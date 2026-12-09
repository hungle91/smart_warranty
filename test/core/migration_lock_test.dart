import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/db/open_database.dart';
import 'package:sqlite3/sqlite3.dart';

import '../generated_migrations/schema_v1.dart' as v1;
import '../generated_migrations/schema_v3.dart' as v3;

void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('migration_lock_test');
    file = File(p.join(dir.path, 'db.sqlite'));
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> createAt(GeneratedDatabase db) async {
    await db.customSelect('SELECT 1').get();
    await db.close();
  }

  int userVersion() {
    final raw = sqlite3.open(file.path);
    try {
      return raw.select('PRAGMA user_version').single.values.first as int;
    } finally {
      raw.close();
    }
  }

  test('two isolates opening an old database migrate it once', () async {
    await createAt(v3.DatabaseAtV3(NativeDatabase(file)));

    final a = await openDatabaseFile(file);
    final b = await openDatabaseFile(file);
    addTearDown(a.close);
    addTearDown(b.close);
    // Drift opens on first use. Holding the write lock until then makes both
    // read the old version before either can migrate. It is taken after the
    // snapshot, which waits for that lock and would block this isolate.
    final blocker = sqlite3.open(file.path)..execute('BEGIN IMMEDIATE');
    final opened = Future.wait([
      a.customSelect('SELECT 1').get(),
      b.customSelect('SELECT 1').get(),
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    blocker
      ..execute('COMMIT')
      ..close();

    await opened;
    expect(userVersion(), AppDatabase.latestSchemaVersion);
  });

  test('a failed migration leaves the old database untouched', () async {
    await createAt(v1.DatabaseAtV1(NativeDatabase(file)));
    // Claims the v4 step's index name, so it fails after v2 and v3 ran.
    sqlite3.open(file.path)
      ..execute('CREATE INDEX idx_reminders_item_id ON items (name)')
      ..close();

    final broken = AppDatabase(NativeDatabase(file));
    await expectLater(broken.customSelect('SELECT 1').get(), throwsA(anything));
    await broken.close();

    expect(userVersion(), 1);
    final check = sqlite3.open(file.path);
    final tables = check
        .select("SELECT name FROM sqlite_master WHERE type = 'table'")
        .map((r) => r['name'])
        .toSet();
    final columns = check
        .select('PRAGMA table_info(items)')
        .map((r) => r['name'])
        .toSet();
    check
      ..execute('DROP INDEX idx_reminders_item_id')
      ..close();
    expect(tables, isNot(contains('attachments')));
    expect(columns, isNot(contains('search_key')));

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();
    expect(userVersion(), AppDatabase.latestSchemaVersion);
  });
}
