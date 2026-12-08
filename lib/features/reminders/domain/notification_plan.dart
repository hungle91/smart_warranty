import '../../items/domain/dates.dart';
import 'reminder.dart';

const notificationWindow = 50;

enum NotificationChannelKind { warranty, maintenance, custom, backup }

/// The enum name is the action id the plugin sends back.
enum NotificationAction { view, snoozeSevenDays, snoozeToLastDay, done, mute }

const _snoozeLimitDays = 7;

abstract interface class NotificationTexts {
  String channelName(NotificationChannelKind channel);
  String actionLabel(NotificationAction action);
  String warrantyTitle(int daysLeft);
  String warrantyBody(int daysLeft, String itemName, DateTime end);
  String groupTitle(int count);
  String groupLine(String itemName, int daysLeft);
  String hiddenTitle();
  String hiddenBody();
  String hiddenCustomBody();
  String groupHiddenBody();
  String backupTitle();
  String backupBody();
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
List<PlannedNotification> planNotifications({
  required List<ScheduledReminder> reminders,
  required DateTime now,
  required bool hideItemName,
  required NotificationTexts texts,
  int limit = notificationWindow,
}) {
  final due = [
    for (final d in _dueOf(reminders))
      if (d.fireAt.isAfter(now)) d,
  ];
  final window = due.take(limit).toList();
  if (window.isNotEmpty && window.length < due.length) {
    final lastDay = window.last.day;
    window.addAll(due.skip(window.length).takeWhile((d) => d.day == lastDay));
  }
  return _notificationsOf(window, hideItemName: hideItemName, texts: texts);
}

/// The notifications of open reminders that already fired and may still be
/// on screen: only reminders whose own or day-group id is in [scheduledIds],
/// so a reminder added to a day that already fired does not reshape it.
List<PlannedNotification> firedNotifications({
  required List<ScheduledReminder> reminders,
  required DateTime now,
  required Set<int> scheduledIds,
  required bool hideItemName,
  required NotificationTexts texts,
}) => _notificationsOf(
  [
    for (final d in _dueOf(reminders))
      if (!d.fireAt.isAfter(now) &&
          (scheduledIds.contains(d.source.reminder.notificationId) ||
              scheduledIds.contains(_groupId(d.day))))
        d,
  ],
  hideItemName: hideItemName,
  texts: texts,
);

typedef _Due = ({ScheduledReminder source, DateTime fireAt, int day});

int _groupId(int day) => stableNotificationId('group:$day');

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
}) {
  final byDay = <int, List<_Due>>{};
  final planned = <PlannedNotification>[];
  for (final d in window) {
    final r = d.source.reminder;
    if (r.type == ReminderType.custom) {
      planned.add(
        PlannedNotification(
          id: r.notificationId,
          fireAt: d.fireAt,
          title: hideItemName ? texts.hiddenTitle() : r.title,
          body: hideItemName ? texts.hiddenCustomBody() : d.source.itemName,
          payload: r.itemId == null
              ? remindersPayload
              : 'sw://item/${r.itemId}?r=${Uri.encodeQueryComponent(r.id)}',
          channel: NotificationChannelKind.custom,
          actions: const [
            NotificationAction.view,
            NotificationAction.done,
            NotificationAction.snoozeSevenDays,
          ],
        ),
      );
    } else {
      byDay.putIfAbsent(d.day, () => []).add(d);
    }
  }
  for (final entry in byDay.entries) {
    final group = entry.value;
    final fireAt = group.first.fireAt;
    int daysLeft(ScheduledReminder s) =>
        s.warrantyEnd == null ? 0 : s.warrantyEnd! - entry.key;
    if (group.length == 1) {
      final s = group.single.source;
      final r = s.reminder;
      final payload = r.itemId == null
          ? remindersPayload
          : 'sw://item/${r.itemId}?r=${Uri.encodeQueryComponent(r.id)}';
      final channel = switch (r.type) {
        ReminderType.maintenance => NotificationChannelKind.maintenance,
        ReminderType.custom => NotificationChannelKind.custom,
        _ => NotificationChannelKind.warranty,
      };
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
          channel: channel,
          actions: r.type == ReminderType.warrantyAuto && s.warrantyEnd != null
              ? _actionsFor(left)
              : const [],
        ),
      );
    } else {
      planned.add(
        PlannedNotification(
          id: _groupId(entry.key),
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
  if (daysLeft <= 0) return const [NotificationAction.view];
  if (daysLeft <= _snoozeLimitDays) {
    return const [
      NotificationAction.view,
      NotificationAction.done,
      NotificationAction.snoozeToLastDay,
    ];
  }
  return const [
    NotificationAction.view,
    NotificationAction.snoozeSevenDays,
    NotificationAction.mute,
  ];
}
