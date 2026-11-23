import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/reminders/domain/reminder_actions.dart';

void main() {
  const end = 1000;
  final now = DateTime.utc(2026, 6, 15);

  Reminder reminder(int offset, {ReminderStatus? status}) => Reminder(
    id: 'warranty:i:$offset',
    itemId: 'i',
    type: ReminderType.warrantyAuto,
    dueDate: end - offset,
    status: status ?? ReminderStatus.open,
    notificationId: 1,
    createdAt: now,
    updatedAt: now,
  );

  T ok<T>(Result<T> r) => (r as Ok<T>).value;

  test('done closes only that reminder', () {
    final done = ok(markDone(reminder(7), now));
    expect(done.status, ReminderStatus.done);
    expect(done.snoozedUntil, isNull);
  });

  test('done fails on a reminder that is not open', () {
    expect(
      markDone(reminder(7, status: ReminderStatus.dismissed), now),
      isA<Err<Reminder>>(),
    );
  });

  test('snooze adds 7 days with the plain label', () {
    final result = ok(
      snooze(reminder(30), today: end - 30, warrantyEnd: end, now: now),
    );
    expect(result.reminder.snoozedUntil, end - 23);
    expect(result.label, SnoozeLabel.sevenDays);
    expect(result.reminder.status, ReminderStatus.open);
  });

  test('snooze with 3 days left stops at the warranty end', () {
    final result = ok(
      snooze(reminder(7), today: end - 3, warrantyEnd: end, now: now),
    );
    expect(result.reminder.snoozedUntil, end);
    expect(result.label, SnoozeLabel.untilLastDay);
  });

  test('snooze with exactly 7 days left uses the last day label', () {
    final result = ok(
      snooze(reminder(7), today: end - 7, warrantyEnd: end, now: now),
    );
    expect(result.reminder.snoozedUntil, end);
    expect(result.label, SnoozeLabel.untilLastDay);
  });

  test('the 0 day reminder cannot be snoozed', () {
    expect(
      snooze(reminder(0), today: end, warrantyEnd: end, now: now),
      isA<Err<SnoozeOutcome>>(),
    );
  });

  test('snooze fails after the warranty end or on a closed reminder', () {
    expect(
      snooze(reminder(7), today: end + 1, warrantyEnd: end, now: now),
      isA<Err<SnoozeOutcome>>(),
    );
    expect(
      snooze(
        reminder(7, status: ReminderStatus.done),
        today: end - 3,
        warrantyEnd: end,
        now: now,
      ),
      isA<Err<SnoozeOutcome>>(),
    );
  });
}
