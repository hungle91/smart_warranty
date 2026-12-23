import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/items/data/drift_item_repository.dart';
import 'package:smart_warranty/features/items/domain/coverage.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_query.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';

CryptoService crypto() => CryptoService(Uint8List.fromList(List.filled(32, 7)));

class _CountingCrypto extends CryptoService {
  _CountingCrypto() : super(Uint8List.fromList(List.filled(32, 7)));

  var decrypts = 0;

  @override
  Future<Result<String>> decryptField(
    Uint8List blob,
    String table,
    String column,
    String rowId,
  ) {
    decrypts++;
    return super.decryptField(blob, table, column, rowId);
  }
}

void main() {
  late AppDatabase db;
  late DateTime now;
  late DriftItemRepository repo;
  late SaveItem save;

  DateTime clock() => now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 6, 15, 10);
    repo = DriftItemRepository(db, Ok(crypto()), clock);
    save = SaveItem(repo, clock);
  });
  tearDown(() => db.close());

  Item draft({String name = 'Máy giặt'}) => Item(
    id: '',
    name: name,
    serial: 'SN-001',
    invoiceNo: 'INV-9',
    notes: 'mua ở siêu thị',
    purchaseDate: DateTime.utc(2026, 1, 31),
    price: const Money(1250000, 'VND'),
    warranty: const WarrantyMonths(1),
  );

  T ok<T>(Result<T> r) => (r as Ok<T>).value;

  group('coverages', () {
    Coverage extended(DateTime end, {String id = ''}) => Coverage(
      id: id,
      kind: CoverageKind.extendedWarranty,
      label: 'Care+',
      start: DateTime.utc(2026, 3, 1),
      end: end,
      provider: 'Shop',
      cost: const Money(500000, 'VND'),
    );

    final returns = Coverage(
      id: '',
      kind: CoverageKind.returnWindow,
      start: DateTime.utc(2026, 1, 31),
      end: DateTime.utc(2026, 2, 7),
    );

    Future<int?> storedEnd(String id) async => (await (db.select(
      db.items,
    )..where((t) => t.id.equals(id))).getSingle()).coverageEnd;

    test('are saved with the item and read back with it', () async {
      final saved = ok(
        await save(
          draft().copyWith(
            coverages: [extended(DateTime.utc(2028, 3, 1)), returns],
          ),
        ),
      );
      final got = ok(await repo.get(saved.id));
      expect(got.coverages, hasLength(2));
      expect(got.coverages.every((c) => c.id.isNotEmpty), isTrue);
      expect(got.coverages.map((c) => c.copyWith(id: '')).toSet(), {
        extended(DateTime.utc(2028, 3, 1)),
        returns,
      });
      expect(got.coverageEnd, DateTime.utc(2028, 3, 1));
      expect(await storedEnd(saved.id), toEpochDay(DateTime.utc(2028, 3, 1)));
      expect((await repo.watchAll().first).single.coverageEnd, got.coverageEnd);
      expect((await repo.loadFull()).single.coverages, got.coverages);
      expect((await repo.watchOne(saved.id).first)!.coverages, got.coverages);
    });

    test('an item without coverages ends with its warranty', () async {
      final saved = ok(await save(draft()));
      expect(await storedEnd(saved.id), toEpochDay(DateTime.utc(2026, 2, 28)));
    });

    test('an edit changes, adds and drops them', () async {
      final saved = ok(
        await save(
          draft().copyWith(
            coverages: [extended(DateTime.utc(2028, 3, 1)), returns],
          ),
        ),
      );
      final kept = saved.coverages.firstWhere(
        (c) => c.kind == CoverageKind.extendedWarranty,
      );
      now = now.add(const Duration(hours: 1));
      final updated = ok(
        await save(
          saved.copyWith(
            coverages: [kept.copyWith(end: DateTime.utc(2027, 3, 1))],
          ),
        ),
      );
      expect(updated.coverages, [kept.copyWith(end: DateTime.utc(2027, 3, 1))]);
      expect(await storedEnd(saved.id), toEpochDay(DateTime.utc(2027, 3, 1)));
      final rows = {
        for (final r in await db.select(db.coverages).get()) r.kind: r,
      };
      expect(rows['EXTENDED_WARRANTY']!.rev, 1);
      expect(rows['EXTENDED_WARRANTY']!.deletedAt, isNull);
      expect(rows['RETURN_WINDOW']!.deletedAt, now.millisecondsSinceEpoch);
      expect(rows['RETURN_WINDOW']!.rev, 1);
    });

    test('a dropped coverage named again by a draft comes back', () async {
      final saved = ok(
        await save(draft().copyWith(coverages: [extended(DateTime.utc(2028))])),
      );
      final dropped = saved.coverages.single;
      final created = (await db.select(db.coverages).getSingle()).createdAt;
      now = now.add(const Duration(minutes: 1));
      final emptied = ok(await save(saved.copyWith(coverages: const [])));
      ok(await save(emptied.copyWith(coverages: [dropped])));

      final row = await db.select(db.coverages).getSingle();
      expect(
        (row.id, row.deletedAt, row.rev, row.createdAt),
        (dropped.id, null, 2, created),
      );
    });

    test('saving unchanged coverages leaves their rows alone', () async {
      final saved = ok(
        await save(
          draft().copyWith(coverages: [extended(DateTime.utc(2028, 3, 1))]),
        ),
      );
      now = now.add(const Duration(hours: 1));
      await save(saved.copyWith(name: 'Máy sấy'));
      final row = await db.select(db.coverages).getSingle();
      expect(
        (row.rev, row.updatedAt),
        (0, saved.updatedAt!.millisecondsSinceEpoch),
      );
    });

    test('a coverage of a kind this version does not know survives', () async {
      final saved = ok(await save(draft()));
      await db
          .into(db.coverages)
          .insert(
            CoveragesCompanion.insert(
              id: 'later',
              itemId: saved.id,
              kind: 'SOMETHING_NEWER',
              startDate: 1,
              endDate: 2,
              createdAt: 1,
              updatedAt: 1,
            ),
          );
      final got = ok(await repo.get(saved.id));
      expect(got.coverages, isEmpty);
      await save(got.copyWith(name: 'Máy sấy'));
      final row = await db.select(db.coverages).getSingle();
      expect(row.deletedAt, isNull);
    });

    test('a duplicate starts without the coverages', () async {
      final saved = ok(
        await save(
          draft().copyWith(coverages: [extended(DateTime.utc(2028, 3, 1))]),
        ),
      );
      final copy = ok(await DuplicateItem(save)(saved, 'Bản sao'));
      expect(copy.coverages, isEmpty);
    });

    test('status filters and counts follow the coverage end', () async {
      // The warranty ended in February 2026; today is 15 June 2026.
      final saved = ok(
        await save(
          draft().copyWith(coverages: [extended(DateTime.utc(2028, 3, 1))]),
        ),
      );
      ItemQuery q(StatusFilter status) => ItemQuery(
        today: now,
        expiringSoonDays: 30,
        primaryCurrency: 'VND',
        status: status,
      );
      expect(
        [
          for (final i in await repo.watchList(q(StatusFilter.active)).first)
            i.id,
        ],
        [saved.id],
      );
      expect(await repo.watchList(q(StatusFilter.expired)).first, isEmpty);
      final summary = await repo
          .watchSummary(
            today: now,
            expiringSoonDays: 30,
            primaryCurrency: 'VND',
          )
          .first;
      expect((summary.active, summary.expired), (1, 0));
    });
  });

  test('a category or room that no longer exists is saved as none', () async {
    final created = ok(
      await save(draft().copyWith(categoryId: 'gone', roomId: 'gone')),
    );
    expect(created.categoryId, isNull);
    expect(created.roomId, isNull);

    final updated = ok(
      await save(created.copyWith(categoryId: 'gone', roomId: 'gone')),
    );
    expect(updated.categoryId, isNull);
    expect(updated.roomId, isNull);
  });

  test('create then get returns decrypted fields and computed end', () async {
    final saved = ok(await save(draft()));
    final got = ok(await repo.get(saved.id));
    expect(got.name, 'Máy giặt');
    expect(got.serial, 'SN-001');
    expect(got.invoiceNo, 'INV-9');
    expect(got.notes, 'mua ở siêu thị');
    expect(got.price, const Money(1250000, 'VND'));
    expect(got.warrantyEnd, DateTime.utc(2026, 2, 28));
    expect(got.rev, 0);
  });

  test('sensitive fields are stored encrypted, serial_hash is set', () async {
    final saved = ok(await save(draft()));
    final row = await (db.select(
      db.items,
    )..where((t) => t.id.equals(saved.id))).getSingle();
    expect(row.serialEnc, isNot(equals('SN-001'.codeUnits)));
    expect(row.serialHash, await crypto().serialHash('SN-001'));
  });

  test(
    'update bumps rev and updated_at, keeps created_at, rehashes serial',
    () async {
      final saved = ok(await save(draft()));
      now = now.add(const Duration(hours: 1));
      final updated = ok(await save(saved.copyWith(serial: 'SN-002')));
      expect(updated.rev, 1);
      expect(updated.updatedAt, now);
      expect(updated.createdAt, saved.createdAt);
      final row = await (db.select(
        db.items,
      )..where((t) => t.id.equals(saved.id))).getSingle();
      expect(row.serialHash, await crypto().serialHash('SN-002'));
      expect(ok(await repo.get(saved.id)).serial, 'SN-002');
    },
  );

  test('invalid item is rejected with ValidationFailure errors', () async {
    final r = await save(draft(name: ' '));
    final failure = (r as Err<Item>).failure as ValidationFailure;
    expect(failure.errors, isNotEmpty);
    expect(await db.select(db.items).get(), isEmpty);
  });

  test('soft delete hides from list, restore brings it back', () async {
    final saved = ok(await save(draft()));
    expect((await repo.watchAll().first).map((i) => i.id), [saved.id]);

    ok(await DeleteItem(repo)(saved.id));
    expect(await repo.watchAll().first, isEmpty);
    expect(ok(await repo.get(saved.id)).deletedAt, isNotNull);

    ok(await RestoreItem(repo)(saved.id));
    final list = await repo.watchAll().first;
    expect(list.map((i) => i.id), [saved.id]);
    expect(list.single.deletedAt, isNull);
    expect(list.single.rev, 2);
  });

  test('countLive ignores soft-deleted items', () async {
    expect(await repo.countLive(), 0);
    final a = ok(await save(draft(name: 'A')));
    ok(await save(draft(name: 'B')));
    expect(await repo.countLive(), 2);
    ok(await repo.softDelete(a.id));
    expect(await repo.countLive(), 1);
  });

  test('update of missing or deleted item returns notFound', () async {
    final saved = ok(await save(draft()));
    ok(await repo.softDelete(saved.id));
    expect(((await save(saved)) as Err<Item>).failure, isA<NotFoundFailure>());
    expect(
      ((await repo.get('nope')) as Err<Item>).failure,
      isA<NotFoundFailure>(),
    );
  });

  test('purge removes only items deleted more than 30 days ago', () async {
    final oldItem = ok(await save(draft(name: 'old')));
    final recent = ok(await save(draft(name: 'recent')));
    final live = ok(await save(draft(name: 'live')));
    now = DateTime.utc(2026, 6, 1);
    ok(await repo.softDelete(oldItem.id));
    now = DateTime.utc(2026, 6, 10);
    ok(await repo.softDelete(recent.id));
    now = DateTime.utc(2026, 7, 5);

    final removed = await repo.purgeDeletedBefore(
      now.subtract(const Duration(days: 30)),
    );
    expect(removed.count, 1);
    final ids = (await db.select(db.items).get()).map((r) => r.id).toSet();
    expect(ids, {recent.id, live.id});
  });

  test(
    'watchDeleted lists deleted items of the last 30 days, newest first',
    () async {
      final old = ok(await save(draft(name: 'old')));
      final first = ok(await save(draft(name: 'first')));
      final second = ok(await save(draft(name: 'second')));
      ok(await save(draft(name: 'live')));
      now = DateTime.utc(2026, 6, 1);
      ok(await repo.softDelete(old.id));
      now = DateTime.utc(2026, 6, 20);
      ok(await repo.softDelete(first.id));
      now = DateTime.utc(2026, 6, 25);
      ok(await repo.softDelete(second.id));
      now = DateTime.utc(2026, 7, 5);

      final deleted = await repo.watchDeleted().first;

      expect(deleted.map((i) => i.name), ['second', 'first']);
      expect(deleted.every((i) => i.deletedAt != null), isTrue);
    },
  );

  test('watchDeleted drops an item once it is restored', () async {
    final saved = ok(await save(draft()));
    ok(await repo.softDelete(saved.id));
    final stream = repo.watchDeleted();
    expectLater(stream.map((l) => l.length), emitsInOrder([1, 0]));

    await Future<void>.delayed(Duration.zero);
    ok(await repo.restore(saved.id));
  });

  test(
    'crypto failure: writes fail, lenient reads leave the fields out',
    () async {
      final saved = ok(await save(draft()));
      final broken = DriftItemRepository(
        db,
        const Err(CryptoFailure('DEK missing')),
        clock,
      );
      expect(
        ((await broken.create(
          draft().copyWith(id: 'z', createdAt: now),
        )) as Err).failure,
        isA<CryptoFailure>(),
      );
      expect(
        ((await broken.get(saved.id)) as Err).failure,
        isA<CryptoFailure>(),
      );
      for (final item in [
        (await broken.watchOne(saved.id).first)!,
        (await broken.loadFull()).single,
      ]) {
        expect(item.name, 'Máy giặt');
        expect(item.serial, isNull);
        expect(item.encryptedFieldsLoaded, isFalse);
      }
    },
  );

  test('wrong key makes get fail but watchOne keeps working', () async {
    final saved = ok(await save(draft()));
    final other = DriftItemRepository(
      db,
      Ok(CryptoService(Uint8List.fromList(List.filled(32, 9)))),
      clock,
    );
    expect(((await other.get(saved.id)) as Err).failure, isA<CryptoFailure>());
    final item = (await other.watchOne(saved.id).first)!;
    expect(item.name, 'Máy giặt');
    expect(item.serial, isNull);
  });

  test('saving an item with unreadable fields is refused', () async {
    final saved = ok(await save(draft()));
    final other = DriftItemRepository(
      db,
      Ok(CryptoService(Uint8List.fromList(List.filled(32, 9)))),
      clock,
    );
    final unreadable = (await other.watchOne(saved.id).first)!;
    expect(unreadable.encryptedFieldsLoaded, isFalse);
    expect(
      ((await other.update(unreadable)) as Err).failure,
      isA<CryptoFailure>(),
    );
    expect(ok(await repo.get(saved.id)).serial, 'SN-001');
  });

  test('saving an item taken from a list is refused', () async {
    final saved = ok(await save(draft()));
    final listed = (await repo.watchAll().first).single;
    expect(
      ((await repo.update(listed.copyWith(name: 'Khác'))) as Err).failure,
      isA<CryptoFailure>(),
    );
    final kept = ok(await repo.get(saved.id));
    expect(kept.name, 'Máy giặt');
    expect(kept.serial, 'SN-001');
  });

  test('repeated softDelete keeps the first deleted_at and rev', () async {
    final saved = ok(await save(draft()));
    now = DateTime.utc(2026, 6, 20);
    ok(await repo.softDelete(saved.id));
    now = DateTime.utc(2026, 7, 1);
    ok(await repo.softDelete(saved.id));
    final got = ok(await repo.get(saved.id));
    expect(got.deletedAt, DateTime.utc(2026, 6, 20));
    expect(got.rev, 1);
  });

  test('stale rev is rejected', () async {
    final saved = ok(await save(draft()));
    ok(await save(saved.copyWith(name: 'A')));
    expect(
      ((await save(saved.copyWith(name: 'B'))) as Err).failure,
      isA<ValidationFailure>(),
    );
    expect(ok(await repo.get(saved.id)).name, 'A');
  });

  test('create rejects empty id and duplicate id without throwing', () async {
    expect(
      ((await repo.create(draft())) as Err).failure,
      isA<ValidationFailure>(),
    );
    final saved = ok(await save(draft()));
    expect(((await repo.create(saved)) as Err).failure, isA<UnknownFailure>());
  });

  test('create returns dates normalised like get', () async {
    final saved = ok(
      await save(draft().copyWith(purchaseDate: DateTime.utc(2026, 1, 31, 15))),
    );
    expect(saved.purchaseDate, DateTime.utc(2026, 1, 31));
    expect(saved, ok(await repo.get(saved.id)));
  });

  test('nullable columns can be cleared on update', () async {
    final saved = ok(await save(draft()));
    final cleared = ok(
      await save(
        saved.copyWith(serial: null, warranty: null, price: null, notes: null),
      ),
    );
    final got = ok(await repo.get(cleared.id));
    expect(got.serial, isNull);
    expect(got.warranty, isNull);
    expect(got.price, isNull);
    final row = await (db.select(
      db.items,
    )..where((t) => t.id.equals(got.id))).getSingle();
    expect(row.serialHash, isNull);
    expect(row.warrantyEnd, isNull);
  });

  group('encrypted fields', () {
    late _CountingCrypto counting;
    late DriftItemRepository counted;

    setUp(() {
      counting = _CountingCrypto();
      counted = DriftItemRepository(db, Ok(counting), clock);
    });

    ItemQuery query({String text = ''}) => ItemQuery(
      today: DateTime.utc(2026, 6, 15),
      expiringSoonDays: 30,
      primaryCurrency: 'VND',
      text: text,
    );

    test('list streams leave them unread', () async {
      ok(await save(draft(name: 'Tủ lạnh')));
      final gone = ok(await save(draft()));
      ok(await repo.softDelete(gone.id));

      final listed = [
        ...await counted.watchAll().first,
        ...await counted.watchList(query()).first,
        ...await counted.watchDeleted().first,
      ];

      expect(listed.map((i) => i.name), ['Tủ lạnh', 'Tủ lạnh', 'Máy giặt']);
      for (final item in listed) {
        expect(item.serial, isNull);
        expect(item.invoiceNo, isNull);
        expect(item.notes, isNull);
        expect(item.encryptedFieldsLoaded, isFalse);
      }
      expect(counting.decrypts, 0);
    });

    test('watchOne reads them for that item only', () async {
      final saved = ok(await save(draft()));
      ok(await save(draft(name: 'Tủ lạnh')));

      final item = (await counted.watchOne(saved.id).first)!;

      expect(item.serial, 'SN-001');
      expect(item.invoiceNo, 'INV-9');
      expect(item.notes, 'mua ở siêu thị');
      expect(item.encryptedFieldsLoaded, isTrue);
      expect(counting.decrypts, 3);
    });

    test('watchOne follows the item until it is deleted', () async {
      final saved = ok(await save(draft()));
      expect(await repo.watchOne('nope').first, isNull);
      expectLater(
        repo.watchOne(saved.id).map((i) => i?.remindersEnabled),
        emitsInOrder([true, false, null]),
      );

      await Future<void>.delayed(Duration.zero);
      ok(await repo.setRemindersEnabled(saved.id, false));
      await Future<void>.delayed(Duration.zero);
      ok(await repo.softDelete(saved.id));
    });

    test('loadFull reads them for every live item, newest first', () async {
      ok(await save(draft(name: 'Tủ lạnh')));
      now = now.add(const Duration(hours: 1));
      ok(await save(draft()));
      final gone = ok(await save(draft(name: 'Lò vi sóng')));
      ok(await repo.softDelete(gone.id));

      final all = await counted.loadFull();

      expect(all.map((i) => i.name), ['Máy giặt', 'Tủ lạnh']);
      expect(all.map((i) => i.serial), ['SN-001', 'SN-001']);
      expect(all.every((i) => i.encryptedFieldsLoaded), isTrue);
      expect(counting.decrypts, 6);
    });

    test('loadFull narrows to a query', () async {
      ok(await save(draft(name: 'Tủ lạnh')));
      ok(await save(draft()));

      final found = await repo.loadFull(query(text: 'tu lanh'));

      expect(found.map((i) => i.name), ['Tủ lạnh']);
      expect(found.single.notes, 'mua ở siêu thị');
    });

    test('loadFull leaves out a field it cannot decrypt', () async {
      ok(await save(draft()));
      final other = DriftItemRepository(
        db,
        Ok(CryptoService(Uint8List.fromList(List.filled(32, 9)))),
        clock,
      );

      final item = (await other.loadFull()).single;

      expect(item.name, 'Máy giặt');
      expect(item.serial, isNull);
      expect(item.encryptedFieldsLoaded, isFalse);
    });
  });

  group('findByBarcode', () {
    test('matches a live item by its exact code', () async {
      final saved = ok(await save(draft().copyWith(barcode: '8935001234567')));
      expect(ok(await repo.findByBarcode(' 8935001234567 '))?.id, saved.id);
      expect(ok(await repo.findByBarcode('8935001234568')), isNull);
    });

    test('a deleted item does not match', () async {
      final saved = ok(await save(draft().copyWith(barcode: 'X-1')));
      await repo.softDelete(saved.id);
      expect(ok(await repo.findByBarcode('X-1')), isNull);
    });

    test('with several matches the newest live item wins', () async {
      ok(await save(draft(name: 'Cũ').copyWith(barcode: 'X-2')));
      now = now.add(const Duration(days: 1));
      final newer = ok(await save(draft(name: 'Mới').copyWith(barcode: 'X-2')));
      expect(ok(await repo.findByBarcode('X-2'))?.id, newer.id);
      expect(
        ok(await repo.findByBarcode('X-2', excludingId: newer.id))?.id,
        isNot(anyOf(isNull, newer.id)),
      );
    });

    test('an empty code matches nothing', () async {
      ok(await save(draft()));
      expect(ok(await repo.findByBarcode('  ')), isNull);
    });
  });

  group('lastWarrantyMonths', () {
    Future<void> add(
      String name, {
      String? brand,
      String? categoryId,
      WarrantyPeriod warranty = const WarrantyMonths(24),
    }) async {
      now = now.add(const Duration(days: 1));
      ok(
        await save(
          draft(
            name: name,
          ).copyWith(brand: brand, categoryId: categoryId, warranty: warranty),
        ),
      );
    }

    setUp(() async {
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'cat',
              iconKey: 'package',
              createdAt: 0,
            ),
          );
    });

    test('the newest item of the brand wins, case ignored', () async {
      await add('Cũ', brand: 'Samsung', warranty: const WarrantyMonths(12));
      await add('Mới', brand: 'samsung', warranty: const WarrantyMonths(36));
      final found = await repo.lastWarrantyMonths(brand: ' SAMSUNG ');
      expect(found, (months: 36, byBrand: true));
    });

    test('a brand with accents matches whatever its case', () async {
      await add('Đèn', brand: 'Điện Quang', warranty: const WarrantyMonths(18));
      final found = await repo.lastWarrantyMonths(brand: 'ĐIỆN QUANG');
      expect(found, (months: 18, byBrand: true));
    });

    test('falls back to the category when the brand has no term', () async {
      await add('Tivi', brand: 'Sony', categoryId: 'cat');
      final found = await repo.lastWarrantyMonths(
        brand: 'LG',
        categoryId: 'cat',
      );
      expect(found, (months: 24, byBrand: false));
    });

    test('skips end-date items and deleted items', () async {
      await add(
        'Đến ngày',
        brand: 'Sony',
        warranty: WarrantyUntil(DateTime.utc(2030, 1, 1)),
      );
      expect(await repo.lastWarrantyMonths(brand: 'Sony'), isNull);

      await add('Xóa', brand: 'Sony');
      final deleted = (await repo.loadFull()).firstWhere(
        (i) => i.name == 'Xóa',
      );
      await repo.softDelete(deleted.id);
      expect(await repo.lastWarrantyMonths(brand: 'Sony'), isNull);
    });

    test('nothing to match on gives null', () async {
      await add('Tivi', brand: 'Sony', categoryId: 'cat');
      expect(await repo.lastWarrantyMonths(), isNull);
      expect(await repo.lastWarrantyMonths(brand: '  '), isNull);
    });
  });
}
