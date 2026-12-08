import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/household/application/manage_members.dart';
import 'package:smart_warranty/features/household/data/drift_member_repository.dart';
import 'package:smart_warranty/features/household/domain/household_member.dart';
import 'package:smart_warranty/features/items/data/drift_item_repository.dart';
import 'package:smart_warranty/features/items/domain/item.dart';

void main() {
  late AppDatabase db;
  late ManageMembers manage;
  late DriftItemRepository items;
  DateTime clock() => DateTime.utc(2026, 6, 15);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    manage = ManageMembers(DriftMemberRepository(db, clock));
    items = DriftItemRepository(
      db,
      Ok(CryptoService(Uint8List.fromList(List.filled(32, 3)))),
      clock,
    );
  });
  tearDown(() => db.close());

  T ok<T>(Result<T> r) => (r as Ok<T>).value;
  Object? errorOf(Result<Object?> r) =>
      ((r as Err).failure as ValidationFailure).errors.first;

  test('members are listed by name, with trimmed name and role', () async {
    ok(await manage.create('  Út  ', ''));
    ok(await manage.create('bố', ' Chủ nhà '));
    ok(await manage.create('Đào', null));

    final list = await manage.watchAll().first;
    expect(list.map((m) => (m.name, m.role)), [
      ('bố', 'Chủ nhà'),
      ('Đào', null),
      ('Út', null),
    ]);
  });

  test('a name is required, short enough and not taken', () async {
    ok(await manage.create('Đào', null));

    expect(errorOf(await manage.create('  ', null)), MemberError.nameRequired);
    expect(
      errorOf(await manage.create('a' * 41, null)),
      MemberError.nameTooLong,
    );
    expect(
      errorOf(await manage.create('đÀO', null)),
      MemberError.nameDuplicate,
    );
    expect(
      errorOf(await manage.create('Mẹ', 'a' * 41)),
      MemberError.roleTooLong,
    );
  });

  test('a member can keep their own name while the role changes', () async {
    final m = ok(await manage.create('Mẹ', null));
    ok(await manage.update(m.id, 'Mẹ', 'Chủ nhà'));

    expect((await manage.watchAll().first).single.role, 'Chủ nhà');
  });

  test('an item naming a member who is gone saves without one', () async {
    ok(
      await items.createMany([
        const Item(id: 'a', name: 'a', responsibleMemberId: 'gone'),
      ]),
    );

    expect((await db.select(db.items).getSingle()).responsibleMemberId, isNull);
  });

  test('deleting counts live items, and unassigns deleted ones too', () async {
    final m = ok(await manage.create('Mẹ', null));
    for (final id in ['a', 'b']) {
      ok(
        await items.createMany([
          Item(id: id, name: id, responsibleMemberId: m.id),
        ]),
      );
    }
    ok(await items.softDelete('b'));

    expect(await manage.countAffectedItems(m.id), 1);
    ok(await manage.delete(m.id));

    expect(await manage.watchAll().first, isEmpty);
    final rows = await db.select(db.items).get();
    expect(rows.map((r) => r.responsibleMemberId), [null, null]);
  });
}
