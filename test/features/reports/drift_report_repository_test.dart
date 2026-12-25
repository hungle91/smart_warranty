import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/items/data/drift_item_repository.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/reports/data/drift_report_repository.dart';
import 'package:smart_warranty/features/reports/domain/report.dart';
import 'package:smart_warranty/features/taxonomy/data/seed_defaults.dart';

void main() {
  late AppDatabase db;
  late DriftItemRepository items;
  late SaveItem save;
  late DriftReportRepository reports;
  final now = DateTime.utc(2026, 6, 15, 10);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    items = DriftItemRepository(
      db,
      Ok(CryptoService(Uint8List.fromList(List.filled(32, 7)))),
      () => now,
    );
    save = SaveItem(items, () => now);
    reports = DriftReportRepository(db);
  });
  tearDown(() => db.close());

  Future<Item> add({
    String name = 'A',
    Money? price,
    DateTime? warrantyEnd,
    String? roomId,
    String? categoryId,
  }) async => (await save(
    Item(
      id: '',
      name: name,
      price: price,
      roomId: roomId,
      categoryId: categoryId,
      purchaseDate: DateTime.utc(2026, 1, 1),
      warranty: warrantyEnd == null ? null : WarrantyUntil(warrantyEnd),
    ),
  ) as Ok<Item>).value;

  Future<ReportSnapshot> load() =>
      reports.watch(today: now, primaryCurrency: 'VND').first;

  test('timeline has 12 months from the current one, zero-filled', () async {
    final r = await load();
    expect(r.months.length, 12);
    expect(r.months.first, const MonthCount(2026, 6, 0));
    expect(r.months.last, const MonthCount(2027, 5, 0));
  });

  test('counts items by warranty end month, month edges included', () async {
    await add(name: 'last-day', warrantyEnd: DateTime.utc(2026, 6, 30));
    await add(name: 'next-first', warrantyEnd: DateTime.utc(2026, 7, 1));
    await add(name: 'year-end', warrantyEnd: DateTime.utc(2026, 12, 31));
    await add(name: 'last-bucket', warrantyEnd: DateTime.utc(2027, 5, 31));
    await add(name: 'beyond', warrantyEnd: DateTime.utc(2027, 6, 1));
    await add(name: 'before', warrantyEnd: DateTime.utc(2026, 5, 31));
    final r = await load();
    final m = {for (final c in r.months) c.year * 100 + c.month: c.count};
    expect(m[202606], 1);
    expect(m[202607], 1);
    expect(m[202612], 1);
    expect(m[202705], 1);
    expect(r.months.fold(0, (a, b) => a + b.count), 4);
  });

  test(
    'this month counts from today: before is out, today and after in',
    () async {
      await add(name: 'before', warrantyEnd: DateTime.utc(2026, 6, 14));
      await add(name: 'first', warrantyEnd: DateTime.utc(2026, 6, 1));
      await add(name: 'today', warrantyEnd: DateTime.utc(2026, 6, 15));
      await add(name: 'after', warrantyEnd: DateTime.utc(2026, 6, 16));
      await add(name: 'next', warrantyEnd: DateTime.utc(2026, 7, 2));
      final r = await load();
      final m = {for (final c in r.months) c.year * 100 + c.month: c.count};
      expect(m[202606], 2);
      expect(m[202607], 1);
      expect(r.months.fold(0, (a, b) => a + b.count), 3);
    },
  );

  test('deleted items and items without warranty skip the timeline', () async {
    final gone = await add(name: 'gone', warrantyEnd: DateTime.utc(2026, 8, 1));
    await add(name: 'none');
    await items.softDelete(gone.id);
    final r = await load();
    expect(r.months.fold(0, (a, b) => a + b.count), 0);
    expect(r.itemCount, 1);
  });

  test('active count includes the last warranty day, not expired', () async {
    await add(name: 'today', warrantyEnd: DateTime.utc(2026, 6, 15));
    await add(name: 'later', warrantyEnd: DateTime.utc(2027, 1, 1));
    await add(name: 'yesterday', warrantyEnd: DateTime.utc(2026, 6, 14));
    await add(name: 'none');
    final r = await load();
    expect(r.itemCount, 4);
    expect(r.activeCount, 2);
  });

  test(
    'Reports and the Home summary count the same items in warranty',
    () async {
      for (var i = 0; i < 4; i++) {
        await add(name: 'long $i', warrantyEnd: DateTime.utc(2028, 1, 1));
      }
      for (var i = 0; i < 3; i++) {
        await add(name: 'soon $i', warrantyEnd: DateTime.utc(2026, 6, 25));
      }
      for (var i = 0; i < 2; i++) {
        await add(name: 'gone $i', warrantyEnd: DateTime.utc(2026, 1, 1));
      }
      await add(name: 'none');
      final home = await items
          .watchSummary(
            today: now,
            expiringSoonDays: 30,
            primaryCurrency: 'VND',
          )
          .first;
      expect((home.active, home.expiringSoon, home.expired), (4, 3, 2));
      expect(home.inWarranty, 7);
      expect(home.tracked, 9);
      expect((await load()).activeCount, 7);
    },
  );

  test(
    'totals per currency, largest first, deleted and unpriced out',
    () async {
      await add(name: 'a', price: const Money(1000000, 'VND'));
      await add(name: 'b', price: const Money(500000, 'VND'));
      await add(name: 'c', price: const Money(2500, 'USD'));
      await add(name: 'd');
      final gone = await add(name: 'e', price: const Money(9999999, 'VND'));
      await items.softDelete(gone.id);
      expect((await load()).totals, const [
        CurrencyTotal('VND', 1500000),
        CurrencyTotal('USD', 2500),
      ]);
    },
  );

  test(
    'the primary currency leads even when its raw total is smaller',
    () async {
      await add(name: 'a', price: const Money(300000, 'USD'));
      await add(name: 'b', price: const Money(1000000000, 'VND'));
      final r = await reports.watch(today: now, primaryCurrency: 'USD').first;
      expect(r.totals.map((t) => t.currency), ['USD', 'VND']);
    },
  );

  test('renaming a room updates the breakdown without new items', () async {
    await db
        .into(db.rooms)
        .insert(
          RoomsCompanion.insert(
            id: 'r1',
            name: const Value('Studio'),
            iconKey: 'house',
            createdAt: 0,
          ),
        );
    await add(name: 'desk', price: const Money(50, 'VND'), roomId: 'r1');
    final names = <String?>[];
    final sub = reports
        .watch(today: now, primaryCurrency: 'VND')
        .listen(
          (r) => names.add(r.rooms.singleWhere((g) => g.id == 'r1').name),
        );
    addTearDown(sub.cancel);
    await pumpEventQueue();
    expect(names.last, 'Studio');

    await (db.update(db.rooms)..where((r) => r.id.equals('r1'))).write(
      const RoomsCompanion(name: Value('Den')),
    );
    await pumpEventQueue();
    expect(names.last, 'Den');
  });

  test('renaming a category updates the breakdown without new items', () async {
    await db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: 'c1',
            name: const Value('Gadgets'),
            iconKey: 'tv',
            createdAt: 0,
          ),
        );
    await add(name: 'desk', price: const Money(50, 'VND'), categoryId: 'c1');
    final names = <String?>[];
    final sub = reports
        .watch(today: now, primaryCurrency: 'VND')
        .listen(
          (r) => names.add(r.categories.singleWhere((g) => g.id == 'c1').name),
        );
    addTearDown(sub.cancel);
    await pumpEventQueue();
    expect(names.last, 'Gadgets');

    await (db.update(db.categories)..where((c) => c.id.equals('c1'))).write(
      const CategoriesCompanion(name: Value('Electronics')),
    );
    await pumpEventQueue();
    expect(names.last, 'Electronics');
  });

  test('empty database gives zero counts and no totals', () async {
    final r = await load();
    expect(r.itemCount, 0);
    expect(r.activeCount, 0);
    expect(r.totals, isEmpty);
  });
  test('value per room and per category, by id and currency', () async {
    await seedDefaults(db, () => now);
    await db
        .into(db.rooms)
        .insert(
          RoomsCompanion.insert(
            id: 'r1',
            name: const Value('Studio'),
            iconKey: 'house',
            createdAt: 0,
          ),
        );
    await add(
      name: 'tv',
      price: const Money(900, 'VND'),
      roomId: 'sys_room_living',
      categoryId: 'sys_cat_television',
    );
    await add(
      name: 'sofa',
      price: const Money(100, 'VND'),
      roomId: 'sys_room_living',
    );
    await add(name: 'desk', price: const Money(50, 'USD'), roomId: 'r1');
    await add(name: 'lamp', price: const Money(7, 'VND'));
    await add(name: 'free', roomId: 'r1');
    final gone = await add(
      name: 'gone',
      price: const Money(5, 'VND'),
      roomId: 'r1',
    );
    await items.softDelete(gone.id);

    String key(GroupTotal g) =>
        '${g.id}|${g.name}|${g.currency}|${g.minor}|${g.count}';
    final r = await load();
    expect(
      r.rooms.map(key),
      unorderedEquals([
        'sys_room_living|null|VND|1000|2',
        'r1|Studio|USD|50|1',
        'null|null|VND|7|1',
      ]),
    );
    expect(
      r.categories.map(key),
      unorderedEquals([
        'sys_cat_television|null|VND|900|1',
        'null|null|VND|107|2',
        'null|null|USD|50|1',
      ]),
    );
  });

  Future<void> event(
    String id,
    Item item,
    String type, {
    int? cost,
    int? deletedAt,
  }) => db
      .into(db.serviceEvents)
      .insert(
        ServiceEventsCompanion.insert(
          id: id,
          itemId: item.id,
          type: type,
          eventDate: toEpochDay(DateTime.utc(2026, 3, 1)),
          costMinor: Value(cost),
          currency: Value(cost == null ? null : 'VND'),
          deletedAt: Value(deletedAt),
          createdAt: 0,
          updatedAt: 0,
        ),
      );

  test('owned items carry their price and live service costs', () async {
    await seedDefaults(db, () => now);
    final tv = await add(
      name: 'TV',
      price: const Money(1000, 'VND'),
      warrantyEnd: DateTime.utc(2027),
      categoryId: 'sys_cat_television',
    );
    final fan = await add(name: 'Fan');
    await add(name: 'Nothing spent');
    final gone = await add(name: 'Gone', price: const Money(5, 'VND'));
    await items.softDelete(gone.id);
    await event('r', tv, 'REPAIR', cost: 300);
    await event('m', tv, 'MAINTENANCE', cost: 20);
    await event('free', tv, 'REPAIR');
    await event('old', tv, 'REPAIR', cost: 9, deletedAt: 1);
    await event('c', fan, 'MAINTENANCE', cost: 7);

    final owned = {for (final i in (await load()).owned) i.name: i};
    expect(owned.keys, unorderedEquals(['TV', 'Fan']));
    final o = owned['TV']!;
    expect(o.price, const Money(1000, 'VND'));
    expect(o.purchaseDate, DateTime.utc(2026, 1, 1));
    expect(o.coverageEnd, DateTime.utc(2027));
    expect(o.categoryId, 'sys_cat_television');
    expect(o.categoryName, isNull);
    expect(
      [for (final c in o.costs) (c.cost.minor, c.isRepair, c.date)],
      unorderedEquals([
        (300, true, DateTime.utc(2026, 3, 1)),
        (20, false, DateTime.utc(2026, 3, 1)),
      ]),
    );
    expect(owned['Fan']!.price, isNull);
  });

  test('a new repair cost reaches the watcher', () async {
    final tv = await add(price: const Money(1000, 'VND'));
    final costs = reports
        .watch(today: now, primaryCurrency: 'VND')
        .map((r) => r.owned.single.costs.length);
    final seen = expectLater(costs, emitsInOrder([0, 1]));
    await pumpEventQueue();
    await event('r', tv, 'REPAIR', cost: 300);
    await seen;
  });
}
