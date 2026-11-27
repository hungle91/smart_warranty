import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/db/db_open_problem.dart';
import 'package:smart_warranty/core/db/open_database.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory dir;
  late File dbFile;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('db_open_problem_test');
    dbFile = File(p.join(dir.path, 'db.sqlite'));
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<Object> openError() async {
    final db = await openDatabaseFile(dbFile);
    try {
      await db.customSelect('SELECT 1').get();
    } on Object catch (e) {
      return e;
    } finally {
      await db.close().catchError((_) {});
    }
    fail('the database opened');
  }

  SqliteException sqlite(int code) =>
      SqliteException(extendedResultCode: code, message: 'test');

  test('a file that is not a database is corrupt', () async {
    dbFile.writeAsStringSync('x' * 4096);

    final e = await openError();

    expect(
      classifyOpenError(e, fileVersion: readUserVersion(dbFile), latest: 5),
      DbOpenProblem.corrupt,
    );
  });

  test('a failing migration on an older file is a migration problem', () async {
    final raw = sqlite3.open(dbFile.path);
    raw.execute('CREATE TABLE attachments (x TEXT)');
    raw.execute('PRAGMA user_version = 1');
    raw.close();

    final e = await openError();

    expect(readUserVersion(dbFile), 1);
    expect(
      classifyOpenError(e, fileVersion: readUserVersion(dbFile), latest: 5),
      DbOpenProblem.migration,
    );
  });

  test('busy, locked, I/O, full and cannot-open are transient', () {
    for (final code in [5, 6, 10, 13, 14, 266]) {
      expect(
        classifyOpenError(sqlite(code), fileVersion: 1, latest: 5),
        DbOpenProblem.transient,
        reason: '$code',
      );
    }
  });

  test('an unknown error on a current file is transient', () {
    expect(
      classifyOpenError(StateError('x'), fileVersion: 5, latest: 5),
      DbOpenProblem.transient,
    );
    expect(
      classifyOpenError(sqlite(1), fileVersion: null, latest: 5),
      DbOpenProblem.transient,
    );
  });

  test('reading the version of a missing file does not create it', () {
    expect(readUserVersion(dbFile), isNull);
    expect(dbFile.existsSync(), isFalse);
  });

  test('DbOpenFailure still counts as an unknown failure', () {
    const AppFailure f = DbOpenFailure(DbOpenProblem.corrupt);
    expect(f, isA<UnknownFailure>());
  });
}
