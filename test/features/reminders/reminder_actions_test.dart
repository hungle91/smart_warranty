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

  test('snoozing one that has not fired yet never pulls it earlier', () {
    final result = ok(
      snooze(reminder(30), today: end - 50, warrantyEnd: end, now: now),
    );
    expect(result.reminder.snoozedUntil, end - 23);
    expect(result.label, SnoozeLabel.sevenDays);
  });

  test('a snooze that already reaches the warranty end cannot go on', () {
    expect(
      snooze(
        reminder(30).copyWith(snoozedUntil: end),
        today: end - 5,
        warrantyEnd: end,
        now: now,
      ),
      isA<Err<SnoozeOutcome>>(),
    );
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

  group('custom reminders', () {
    Reminder custom({int repeat = 0, int due = 5000}) => Reminder(
      id: 'custom:c1',
      itemId: 'i',
      type: ReminderType.custom,
      title: 'Clean the filter',
      dueDate: due,
      timeOfDay: 600,
      repeatDays: repeat,
      notificationId: 1,
      createdAt: now,
      updatedAt: now,
    );

    test('done on a reminder that repeats every 90 days adds the next', () {
      final outcome = ok(
        completeReminder(
          custom(repeat: 90),
          now: now,
          today: 5000,
          newId: () => 'c2',
        ),
      );
      expect(outcome.closed.status, ReminderStatus.done);
      final next = outcome.next!;
      expect(next.dueDate, 5090);
      expect(next.id, 'custom:c2');
      expect(next.status, ReminderStatus.open);
      expect(next.title, 'Clean the filter');
      expect(next.timeOfDay, 600);
      expect(next.repeatDays, 90);
      expect(next.notificationId, stableNotificationId('custom:c2'));
    });

    test('finishing late moves the next one past today', () {
      final outcome = ok(
        completeReminder(
          custom(repeat: 30),
          now: now,
          today: 5100,
          newId: () => 'c2',
        ),
      );
      expect(outcome.next!.dueDate, 5120);
    });

    test('without a repeat it only closes', () {
      final outcome = ok(
        completeReminder(custom(), now: now, today: 5000, newId: () => 'c2'),
      );
      expect(outcome.closed.status, ReminderStatus.done);
      expect(outcome.next, isNull);
    });

    test('a warranty reminder never repeats', () {
      final outcome = ok(
        completeReminder(
          reminder(7).copyWith(repeatDays: 30),
          now: now,
          today: 5000,
          newId: () => 'x',
        ),
      );
      expect(outcome.next, isNull);
    });

    test('snoozing before the due day moves a week past it', () {
      final result = ok(
        snooze(custom(), today: 4980, warrantyEnd: null, now: now),
      );
      expect(result.reminder.snoozedUntil, 5007);
    });

    test('snooze moves a week on whatever the warranty says', () {
      final result = ok(
        snooze(custom(), today: 5000, warrantyEnd: null, now: now),
      );
      expect(result.reminder.snoozedUntil, 5007);
      expect(result.label, SnoozeLabel.sevenDays);
      final past = ok(
        snooze(custom(), today: 5000, warrantyEnd: 4000, now: now),
      );
      expect(past.reminder.snoozedUntil, 5007);
    });
  });

  group('maintenance plans', () {
    Reminder plan({int due = 5000}) => Reminder(
      id: 'maintenance:m1',
      itemId: 'i',
      type: ReminderType.maintenance,
      title: 'Clean the filter',
      dueDate: due,
      timeOfDay: 600,
      repeatDays: 90,
      notificationId: 1,
      createdAt: now,
      updatedAt: now,
    );

    Reminder nextAfter(int today) =>
        ok(completeReminder(plan(), now: now, today: today, newId: () => 'm2'))
            .next!;

    test('the next one counts from the day it was done', () {
      expect(nextAfter(5000).dueDate, 5090);
      expect(nextAfter(5020).dueDate, 5110);
      expect(nextAfter(4990).dueDate, 5080);
    });

    test('the next one is a plan of its own with the same settings', () {
      final next = nextAfter(5000);
      expect(
        (next.id, next.type),
        ('maintenance:m2', ReminderType.maintenance),
      );
      expect((next.title, next.timeOfDay), ('Clean the filter', 600));
      expect((next.repeatDays, next.itemId, next.isOpen), (90, 'i', true));
      expect(next.notificationId, stableNotificationId('maintenance:m2'));
    });

    test('snoozes a week, past the end of the warranty too', () {
      final result = ok(
        snooze(plan(), today: 5000, warrantyEnd: 4000, now: now),
      );
      expect(result.reminder.snoozedUntil, 5007);
      expect(result.label, SnoozeLabel.sevenDays);
    });

    test('names the service event it records', () {
      expect(maintenanceEventIdOf(plan()), 'm1');
    });
  });
}
