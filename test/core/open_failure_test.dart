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
  });
}
