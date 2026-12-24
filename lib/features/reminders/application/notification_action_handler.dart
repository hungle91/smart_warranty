import 'package:uuid/uuid.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../items/domain/dates.dart';
import '../../items/domain/item_repository.dart';
import '../domain/custom_reminder.dart';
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
    String Function()? newId,
  }) : newId = newId ?? (() => customReminderId(const Uuid().v4()));

  final ReminderStore store;
  final ItemRepository items;
  final Future<void> Function() reschedule;
  final Clock clock;
  final String Function() newId;

  Future<void> handle({String? actionId, String? payload}) async {
    final link = parseNotificationPayload(payload);
    final action = NotificationAction.values
        .where((a) => a.name == actionId)
        .firstOrNull;
    if (link is! ItemLink || action == null) return;
    switch (action) {
      case NotificationAction.view:
      case NotificationAction.check:
        return;
      case NotificationAction.mute:
        await items.setRemindersEnabled(link.itemId, false);
      case NotificationAction.done:
        await _complete(link);
      case NotificationAction.snoozeSevenDays:
      case NotificationAction.snoozeToLastDay:
        await _update(link, (found, now) {
          return switch (snooze(
            found.reminder,
            today: toEpochDay(now),
            warrantyEnd: found.warrantyEnd,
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

  Future<void> _complete(ItemLink link) async {
    final reminderId = link.reminderId;
    if (reminderId == null) return;
    final found = await store.find(reminderId);
    if (found == null || found.reminder.itemId != link.itemId) return;
    final now = clock();
    final outcome = completeReminder(
      found.reminder,
      now: now,
      today: toEpochDay(now),
      newId: newId,
    );
    if (outcome case Ok(:final value)) {
      await store.saveAll([value.closed, ?value.next]);
    }
  }
}
