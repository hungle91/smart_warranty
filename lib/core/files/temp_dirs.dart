import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Folders under the temp directory that may hold decrypted or exported
/// copies: shared attachments, report PDFs and CSVs, backups, restore ZIPs,
/// OCR input, files shared from other apps, the copies `share_plus` and
/// `file_picker` make, and the automatic backup on its way to its folder.
class TempDirs {
  TempDirs(this.root)
    : attachmentCache = Directory(p.join(root.path, 'attachment_cache')),
      exports = Directory(p.join(root.path, 'exports')),
      backups = Directory(p.join(root.path, 'backups')),
      autoBackup = Directory(p.join(root.path, 'auto_backup')),
      restore = Directory(p.join(root.path, 'restore')),
      ocr = Directory(p.join(root.path, 'ocr')),
      sharePlus = Directory(p.join(root.path, 'share_plus')),
      filePicker = Directory(p.join(root.path, 'file_picker')),
      sharedIn = Directory(p.join(root.path, 'shared_in'));

  static Future<TempDirs> current() async =>
      TempDirs(await getTemporaryDirectory());

  final Directory root;
  final Directory attachmentCache;
  final Directory exports;
  final Directory backups;

  /// Written by a run that may be a background job, while the app starts.
  final Directory autoBackup;
  final Directory restore;
  final Directory ocr;
  final Directory sharePlus;
  final Directory filePicker;

  /// Written by `ShareActivity.kt`, read by `FolderSharedDrop`.
  final Directory sharedIn;

  List<Directory> get all => [
    attachmentCache,
    exports,
    backups,
    autoBackup,
    restore,
    ocr,
    sharePlus,
    filePicker,
    sharedIn,
  ];

  /// Nothing of a previous process is still in use, except a camera photo
  /// that `retrieveLostData` may still hand back, shared files the user has
  /// not decided on, and an automatic backup that a background job is
  /// writing right now.
  Future<void> cleanOnStart(DateTime now) async {
    for (final dir in all) {
      if (dir != sharedIn && dir != autoBackup) await cleanDir(dir);
    }
    await cleanDir(sharedIn, where: (n) => n.startsWith(claimedSharePrefix));
    await cleanDir(sharedIn, olderThan: now.subtract(sharedFilesMaxAge));
    await cleanDir(autoBackup, olderThan: now.subtract(staleTempAge));
    await _cleanPickerCopies(now);
  }

  /// Copies older than [staleTempAge] are left over from a killed process;
  /// younger ones may still be read by the running app or a share target.
  Future<void> cleanStale(DateTime now) async {
    for (final dir in all) {
      final age = dir == sharedIn ? sharedFilesMaxAge : staleTempAge;
      await cleanDir(dir, olderThan: now.subtract(age));
    }
    await _cleanPickerCopies(now);
  }

  /// `image_picker` writes `<uuid>….jpg` and `<uuid>/<name>` straight into
  /// the cache root, with no folder of its own.
  Future<void> _cleanPickerCopies(DateTime now) => cleanDir(
    root,
    olderThan: now.subtract(staleTempAge),
    where: _uuidPrefix.hasMatch,
  );

  /// Pickers hand over a plaintext copy in [root]; removes it once read, with
  /// the UUID folder the plugin made for it. A path outside [root] is the
  /// user's own file and stays. `file_picker` returns a canonical path
  /// (`/data/data/…`) while [root] is `/data/user/0/…`, so both are resolved
  /// before comparing. Never throws.
  Future<void> deletePickedCopy(String path) async {
    try {
      final cache = await root.resolveSymbolicLinks();
      final file = File(await File(path).resolveSymbolicLinks());
      if (!p.isWithin(cache, file.path)) return;
      await file.delete();
      final parent = file.parent;
      if (p.isWithin(cache, parent.path) &&
          _uuidPrefix.hasMatch(p.basename(parent.path)) &&
          await parent.list().isEmpty) {
        await parent.delete();
      }
    } on FileSystemException {
      return;
    }
  }
}

/// Plugins name their copies, or the folder each one sits in, by a UUID.
final _uuidPrefix = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}',
);

/// Marks a folder of shared files the running app has taken.
const claimedSharePrefix = '.claimed_';

const staleTempAge = Duration(hours: 1);

/// How long shared files wait for the user's decision.
const sharedFilesMaxAge = staleTempAge;

/// Empties [dir], or with [olderThan] removes only what was last changed
/// before it, so files in use by a running app survive. [where] limits it to
/// entries with matching names. Never throws.
Future<void> cleanDir(
  Directory dir, {
  DateTime? olderThan,
  bool Function(String name)? where,
}) async {
  try {
    if (!await dir.exists()) return;
    await for (final e in dir.list()) {
      try {
        if (where != null && !where(p.basename(e.path))) continue;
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
