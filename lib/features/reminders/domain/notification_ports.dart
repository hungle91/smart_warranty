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

/// Remembers what was scheduled, and what fired and may still be on screen,
/// because the plugin cannot say when or with what content a notification
/// fires or what it showed.
abstract interface class ScheduleLedger {
  Future<Map<int, String>> read();
  Future<void> write(Map<int, String> scheduled);
}

abstract interface class ReminderStore {
  Future<ScheduledReminder?> find(String reminderId);
  Future<void> save(Reminder reminder);

  /// Writes all of them or none, for a reminder and its next occurrence.
  Future<void> saveAll(List<Reminder> reminders);

  Future<void> delete(String reminderId);

  /// Open and done reminders of items that are not deleted.
  Stream<List<ScheduledReminder>> watchReminders();
}
