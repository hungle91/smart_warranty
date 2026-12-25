import '../../../core/utils/clock.dart';
import '../domain/monthly_digest.dart';
import '../domain/notification_plan.dart';
import '../domain/notification_ports.dart';
import '../domain/reminder.dart';

class NotificationScheduler {
  NotificationScheduler({
    required this.gateway,
    required this.source,
    required this.ledger,
    required this.texts,
    required this.clock,
    Future<bool> Function()? hideItemName,
    this.recordError,
    this.backupReminder,
    this.digest,
    this.autoBackupAlert,
  }) : hideItemName = hideItemName ?? (() async => false);

  final NotificationGateway gateway;
  final ReminderSource source;
  final ScheduleLedger ledger;
  final Future<NotificationTexts> Function() texts;
  final Clock clock;
  final Future<bool> Function() hideItemName;
  final Future<PlannedNotification?> Function(
    DateTime now,
    NotificationTexts texts,
  )?
  backupReminder;

  /// The next monthly digest. [pending] and [fired] tell about the one of the
  /// current month, see `nextDigestAt`.
  final Future<PlannedNotification?> Function(
    DateTime now,
    NotificationTexts texts, {
    required bool pending,
    required bool fired,
  })?
  digest;

  /// The notice of failing automatic backups. Its time is when the failures
  /// became worth telling, which is in the past by the time anything runs. So
  /// unlike the others it counts as up to date once it fired, and is left
  /// alone for as long as it is planned unchanged: scheduling it again would
  /// show it again.
  final Future<PlannedNotification?> Function(NotificationTexts texts)?
  autoBackupAlert;
  final Future<void> Function(Object error)? recordError;

  Future<void> _last = Future.value();

  /// Runs one after another, so a foreground run and a sync hook never
  /// interleave their cancels and schedules.
  Future<void> run() {
    final next = _last.catchError((_) {}).then((_) => _run());
    _last = next;
    return next;
  }

  Future<void> _run() async {
    try {
      await _plan();
    } on Object catch (e) {
      try {
        await recordError?.call(e);
      } on Object {
        // The original failure matters more than a failed record of it.
      }
      rethrow;
    }
  }

  Future<void> _plan() async {
    final now = clock();
    final words = await texts();
    final open = await source.openReminders();
    final hide = await hideItemName();
    final zone = await gateway.prepare(words);
    final known = await ledger.read();
    final pending = await gateway.pendingIds();
    final upcoming = planNotifications(
      reminders: open,
      now: now,
      hideItemName: hide,
      texts: words,
      scheduledIds: known.keys.toSet(),
      pendingIds: pending,
    );
    final digestId = digestIdOf(now);
    final digestFired =
        known.containsKey(digestId) && !pending.contains(digestId);
    final nextDigest = await digest?.call(
      now,
      words,
      pending: pending.contains(digestId),
      fired: digestFired,
    );
    final alert = await autoBackupAlert?.call(words);
    final planned = [
      ...upcoming,
      ?await backupReminder?.call(now, words),
      ?nextDigest,
      ?alert,
    ];
    final wanted = {for (final n in planned) n.id: _fingerprint(n, zone)};
    // A notification that fired stays on screen until its reminder closes or
    // what it says changes (App Lock, rename, language).
    final shown = <int, String>{
      for (final n in firedNotifications(
        reminders: open,
        now: now,
        scheduledIds: known.keys.toSet(),
        pendingIds: pending,
        hideItemName: hide,
        texts: words,
      ))
        if (!wanted.containsKey(n.id) && known[n.id] == _fingerprint(n, zone))
          n.id: known[n.id]!,
      // This month's digest stays until the next month. Its entry is also what
      // says that it was shown.
      if (digestFired) digestId: known[digestId]!,
    };
    // Removed from screen but kept until the day ends, so a reminder of today
    // that already showed is not caught up again.
    final firedToday = <int, String>{
      for (final id in firedTodayIds(
        reminders: open,
        now: now,
        scheduledIds: known.keys.toSet(),
        pendingIds: pending,
      ))
        if (!wanted.containsKey(id) && !shown.containsKey(id)) id: _offScreen,
    };

    for (final id in {...known.keys, ...pending}) {
      if (!wanted.containsKey(id) &&
          !shown.containsKey(id) &&
          (known[id] != _offScreen || pending.contains(id))) {
        await gateway.cancel(id);
      }
    }
    final reminderNotificationIds = {for (final n in upcoming) n.id};
    final scheduled = <int, String>{...firedToday, ...shown};
    for (final n in planned) {
      final fingerprint = wanted[n.id]!;
      final upToDate =
          known[n.id] == fingerprint &&
          (pending.contains(n.id) || n.id == alert?.id);
      try {
        if (!upToDate) {
          // A reminder snoozed in the app leaves no stale copy on screen; the
          // backup reminder keeps its shown copy until the next one fires.
          if (reminderNotificationIds.contains(n.id) &&
              known.containsKey(n.id) &&
              !pending.contains(n.id)) {
            await gateway.cancel(n.id);
          }
          await gateway.schedule(n);
        }
        scheduled[n.id] = fingerprint;
      } on Object {
        // Left out of the ledger, so the next run tries it again.
      }
    }
    await ledger.write(scheduled);
  }

  static const _offScreen = '';

  String _fingerprint(PlannedNotification n, String zone) {
    final parts = [
      zone,
      n.fireAt.toIso8601String(),
      n.title,
      n.body,
      n.payload,
      n.channel.name,
      ...n.lines,
      ...n.actions.map((a) => a.name),
    ];
    return stableNotificationId(parts.join('|')).toString();
  }
}
