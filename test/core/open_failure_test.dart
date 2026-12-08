import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/bootstrap.dart';
import 'package:smart_warranty/core/db/db_snapshots.dart';
import 'package:smart_warranty/core/db/open_database.dart';
import 'package:smart_warranty/core/utils/result.dart';

void main() {
  test('a keystore error asks for a restart, a missing key does not', () {
    const keystore = CryptoFailure('keystore error');
    expect(openFailureOf(null, const Err(keystore)), same(keystore));
    expect(openFailureOf(null, const Err(KeyMissingFailure())), isNull);
    expect(openFailureOf(null, Ok(Uint8List(32))), isNull);
  });

  test('a database that failed to open wins over the key', () {
    const db = UnknownFailure('db open failed');
    expect(openFailureOf(db, const Err(KeyMissingFailure())), same(db));
    expect(openFailureOf(db, Ok(Uint8List(32))), same(db));
  });

  group('notification rescheduling', () {
    test('runs the scheduler when the database opened', () async {
      var runs = 0;
      await rescheduleOf(null, () async => runs++)();
      expect(runs, 1);
    });

    test('never runs on the in-memory stand-in', () async {
      var runs = 0;
      await rescheduleOf(
        const DbOpenFailure(DbOpenProblem.transient),
        () async => runs++,
      )();
      expect(runs, 0);
    });
  });

  group('keystore failed launches', () {
    const keystore = Err<Object?>(CryptoFailure('keystore error'));

    test('count up while the keystore fails and the file DB is open', () {
      expect(
        keystoreFailedLaunchesOf(dbOpen: true, key: keystore, previous: 2),
        3,
      );
    });

    test('start over once the key loads or is known to be missing', () {
      expect(
        keystoreFailedLaunchesOf(
          dbOpen: true,
          key: Ok(Uint8List(32)),
          previous: 5,
        ),
        0,
      );
      expect(
        keystoreFailedLaunchesOf(
          dbOpen: true,
          key: const Err(KeyMissingFailure()),
          previous: 5,
        ),
        0,
      );
    });

    test('a first failure starts the count at one', () {
      expect(
        keystoreFailedLaunchesOf(dbOpen: true, key: keystore, previous: 0),
        1,
      );
    });

    test('offer a key reset from the third launch, with the file DB', () {
      expect(keystoreStuckOf(dbOpen: true, failedLaunches: 2), isFalse);
      expect(keystoreStuckOf(dbOpen: true, failedLaunches: 3), isTrue);
      expect(keystoreStuckOf(dbOpen: false, failedLaunches: 9), isFalse);
    });

    test('stay as they are without the file DB to reset', () {
      expect(
        keystoreFailedLaunchesOf(dbOpen: false, key: keystore, previous: 2),
        2,
      );
    });
  });

  group('snapshot restore', () {
    late Directory dir;
    late File dbFile;
    late DbSnapshots snapshots;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('snapshot_restore_of');
      dbFile = File(p.join(dir.path, 'db.sqlite'))..writeAsStringSync('bad');
      snapshots = DbSnapshots(dbFile, schemaVersion: 5);
    });
    tearDown(() => dir.deleteSync(recursive: true));

    const corrupt = DbOpenFailure(DbOpenProblem.corrupt);

    test(
      'is offered for a damaged file and keeps background isolates out',
      () async {
        final taken = DateTime(2026, 11, 20, 9);
        File('${dbFile.path}.pre-v4')
          ..writeAsStringSync('v4')
          ..setLastModifiedSync(taken);

        final restore = await snapshotRestoreOf(corrupt, snapshots);

        expect(restore!.takenAt, taken);
        expect(await snapshots.restorePending(), isFalse);
        await restore.request();
        expect(await snapshots.restorePending(), isTrue);
        expect(await openDatabaseInBackground(dbFile), isNull);
      },
    );

    test('is not offered for other failures or without a snapshot', () async {
      expect(await snapshotRestoreOf(corrupt, snapshots), isNull);
      File('${dbFile.path}.pre-v4').writeAsStringSync('v4');
      for (final failure in [
        null,
        const DbOpenFailure(DbOpenProblem.migration),
        const DbOpenFailure(DbOpenProblem.transient),
        const CryptoFailure('keystore'),
      ]) {
        expect(
          await snapshotRestoreOf(failure, snapshots),
          isNull,
          reason: '$failure',
        );
      }
    });

    test('a fresh start is offered only for a damaged file', () async {
      final fresh = freshStartOf(corrupt, snapshots);
      expect(fresh, isNotNull, reason: 'no snapshot needed');
      await fresh!();
      expect(await snapshots.restorePending(), isTrue);

      for (final failure in [
        null,
        const DbOpenFailure(DbOpenProblem.migration),
        const DbOpenFailure(DbOpenProblem.transient),
        const CryptoFailure('keystore'),
      ]) {
        expect(freshStartOf(failure, snapshots), isNull, reason: '$failure');
      }
    });

    test(
      'orphans are swept only against the real file with nothing kept aside',
      () async {
        expect(await shouldSweepOrphans(null, snapshots), isTrue);
        expect(
          await shouldSweepOrphans(corrupt, snapshots),
          isFalse,
          reason: 'the stand-in database knows no file',
        );
        File('${dbFile.path}.failed-1').writeAsStringSync('old');
        expect(
          await shouldSweepOrphans(null, snapshots),
          isFalse,
          reason: 'the kept file may still point to them',
        );
      },
    );
  });
}
