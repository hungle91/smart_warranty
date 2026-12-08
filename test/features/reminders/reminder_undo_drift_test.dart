import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/items/data/drift_item_repository.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/reminders/application/reminder_controller.dart';
import 'package:smart_warranty/features/reminders/data/drift_reminder_store.dart';
import 'package:smart_warranty/features/reminders/domain/custom_reminder.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';

void main() {
  // Sub-millisecond local time: the DB keeps UTC milliseconds only.
  final now = DateTime(2026, 6, 15, 9, 0, 0, 123, 456);
  late AppDatabase db;
  late DriftReminderStore store;
  late ReminderController controller;
  late ScheduledReminder shown;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final repo = DriftItemRepository(
      db,
      Ok(CryptoService(Uint8List.fromList(List.filled(32, 7)))),
      () => now,
      null,
    );
    final item = (await SaveItem(repo, () => now)(
      Item(
        id: '',
        name: 'Máy giặt',
        warranty: WarrantyUntil(DateTime.utc(2026, 9, 15)),
      ),
    ) as Ok<Item>).value;
    store = DriftReminderStore(db);
    final reminder = newCustomReminder(
      id: 'custom:a',
      itemId: item.id,
      title: 'Vệ sinh lọc',
      dueDay: toEpochDay(now),
      timeOfDay: 540,
      repeatDays: 30,
      now: now,
    );
    await store.save(reminder);
    shown = ScheduledReminder(
      reminder: reminder,
      itemName: item.name,
      warrantyEnd: null,
    );
    controller = ReminderController(
      store,
      () async {},
      () => now,
      newId: () => 'custom:next',
    );
  });
  tearDown(() => db.close());

  Future<ReminderStatus> status() async =>
      (await store.find('custom:a'))!.reminder.status;

  test('undo after Done reopens the reminder and drops the next one', () async {
    final undo = (await controller.markDone(shown))!;
    expect(await status(), ReminderStatus.done);
    await controller.undo(undo);
    expect(await status(), ReminderStatus.open);
    expect(await store.find('custom:next'), isNull);
  });

  test('undo after Snooze reopens the reminder', () async {
    final result = (await controller.snooze(shown))!;
    expect((await store.find('custom:a'))!.reminder.snoozedUntil, isNotNull);
    await controller.undo(result.undo);
    expect((await store.find('custom:a'))!.reminder.snoozedUntil, isNull);
  });
}
