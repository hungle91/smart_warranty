import 'dart:async';
import 'dart:io';
import 'dart:isolate';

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

  test('dates the snapshot when it is taken, not by the source file', () async {
    createDb(3);
    dbFile.setLastModifiedSync(DateTime(2020));
    final before = DateTime.now().subtract(const Duration(seconds: 2));

    await snapshots().takeBeforeMigration();

    expect(File(snapshotPath(3)).lastModifiedSync().isAfter(before), isTrue);
  });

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
    'waits for a migration that holds the write lock, then sees it done',
    () async {
      createDb(3);
      final ready = ReceivePort();
      final exited = ReceivePort();
      await Isolate.spawn(_migrate, (
        path: dbFile.path,
        ready: ready.sendPort,
      ), onExit: exited.sendPort);
      await ready.first;

      await snapshots().takeBeforeMigration();
      await exited.first;

      expect(File(snapshotPath(3)).existsSync(), isFalse);
      expect(warnings(), isEmpty);
    },
  );

  test(
    'copies only what another connection committed, not its open write',
    () async {
      createDb(3);
      final ready = ReceivePort();
      final exited = ReceivePort();
      await Isolate.spawn(_writeThenRollBack, (
        path: dbFile.path,
        ready: ready.sendPort,
      ), onExit: exited.sendPort);
      await ready.first;

      await snapshots().takeBeforeMigration();
      await exited.first;

      final copy = sqlite3.open(snapshotPath(3));
      addTearDown(copy.close);
      expect(copy.select('PRAGMA integrity_check').single.values.single, 'ok');
      expect(copy.select('SELECT count(*) FROM t').single.values.single, 1);
      expect(copy.select('PRAGMA user_version').single.values.single, 3);
    },
  );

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

  group('restore', () {
    final now = DateTime.utc(2026, 11, 27, 10);
    final failedName = 'db.sqlite.failed-${now.millisecondsSinceEpoch}';

    String readMarker(String path) {
      final db = sqlite3.open(path);
      try {
        return db.select('SELECT v FROM t').single['v'] as String;
      } finally {
        db.close();
      }
    }

    test('offers the newest snapshot not yet tried', () async {
      createDb(3);
      File(snapshotPath(2)).writeAsStringSync('v2');
      File(snapshotPath(4)).writeAsStringSync('v4');
      File('${snapshotPath(4)}.tried').writeAsStringSync('');

      final found = await snapshots(schemaVersion: 5).restorable();

      expect(found!.version, 2);
      expect(found.file.path, snapshotPath(2));
    });

    test('offers nothing without a snapshot', () async {
      createDb(3);
      expect(await snapshots().restorable(), isNull);
    });

    test(
      'swaps the snapshot in on the next start and keeps the old file',
      () async {
        createDb(3, marker: 'snap');
        final s = snapshots();
        await s.takeBeforeMigration();
        dbFile.writeAsStringSync('damaged');
        File('${dbFile.path}-journal').writeAsStringSync('hot journal');

        await s.requestRestore(File(snapshotPath(3)));
        await s.applyPendingRestore(now);

        expect(readMarker(dbFile.path), 'snap');
        expect(readMarker(snapshotPath(3)), 'snap');
        expect(
          File(p.join(dir.path, failedName)).readAsStringSync(),
          'damaged',
        );
        expect(
          File(p.join(dir.path, '$failedName-journal')).readAsStringSync(),
          'hot journal',
        );
        expect(File('${dbFile.path}-journal').existsSync(), isFalse);
        expect(await s.restorable(), isNull, reason: 'tried once');
        expect(await s.restorePending(), isFalse);
      },
    );

    test('runs once: the marker is gone after the swap', () async {
      createDb(3, marker: 'snap');
      final s = snapshots();
      await s.takeBeforeMigration();
      await s.requestRestore(File(snapshotPath(3)));
      await s.applyPendingRestore(now);

      await s.applyPendingRestore(now.add(const Duration(minutes: 1)));

      expect(names().where((n) => n.contains('failed-')), [failedName]);
    });

    test('finishes a swap that a crash cut off between the renames', () async {
      createDb(3, marker: 'snap');
      File('${dbFile.path}.restoring')
          .writeAsBytesSync(dbFile.readAsBytesSync());
      dbFile.renameSync('${dbFile.path}.failed-1');

      await snapshots().applyPendingRestore(now);

      expect(readMarker(dbFile.path), 'snap');
      expect(File('${dbFile.path}.restoring').existsSync(), isFalse);
    });

    test('drops a copy that a crash cut off before the swap', () async {
      createDb(3);
      File('${dbFile.path}.restoring').writeAsStringSync('partial');

      await snapshots().applyPendingRestore(now);

      expect(names(), ['db.sqlite']);
    });

    test('does nothing without a marker', () async {
      createDb(3);
      await snapshots().applyPendingRestore(now);
      expect(names(), ['db.sqlite']);
    });

    test('ignores a marker that names something else', () async {
      createDb(3);
      File('${dbFile.path}.restore').writeAsStringSync('../elsewhere');

      await snapshots().applyPendingRestore(now);

      expect(names(), ['db.sqlite']);
      expect(warnings(), hasLength(1));
    });

    test(
      'a failed copy keeps the current file and is logged, not thrown',
      () async {
        createDb(3);
        Directory(snapshotPath(3)).createSync();
        File('${dbFile.path}.restore').writeAsStringSync('db.sqlite.pre-v3');

        await snapshots().applyPendingRestore(now);

        expect(readMarker(dbFile.path), 'a');
        expect(names().where((n) => n.contains('failed-')), isEmpty);
        expect(warnings(), hasLength(1));
      },
    );

    test('the kept file is deleted after 3 successful starts', () async {
      createDb(3);
      final s = snapshots();
      await s.takeBeforeMigration();
      await s.requestRestore(File(snapshotPath(3)));
      await s.applyPendingRestore(now);
      File(p.join(dir.path, '$failedName-journal')).writeAsStringSync('j');

      for (var i = 0; i < 3; i++) {
        await s.recordSuccessfulStart();
      }

      expect(names(), ['db.sqlite']);
    });

    test('a snapshot swap is not reported as a fresh start', () async {
      createDb(3);
      final s = snapshots();
      await s.takeBeforeMigration();
      await s.requestRestore(File(snapshotPath(3)));

      expect(await s.applyPendingRestore(now), isFalse);
    });
  });

  group('fresh start', () {
    final now = DateTime.utc(2026, 11, 27, 10);
    final failedName = 'db.sqlite.failed-${now.millisecondsSinceEpoch}';

    test('moves the damaged file and its journal aside, once', () async {
      dbFile.writeAsStringSync('damaged');
      File('${dbFile.path}-journal').writeAsStringSync('hot journal');
      final s = snapshots();

      await s.requestFreshStart();
      expect(await s.restorePending(), isTrue);
      expect(await s.applyPendingRestore(now), isTrue);

      expect(dbFile.existsSync(), isFalse);
      expect(File(p.join(dir.path, failedName)).readAsStringSync(), 'damaged');
      expect(
        File(p.join(dir.path, '$failedName-journal')).readAsStringSync(),
        'hot journal',
      );
      expect(await s.restorePending(), isFalse);
      expect(await s.applyPendingRestore(now), isFalse);
    });

    test(
      'a crash after the move but before the marker delete is harmless',
      () async {
        dbFile.writeAsStringSync('damaged');
        final s = snapshots();
        await s.requestFreshStart();
        dbFile.renameSync(p.join(dir.path, 'db.sqlite.failed-1'));

        expect(await s.applyPendingRestore(now), isTrue);

        expect(names(), ['db.sqlite.failed-1']);
      },
    );

    test(
      'puts the file back when the move fails, and can be asked again',
      () async {
        dbFile.writeAsStringSync('damaged');
        File('${dbFile.path}-journal').writeAsStringSync('hot journal');
        Directory(p.join(dir.path, failedName)).createSync();
        final s = snapshots();

        await s.requestFreshStart();
        expect(await s.applyPendingRestore(now), isFalse);

        expect(dbFile.readAsStringSync(), 'damaged');
        expect(
          File('${dbFile.path}-journal').readAsStringSync(),
          'hot journal',
        );
        expect(await s.restorePending(), isFalse);
        expect(warnings(), hasLength(1));
      },
    );

    test(
      'a kept failed file holds the orphan sweep until it is deleted',
      () async {
        createDb(3);
        final s = snapshots();
        await s.takeBeforeMigration();
        expect(await s.holdsFailedFile(), isFalse, reason: 'a snapshot is not');

        await s.requestFreshStart();
        await s.applyPendingRestore(now);
        expect(await s.holdsFailedFile(), isTrue);

        for (var i = 0; i < 3; i++) {
          await s.recordSuccessfulStart();
        }
        expect(await s.holdsFailedFile(), isFalse);
      },
    );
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

/// Another isolate's migration, holding the write lock for a while after it
/// says ready.
void _migrate(({String path, SendPort ready}) args) {
  final db = sqlite3.open(args.path);
  db.execute('BEGIN IMMEDIATE');
  db.execute("INSERT INTO t VALUES ('b')");
  db.execute('PRAGMA user_version = 4');
  args.ready.send(null);
  sleep(const Duration(milliseconds: 300));
  db.execute('COMMIT');
  db.close();
}

/// Holds the write lock with enough written to spill pages into the file,
/// then rolls the write back.
void _writeThenRollBack(({String path, SendPort ready}) args) {
  final db = sqlite3.open(args.path);
  db.execute('PRAGMA cache_size = 10');
  db.execute('BEGIN IMMEDIATE');
  final insert = db.prepare('INSERT INTO t VALUES (?)');
  for (var i = 0; i < 500; i++) {
    insert.execute(['x' * 1000]);
  }
  insert.close();
  args.ready.send(null);
  sleep(const Duration(milliseconds: 300));
  db.execute('ROLLBACK');
  db.close();
}
