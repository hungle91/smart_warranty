import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/service_history/data/drift_claim_repository.dart';
import 'package:smart_warranty/features/service_history/data/drift_repair_repository.dart';
import 'package:smart_warranty/features/service_history/domain/claim.dart';
import 'package:smart_warranty/features/service_history/domain/repair.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late DriftRepairRepository repo;
  final crypto = Ok(CryptoService(Uint8List.fromList(List.filled(32, 7))));

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 24, 9);
    repo = DriftRepairRepository(db, crypto, () => now);
    await db.customStatement(
      "INSERT INTO items (id, name, created_at, updated_at) "
      "VALUES ('i1', 'Tivi', 1, 1), ('i2', 'Quạt', 1, 1)",
    );
  });
  tearDown(() => db.close());

  Repair repair(
    String id, {
    String itemId = 'i1',
    DateTime? date,
    String description = 'Thay bo nguồn',
    String? provider,
    Money? cost,
    DateTime? warrantyEnd,
  }) => Repair(
    id: id,
    itemId: itemId,
    date: date ?? DateTime.utc(2026, 12, 20),
    description: description,
    provider: provider,
    cost: cost,
    warrantyEnd: warrantyEnd,
    createdAt: now,
    updatedAt: now,
  );

  test('a repair reads back, with its text and provider encrypted', () async {
    final saved = await repo.save(
      repair(
        'r1',
        description: ' Thay bo nguồn ',
        provider: ' Tiệm Ba ',
        cost: const Money(350000, 'VND'),
        warrantyEnd: DateTime.utc(2027, 3, 20),
      ),
    );
    expect(saved, isA<Ok<Repair>>());
    final row = await db.select(db.serviceEvents).getSingle();
    expect((row.type, row.status, row.rev), ('REPAIR', null, 0));
    expect((row.costMinor, row.currency), (350000, 'VND'));
    expect(String.fromCharCodes(row.descriptionEnc!), isNot(contains('bo')));
    expect(String.fromCharCodes(row.providerEnc!), isNot(contains('Ba')));
    final read = await repo.find('r1');
    expect(
      (
        read!.description,
        read.provider,
        read.cost,
        read.date,
        read.warrantyEnd,
      ),
      (
        'Thay bo nguồn',
        'Tiệm Ba',
        const Money(350000, 'VND'),
        DateTime.utc(2026, 12, 20),
        DateTime.utc(2027, 3, 20),
      ),
    );
  });

  test(
    'the optional fields stay empty, and a blank provider is none',
    () async {
      await repo.save(repair('r1', provider: '  '));
      final row = await db.select(db.serviceEvents).getSingle();
      expect(
        (row.providerEnc, row.costMinor, row.currency, row.repairWarrantyEnd),
        (null, null, null, null),
      );
      final read = await repo.find('r1');
      expect((read!.provider, read.cost, read.warrantyEnd), (null, null, null));
    },
  );

  test('saving again bumps rev and keeps the creation time', () async {
    await repo.save(repair('r1'));
    final created = now;
    now = now.add(const Duration(hours: 1));
    final again = await repo.save(repair('r1', description: 'Thay tụ'));
    final stored = (again as Ok<Repair>).value;
    expect((stored.rev, stored.createdAt, stored.updatedAt), (1, created, now));
    expect((await repo.find('r1'))!.description, 'Thay tụ');
  });

  test('repairs of an item come newest first, without claims', () async {
    await repo.save(repair('r1', date: DateTime.utc(2026, 1, 5)));
    await repo.save(repair('r2', date: DateTime.utc(2026, 6, 5)));
    await repo.save(repair('r3', itemId: 'i2'));
    await DriftClaimRepository(db, crypto, () => now).save(
      Claim(
        id: 'c1',
        itemId: 'i1',
        date: DateTime.utc(2026, 12, 24),
        createdAt: now,
        updatedAt: now,
      ),
    );
    final list = await repo.watchByItem('i1').first;
    expect([for (final r in list) r.id], ['r2', 'r1']);
    expect(await repo.find('c1'), isNull);
  });

  test('a deleted repair is gone and cannot be saved again', () async {
    await repo.save(repair('r1'));
    expect(await repo.softDelete('r1'), isA<Ok<void>>());
    expect(await repo.softDelete('r1'), isA<Ok<void>>());
    expect(await repo.find('r1'), isNull);
    expect(await repo.watchByItem('i1').first, isEmpty);
    final row = await db.select(db.serviceEvents).getSingle();
    expect((row.deletedAt, row.rev), (now.millisecondsSinceEpoch, 1));
    expect(
      (await repo.save(repair('r1')) as Err).failure,
      isA<NotFoundFailure>(),
    );
  });

  test('a claim is never saved over or deleted as a repair', () async {
    await DriftClaimRepository(db, crypto, () => now).save(
      Claim(
        id: 'c1',
        itemId: 'i1',
        date: DateTime.utc(2026, 12, 24),
        createdAt: now,
        updatedAt: now,
      ),
    );
    expect(
      (await repo.save(repair('c1')) as Err).failure,
      isA<NotFoundFailure>(),
    );
    expect(
      (await repo.softDelete('c1') as Err).failure,
      isA<NotFoundFailure>(),
    );
    expect((await db.select(db.serviceEvents).getSingle()).type, 'CLAIM');
  });

  test('an unknown repair and a missing item are not found', () async {
    expect(
      (await repo.softDelete('nope') as Err).failure,
      isA<NotFoundFailure>(),
    );
    final saved = await repo.save(repair('r1', itemId: 'gone'));
    expect((saved as Err).failure, isA<NotFoundFailure>());
  });

  test('without the key nothing is written', () async {
    final locked = DriftRepairRepository(
      db,
      const Err(UnknownFailure('no key')),
      () => now,
    );
    expect(await locked.save(repair('r1')), isA<Err<Repair>>());
    expect(await db.select(db.serviceEvents).get(), isEmpty);
  });
}
