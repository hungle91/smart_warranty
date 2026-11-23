import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../items/domain/dates.dart';
import '../domain/notification_plan.dart';
import '../domain/notification_ports.dart';
import '../domain/reminder.dart' as model;
import '../domain/reminder_actions.dart' as actions;

/// What the Reminders tab does to a reminder. Each call returns the state
/// before the change so the caller can offer Undo.
class ReminderController {
  ReminderController(this._store, this._reschedule, this._clock);

  final ReminderStore _store;
  final Future<void> Function() _reschedule;
  final Clock _clock;

  Future<model.Reminder?> markDone(ScheduledReminder source) async {
    final done = actions.markDone(source.reminder, _clock());
    if (done is! Ok<model.Reminder>) return null;
    await _save(done.value);
    return source.reminder;
  }

  Future<({model.Reminder previous, actions.SnoozeLabel label})?> snooze(
    ScheduledReminder source,
  ) async {
    final end = source.warrantyEnd;
    if (end == null) return null;
    final now = _clock();
    final result = actions.snooze(
      source.reminder,
      today: toEpochDay(now),
      warrantyEnd: end,
      now: now,
    );
    if (result is! Ok<actions.SnoozeOutcome>) return null;
    await _save(result.value.reminder);
    return (previous: source.reminder, label: result.value.label);
  }

  Future<void> undo(model.Reminder previous) => _save(previous);

  Future<void> _save(model.Reminder reminder) async {
    await _store.save(reminder);
    try {
      await _reschedule();
    } on Object {
      // The daily job and the next foreground run schedule again.
    }
  }
}
