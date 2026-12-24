import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/items/data/drift_item_repository.dart';
import 'package:smart_warranty/features/items/domain/coverage.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/reminders/data/drift_reminder_sync.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late DriftItemRepository repo;
  late DriftReminderSync sync;
  late SaveItem save;
  var notified = 0;

  DateTime clock() => now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 6, 15, 10);
    notified = 0;
    sync = DriftReminderSync(db, clock, onSynced: () async => notified++);
    repo = DriftItemRepository(
      db,
      Ok(CryptoService(Uint8List.fromList(List.filled(32, 7)))),
      clock,
      sync,
    );
    save = SaveItem(repo, clock);
  });
  tearDown(() => db.close());

  T ok<T>(Result<T> r) => (r as Ok<T>).value;

  Item draft({DateTime? end, bool reminders = true, List<int>? offsets}) =>
      Item(
        id: '',
        name: 'Máy giặt',
        warranty: WarrantyUntil(end ?? DateTime.utc(2026, 9, 15)),
        remindersEnabled: reminders,
        reminderOffsetsOverride: offsets,
      );

  Future<Map<String, String>> auto() async => {
    for (final r in await db.select(db.reminders).get())
      if (r.type == 'WARRANTY_AUTO') r.id.split(':').last: r.status,
  };

  group('coverages', () {
    Coverage returns(DateTime end) => Coverage(
      id: '',
      kind: CoverageKind.returnWindow,
      start: DateTime.utc(2026, 6, 15),
      end: end,
    );

    Future<Map<String, int>> returnDays() async => {
      for (final r in await db.select(db.reminders).get())
        if (r.type == 'RETURN_AUTO') r.id.split(':').last: r.dueDate,
    };

    int day(int y, int m, int d) =>
        DateTime.utc(y, m, d).millisecondsSinceEpoch ~/ 86400000;

    test('a return window gets reminders 3, 1 and 0 days ahead', () async {
      ok(
        await save(
          draft().copyWith(coverages: [returns(DateTime.utc(2026, 6, 22))]),
        ),
      );
      expect(await returnDays(), {
        '3': day(2026, 6, 19),
        '1': day(2026, 6, 21),
        '0': day(2026, 6, 22),
      });
      expect(await auto(), {'30': 'OPEN', '7': 'OPEN', '0': 'OPEN'});
    });

    test('dropping the window drops its reminders', () async {
      final saved = ok(
        await save(
          draft().copyWith(coverages: [returns(DateTime.utc(2026, 6, 22))]),
        ),
      );
      ok(await save(saved.copyWith(coverages: const [])));
      expect(await returnDays(), isEmpty);
      expect(await auto(), hasLength(3));
    });

    test('an item with reminders off gets none for its window', () async {
      ok(
        await save(
          draft(reminders: false)
              .copyWith(coverages: [returns(DateTime.utc(2026, 6, 22))]),
        ),
      );
      expect(await returnDays(), isEmpty);
    });

    test('a deleted item loses them, a restored one gets them back', () async {
      final saved = ok(
        await save(
          draft().copyWith(coverages: [returns(DateTime.utc(2026, 6, 22))]),
        ),
      );
      await repo.softDelete(saved.id);
      expect(await returnDays(), isEmpty);
      await repo.restore(saved.id);
      expect(await returnDays(), hasLength(3));
    });

    test('syncing everything keeps them as they are', () async {
      ok(
        await save(
          draft().copyWith(coverages: [returns(DateTime.utc(2026, 6, 22))]),
        ),
      );
      final before = await db.select(db.reminders).get();
      await sync.syncAll();
      expect(await db.select(db.reminders).get(), before);
    });

    test('warranty reminders count from the extended warranty', () async {
      ok(
        await save(
          draft().copyWith(
            coverages: [
              Coverage(
                id: '',
                kind: CoverageKind.extendedWarranty,
                start: DateTime.utc(2026, 9, 16),
                end: DateTime.utc(2027, 9, 15),
              ),
            ],
          ),
        ),
      );
      final days = {
        for (final r in await db.select(db.reminders).get())
          r.id.split(':').last: r.dueDate,
      };
      expect(days, {
        '30': day(2027, 8, 16),
        '7': day(2027, 9, 8),
        '0': day(2027, 9, 15),
      });
    });
  });

  test(
    'saving an item creates its reminders and notifies the scheduler',
    () async {
      ok(await save(draft()));
      expect(await auto(), {'30': 'OPEN', '7': 'OPEN', '0': 'OPEN'});
      expect(notified, greaterThan(0));
    },
  );

  test('syncing twice does not duplicate or change anything', () async {
    ok(await save(draft()));
    final before = await db.select(db.reminders).get();
    await sync.syncAll();
    await sync.syncAll();
    expect(await db.select(db.reminders).get(), before);
  });

  test('days passing close the older reminder', () async {
    ok(await save(draft()));
    now = DateTime.utc(2026, 9, 8, 10);
    await sync.syncAll();
    expect(await auto(), {'30': 'DISMISSED', '7': 'OPEN', '0': 'OPEN'});
    now = DateTime.utc(2026, 9, 16, 10);
    await sync.syncAll();
    expect(await auto(), {
      '30': 'DISMISSED',
      '7': 'DISMISSED',
      '0': 'DISMISSED',
    });
  });

  test('custom reminders are never touched', () async {
    final saved = ok(await save(draft()));
    await db
        .into(db.reminders)
        .insert(
          RemindersCompanion.insert(
            id: 'custom-1',
            itemId: Value(saved.id),
            type: 'CUSTOM',
            dueDate: 1,
            status: 'OPEN',
            notificationId: 5,
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    ok(await save(saved.copyWith(reminderOffsetsOverride: const [0])));
    ok(await repo.softDelete(saved.id));
    await sync.syncAll();
    expect(
      (await db.select(db.reminders).get()).map((r) => r.id),
      contains('custom-1'),
    );
  });

  test(
    'soft delete stops the auto reminders and restore brings them back',
    () async {
      final saved = ok(await save(draft()));
      ok(await repo.softDelete(saved.id));
      expect(await auto(), isEmpty);
      ok(await repo.restore(saved.id));
      expect(await auto(), {'30': 'OPEN', '7': 'OPEN', '0': 'OPEN'});
    },
  );

  test('changing the warranty end reopens a done reminder', () async {
    final saved = ok(await save(draft()));
    final id = 'warranty:${saved.id}:0';
    await (db.update(db.reminders)..where((t) => t.id.equals(id))).write(
      const RemindersCompanion(status: Value('DONE')),
    );
    ok(
      await save(
        saved.copyWith(warranty: WarrantyUntil(DateTime.utc(2026, 10, 1))),
      ),
    );
    final row = await (db.select(
      db.reminders,
    )..where((t) => t.id.equals(id))).getSingle();
    expect(row.status, 'OPEN');
    expect(row.snoozedUntil, isNull);
    expect(
      row.dueDate,
      DateTime.utc(2026, 10, 1).millisecondsSinceEpoch ~/ 86400000,
    );
  });

  test('item offsets override and the per-item switch', () async {
    final saved = ok(await save(draft(offsets: const [14, 0])));
    expect(await auto(), {'14': 'OPEN', '0': 'OPEN'});
    ok(await save(saved.copyWith(remindersEnabled: false)));
    expect(await auto(), isEmpty);
  });

  test('global settings drive the offsets and the master switch', () async {
    ok(await save(draft()));
    await db
        .into(db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(key: 'reminder_offsets', value: '[3]'),
        );
    await sync.syncAll();
    expect(await auto(), {'3': 'OPEN'});
    await db
        .into(db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(key: 'reminders_enabled', value: '0'),
        );
    await sync.syncAll();
    expect(await auto(), isEmpty);
  });

  test('an item added late only gets the offsets still ahead', () async {
    ok(await save(draft(end: DateTime.utc(2026, 6, 20))));
    expect(await auto(), {'0': 'OPEN'});
  });

  test('a failing scheduler hook does not fail the save', () async {
    sync.onSynced = () async => throw StateError('no plugin');
    expect(await save(draft()), isA<Ok<Item>>());
  });

  group('repair warranty', () {
    var premium = true;

    setUp(() {
      premium = true;
      sync = DriftReminderSync(db, clock, isPremium: () async => premium);
    });

    int day(int y, int m, int d) =>
        DateTime.utc(y, m, d).millisecondsSinceEpoch ~/ 86400000;

    Future<String> item({bool reminders = true}) async =>
        ok(await save(draft(reminders: reminders))).id;

    Future<void> repair(
      String id,
      String itemId, {
      int? warrantyEnd,
      int? deletedAt,
      String type = 'REPAIR',
    }) => db
        .into(db.serviceEvents)
        .insertOnConflictUpdate(
          ServiceEventsCompanion.insert(
            id: id,
            itemId: itemId,
            type: type,
            eventDate: day(2026, 6, 1),
            repairWarrantyEnd: Value(warrantyEnd),
            deletedAt: Value(deletedAt),
            createdAt: 1,
            updatedAt: 1,
          ),
        );

    Future<Map<String, int>> repairDays() async => {
      for (final r in await db.select(db.reminders).get())
        if (r.type == 'REPAIR_WARRANTY') r.id: r.dueDate,
    };

    test(
      'a repair with a warranty gets reminders 7 and 0 days ahead',
      () async {
        final id = await item();
        await repair('r1', id, warrantyEnd: day(2026, 9, 1));
        await repair('r2', id);
        await sync.syncItem(id);
        expect(await repairDays(), {
          'repair:r1:7': day(2026, 8, 25),
          'repair:r1:0': day(2026, 9, 1),
        });
      },
    );

    test('Free has none, and they come and go with Premium', () async {
      final id = await item();
      await repair('r1', id, warrantyEnd: day(2026, 9, 1));
      premium = false;
      await sync.syncAll();
      expect(await repairDays(), isEmpty);
      premium = true;
      await sync.syncAll();
      expect(await repairDays(), hasLength(2));
      premium = false;
      await sync.syncAll();
      expect(await repairDays(), isEmpty);
    });

    test(
      'a deleted repair, a cleared warranty and a claim leave none',
      () async {
        final id = await item();
        await repair('r1', id, warrantyEnd: day(2026, 9, 1));
        await repair('r2', id, warrantyEnd: day(2026, 9, 1));
        await repair('c1', id, warrantyEnd: day(2026, 9, 1), type: 'CLAIM');
        await sync.syncItem(id);
        expect(await repairDays(), hasLength(4));

        await repair('r1', id, warrantyEnd: day(2026, 9, 1), deletedAt: 5);
        await repair('r2', id);
        await sync.syncItem(id);
        expect(await repairDays(), isEmpty);
      },
    );

    test('follows the reminder switch of the item', () async {
      final id = await item(reminders: false);
      await repair('r1', id, warrantyEnd: day(2026, 9, 1));
      await sync.syncItem(id);
      expect(await repairDays(), isEmpty);
    });

    test('with no entitlement service the cache decides', () async {
      sync = DriftReminderSync(db, clock);
      final id = await item();
      await repair('r1', id, warrantyEnd: day(2026, 9, 1));
      await sync.syncItem(id);
      expect(await repairDays(), isEmpty);

      await db
          .into(db.entitlementCache)
          .insert(
            EntitlementCacheCompanion.insert(
              isPremium: true,
              updatedAt: now.millisecondsSinceEpoch,
            ),
          );
      await sync.syncItem(id);
      expect(await repairDays(), hasLength(2));
    });
  });
}
