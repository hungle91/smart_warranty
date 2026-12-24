import '../../../core/utils/result.dart';
import 'reminder.dart';

const snoozeDays = 7;

enum SnoozeLabel { sevenDays, untilLastDay }

class SnoozeOutcome {
  const SnoozeOutcome(this.reminder, this.label);

  final Reminder reminder;
  final SnoozeLabel label;
}

Result<Reminder> markDone(Reminder reminder, DateTime now) {
  if (!reminder.isOpen) {
    return const Err(ValidationFailure('reminder is not open'));
  }
  return Ok(
    reminder.copyWith(
      status: ReminderStatus.done,
      snoozedUntil: null,
      updatedAt: now,
    ),
  );
}

class CompletionOutcome {
  const CompletionOutcome(this.closed, this.next, {required this.doneOn});

  final Reminder closed;

  /// The following occurrence of a repeating reminder.
  final Reminder? next;

  /// Epoch day it was done.
  final int doneOn;
}

/// Marks a reminder done. A repeating custom reminder also gets its next
/// occurrence: the old date plus the interval, moved on by whole intervals
/// until it is after [today] so finishing late does not leave it overdue. A
/// maintenance plan counts from [today], the day the work was really done.
/// [newId] makes a UUID.
Result<CompletionOutcome> completeReminder(
  Reminder reminder, {
  required DateTime now,
  required int today,
  required String Function() newId,
}) {
  final done = markDone(reminder, now);
  if (done is! Ok<Reminder>) return Err((done as Err<Reminder>).failure);
  final every = reminder.repeatDays;
  if (!reminder.isUserMade || every <= 0) {
    return Ok(CompletionOutcome(done.value, null, doneOn: today));
  }
  final maintenance = reminder.type == ReminderType.maintenance;
  var due = (maintenance ? today : reminder.dueDate) + every;
  while (due <= today) {
    due += every;
  }
  final id = maintenance
      ? maintenanceReminderId(newId())
      : customReminderId(newId());
  return Ok(
    CompletionOutcome(
      done.value,
      Reminder(
        id: id,
        itemId: reminder.itemId,
        type: reminder.type,
        title: reminder.title,
        dueDate: due,
        timeOfDay: reminder.timeOfDay,
        repeatDays: every,
        notificationId: stableNotificationId(id),
        createdAt: now,
        updatedAt: now,
      ),
      doneOn: today,
    ),
  );
}

/// A snooze moves a reminder a week past the day it fires next, never earlier:
/// one that has not fired yet counts from its fire day, not from today. A
/// warranty reminder never snoozes past the warranty end, and the one due on
/// the end day itself cannot be snoozed (design section 5.2).
Result<SnoozeOutcome> snooze(
  Reminder reminder, {
  required int today,
  required int? warrantyEnd,
  required DateTime now,
}) {
  if (!reminder.isOpen) {
    return const Err(ValidationFailure('reminder cannot be snoozed'));
  }
  final fireDay = reminder.snoozedUntil ?? reminder.dueDate;
  final from = fireDay > today ? fireDay : today;
  if (reminder.isUserMade) {
    return Ok(
      SnoozeOutcome(
        reminder.copyWith(snoozedUntil: from + snoozeDays, updatedAt: now),
        SnoozeLabel.sevenDays,
      ),
    );
  }
  if (reminder.type != ReminderType.warrantyAuto || warrantyEnd == null) {
    return const Err(ValidationFailure('reminder cannot be snoozed'));
  }
  if (reminder.dueDate >= warrantyEnd || from >= warrantyEnd) {
    return const Err(ValidationFailure('no snooze on the last day'));
  }
  final capped = warrantyEnd - from <= snoozeDays;
  return Ok(
    SnoozeOutcome(
      reminder.copyWith(
        snoozedUntil: capped ? warrantyEnd : from + snoozeDays,
        updatedAt: now,
      ),
      capped ? SnoozeLabel.untilLastDay : SnoozeLabel.sevenDays,
    ),
  );
}
