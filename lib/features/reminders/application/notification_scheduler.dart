import '../../../core/utils/clock.dart';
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
    final planned = [
      ...planNotifications(
        reminders: await source.openReminders(),
        now: now,
        hideItemName: await hideItemName(),
        texts: words,
      ),
      ?await backupReminder?.call(now, words),
    ];
    final zone = await gateway.timeZoneName();
    final known = await ledger.read();
    final pending = await gateway.pendingIds();
    final wanted = {for (final n in planned) n.id: _fingerprint(n, zone)};

    for (final id in {...known.keys, ...pending}) {
      if (!wanted.containsKey(id)) await gateway.cancel(id);
    }
    final scheduled = <int, String>{};
    for (final n in planned) {
      final fingerprint = wanted[n.id]!;
      final upToDate = known[n.id] == fingerprint && pending.contains(n.id);
      try {
        if (!upToDate) await gateway.schedule(n);
        scheduled[n.id] = fingerprint;
      } on Object {
        // Left out of the ledger, so the next run tries it again.
      }
    }
    await ledger.write(scheduled);
  }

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
