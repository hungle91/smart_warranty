import 'notification_plan.dart';
import 'reminder.dart';
import 'reminder_actions.dart';

abstract interface class NotificationGateway {
  /// Called at the start of every scheduling run, before any other call: the
  /// device time zone, action labels and channel names can change while the
  /// process lives. Returns the time zone name.
  Future<String> prepare(NotificationTexts texts);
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

  /// Writes a finished reminder and its next occurrence, or neither. A
  /// maintenance plan also gets its record in the service history.
  Future<void> complete(CompletionOutcome outcome);

  /// Takes [complete] back: puts [previous] in place again and removes the
  /// next occurrence [nextId] and the maintenance record.
  Future<void> reopen(Reminder previous, {String? nextId});

  Future<void> delete(String reminderId);

  /// Open and done reminders of items that are not deleted.
  Stream<List<ScheduledReminder>> watchReminders();
}
