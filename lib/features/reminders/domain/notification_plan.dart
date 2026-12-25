import '../../items/domain/dates.dart';
import 'reminder.dart';

const notificationWindow = 50;

enum NotificationChannelKind { warranty, maintenance, custom, backup, digest }

/// The enum name is the action id the plugin sends back.
enum NotificationAction {
  view,
  check,
  snoozeSevenDays,
  snoozeToLastDay,
  done,
  mute;

  /// The others are handled in the background.
  bool get opensApp => this == view || this == check;
}

const _snoozeLimitDays = 7;

abstract interface class NotificationTexts {
  String channelName(NotificationChannelKind channel);
  String actionLabel(NotificationAction action);
  String warrantyTitle(int daysLeft);
  String warrantyBody(int daysLeft, String itemName, DateTime end);
  String groupTitle(int count);
  String groupLine(String itemName, int daysLeft);
  String returnTitle(int daysLeft);
  String returnBody(String itemName, DateTime end);
  String hiddenReturnBody();
  String repairTitle(int daysLeft);
  String repairBody(String itemName, DateTime end);
  String hiddenTitle();
  String hiddenBody();
  String hiddenCustomBody();
  String groupHiddenBody();
  String backupTitle();

  /// [onThisPhone] is automatic backups kept on the phone itself: they do
  /// not count, and the reminder says why it still comes.
  String backupBody({bool onThisPhone = false});
  String autoBackupTitle();

  /// [needsAction] is a failure that lasts until the user does something.
  String autoBackupBody({required bool needsAction});
  String digestTitle();
  String digestExpiring(int count, int days);
  String digestIncomplete(int count);
  String digestBackup();
}

class ScheduledReminder {
  const ScheduledReminder({
    required this.reminder,
    required this.itemName,
    required this.warrantyEnd,
  });

  final Reminder reminder;
  final String itemName;

  /// Epoch day. Null for reminders that are not tied to a warranty.
  final int? warrantyEnd;
}

class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.fireAt,
    required this.title,
    required this.body,
    required this.payload,
    required this.channel,
    this.lines = const [],
    this.actions = const [],
  });

  final int id;

  /// Local wall-clock time.
  final DateTime fireAt;
  final String title;
  final String body;
  final String payload;
  final NotificationChannelKind channel;

  /// Digest lines of a grouped notification. Empty for a single reminder.
  final List<String> lines;
  final List<NotificationAction> actions;
}

const remindersPayload = 'sw://reminders';
const backupPayload = 'sw://backup';
const autoBackupPayload = 'sw://backup/auto';

DateTime fireTimeOf(Reminder reminder) {
  final date = fromEpochDay(reminder.snoozedUntil ?? reminder.dueDate);
  return DateTime(
    date.year,
    date.month,
    date.day,
    reminder.timeOfDay ~/ 60,
    reminder.timeOfDay % 60,
  );
}

/// What to schedule for the open reminders (design section 6.3): the nearest
/// [limit] reminders from [now] on, with reminders firing on the same day
/// merged into one notification.
///
/// A reminder of today whose time already passed and that never fired is
/// planned at its own time too (the gateway moves it just after now): it was
/// created, or its time set, after that time. [scheduledIds] and [pendingIds]
/// tell which notifications fired: scheduled but no longer pending.
List<PlannedNotification> planNotifications({
  required List<ScheduledReminder> reminders,
  required DateTime now,
  required bool hideItemName,
  required NotificationTexts texts,
  Set<int> scheduledIds = const {},
  Set<int> pendingIds = const {},
  int limit = notificationWindow,
}) {
  final fired = _Fired(scheduledIds, pendingIds);
  final due = [
    for (final d in _dueOf(reminders))
      if (d.fireAt.isAfter(now) || fired.missed(d, now)) d,
  ];
  final window = due.take(limit).toList();
  if (window.isNotEmpty && window.length < due.length) {
    final lastDay = window.last.day;
    window.addAll(due.skip(window.length).takeWhile((d) => d.day == lastDay));
  }
  return _notificationsOf(
    window,
    hideItemName: hideItemName,
    texts: texts,
    // The day's group already fired: a group with the same id would replace it.
    alone: (d) => fired.missed(d, now) && fired.has(_groupId(d.day)),
  );
}

/// The notifications of open reminders that already fired and may still be
/// on screen: only reminders whose own or day-group id is in [scheduledIds],
/// so a reminder added to a day that already fired does not reshape it.
List<PlannedNotification> firedNotifications({
  required List<ScheduledReminder> reminders,
  required DateTime now,
  required Set<int> scheduledIds,
  required Set<int> pendingIds,
  required bool hideItemName,
  required NotificationTexts texts,
}) {
  final fired = _Fired(scheduledIds, pendingIds);
  return _notificationsOf(
    [
      for (final d in _dueOf(reminders))
        if (!d.fireAt.isAfter(now) &&
            !fired.missed(d, now) &&
            (scheduledIds.contains(d.source.reminder.notificationId) ||
                scheduledIds.contains(_groupId(d.day))))
          d,
    ],
    hideItemName: hideItemName,
    texts: texts,
    alone: (d) => scheduledIds.contains(d.source.reminder.notificationId),
  );
}

/// Ids of the notifications that already showed a reminder of today, so the
/// ledger keeps them for the day even once they are off screen.
Set<int> firedTodayIds({
  required List<ScheduledReminder> reminders,
  required DateTime now,
  required Set<int> scheduledIds,
  required Set<int> pendingIds,
}) {
  final fired = _Fired(scheduledIds, pendingIds);
  final today = toEpochDay(now);
  return {
    for (final d in _dueOf(reminders))
      if (d.day == today && !d.fireAt.isAfter(now))
        ..._shownAs(d).where(fired.has),
  };
}

typedef _Due = ({ScheduledReminder source, DateTime fireAt, int day});

int _groupId(int day) => stableNotificationId('group:$day');

/// The ids that may have shown [d]: its own, and its day's group unless the
/// reminder was written after the group fired.
Iterable<int> _shownAs(_Due d) => [
  d.source.reminder.notificationId,
  if (!d.source.reminder.createdAt.isAfter(d.fireAt)) _groupId(d.day),
];

class _Fired {
  const _Fired(this.scheduled, this.pending);

  final Set<int> scheduled;
  final Set<int> pending;

  bool has(int id) => scheduled.contains(id) && !pending.contains(id);

  bool missed(_Due d, DateTime now) =>
      !d.fireAt.isAfter(now) &&
      d.day == toEpochDay(now) &&
      !_shownAs(d).any(has);
}

List<_Due> _dueOf(List<ScheduledReminder> reminders) {
  final due = <_Due>[
    for (final s in reminders)
      if (s.reminder.isOpen)
        (
          source: s,
          fireAt: fireTimeOf(s.reminder),
          day: s.reminder.snoozedUntil ?? s.reminder.dueDate,
        ),
  ];
  due.sort((a, b) {
    final byTime = a.fireAt.compareTo(b.fireAt);
    return byTime != 0
        ? byTime
        : a.source.reminder.id.compareTo(b.source.reminder.id);
  });
  return _onePerItemDay(due);
}

/// Between two syncs a snoozed warranty reminder can land on the day of a
/// later one (design section 5.2.6): the item gets one notification, for the
/// reminder with the latest due date.
List<_Due> _onePerItemDay(List<_Due> due) {
  final latest = <(String, int), _Due>{};
  for (final d in due) {
    final r = d.source.reminder;
    if (r.type != ReminderType.warrantyAuto || r.itemId == null) continue;
    final key = (r.itemId!, d.day);
    final kept = latest[key];
    if (kept == null || r.dueDate > kept.source.reminder.dueDate) {
      latest[key] = d;
    }
  }
  return [
    for (final d in due)
      if (d.source.reminder.type != ReminderType.warrantyAuto ||
          d.source.reminder.itemId == null ||
          identical(latest[(d.source.reminder.itemId!, d.day)], d))
        d,
  ];
}

List<PlannedNotification> _notificationsOf(
  List<_Due> window, {
  required bool hideItemName,
  required NotificationTexts texts,
  required bool Function(_Due) alone,
}) {
  // Keyed by day for a group, by reminder id for one shown alone.
  final byDay = <Object, List<_Due>>{};
  final planned = <PlannedNotification>[];
  for (final d in window) {
    final r = d.source.reminder;
    if (r.isUserMade) {
      planned.add(
        PlannedNotification(
          id: r.notificationId,
          fireAt: d.fireAt,
          title: hideItemName ? texts.hiddenTitle() : r.title,
          body: hideItemName ? texts.hiddenCustomBody() : d.source.itemName,
          payload: r.itemId == null
              ? remindersPayload
              : 'sw://item/${r.itemId}?r=${Uri.encodeQueryComponent(r.id)}',
          channel: r.type == ReminderType.maintenance
              ? NotificationChannelKind.maintenance
              : NotificationChannelKind.custom,
          actions: const [
            NotificationAction.view,
            NotificationAction.done,
            NotificationAction.snoozeSevenDays,
          ],
        ),
      );
    } else if (r.type == ReminderType.returnAuto) {
      final end = returnEndOf(r);
      planned.add(
        PlannedNotification(
          id: r.notificationId,
          fireAt: d.fireAt,
          title: hideItemName
              ? texts.hiddenTitle()
              : texts.returnTitle(end - d.day),
          body: hideItemName
              ? texts.hiddenReturnBody()
              : texts.returnBody(d.source.itemName, fromEpochDay(end)),
          payload: r.itemId == null
              ? remindersPayload
              : 'sw://item/${r.itemId}?r=${Uri.encodeQueryComponent(r.id)}',
          channel: NotificationChannelKind.warranty,
          actions: const [NotificationAction.view, NotificationAction.done],
        ),
      );
    } else if (r.type == ReminderType.repairWarranty) {
      final end = repairWarrantyEndOf(r);
      planned.add(
        PlannedNotification(
          id: r.notificationId,
          fireAt: d.fireAt,
          title: hideItemName
              ? texts.hiddenTitle()
              : texts.repairTitle(end - d.day),
          body: hideItemName
              ? texts.hiddenBody()
              : texts.repairBody(d.source.itemName, fromEpochDay(end)),
          payload: r.itemId == null
              ? remindersPayload
              : 'sw://item/${r.itemId}?r=${Uri.encodeQueryComponent(r.id)}',
          channel: NotificationChannelKind.warranty,
          actions: const [NotificationAction.view, NotificationAction.done],
        ),
      );
    } else {
      byDay.putIfAbsent(alone(d) ? r.id : d.day, () => []).add(d);
    }
  }
  for (final group in byDay.values) {
    final day = group.first.day;
    final fireAt = group.first.fireAt;
    int daysLeft(ScheduledReminder s) =>
        s.warrantyEnd == null ? 0 : s.warrantyEnd! - day;
    if (group.length == 1) {
      final s = group.single.source;
      final r = s.reminder;
      final payload = r.itemId == null
          ? remindersPayload
          : 'sw://item/${r.itemId}?r=${Uri.encodeQueryComponent(r.id)}';
      final left = daysLeft(s);
      planned.add(
        PlannedNotification(
          id: r.notificationId,
          fireAt: fireAt,
          title: hideItemName ? texts.hiddenTitle() : texts.warrantyTitle(left),
          body: hideItemName
              ? texts.hiddenBody()
              : texts.warrantyBody(
                  left,
                  s.itemName,
                  s.warrantyEnd == null
                      ? fromEpochDay(r.dueDate)
                      : fromEpochDay(s.warrantyEnd!),
                ),
          payload: payload,
          channel: NotificationChannelKind.warranty,
          actions: r.type == ReminderType.warrantyAuto && s.warrantyEnd != null
              ? _actionsFor(left)
              : const [],
        ),
      );
    } else {
      planned.add(
        PlannedNotification(
          id: _groupId(day),
          fireAt: fireAt,
          title: texts.groupTitle(group.length),
          body: hideItemName
              ? texts.groupHiddenBody()
              : texts.groupLine(
                  group.first.source.itemName,
                  daysLeft(group.first.source),
                ),
          payload: remindersPayload,
          channel: NotificationChannelKind.warranty,
          lines: hideItemName
              ? const []
              : [
                  for (final g in group)
                    texts.groupLine(g.source.itemName, daysLeft(g.source)),
                ],
        ),
      );
    }
  }
  planned.sort((a, b) => a.fireAt.compareTo(b.fireAt));
  return planned;
}

List<NotificationAction> _actionsFor(int daysLeft) {
  if (daysLeft <= 0) return const [NotificationAction.check];
  if (daysLeft <= _snoozeLimitDays) {
    return const [
      NotificationAction.check,
      NotificationAction.done,
      NotificationAction.snoozeToLastDay,
    ];
  }
  return const [
    NotificationAction.check,
    NotificationAction.snoozeSevenDays,
    NotificationAction.mute,
  ];
}
