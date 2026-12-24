import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/service_history/data/drift_claim_repository.dart';
import 'package:smart_warranty/features/service_history/domain/claim.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late DriftClaimRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 24, 9);
    repo = DriftClaimRepository(
      db,
      Ok(CryptoService(Uint8List.fromList(List.filled(32, 7)))),
      () => now,
    );
    await db.customStatement(
      "INSERT INTO items (id, name, created_at, updated_at) "
      "VALUES ('i1', 'Tivi', 1, 1), ('i2', 'Quạt', 1, 1)",
    );
  });
  tearDown(() => db.close());

  Claim claim(
    String id, {
    String itemId = 'i1',
    ClaimStatus status = ClaimStatus.draft,
    String description = 'Màn hình sọc',
    String? reference,
  }) => Claim(
    id: id,
    itemId: itemId,
    date: DateTime.utc(2026, 12, 24),
    status: status,
    description: description,
    reference: reference,
    createdAt: now,
    updatedAt: now,
  );

  test('a claim reads back, with its text and reference encrypted', () async {
    final saved = await repo.save(
      claim('c1', status: ClaimStatus.submitted, reference: 'RMA-7'),
    );
    expect(saved, isA<Ok<Claim>>());
    final row = await db.select(db.serviceEvents).getSingle();
    expect((row.type, row.status, row.rev), ('CLAIM', 'SUBMITTED', 0));
    expect(String.fromCharCodes(row.descriptionEnc!), isNot(contains('sọc')));
    expect(String.fromCharCodes(row.referenceEnc!), isNot(contains('RMA')));
    final read = await repo.find('c1');
    expect(
      (read!.description, read.reference, read.date, read.status),
      (
        'Màn hình sọc',
        'RMA-7',
        DateTime.utc(2026, 12, 24),
        ClaimStatus.submitted,
      ),
    );
  });

  test('saving again bumps rev and keeps the creation time', () async {
    await repo.save(claim('c1'));
    now = now.add(const Duration(hours: 1));
    final again =
        await repo.save(claim('c1', description: 'Sọc dọc')) as Ok<Claim>;
    expect(again.value.rev, 1);
    expect(again.value.createdAt, DateTime.utc(2026, 12, 24, 9));
    expect(again.value.updatedAt, now);
    expect((await repo.find('c1'))!.description, 'Sọc dọc');
  });

  test('an empty text and no reference store no blob', () async {
    await repo.save(claim('c1', description: ''));
    final row = await db.select(db.serviceEvents).getSingle();
    expect((row.descriptionEnc, row.referenceEnc), (null, null));
    expect((await repo.find('c1'))!.description, '');
  });

  test('an item takes one open claim; another item is not affected', () async {
    await repo.save(claim('c1'));
    final second = await repo.save(claim('c2', status: ClaimStatus.submitted));
    expect(((second as Err<Claim>).failure as ValidationFailure).errors, [
      ClaimError.openClaimExists,
    ]);
    expect(await repo.save(claim('c3', itemId: 'i2')), isA<Ok<Claim>>());
    expect(
      await repo.save(claim('c4', status: ClaimStatus.resolved)),
      isA<Ok<Claim>>(),
    );
  });

  test('once the open claim ends or is deleted, a new one starts', () async {
    await repo.save(claim('c1', status: ClaimStatus.submitted));
    await repo.save(claim('c1', status: ClaimStatus.resolved));
    expect(await repo.save(claim('c2')), isA<Ok<Claim>>());
    await repo.softDelete('c2');
    expect(await repo.save(claim('c3')), isA<Ok<Claim>>());
  });

  test('the list has the open claim first, then newest first', () async {
    await repo.save(claim('old', status: ClaimStatus.resolved));
    now = now.add(const Duration(days: 1));
    await repo.save(claim('open'));
    now = now.add(const Duration(days: 1));
    await repo.save(claim('new', status: ClaimStatus.rejected));
    await repo.save(claim('other', itemId: 'i2'));
    final list = await repo.watchByItem('i1').first;
    expect([for (final c in list) c.id], ['open', 'new', 'old']);
  });

  test('a deleted claim is gone from reads and cannot be saved', () async {
    await repo.save(claim('c1'));
    expect(await repo.softDelete('c1'), isA<Ok<void>>());
    expect(await repo.find('c1'), isNull);
    expect(await repo.watchByItem('i1').first, isEmpty);
    expect(
      (await db.select(db.serviceEvents).getSingle()).deletedAt,
      isNotNull,
    );
    expect(
      (await repo.save(claim('c1')) as Err<Claim>).failure,
      isA<NotFoundFailure>(),
    );
    expect(await repo.softDelete('nope'), isA<Err<void>>());
  });

  test('a status or type this version does not know is left out', () async {
    await db.customStatement(
      "INSERT INTO service_events (id, item_id, type, event_date, status, "
      "created_at, updated_at) VALUES "
      "('x', 'i1', 'CLAIM', 1, 'IN_REPAIR', 1, 1), "
      "('y', 'i1', 'REPAIR', 1, NULL, 1, 1)",
    );
    expect(await repo.watchByItem('i1').first, isEmpty);
    expect(await repo.find('y'), isNull);
  });

  test('a claim for an item that is not there is refused', () async {
    expect(
      (await repo.save(claim('c1', itemId: 'gone')) as Err<Claim>).failure,
      isA<NotFoundFailure>(),
    );
  });

  test('without a key nothing is written', () async {
    final locked = DriftClaimRepository(
      db,
      const Err(CryptoFailure('no key')),
      () => now,
    );
    expect(
      (await locked.save(claim('c1')) as Err<Claim>).failure,
      isA<CryptoFailure>(),
    );
    expect(await db.select(db.serviceEvents).get(), isEmpty);
  });
}
