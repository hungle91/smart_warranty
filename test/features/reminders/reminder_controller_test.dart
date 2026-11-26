import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/reminders/application/reminder_controller.dart';
import 'package:smart_warranty/features/reminders/domain/custom_reminder.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';

import '../../support/reminder_fakes.dart';

void main() {
  final now = DateTime(2026, 6, 15, 9);
  final today = toEpochDay(now);
  final open = newCustomReminder(
    id: 'custom:a',
    itemId: 'item',
    title: 'Vệ sinh lọc',
    dueDay: today,
    timeOfDay: 540,
    repeatDays: 30,
    now: now,
  );
  ScheduledReminder scheduled(Reminder r) =>
      ScheduledReminder(reminder: r, itemName: 'Máy lọc', warrantyEnd: null);

  ReminderController controller(FakeReminderStore store) => ReminderController(
    store,
    () async {},
    () => now,
    newId: () => 'custom:next',
  );

  group('acting on a reminder another isolate already changed', () {
    test('done is not repeated and no second occurrence is made', () async {
      final store = FakeReminderStore([
        scheduled(open.copyWith(status: ReminderStatus.done)),
      ]);
      final undo = await controller(store).markDone(scheduled(open));
      expect(undo, isNull);
      expect(store.saves, 0);
      expect(store.all.map((s) => s.reminder.id), ['custom:a']);
    });

    test('snooze does not reopen a reminder that is done', () async {
      final store = FakeReminderStore([
        scheduled(open.copyWith(status: ReminderStatus.done)),
      ]);
      expect(await controller(store).snooze(scheduled(open)), isNull);
      expect(store.byId('custom:a').reminder.status, ReminderStatus.done);
    });

    test('snooze starts from the stored reminder', () async {
      final moved = open.copyWith(title: 'Đổi tên', dueDate: today + 2);
      final store = FakeReminderStore([scheduled(moved)]);
      final result = await controller(store).snooze(scheduled(open));
      expect(result, isNotNull);
      expect(result!.undo.previous, moved);
      expect(store.byId('custom:a').reminder.title, 'Đổi tên');
    });

    test('a deleted reminder is left alone', () async {
      final store = FakeReminderStore();
      expect(await controller(store).markDone(scheduled(open)), isNull);
      expect(store.saves, 0);
    });
  });
}
