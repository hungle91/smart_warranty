import 'dart:io';

import 'package:drift/native.dart';

import 'app_database.dart';
import 'db_snapshots.dart';

/// The UI isolate and the background job both write this file, so a locked
/// database is waited for instead of failing at once. Whoever opens it first
/// after an update runs the migration, so the snapshot happens here.
Future<AppDatabase> openDatabaseFile(File file) async {
  await DbSnapshots(
    file,
    schemaVersion: AppDatabase.latestSchemaVersion,
  ).takeBeforeMigration();
  return AppDatabase(
    NativeDatabase.createInBackground(
      file,
      setup: (db) => db.execute('PRAGMA busy_timeout = 5000'),
    ),
  );
}
