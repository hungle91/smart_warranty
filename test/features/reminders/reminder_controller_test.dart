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

    test('an edit keeps a status set elsewhere', () async {
      final store = FakeReminderStore([
        scheduled(open.copyWith(status: ReminderStatus.done)),
      ]);
      final saved = await controller(store).saveCustom(
        base: open,
        itemId: 'item',
        title: 'Thay lõi',
        dueDay: today + 5,
        timeOfDay: 600,
        repeatDays: 30,
      );
      expect(saved?.status, ReminderStatus.done);
      final stored = store.byId('custom:a').reminder;
      expect(stored.status, ReminderStatus.done);
      expect(stored.title, 'Thay lõi');
    });

    test('an edit of a deleted reminder saves nothing', () async {
      final store = FakeReminderStore();
      final saved = await controller(store).saveCustom(
        base: open,
        itemId: 'item',
        title: 'Thay lõi',
        dueDay: today + 5,
        timeOfDay: 600,
        repeatDays: 30,
      );
      expect(saved, isNull);
      expect(store.saves, 0);
    });

    test('undo is skipped once something else wrote the reminder', () async {
      final store = FakeReminderStore([scheduled(open)]);
      final ctrl = controller(store);
      final undo = await ctrl.markDone(scheduled(open));
      final later = store
          .byId('custom:a')
          .reminder
          .copyWith(
            title: 'Đổi tên',
            updatedAt: now.add(const Duration(minutes: 1)),
          );
      await store.save(later);

      await ctrl.undo(undo!);
      expect(store.byId('custom:a').reminder, later);
      expect(store.all.map((s) => s.reminder.id), contains('custom:next'));
    });
  });

  test('undo puts the reminder back and removes the next occurrence', () async {
    final store = FakeReminderStore([scheduled(open)]);
    final ctrl = controller(store);
    final undo = await ctrl.markDone(scheduled(open));
    await ctrl.undo(undo!);
    expect(store.byId('custom:a').reminder, open);
    expect(store.all.map((s) => s.reminder.id), ['custom:a']);
  });
}
