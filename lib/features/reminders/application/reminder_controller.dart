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
  const ReminderUndo(this.previous, {required this.writtenAt, this.removeId});

  final model.Reminder previous;

  /// The `updatedAt` the change wrote. A different one means something else
  /// changed the reminder since, and Undo would overwrite that.
  final DateTime writtenAt;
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
  }) : _newId = newId ?? const Uuid().v4;

  final ReminderStore _store;
  final Future<void> Function() _reschedule;
  final Clock _clock;
  final String Function() _newId;

  /// The list may be stale: a notification action changes reminders from
  /// another isolate. Null when the reminder is gone or no longer open.
  Future<ScheduledReminder?> _current(ScheduledReminder shown) async {
    final stored = await _store.find(shown.reminder.id);
    return stored != null && stored.reminder.isOpen ? stored : null;
  }

  Future<ReminderUndo?> markDone(ScheduledReminder shown) async {
    final current = await _current(shown);
    if (current == null) return null;
    final now = _clock();
    final outcome = actions.completeReminder(
      current.reminder,
      now: now,
      today: toEpochDay(now),
      newId: _newId,
    );
    if (outcome is! Ok<actions.CompletionOutcome>) return null;
    final value = outcome.value;
    await _store.complete(value);
    await _schedule();
    return ReminderUndo(
      current.reminder,
      writtenAt: now,
      removeId: value.next?.id,
    );
  }

  Future<({ReminderUndo undo, actions.SnoozeLabel label})?> snooze(
    ScheduledReminder shown,
  ) async {
    final current = await _current(shown);
    if (current == null) return null;
    final now = _clock();
    final result = actions.snooze(
      current.reminder,
      today: toEpochDay(now),
      warrantyEnd: current.warrantyEnd,
      now: now,
    );
    if (result is! Ok<actions.SnoozeOutcome>) return null;
    await _store.save(result.value.reminder);
    await _schedule();
    return (
      undo: ReminderUndo(current.reminder, writtenAt: now),
      label: result.value.label,
    );
  }

  Future<void> undo(ReminderUndo undo) async {
    final stored = await _store.find(undo.previous.id);
    // The DB keeps whole UTC milliseconds, so DateTime == never matches.
    if (stored?.reminder.updatedAt.millisecondsSinceEpoch !=
        undo.writtenAt.millisecondsSinceEpoch) {
      return;
    }
    await _store.reopen(undo.previous, nextId: undo.removeId);
    await _schedule();
  }

  /// Creates a custom reminder, or a maintenance plan when [type] says so, or
  /// updates [base] when given. Moving the date
  /// of an existing one clears its snooze. The edit lands on the stored
  /// reminder, so a status changed from a notification meanwhile is kept;
  /// null when it was deleted meanwhile.
  Future<model.Reminder?> saveCustom({
    model.Reminder? base,
    model.ReminderType type = model.ReminderType.custom,
    required String itemId,
    required String title,
    required int dueDay,
    required int timeOfDay,
    required int repeatDays,
  }) async {
    final now = _clock();
    final model.Reminder saved;
    if (base == null) {
      saved = newCustomReminder(
        id: type == model.ReminderType.maintenance
            ? model.maintenanceReminderId(_newId())
            : model.customReminderId(_newId()),
        itemId: itemId,
        title: title,
        dueDay: dueDay,
        timeOfDay: timeOfDay,
        repeatDays: repeatDays,
        now: now,
        type: type,
      );
    } else {
      final stored = (await _store.find(base.id))?.reminder;
      if (stored == null) return null;
      saved = stored.copyWith(
        itemId: itemId,
        title: title.trim(),
        dueDate: dueDay,
        timeOfDay: timeOfDay,
        repeatDays: repeatDays,
        snoozedUntil: dueDay == stored.dueDate ? stored.snoozedUntil : null,
        updatedAt: now,
      );
    }
    await _store.save(saved);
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
