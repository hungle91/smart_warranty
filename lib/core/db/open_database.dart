import 'dart:io';

import 'package:drift/native.dart';

import 'app_database.dart';
import 'db_snapshots.dart';

/// The UI isolate and the background job both write this file, so a locked
/// database is waited for instead of failing at once. Whoever opens it first
/// after an update runs the migration, so the snapshot happens here.
/// For background isolates: null when there is no database yet, or while the
/// app swaps a snapshot in (design section 4.4), which would otherwise leave
/// this isolate writing to the replaced file.
Future<AppDatabase?> openDatabaseInBackground(File file) async {
  if (!await file.exists()) return null;
  final snapshots = DbSnapshots(
    file,
    schemaVersion: AppDatabase.latestSchemaVersion,
  );
  if (await snapshots.restorePending()) return null;
  return openDatabaseFile(file);
}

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
