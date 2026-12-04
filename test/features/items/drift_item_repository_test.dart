import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/items/data/drift_item_repository.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';

CryptoService crypto() => CryptoService(Uint8List.fromList(List.filled(32, 7)));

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
    'crypto failure: writes fail, list hides undecryptable fields',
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
      final listed = (await broken.watchAll().first).single;
      expect(listed.name, 'Máy giặt');
      expect(listed.serial, isNull);
    },
  );

  test('wrong key makes get fail but list keeps working', () async {
    final saved = ok(await save(draft()));
    final other = DriftItemRepository(
      db,
      Ok(CryptoService(Uint8List.fromList(List.filled(32, 9)))),
      clock,
    );
    expect(((await other.get(saved.id)) as Err).failure, isA<CryptoFailure>());
    expect((await other.watchAll().first).single.serial, isNull);
  });

  test('saving an item with unreadable fields is refused', () async {
    final saved = ok(await save(draft()));
    final other = DriftItemRepository(
      db,
      Ok(CryptoService(Uint8List.fromList(List.filled(32, 9)))),
      clock,
    );
    final listed = (await other.watchAll().first).single;
    expect(listed.fieldsReadable, isFalse);
    expect(((await other.update(listed)) as Err).failure, isA<CryptoFailure>());
    expect(ok(await repo.get(saved.id)).serial, 'SN-001');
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
}
