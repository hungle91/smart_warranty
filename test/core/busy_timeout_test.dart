import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/db/busy_wait.dart';
import 'package:smart_warranty/core/db/open_database.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('busy_timeout_test');
    file = File(p.join(dir.path, 'db.sqlite'));
  });
  tearDown(() => dir.deleteSync(recursive: true));

  // SQLite's own busy_timeout gave up after about 60 ms instead of 5 s on
  // Linux (issue #81).
  test('a write waits for a lock held by another connection', () async {
    final db = await openDatabaseFile(file);
    addTearDown(db.close);
    await db.customStatement('CREATE TABLE probe (x INTEGER)');

    final blocker = sqlite3.open(file.path)..execute('BEGIN IMMEDIATE');
    final write = db.customStatement('INSERT INTO probe VALUES (1)');
    await Future<void>.delayed(const Duration(seconds: 3));
    blocker
      ..execute('COMMIT')
      ..close();

    await write;
    final rows = await db.customSelect('SELECT x FROM probe').get();
    expect(rows, hasLength(1));
  });

  test('a write gives up once the wait has run out', () {
    final blocker = sqlite3.open(file.path)
      ..execute('CREATE TABLE probe (x INTEGER)')
      ..execute('BEGIN IMMEDIATE');
    addTearDown(blocker.close);
    final db = sqlite3.open(file.path);
    addTearDown(db.close);
    installBusyWait(db, timeout: const Duration(seconds: 1));

    final waited = Stopwatch()..start();
    expect(
      () => db.execute('INSERT INTO probe VALUES (1)'),
      throwsA(
        isA<SqliteException>().having(
          (e) => e.resultCode,
          'resultCode',
          SqlError.SQLITE_BUSY,
        ),
      ),
    );
    expect(waited.elapsedMilliseconds, inInclusiveRange(1000, 2500));
  });
}
