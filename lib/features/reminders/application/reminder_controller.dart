import '../../../core/analytics/analytics_service.dart';

import 'package:uuid/uuid.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../items/domain/dates.dart';
import '../domain/custom_reminder.dart';
import '../domain/notification_plan.dart';
import '../domain/notification_ports.dart';
import '../domain/reminder.dart' as model;
import '../domain/reminder_actions.dart' as actions;

/// What it takes to put a reminder back: its state before the change, and a
/// following occurrence that the change created and Undo has to remove.
class ReminderUndo {
  const ReminderUndo(this.previous, {this.removeId});

  final model.Reminder previous;
  final String? removeId;
}

/// What the Reminders tab does to a reminder. Each change returns what Undo
/// needs.
class ReminderController {
  ReminderController(
    this._store,
    this._reschedule,
    this._clock, {
    String Function()? newId,
    this._analytics = const NoopAnalytics(),
  }) : _newId = newId ?? (() => customReminderId(const Uuid().v4()));

  final ReminderStore _store;
  final Future<void> Function() _reschedule;
  final Clock _clock;
  final String Function() _newId;
  final AnalyticsService _analytics;

  Future<ReminderUndo?> markDone(ScheduledReminder source) async {
    final now = _clock();
    final outcome = actions.completeReminder(
      source.reminder,
      now: now,
      today: toEpochDay(now),
      newId: _newId,
    );
    if (outcome is! Ok<actions.CompletionOutcome>) return null;
    final value = outcome.value;
    await _store.saveAll([value.closed, ?value.next]);
    _analytics.reminderDone();
    await _schedule();
    return ReminderUndo(source.reminder, removeId: value.next?.id);
  }

  Future<({ReminderUndo undo, actions.SnoozeLabel label})?> snooze(
    ScheduledReminder source,
  ) async {
    final now = _clock();
    final result = actions.snooze(
      source.reminder,
      today: toEpochDay(now),
      warrantyEnd: source.warrantyEnd,
      now: now,
    );
    if (result is! Ok<actions.SnoozeOutcome>) return null;
    await _store.save(result.value.reminder);
    await _schedule();
    return (undo: ReminderUndo(source.reminder), label: result.value.label);
  }

  Future<void> undo(ReminderUndo undo) async {
    await _store.save(undo.previous);
    final remove = undo.removeId;
    if (remove != null) await _store.delete(remove);
    await _schedule();
  }

  /// Creates a custom reminder, or updates [base] when given. Moving the date
  /// of an existing one clears its snooze.
  Future<model.Reminder> saveCustom({
    model.Reminder? base,
    required String itemId,
    required String title,
    required int dueDay,
    required int timeOfDay,
    required int repeatDays,
  }) async {
    final now = _clock();
    final saved = base == null
        ? newCustomReminder(
            id: _newId(),
            itemId: itemId,
            title: title,
            dueDay: dueDay,
            timeOfDay: timeOfDay,
            repeatDays: repeatDays,
            now: now,
          )
        : base.copyWith(
            itemId: itemId,
            title: title.trim(),
            dueDate: dueDay,
            timeOfDay: timeOfDay,
            repeatDays: repeatDays,
            snoozedUntil: dueDay == base.dueDate ? base.snoozedUntil : null,
            updatedAt: now,
          );
    await _store.save(saved);
    if (base == null) _analytics.reminderCreated(ReminderKind.custom);
    await _schedule();
    return saved;
  }

  Future<void> delete(model.Reminder reminder) async {
    await _store.delete(reminder.id);
    await _schedule();
  }

  Future<void> restore(model.Reminder reminder) async {
    await _store.save(reminder);
    await _schedule();
  }

  Future<void> _schedule() async {
    try {
      await _reschedule();
    } on Object {
      // The daily job and the next foreground run schedule again.
    }
  }
}
