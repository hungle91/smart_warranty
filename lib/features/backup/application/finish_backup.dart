import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/settings_store.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../domain/backup.dart';

/// Hands a finished backup to the place the user picks and records the time.
/// The temp copy goes only after a successful save; when the user backs out
/// or the save fails it stays so the picker can be opened again, and the
/// caller calls [discard] when it lets go.
class FinishBackup {
  FinishBackup({
    required this.saver,
    required this.settings,
    required this.clock,
  });

  final BackupSaver saver;
  final SettingsStore settings;
  final Clock clock;

  /// The saved location, or null when the user cancelled the picker.
  Future<Result<String?>> call(BackupReady ready) async {
    final file = File(ready.path);
    final saved = await saver.save(file, p.basename(file.path));
    if (saved is Ok<String?> && saved.value != null) {
      try {
        await settings.write(
          backupLastAtKey,
          clock().toUtc().toIso8601String(),
        );
      } on Object {
        // The backup is saved; only the reminder timestamp is missing.
      }
      await discard(ready);
    }
    return saved;
  }

  Future<void> discard(BackupReady ready) async {
    final file = File(ready.path);
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // The folder is emptied on the next start.
    }
  }
}
