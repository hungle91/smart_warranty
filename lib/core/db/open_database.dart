import 'dart:io';

import 'package:drift/native.dart';

import 'app_database.dart';

/// The UI isolate and the background job both write this file, so a locked
/// database is waited for instead of failing at once.
AppDatabase openDatabaseFile(File file) => AppDatabase(
  NativeDatabase.createInBackground(
    file,
    setup: (db) => db.execute('PRAGMA busy_timeout = 5000'),
  ),
);
