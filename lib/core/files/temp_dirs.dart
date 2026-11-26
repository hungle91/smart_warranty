import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Folders under the temp directory that may hold decrypted or exported
/// copies: shared attachments, report PDFs and CSVs, backups, restore ZIPs.
class TempDirs {
  TempDirs(Directory tmp)
    : attachmentCache = Directory(p.join(tmp.path, 'attachment_cache')),
      exports = Directory(p.join(tmp.path, 'exports')),
      backups = Directory(p.join(tmp.path, 'backups')),
      restore = Directory(p.join(tmp.path, 'restore'));

  static Future<TempDirs> current() async =>
      TempDirs(await getTemporaryDirectory());

  final Directory attachmentCache;
  final Directory exports;
  final Directory backups;
  final Directory restore;

  List<Directory> get all => [attachmentCache, exports, backups, restore];

  /// Copies older than [staleTempAge] are left over from a killed process;
  /// younger ones may still be read by the running app or a share target.
  Future<void> cleanStale(DateTime now) async {
    for (final dir in all) {
      await cleanDir(dir, olderThan: now.subtract(staleTempAge));
    }
  }
}

const staleTempAge = Duration(hours: 1);

/// Empties [dir], or with [olderThan] removes only what was last changed
/// before it, so files in use by a running app survive. Never throws.
Future<void> cleanDir(Directory dir, {DateTime? olderThan}) async {
  try {
    if (!await dir.exists()) return;
    await for (final e in dir.list()) {
      try {
        if (olderThan != null &&
            !(await e.stat()).modified.isBefore(olderThan)) {
          continue;
        }
        await e.delete(recursive: true);
      } on FileSystemException {
        continue;
      }
    }
  } on FileSystemException {
    return;
  }
}
