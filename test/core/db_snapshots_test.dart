import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/db/db_snapshots.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory dir;
  late File dbFile;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('db_snapshots_test');
    dbFile = File(p.join(dir.path, 'db.sqlite'));
  });
  tearDown(() => dir.deleteSync(recursive: true));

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

  test('a failed copy is swallowed and leaves no partial file', () async {
    createDb(3);
    Directory('${snapshotPath(3)}.tmp').createSync();

    await snapshots().takeBeforeMigration();

    expect(File(snapshotPath(3)).existsSync(), isFalse);
  });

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
