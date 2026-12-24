import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/reminders/domain/reminder_actions.dart';
import 'package:smart_warranty/features/reminders/domain/reminder_board.dart';
import 'package:smart_warranty/features/warranty/domain/warranty_status.dart';

void main() {
  final created = DateTime.utc(2026, 1, 1);
  // Wednesday 2026-11-18.
  final today = toEpochDay(DateTime.utc(2026, 11, 18));
  const monday = 1;
  const sunday = 0;

  ScheduledReminder reminder(
    String id, {
    required int due,
    int offset = 0,
    int? end,
    int? snoozedUntil,
    ReminderStatus status = ReminderStatus.open,
    DateTime? updatedAt,
    ReminderType type = ReminderType.warrantyAuto,
  }) => ScheduledReminder(
    reminder: Reminder(
      id: 'warranty:$id:$offset',
      itemId: id,
      type: type,
      dueDate: due,
      status: status,
      snoozedUntil: snoozedUntil,
      notificationId: 1,
      createdAt: created,
      updatedAt: updatedAt ?? created,
    ),
    itemName: id,
    warrantyEnd: end ?? due + offset,
  );

  ReminderBoard board(List<ScheduledReminder> rs, {int firstDay = monday}) =>
      buildReminderBoard(rs, today: today, firstDayOfWeek: firstDay);

  test('reminders split into upcoming, overdue and done', () {
    final b = board([
      reminder('a', due: today + 2),
      reminder('b', due: today - 1),
      reminder('c', due: today + 5, status: ReminderStatus.done),
      reminder('d', due: today + 5, status: ReminderStatus.dismissed),
    ]);
    expect(b.upcomingCount, 1);
    expect(b.overdue.map((e) => e.source.itemName), ['b']);
    expect(b.done.map((e) => e.source.itemName), ['c']);
  });

  group('dueToday', () {
    bool dueToday(ScheduledReminder r) {
      final b = buildReminderBoard([r], today: today, firstDayOfWeek: monday);
      return b.upcoming.single.entries.single.dueToday;
    }

    test('is true for a reminder due today, whatever its time', () {
      expect(dueToday(reminder('a', due: today, end: today + 30)), isTrue);
    });

    test('is false for a reminder due another day', () {
      expect(dueToday(reminder('a', due: today + 1, end: today + 30)), isFalse);
    });

    test('follows the day a reminder was snoozed to', () {
      final snoozedHere = reminder(
        'a',
        due: today - 1,
        end: today + 30,
        snoozedUntil: today,
      );
      final snoozedAway = reminder(
        'a',
        due: today,
        end: today + 30,
        snoozedUntil: today + 3,
      );
      expect(dueToday(snoozedHere), isTrue);
      expect(dueToday(snoozedAway), isFalse);
    });

    test('matches the badge count of upcoming reminders', () {
      final b = board([
        reminder('a', due: today, end: today + 30),
        reminder('b', due: today, end: today + 30),
        reminder('c', due: today + 2, end: today + 30),
      ]);
      final lit = b.upcoming
          .expand((g) => g.entries)
          .where((e) => e.dueToday)
          .length;
      expect(lit, b.badge);
    });
  });

  test('open warranty reminders of one item fold into its nearest one', () {
    final end = today + 30;
    final b = board([
      reminder('a', due: end, offset: 0, end: end),
      reminder('a', due: end - 7, offset: 7, end: end),
      reminder('a', due: end - 30, offset: 30, end: end),
      reminder('b', due: today + 2),
    ]);
    expect(b.upcomingCount, 2);
    final a = b.upcoming
        .expand((g) => g.entries)
        .firstWhere((e) => e.source.itemName == 'a');
    expect(a.fireDay, today);
    expect(a.laterDays, [end - 7, end]);
  });

  test('custom reminders are never folded', () {
    final b = board([
      reminder('a', due: today + 2, type: ReminderType.custom),
      reminder('a', due: today + 3, offset: 1, type: ReminderType.custom),
    ]);
    expect(b.upcomingCount, 2);
  });

  test('each maintenance plan is a card and counts for the badge', () {
    final b = board([
      reminder('a', due: today - 1, type: ReminderType.maintenance),
      reminder('a', due: today, offset: 1, type: ReminderType.maintenance),
      reminder('a', due: today + 9, offset: 2, type: ReminderType.maintenance),
      reminder('a', due: today + 9, offset: 3, type: ReminderType.maintenance),
    ]);
    expect((b.overdue.length, b.upcomingCount, b.badge), (1, 3, 2));
    expect(b.overdue.single.isUserMade, isTrue);
    expect(b.overdue.single.snoozeLabel, SnoozeLabel.sevenDays);
  });

  test('upcoming groups follow today, this week, this month, later', () {
    final b = board([
      reminder('today', due: today),
      reminder('week', due: today + 3),
      reminder('month', due: today + 10),
      reminder('later', due: today + 20),
    ]);
    expect(b.upcoming.map((g) => g.group), [
      ReminderGroup.today,
      ReminderGroup.thisWeek,
      ReminderGroup.thisMonth,
      ReminderGroup.later,
    ]);
  });

  test('the week starts on the locale first day', () {
    final saturday = today + 3;
    final mondayWeek = board([reminder('x', due: saturday)]);
    expect(mondayWeek.upcoming.single.group, ReminderGroup.thisWeek);
    final sundayWeek = board([reminder('x', due: today + 4)], firstDay: sunday);
    expect(sundayWeek.upcoming.single.group, ReminderGroup.thisMonth);
    final sundayEdge = board([reminder('x', due: today + 3)], firstDay: sunday);
    expect(sundayEdge.upcoming.single.group, ReminderGroup.thisWeek);
  });

  test('a snoozed reminder sits at its snoozed day', () {
    final b = board([reminder('a', due: today - 5, snoozedUntil: today + 20)]);
    expect(b.overdue, isEmpty);
    expect(b.upcoming.single.group, ReminderGroup.later);
  });

  test('3 days left offers snoozing to the last day', () {
    final b = board([reminder('a', due: today, offset: 3)]);
    final e = b.upcoming.single.entries.single;
    expect(e.snoozeLabel, SnoozeLabel.untilLastDay);
    expect(e.warranty!.daysLeft, 3);
  });

  test('more than 7 days left offers a 7 day snooze', () {
    final b = board([reminder('a', due: today, offset: 30)]);
    expect(b.upcoming.single.entries.single.snoozeLabel, SnoozeLabel.sevenDays);
  });

  test('the last day reminder cannot be snoozed', () {
    final b = board([reminder('a', due: today)]);
    expect(b.upcoming.single.entries.single.canSnooze, isFalse);
  });

  test('overdue days left count from today', () {
    final b = board([reminder('a', due: today - 1, offset: 7)]);
    expect(b.overdue.single.warranty!.daysLeft, 6);
  });

  test('upcoming days left count from today, not from the reminder day', () {
    final b = board([reminder('a', due: today + 13, offset: 7)]);
    final e = b.upcoming.single.entries.single;
    expect(e.warranty!.daysLeft, 20);
    expect(e.fireDay, today + 13);
    expect(e.snoozeLabel, SnoozeLabel.untilLastDay);
  });

  test('a reminder without a warranty end has no warranty info', () {
    final s = reminder('a', due: today + 2, type: ReminderType.custom);
    final b = board([
      ScheduledReminder(reminder: s.reminder, itemName: 'a', warrantyEnd: null),
    ]);
    expect(b.upcoming.single.entries.single.warranty, isNull);
  });

  test('warranty status follows the expiring-soon setting', () {
    final rs = [reminder('a', due: today + 13, offset: 7)];
    expect(
      board(rs).upcoming.single.entries.single.warranty!.status,
      WarrantyStatus.expiringSoon,
    );
    final strict = buildReminderBoard(
      rs,
      today: today,
      firstDayOfWeek: monday,
      expiringSoonDays: 14,
    );
    expect(
      strict.upcoming.single.entries.single.warranty!.status,
      WarrantyStatus.active,
    );
  });

  test('snoozed days left count from today and keep the snoozed day', () {
    final b = board([
      reminder('a', due: today - 2, offset: 27, snoozedUntil: today + 5),
    ]);
    final e = b.upcoming.single.entries.single;
    expect(e.warranty!.daysLeft, 25);
    expect(e.fireDay, today + 5);
    expect(e.snoozeLabel, SnoozeLabel.sevenDays);
  });

  test('the badge counts overdue plus due today', () {
    final b = board([
      reminder('a', due: today - 3),
      reminder('b', due: today),
      reminder('c', due: today + 1),
      reminder('d', due: today, status: ReminderStatus.done),
    ]);
    expect(b.badge, 2);
  });

  test('done lists the latest first', () {
    final b = board([
      reminder(
        'old',
        due: today,
        status: ReminderStatus.done,
        updatedAt: DateTime.utc(2026, 5, 1),
      ),
      reminder(
        'new',
        due: today,
        status: ReminderStatus.done,
        updatedAt: DateTime.utc(2026, 6, 1),
      ),
    ]);
    expect(b.done.map((e) => e.source.itemName), ['new', 'old']);
  });

  test('custom reminders are listed and can always be snoozed a week', () {
    final b = board([
      reminder('a', due: today + 2, type: ReminderType.custom, end: today),
    ]);
    final e = b.upcoming.single.entries.single;
    expect(e.isUserMade, isTrue);
    expect(e.snoozeLabel, SnoozeLabel.sevenDays);
  });

  test('overdue and due-today custom reminders count towards the badge', () {
    final b = board([
      reminder('a', due: today - 1, type: ReminderType.custom),
      reminder('b', due: today, type: ReminderType.custom),
      reminder('c', due: today + 3, type: ReminderType.custom),
    ]);
    expect(b.badge, 2);
  });

  group('return window', () {
    ScheduledReminder returns(int offset, {required int end}) =>
        ScheduledReminder(
          reminder: Reminder(
            id: returnReminderId('c1', offset),
            itemId: 'a',
            type: ReminderType.returnAuto,
            dueDate: end - offset,
            notificationId: 1,
            createdAt: created,
            updatedAt: created,
          ),
          itemName: 'a',
          warrantyEnd: today + 400,
        );

    test('shows as one card next to the warranty card of the item', () {
      final b = board([
        returns(3, end: today + 4),
        returns(1, end: today + 4),
        returns(0, end: today + 4),
        reminder('a', due: today + 2),
      ]);
      final entries = [for (final g in b.upcoming) ...g.entries];
      expect(entries, hasLength(2));
      final card = entries.firstWhere((e) => e.isReturn);
      expect(card.fireDay, today + 1);
      expect(card.laterDays, [today + 3, today + 4]);
    });

    test('counts down to the end of the window and cannot be snoozed', () {
      final b = board([returns(3, end: today + 4)]);
      final card = b.upcoming.single.entries.single;
      expect(card.warranty!.daysLeft, 4);
      expect(card.canSnooze, isFalse);
    });
  });

  group('repair warranty', () {
    ScheduledReminder repair(String repairId, int offset, {required int end}) =>
        ScheduledReminder(
          reminder: Reminder(
            id: repairReminderId(repairId, offset),
            itemId: 'a',
            type: ReminderType.repairWarranty,
            dueDate: end - offset,
            notificationId: 1,
            createdAt: created,
            updatedAt: created,
          ),
          itemName: 'a',
          warrantyEnd: today + 400,
        );

    test('counts down to the end of the repair warranty, with no snooze', () {
      final b = board([repair('r1', 7, end: today + 9)]);
      final card = b.upcoming.single.entries.single;
      expect((card.isRepair, card.hasOwnEnd), (true, true));
      expect(card.warranty!.daysLeft, 9);
      expect(card.canSnooze, isFalse);
    });

    test('each repair of an item has its own card', () {
      final b = board([
        repair('r1', 7, end: today + 9),
        repair('r1', 0, end: today + 9),
        repair('r2', 0, end: today + 20),
      ]);
      final entries = [for (final g in b.upcoming) ...g.entries];
      expect(entries, hasLength(2));
      expect(entries.first.laterDays, [today + 9]);
    });
  });
}
