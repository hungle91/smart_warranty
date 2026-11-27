import 'dart:io';

import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:sqlite3/sqlite3.dart';

import '../utils/result.dart';

/// The SQLite error behind [e], which Drift wraps when it comes from the
/// background isolate.
SqliteException? sqliteCauseOf(Object e) {
  final cause = e is DriftRemoteException ? e.remoteCause : e;
  return cause is SqliteException ? cause : null;
}

/// [fileVersion] is the `user_version` of the file on disk, null when it
/// cannot be read. The migration rolls back on failure, so a file still older
/// than [latest] means the migration itself failed.
DbOpenProblem classifyOpenError(
  Object error, {
  required int? fileVersion,
  required int latest,
}) {
  switch (sqliteCauseOf(error)?.resultCode) {
    case SqlError.SQLITE_BUSY ||
        SqlError.SQLITE_LOCKED ||
        SqlError.SQLITE_IOERR ||
        SqlError.SQLITE_FULL ||
        SqlError.SQLITE_CANTOPEN:
      return DbOpenProblem.transient;
    case SqlError.SQLITE_CORRUPT || SqlError.SQLITE_NOTADB:
      return DbOpenProblem.corrupt;
  }
  if (fileVersion != null && fileVersion < latest) {
    return DbOpenProblem.migration;
  }
  return DbOpenProblem.transient;
}

/// Null when the file is missing or unreadable. Opens read-only so a missing
/// file is not created.
int? readUserVersion(File file) {
  if (!file.existsSync()) return null;
  try {
    final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
    try {
      return db.select('PRAGMA user_version').single.values.single as int;
    } finally {
      db.close();
    }
  } on Object {
    return null;
  }
}
