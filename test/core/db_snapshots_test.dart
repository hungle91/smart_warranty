import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/db/db_snapshots.dart';
import 'package:smart_warranty/core/db/open_database.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory dir;
  late File dbFile;

  late List<LogRecord> records;
  late StreamSubscription<LogRecord> logSub;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('db_snapshots_test');
    dbFile = File(p.join(dir.path, 'db.sqlite'));
    records = [];
    logSub = Logger.root.onRecord.listen(records.add);
  });
  tearDown(() async {
    await logSub.cancel();
    dir.deleteSync(recursive: true);
  });

  List<LogRecord> warnings() => records
      .where((r) => r.loggerName == 'DbSnapshots' && r.level == Level.WARNING)
      .toList();
  List<String> names() =>
      dir.listSync().map((e) => p.basename(e.path)).toList();

  void createDb(int version, {String marker = 'a'}) {
    final db = sqlite3.open(dbFile.path);
    db.execute('CREATE TABLE t (v TEXT)');
    db.execute("INSERT INTO t VALUES ('$marker')");
    db.execute('PRAGMA user_version = $version');
    db.close();
  }

  String snapshotPath(int v) => '${dbFile.path}.pre-v$v';
  String launchesPath(int v) => '${snapshotPath(v)}.launches';
  DbSnapshots snapshots({int schemaVersion = 4}) =>
      DbSnapshots(dbFile, schemaVersion: schemaVersion);

  test(
    'copies the db to pre-v<old version> when the schema is older',
    () async {
      createDb(3);

      await snapshots().takeBeforeMigration();

      expect(File(snapshotPath(3)).existsSync(), isTrue);
      final copy = sqlite3.open(snapshotPath(3));
      addTearDown(copy.close);
      expect(copy.select('SELECT v FROM t').single['v'], 'a');
      expect(copy.select('PRAGMA user_version').single.values.single, 3);
    },
  );

  test('does nothing on a fresh install', () async {
    await snapshots().takeBeforeMigration();

    expect(dir.listSync().map((e) => p.basename(e.path)), isEmpty);
  });

  test('does nothing when the schema is already current', () async {
    createDb(4);

    await snapshots().takeBeforeMigration();

    expect(File(snapshotPath(4)).existsSync(), isFalse);
  });

  test('keeps an existing snapshot instead of copying over it', () async {
    createDb(3, marker: 'new');
    File(snapshotPath(3)).writeAsStringSync('old copy');

    await snapshots().takeBeforeMigration();

    expect(File(snapshotPath(3)).readAsStringSync(), 'old copy');
  });

  test(
    'a failed copy is logged, not thrown, and leaves no temp file',
    () async {
      createDb(3);
      Directory(snapshotPath(3)).createSync();

      await snapshots().takeBeforeMigration();

      expect(warnings(), hasLength(1));
      expect(names(), unorderedEquals(['db.sqlite', 'db.sqlite.pre-v3']));
    },
  );

  test('an unreadable count restarts at zero and is logged', () async {
    createDb(3);
    final s = snapshots();
    await s.takeBeforeMigration();
    File(launchesPath(3)).writeAsStringSync('oops');

    await s.recordSuccessfulStart();

    expect(File(launchesPath(3)).readAsStringSync(), '1');
    expect(File(snapshotPath(3)).existsSync(), isTrue);
    expect(warnings(), hasLength(1));
  });

  test(
    'a migration that throws keeps the snapshot with the old data',
    () async {
      final raw = sqlite3.open(dbFile.path);
      raw.execute('CREATE TABLE attachments (x TEXT)');
      raw.execute('PRAGMA user_version = 1');
      raw.close();

      final db = await openDatabaseFile(dbFile);
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close().catchError((_) {});

      final copy = sqlite3.open(snapshotPath(1));
      addTearDown(copy.close);
      expect(copy.select('PRAGMA user_version').single.values.single, 1);
      expect(
        copy.select('SELECT name FROM sqlite_master').single['name'],
        'attachments',
      );
    },
  );

  test(
    'the db is not in WAL mode, so copying the main file is enough',
    () async {
      final db = await openDatabaseFile(dbFile);
      addTearDown(db.close);

      final row = await db.customSelect('PRAGMA journal_mode').getSingle();

      expect(row.data.values.single, 'delete');
    },
  );

  test('deletes a snapshot after 3 successful starts', () async {
    createDb(3);
    final s = snapshots();
    await s.takeBeforeMigration();

    await s.recordSuccessfulStart();
    await s.recordSuccessfulStart();
    expect(File(snapshotPath(3)).existsSync(), isTrue);
    expect(File(launchesPath(3)).readAsStringSync(), '2');

    await s.recordSuccessfulStart();
    expect(File(snapshotPath(3)).existsSync(), isFalse);
    expect(File(launchesPath(3)).existsSync(), isFalse);
  });

  test('every pending snapshot counts on its own', () async {
    createDb(2);
    final s = snapshots();
    await s.takeBeforeMigration();
    await s.recordSuccessfulStart();
    File(snapshotPath(3)).writeAsStringSync('v3 copy');

    await s.recordSuccessfulStart();
    await s.recordSuccessfulStart();

    expect(File(snapshotPath(2)).existsSync(), isFalse);
    expect(File(snapshotPath(3)).existsSync(), isTrue);
    expect(File(launchesPath(3)).readAsStringSync(), '2');
  });

  test('a failed migration keeps the snapshot and its count', () async {
    createDb(3);
    final s = snapshots();
    await s.takeBeforeMigration();
    await s.recordSuccessfulStart();

    await s.takeBeforeMigration();

    expect(File(snapshotPath(3)).existsSync(), isTrue);
    expect(File(launchesPath(3)).readAsStringSync(), '1');
  });
}
