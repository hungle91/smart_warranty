import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../items/domain/dates.dart';
import '../../items/domain/item_repository.dart';
import '../domain/notification_link.dart';
import '../domain/notification_plan.dart';
import '../domain/notification_ports.dart';
import '../domain/reminder.dart';
import '../domain/reminder_actions.dart';

/// Applies a notification action (Done, Snooze, Stop reminding) without the
/// UI, then schedules again so the handled notification disappears.
class NotificationActionHandler {
  NotificationActionHandler({
    required this.store,
    required this.items,
    required this.reschedule,
    required this.clock,
  });

  final ReminderStore store;
  final ItemRepository items;
  final Future<void> Function() reschedule;
  final Clock clock;

  Future<void> handle({String? actionId, String? payload}) async {
    final link = parseNotificationPayload(payload);
    final action = NotificationAction.values
        .where((a) => a.name == actionId)
        .firstOrNull;
    if (link is! ItemLink || action == null) return;
    switch (action) {
      case NotificationAction.view:
        return;
      case NotificationAction.mute:
        await items.setRemindersEnabled(link.itemId, false);
      case NotificationAction.done:
        await _update(link, (found, now) => markDone(found.reminder, now));
      case NotificationAction.snoozeSevenDays:
      case NotificationAction.snoozeToLastDay:
        await _update(link, (found, now) {
          final end = found.warrantyEnd;
          if (end == null) {
            return const Err(ValidationFailure('reminder has no warranty end'));
          }
          return switch (snooze(
            found.reminder,
            today: toEpochDay(now),
            warrantyEnd: end,
            now: now,
          )) {
            Ok(:final value) => Ok(value.reminder),
            Err(:final failure) => Err(failure),
          };
        });
    }
    await reschedule();
  }

  Future<void> _update(
    ItemLink link,
    Result<Reminder> Function(ScheduledReminder found, DateTime now) change,
  ) async {
    final reminderId = link.reminderId;
    if (reminderId == null) return;
    final found = await store.find(reminderId);
    if (found == null || found.reminder.itemId != link.itemId) return;
    if (change(found, clock()) case Ok(:final value)) await store.save(value);
  }
}
