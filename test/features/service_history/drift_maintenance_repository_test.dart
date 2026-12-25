import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/reminders/application/reminder_controller.dart';
import 'package:smart_warranty/features/reminders/data/drift_reminder_store.dart';
import 'package:smart_warranty/features/reminders/domain/custom_reminder.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/service_history/data/drift_maintenance_repository.dart';
import 'package:smart_warranty/features/service_history/data/drift_repair_repository.dart';
import 'package:smart_warranty/features/service_history/domain/maintenance_record.dart';

import '../../support/ciphertext.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late DriftReminderStore store;
  late DriftMaintenanceRepository repo;
  late ReminderController controller;
  final crypto = Ok(CryptoService(Uint8List.fromList(List.filled(32, 7))));

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 24, 9);
    store = DriftReminderStore(db);
    repo = DriftMaintenanceRepository(db, crypto, () => now);
    var ids = 2;
    controller = ReminderController(
      store,
      () async {},
      () => now,
      newId: () => 'm${ids++}',
    );
    await db.customStatement(
      "INSERT INTO items (id, name, created_at, updated_at) "
      "VALUES ('i1', 'Máy lạnh', 1, 1), ('i2', 'Quạt', 1, 1)",
    );
    await store.save(
      newCustomReminder(
        id: maintenanceReminderId('m1'),
        itemId: 'i1',
        title: 'Vệ sinh lưới lọc',
        dueDay: toEpochDay(now) - 5,
        timeOfDay: 540,
        repeatDays: 90,
        now: now,
        type: ReminderType.maintenance,
      ),
    );
  });
  tearDown(() => db.close());

  Future<ReminderUndo> finish(String id) async => (await controller.markDone(
    (await store.find(maintenanceReminderId(id)))!,
  ))!;

  Future<List<MaintenanceRecord>> records() => repo.watchByItem('i1').first;

  test('done records the day and plans the next one from it', () async {
    await finish('m1');
    final record = (await records()).single;
    expect(
      (record.id, record.title, record.date),
      ('m1', 'Vệ sinh lưới lọc', DateTime.utc(2026, 12, 24)),
    );
    expect((record.cost, record.note, record.provider), (null, null, null));
    final open = [
      for (final s in await store.watchReminders().first)
        if (s.reminder.isOpen) s.reminder,
    ];
    expect(open.single.id, 'maintenance:m2');
    expect(open.single.dueDate, toEpochDay(now) + 90);
    expect(await repo.watchByItem('i2').first, isEmpty);
  });

  test('undo takes the record and the next plan away', () async {
    await controller.undo(await finish('m1'));
    expect(await records(), isEmpty);
    final all = await store.watchReminders().first;
    expect(
      (all.single.reminder.id, all.single.reminder.isOpen),
      ('maintenance:m1', true),
    );
    await finish('m1');
    expect(await records(), hasLength(1));
  });

  test('a custom reminder leaves no record', () async {
    await store.save(
      newCustomReminder(
        id: customReminderId('c1'),
        itemId: 'i1',
        title: 'Gọi thợ',
        dueDay: toEpochDay(now),
        timeOfDay: 540,
        repeatDays: 30,
        now: now,
      ),
    );
    await controller.markDone((await store.find('custom:c1'))!);
    expect(await db.select(db.serviceEvents).get(), isEmpty);
  });

  test('details are stored, the text encrypted, and the plan stays', () async {
    await finish('m1');
    final record = (await records()).single;
    now = DateTime(2026, 12, 25, 9);
    expect(
      await repo.save(
        record.copyWith(
          date: DateTime.utc(2026, 12, 20),
          note: ' Thay lưới ',
          provider: ' Tiệm Ba ',
          cost: const Money(150000, 'VND'),
        ),
      ),
      isA<Ok<void>>(),
    );
    final back = (await records()).single;
    expect(
      (back.date, back.note, back.provider, back.cost, back.rev),
      (
        DateTime.utc(2026, 12, 20),
        'Thay lưới',
        'Tiệm Ba',
        const Money(150000, 'VND'),
        1,
      ),
    );
    final row = await db.select(db.serviceEvents).getSingle();
    expect(row.providerEnc!, hides('Tiệm Ba'));
    final next = (await store.find('maintenance:m2'))!.reminder;
    expect(next.dueDate, toEpochDay(DateTime(2026, 12, 24)) + 90);
  });

  test('a deleted record is gone and cannot be saved again', () async {
    await finish('m1');
    final record = (await records()).single;
    expect(await repo.softDelete('m1'), isA<Ok<void>>());
    expect(await records(), isEmpty);
    expect(await repo.save(record), isA<Err<void>>());
    expect(await repo.softDelete('m1'), isA<Err<void>>());
  });

  test('repairs and maintenance do not read or write each other', () async {
    await finish('m1');
    final repairs = DriftRepairRepository(db, crypto, () => now);
    expect(await repairs.watchByItem('i1').first, isEmpty);
    expect(await repairs.softDelete('m1'), isA<Err<void>>());
    await db.customStatement("UPDATE service_events SET type = 'REPAIR'");
    expect(await records(), isEmpty);
    expect(await repo.softDelete('m1'), isA<Err<void>>());
  });

  test('a record whose reminder is gone keeps an empty title', () async {
    await finish('m1');
    await store.delete('maintenance:m1');
    expect((await records()).single.title, '');
  });

  test('validation', () {
    final today = DateTime.utc(2026, 12, 24);
    final record = MaintenanceRecord(
      id: 'm1',
      itemId: 'i1',
      title: '',
      date: today,
      createdAt: today,
      updatedAt: today,
    );
    expect(validateMaintenanceRecord(record, today: today), isEmpty);
    expect(
      validateMaintenanceRecord(
        record.copyWith(
          date: DateTime.utc(2026, 12, 25),
          note: 'x' * 2001,
          provider: 'x' * 121,
          cost: const Money(-1, 'VND'),
        ),
        today: today,
      ),
      unorderedEquals(MaintenanceRecordError.values),
    );
  });
}
