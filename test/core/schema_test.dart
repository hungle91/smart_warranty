import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/db/app_database.dart';

import '../generated_migrations/schema.dart';
import '../generated_migrations/schema_v1.dart' as v1;
import '../generated_migrations/schema_v2.dart' as v2;

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('schema v5 matches dump', () async {
    final connection = await verifier.startAt(5);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 5);
  });

  test('migrates v1 to v5', () async {
    final connection = await verifier.startAt(1);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 5);
  });

  test('v1 items keep their data and get search keys up to v5', () async {
    final schema = await verifier.schemaAt(1);
    final old = v1.DatabaseAtV1(schema.newConnection());
    await old.customStatement(
      "INSERT INTO items (id, name, brand, model, created_at, updated_at) "
      "VALUES ('a', 'Máy Giặt', 'Toshiba', 'AW-9', 1, 2)",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 5);
    final row = await db.select(db.items).getSingle();
    expect(row.name, 'Máy Giặt');
    expect(row.updatedAt, 2);
    expect(row.searchKey, 'may giat toshiba aw-9');
    expect(row.nameKey, 'may giat');
  });

  test('v2 to v3 gives existing items a search key', () async {
    final schema = await verifier.schemaAt(2);
    final old = v2.DatabaseAtV2(schema.newConnection());
    await old.customStatement(
      "INSERT INTO items (id, name, brand, retailer, created_at, updated_at) "
      "VALUES ('a', 'Tủ Lạnh', 'LG', 'Điện Máy Xanh', 1, 1), "
      "('b', 'Quạt', NULL, NULL, 1, 1)",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 5);
    final keys = {
      for (final r in await db.select(db.items).get()) r.id: r.searchKey,
    };
    expect(keys, {'a': 'tu lanh lg dien may xanh', 'b': 'quat'});
    final names = {
      for (final r in await db.select(db.items).get()) r.id: r.nameKey,
    };
    expect(names, {'a': 'tu lanh', 'b': 'quat'});
  });

  test('migrates v2 to v5', () async {
    final connection = await verifier.startAt(2);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 5);
  });

  test('migrates v3 to v5', () async {
    final connection = await verifier.startAt(3);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 5);
  });

  test('migrates v4 to v5', () async {
    final connection = await verifier.startAt(4);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 5);
  });

  test('entitlement cache holds a single row', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    Future<void> insert(int id) => db
        .into(db.entitlementCache)
        .insert(
          EntitlementCacheCompanion.insert(
            id: Value(id),
            isPremium: true,
            updatedAt: 1,
          ),
        );
    await insert(1);
    await expectLater(insert(2), throwsA(anything));
  });

  test('reindexing repairs items written without search keys', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customStatement(
      "INSERT INTO items (id, name, brand, created_at, updated_at) "
      "VALUES ('a', 'Tủ Lạnh', 'LG', 1, 1), ('b', 'Quạt', NULL, 1, 1)",
    );
    expect(await db.reindexSearchKeys(), 2);
    final rows = {
      for (final r in await db.select(db.items).get())
        r.id: (r.searchKey, r.nameKey),
    };
    expect(rows, {'a': ('tu lanh lg', 'tu lanh'), 'b': ('quat', 'quat')});
    expect(await db.reindexSearchKeys(), 0);
  });
}
