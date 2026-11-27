import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/db/db_open_problem.dart';
import 'package:smart_warranty/core/db/open_database.dart';
import 'package:sqlite3/sqlite3.dart';

/// Measures how long a write waits for a lock held by another isolate before
/// giving up, as between the UI isolate and the WorkManager job (issue
/// #81). Run on a device in debug and profile:
/// flutter test integration_test/busy_timeout_test.dart --flavor dev
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test('a write waits about 5 s for a lock on this device', () async {
    final dir = Directory.systemTemp.createTempSync('busy_timeout');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File(p.join(dir.path, 'db.sqlite'));
    final db = await openDatabaseFile(file);
    addTearDown(db.close);
    await db.customStatement('CREATE TABLE probe (x INTEGER)');

    final port = ReceivePort();
    final messages = StreamIterator<Object?>(port);
    await Isolate.spawn(_holdLock, (file.path, port.sendPort));
    await messages.moveNext();

    final waited = Stopwatch()..start();
    Object? error;
    try {
      await db.customStatement('INSERT INTO probe VALUES (1)');
    } on Object catch (e) {
      error = e;
    }
    waited.stop();
    await messages.moveNext();
    await messages.cancel();

    // ignore: avoid_print
    print('busy wait: waited ${waited.elapsedMilliseconds} ms, $error');
    expect(error, isNotNull);
    expect(sqliteCauseOf(error!)?.resultCode, SqlError.SQLITE_BUSY);
    expect(waited.elapsed, greaterThan(const Duration(milliseconds: 4500)));
  });
}

/// Holds the write lock for 8 s, longer than the busy wait, then reports back.
void _holdLock((String, SendPort) args) {
  final (path, port) = args;
  final db = sqlite3.open(path)..execute('BEGIN IMMEDIATE');
  port.send('locked');
  sleep(const Duration(seconds: 8));
  db
    ..execute('COMMIT')
    ..close();
  port.send('released');
}
