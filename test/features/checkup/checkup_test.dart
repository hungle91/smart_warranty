import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/checkup/domain/checkup.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/taxonomy/domain/default_classifiers.dart';

void main() {
  test('six categories have their own list, the rest share one', () {
    final general = checkupPointsOf(null);
    expect(checkupPointsOf('my-own-category'), general);
    final own = [
      for (final c in defaultCategories)
        if (checkupPointsOf(c.id) != general) c.id,
    ];
    expect(own, [
      'sys_cat_television',
      'sys_cat_mobile',
      'sys_cat_laptop',
      'sys_cat_air_conditioner',
      'sys_cat_washing_machine',
      'sys_cat_refrigerator',
    ]);
    for (final c in defaultCategories) {
      expect(checkupPointsOf(c.id).toSet(), hasLength(5), reason: c.id);
    }
  });

  test('every point is on some list', () {
    expect({
      for (final c in defaultCategories) ...checkupPointsOf(c.id),
    }, CheckupPoint.values.toSet());
  });

  group('dueWarrantyReminder', () {
    const today = 20000;
    ScheduledReminder reminder(
      String id, {
      String item = 'a',
      ReminderType type = ReminderType.warrantyAuto,
      int due = today,
      ReminderStatus status = ReminderStatus.open,
      int? snoozedUntil,
    }) => ScheduledReminder(
      reminder: Reminder(
        id: id,
        itemId: item,
        type: type,
        dueDate: due,
        status: status,
        snoozedUntil: snoozedUntil,
        notificationId: 1,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
      itemName: 'A',
      warrantyEnd: today + 7,
    );
    String? find(List<ScheduledReminder> all) =>
        dueWarrantyReminder(all, itemId: 'a', today: today)?.reminder.id;

    test('skips other items, types, closed and future ones', () {
      expect(
        find([
          reminder('other', item: 'b'),
          reminder('custom', type: ReminderType.custom),
          reminder('return', type: ReminderType.returnAuto),
          reminder('done', status: ReminderStatus.done),
          reminder('later', due: today + 1),
        ]),
        isNull,
      );
    });

    test('finds the one that is due, snoozed or not', () {
      expect(find([reminder('due')]), 'due');
      expect(
        find([reminder('snoozed', due: today - 3, snoozedUntil: today + 4)]),
        'snoozed',
      );
    });
  });
}
