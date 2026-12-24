import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/db/app_database.dart';

import '../generated_migrations/schema.dart';
import '../generated_migrations/schema_v1.dart' as v1;
import '../generated_migrations/schema_v2.dart' as v2;
import '../generated_migrations/schema_v5.dart' as v5;
import '../generated_migrations/schema_v6.dart' as v6;
import '../generated_migrations/schema_v7.dart' as v7;
import '../generated_migrations/schema_v8.dart' as v8;
import '../generated_migrations/schema_v9.dart' as v9;

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('schema v10 matches dump', () async {
    final connection = await verifier.startAt(10);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
  });

  test('migrates v1 to v10', () async {
    final connection = await verifier.startAt(1);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
  });

  test('v1 items keep their data and get search keys up to v10', () async {
    final schema = await verifier.schemaAt(1);
    final old = v1.DatabaseAtV1(schema.newConnection());
    await old.customStatement(
      "INSERT INTO items (id, name, brand, model, created_at, updated_at) "
      "VALUES ('a', 'Máy Giặt', 'Toshiba', 'AW-9', 1, 2)",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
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
    await verifier.migrateAndValidate(db, 10);
    final keys = {
      for (final r in await db.select(db.items).get()) r.id: r.searchKey,
    };
    expect(keys, {'a': 'tu lanh lg dien may xanh', 'b': 'quat'});
    final names = {
      for (final r in await db.select(db.items).get()) r.id: r.nameKey,
    };
    expect(names, {'a': 'tu lanh', 'b': 'quat'});
  });

  test('migrates v2 to v10', () async {
    final connection = await verifier.startAt(2);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
  });

  test('migrates v3 to v10', () async {
    final connection = await verifier.startAt(3);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
  });

  test('migrates v4 to v10', () async {
    final connection = await verifier.startAt(4);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
  });

  test('migrates v5 to v10', () async {
    final connection = await verifier.startAt(5);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
  });

  test('v5 to v6 rebuilds items without losing them or their files', () async {
    final schema = await verifier.schemaAt(5);
    final old = v5.DatabaseAtV5(schema.newConnection());
    await old.customStatement(
      "INSERT INTO items (id, name, brand, created_at, updated_at) "
      "VALUES ('a', 'Máy Giặt', 'LG', 1, 2)",
    );
    await old.customStatement(
      "INSERT INTO attachments (id, item_id, kind, mime_type, file_name, "
      "blob_path, size_bytes, sha256, source, created_at) "
      "VALUES ('f', 'a', 'photo', 'image/jpeg', 'x.jpg', 'p', 1, 's', "
      "'camera', 1)",
    );
    await old.customStatement(
      "INSERT INTO reminders (id, item_id, type, due_date, status, "
      "notification_id, created_at, updated_at) "
      "VALUES ('r', 'a', 'custom', 1, 'open', 7, 1, 1)",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
    final item = await db.select(db.items).getSingle();
    expect((item.name, item.brand, item.updatedAt), ('Máy Giặt', 'LG', 2));
    expect(await db.select(db.attachments).get(), hasLength(1));
    expect(await db.select(db.reminders).get(), hasLength(1));
  });

  test('deleting a member leaves their items unassigned', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customStatement(
      "INSERT INTO household_members (id, name, created_at) "
      "VALUES ('m', 'Mẹ', 1)",
    );
    await db.customStatement(
      "INSERT INTO items (id, name, responsible_member_id, created_at, "
      "updated_at) VALUES ('a', 'Quạt', 'm', 1, 1)",
    );
    await db.customStatement("DELETE FROM household_members WHERE id = 'm'");
    final item = await db.select(db.items).getSingle();
    expect(item.responsibleMemberId, isNull);
  });

  test('migrates v6 to v10', () async {
    final connection = await verifier.startAt(6);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
  });

  test('v6 to v7 keeps the entitlement cache, with no request date', () async {
    final schema = await verifier.schemaAt(6);
    final old = v6.DatabaseAtV6(schema.newConnection());
    await old.customStatement(
      'INSERT INTO entitlement_cache (id, is_premium, product_id, expires_at, '
      "will_renew, updated_at) VALUES (1, 1, 'monthly', 500, 1, 400)",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
    final row = await db.select(db.entitlementCache).getSingle();
    expect(row.isPremium, isTrue);
    expect(row.expiresAt, 500);
    expect(row.updatedAt, 400);
    expect(row.requestDate, isNull);
  });

  test('migrates v7 to v10', () async {
    final connection = await verifier.startAt(7);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
  });

  test('v7 to v8 starts the coverage end at the warranty end', () async {
    final schema = await verifier.schemaAt(7);
    final old = v7.DatabaseAtV7(schema.newConnection());
    await old.customStatement(
      "INSERT INTO categories (id, icon_key, created_at) VALUES ('c', 'k', 1)",
    );
    await old.customStatement(
      "INSERT INTO rooms (id, icon_key, created_at) VALUES ('r', 'k', 1)",
    );
    await old.customStatement(
      "INSERT INTO household_members (id, name, created_at) "
      "VALUES ('m', 'Mẹ', 1)",
    );
    await old.customStatement(
      "INSERT INTO items (id, name, warranty_end, created_at, updated_at) "
      "VALUES ('a', 'Tủ Lạnh', 20000, 1, 1), ('b', 'Quạt', NULL, 1, 1)",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
    final ends = {
      for (final r in await db.select(db.items).get()) r.id: r.coverageEnd,
    };
    expect(ends, {'a': 20000, 'b': null});
    expect(await db.select(db.coverages).get(), isEmpty);
    final category = await db.select(db.categories).getSingle();
    expect((category.rev, category.deletedAt), (0, null));
    final room = await db.select(db.rooms).getSingle();
    expect((room.rev, room.deletedAt), (0, null));
    final member = await db.select(db.householdMembers).getSingle();
    expect((member.rev, member.deletedAt), (0, null));
  });

  test('migrates v8 to v10', () async {
    final connection = await verifier.startAt(8);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
  });

  test('v8 to v9 keeps items and files and starts with no events', () async {
    final schema = await verifier.schemaAt(8);
    final old = v8.DatabaseAtV8(schema.newConnection());
    await old.customStatement(
      "INSERT INTO items (id, name, created_at, updated_at) "
      "VALUES ('a', 'Tủ Lạnh', 1, 2)",
    );
    await old.customStatement(
      "INSERT INTO attachments (id, item_id, kind, mime_type, file_name, "
      "blob_path, size_bytes, sha256, source, created_at) "
      "VALUES ('f', 'a', 'RECEIPT', 'image/jpeg', 'x.jpg', 'p', 1, 's', "
      "'CAMERA', 1)",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
    expect((await db.select(db.items).getSingle()).updatedAt, 2);
    expect(await db.select(db.attachments).get(), hasLength(1));
    expect(await db.select(db.serviceEvents).get(), isEmpty);
  });

  test('migrates v9 to v10', () async {
    final connection = await verifier.startAt(9);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
  });

  test('v9 to v10 keeps claims and leaves the repair columns empty', () async {
    final schema = await verifier.schemaAt(9);
    final old = v9.DatabaseAtV9(schema.newConnection());
    await old.customStatement(
      "INSERT INTO items (id, name, created_at, updated_at) "
      "VALUES ('a', 'Tủ Lạnh', 1, 2)",
    );
    await old.customStatement(
      "INSERT INTO service_events (id, item_id, type, event_date, status, "
      "reference_enc, created_at, updated_at, rev) "
      "VALUES ('c', 'a', 'CLAIM', 20000, 'SUBMITTED', x'0102', 3, 4, 5)",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
    final row = await db.select(db.serviceEvents).getSingle();
    expect(
      (row.id, row.status, row.eventDate, row.rev),
      ('c', 'SUBMITTED', 20000, 5),
    );
    expect(row.referenceEnc, [1, 2]);
    expect(
      (row.providerEnc, row.costMinor, row.currency, row.repairWarrantyEnd),
      (null, null, null, null),
    );
  });

  test('deleting an item deletes its service events', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customStatement(
      "INSERT INTO items (id, name, created_at, updated_at) "
      "VALUES ('a', 'Quạt', 1, 1)",
    );
    await db.customStatement(
      "INSERT INTO service_events (id, item_id, type, event_date, status, "
      "created_at, updated_at) VALUES ('1', 'a', 'CLAIM', 1, 'DRAFT', 1, 1)",
    );
    await db.customStatement("DELETE FROM items WHERE id = 'a'");
    expect(await db.select(db.serviceEvents).get(), isEmpty);
  });

  test('the coverage end is the furthest live extended warranty', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customStatement(
      "INSERT INTO items (id, name, warranty_end, created_at, updated_at) "
      "VALUES ('a', 'Tủ Lạnh', 100, 1, 1), ('b', 'Quạt', NULL, 1, 1), "
      "('c', 'Loa', 300, 1, 1), ('d', 'Đèn', 50, 1, 1)",
    );
    await db.customStatement(
      "INSERT INTO coverages (id, item_id, kind, start_date, end_date, "
      "created_at, updated_at, deleted_at) VALUES "
      "('1', 'a', 'EXTENDED_WARRANTY', 101, 200, 1, 1, NULL), "
      "('2', 'a', 'EXTENDED_WARRANTY', 101, 900, 1, 1, 5), "
      "('3', 'a', 'RETURN_WINDOW', 1, 700, 1, 1, NULL), "
      "('4', 'b', 'EXTENDED_WARRANTY', 1, 150, 1, 1, NULL), "
      "('5', 'c', 'EXTENDED_WARRANTY', 1, 250, 1, 1, NULL)",
    );
    await db.refreshCoverageEnd();
    final ends = {
      for (final r in await db.select(db.items).get()) r.id: r.coverageEnd,
    };
    expect(ends, {'a': 200, 'b': 150, 'c': 300, 'd': 50});
  });

  test('deleting an item deletes its coverages', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customStatement(
      "INSERT INTO items (id, name, created_at, updated_at) "
      "VALUES ('a', 'Quạt', 1, 1)",
    );
    await db.customStatement(
      "INSERT INTO coverages (id, item_id, kind, start_date, end_date, "
      "created_at, updated_at) "
      "VALUES ('1', 'a', 'EXTENDED_WARRANTY', 1, 2, 1, 1)",
    );
    await db.customStatement("DELETE FROM items WHERE id = 'a'");
    expect(await db.select(db.coverages).get(), isEmpty);
  });

  test('a coverage cannot end before it starts', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customStatement(
      "INSERT INTO items (id, name, created_at, updated_at) "
      "VALUES ('a', 'Quạt', 1, 1)",
    );
    await expectLater(
      db.customStatement(
        "INSERT INTO coverages (id, item_id, kind, start_date, end_date, "
        "created_at, updated_at) "
        "VALUES ('1', 'a', 'EXTENDED_WARRANTY', 3, 2, 1, 1)",
      ),
      throwsA(anything),
    );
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
