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

/// Snoozing never goes past the warranty end, and the reminder due on the end
/// day itself cannot be snoozed (design section 5.2).
Result<SnoozeOutcome> snooze(
  Reminder reminder, {
  required int today,
  required int warrantyEnd,
  required DateTime now,
}) {
  if (!reminder.isOpen || reminder.type != ReminderType.warrantyAuto) {
    return const Err(ValidationFailure('reminder cannot be snoozed'));
  }
  if (reminder.dueDate >= warrantyEnd || today > warrantyEnd) {
    return const Err(ValidationFailure('no snooze on the last day'));
  }
  final capped = warrantyEnd - today <= snoozeDays;
  return Ok(
    SnoozeOutcome(
      reminder.copyWith(
        snoozedUntil: capped ? warrantyEnd : today + snoozeDays,
        updatedAt: now,
      ),
      capped ? SnoozeLabel.untilLastDay : SnoozeLabel.sevenDays,
    ),
  );
}
