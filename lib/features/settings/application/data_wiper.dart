import 'dart:io';

import 'package:path/path.dart' as p;

/// Erases everything the app keeps. Each step is attempted even when an
/// earlier one failed, so a half-erased state is as small as it can be.
class DataWiper {
  DataWiper({
    required this.dataDir,
    required this.tempDirs,
    required this.cancelNotifications,
    required this.cancelDailyJob,
    required this.forgetAutoBackup,
    required this.closeDb,
    required this.deleteKey,
    this.dbName = 'db.sqlite',
  });

  static const attachmentDirs = ['attachments', 'thumbs', 'staging'];

  final Directory dataDir;
  final List<Directory> tempDirs;
  final Future<void> Function() cancelNotifications;
  final Future<void> Function() cancelDailyJob;

  /// Stops automatic backups, gives their folder back and removes their key.
  /// The backups already in the folder are the user's and stay.
  final Future<void> Function() forgetAutoBackup;
  final Future<void> Function() closeDb;
  final Future<void> Function() deleteKey;
  final String dbName;

  /// True when the database, the key and the scheduled work are gone. Leftover
  /// temp files do not count: without the key nothing in them can be read.
  Future<bool> call() async {
    final notificationsGone = await _quiet(cancelNotifications);
    final jobGone = await _quiet(cancelDailyJob);
    // Before the database goes: it says which folder to give back.
    final autoBackupGone = await _quiet(forgetAutoBackup);
    final dbGone = await _quiet(() async {
      await closeDb();
      if (!await dataDir.exists()) return;
      await for (final e in dataDir.list()) {
        if (e is File && p.basename(e.path).startsWith(dbName)) {
          await e.delete();
        }
      }
    });
    final keyGone = await _quiet(deleteKey);
    for (final name in attachmentDirs) {
      await _quiet(() => _deleteDir(Directory(p.join(dataDir.path, name))));
    }
    for (final dir in tempDirs) {
      await _quiet(() => _deleteDir(dir));
    }
    return dbGone && keyGone && notificationsGone && jobGone && autoBackupGone;
  }

  Future<void> _deleteDir(Directory dir) async {
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  Future<bool> _quiet(Future<void> Function() step) async {
    try {
      await step();
      return true;
    } on Object {
      return false;
    }
  }
}
