import 'dart:io';

import '../../../core/utils/result.dart';

/// Where a picked folder is kept. One on [device] is lost with the phone.
enum BackupPlace {
  /// The phone's own storage.
  device,

  /// A memory card or a USB drive.
  removable,

  /// A folder that another app serves, such as a cloud storage app.
  app,
}

class BackupFolderInfo {
  const BackupFolderInfo({
    required this.token,
    required this.name,
    required this.place,
    this.provider = '',
  });

  /// Stands for the folder from now on. The platform makes it and only the
  /// platform reads it. It stays in this device's settings and never goes
  /// into a `.swbackup`.
  final String token;
  final String name;
  final BackupPlace place;

  /// What serves the folder. For diagnostics only.
  final String provider;
}

class BackupFolderFile {
  const BackupFolderFile({required this.name, this.bytes, this.modifiedAt});

  final String name;

  /// Null when whatever serves the folder does not say.
  final int? bytes;
  final DateTime? modifiedAt;
}

/// A folder the user picks once, which the app can write to later with nobody
/// present (automatic backups, design section 6.6).
///
/// A failure is a [PermissionDeniedFailure] when access to the folder was
/// taken away, a [NotFoundFailure] when the folder is gone, a
/// [StorageFullFailure] when it has no room, and an [UnknownFailure] for
/// anything that may pass on its own.
///
/// Native contract: channel `com.xocami.smart_warranty/backup_folder`. It is
/// served by the local plugin `packages/backup_folder` and not by the app's
/// activity, because the engine of a background job only has plugins. Every
/// method but `pick` works with no screen.
///
/// - `pick`: no arguments. Shows the system folder picker and keeps read and
///   write access for good. Answers a folder map, or null when the user backs
///   out.
/// - `describe`: `token`. Answers the folder map.
/// - `copyIn`: `token`, `source` (path of a local file), `name`. Writes the
///   file as `<name>.part` and renames it once complete. Where the folder
///   cannot rename, writes it as `name` and removes it on failure. Never
///   replaces a file. Answers a file map, whose `name` is what the folder
///   called the file.
/// - `list`: `token`. Answers the file maps of the files right in the folder.
/// - `delete`: `token`, `name`. Answers false when there is no such file.
/// - `release`: `token`. Gives the access back.
///
/// Folder map: `token`, `name`, `place` (`device`, `removable` or `app`),
/// `provider`. File map: `name`, `bytes` (integer or null), `modified`
/// (milliseconds since the epoch, or null).
///
/// Error codes: `no_access`, `not_found`, `no_space`. Any other code is a
/// failure that may pass. `pick` also answers `no_activity` and `busy`.
///
/// Android: `ACTION_OPEN_DOCUMENT_TREE` with a persisted URI permission; the
/// tree URI is the token. The process that serves the folder may be frozen
/// when a background job calls it, so the plugin asks again until it
/// answers. iOS: `UIDocumentPickerViewController` for folders;
/// a security-scoped bookmark is the token, and writes go through
/// `NSFileCoordinator`.
abstract interface class BackupFolder {
  /// Null when the user backs out of the picker.
  Future<Result<BackupFolderInfo?>> pick();

  Future<Result<BackupFolderInfo>> describe(String token);

  /// The file shows under [name] only once all of it is there.
  Future<Result<BackupFolderFile>> copyIn(
    String token,
    File source,
    String name,
  );

  Future<Result<List<BackupFolderFile>>> list(String token);

  /// Fine when there is no such file.
  Future<Result<void>> delete(String token, String name);

  /// Never fails: the app lets go of the folder either way.
  Future<void> release(String token);
}
