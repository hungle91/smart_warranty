import 'notification_plan.dart';
import 'reminder.dart';

abstract interface class NotificationGateway {
  Future<String> timeZoneName();
  Future<Set<int>> pendingIds();
  Future<void> schedule(PlannedNotification notification);
  Future<void> cancel(int id);
}

abstract interface class ReminderSource {
  Future<List<ScheduledReminder>> openReminders();
}

/// Remembers what was scheduled, because the plugin cannot say when or with
/// what content a pending notification will fire.
abstract interface class ScheduleLedger {
  Future<Map<int, String>> read();
  Future<void> write(Map<int, String> scheduled);
}

abstract interface class ReminderStore {
  Future<ScheduledReminder?> find(String reminderId);
  Future<void> save(Reminder reminder);

  /// Open and done warranty reminders of items that are not deleted.
  Stream<List<ScheduledReminder>> watchReminders();
}
