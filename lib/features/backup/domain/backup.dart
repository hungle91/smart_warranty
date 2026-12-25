import 'dart:io';

import '../../../core/utils/result.dart';

const backupFormat = 'smart-warranty-backup';
const backupFormatVersion = 1;
const backupMinPasswordLength = 8;
const backupSoftLimitBytes = 2 * 1024 * 1024 * 1024;
const backupLastAtKey = 'last_backup_at';

/// Preferences that make sense on another phone. App lock, the free scan
/// counter and similar belong to the device and stay out.
const backupSettingKeys = [
  'expiring_soon_days',
  'sort_mode',
  'reminder_offsets',
  'reminder_time',
  'reminders_enabled',
  'report_owner_name',
  'ownership_lifetime_years',
];

enum BackupPasswordError { tooShort }

enum BackupLimitError { tooLarge }

/// Null when the password is long enough. Counted in characters, not bytes.
ValidationFailure? checkBackupPassword(String password) =>
    password.runes.length < backupMinPasswordLength
    ? const ValidationFailure('password too short', [
        BackupPasswordError.tooShort,
      ])
    : null;

class BackupOptions {
  const BackupOptions({this.includeFiles = true, this.thumbnailsOnly = false});

  /// Free backups leave the attachment files out.
  final bool includeFiles;

  /// Keep the thumbnail instead of the original for plain photos, to make the
  /// file smaller. Receipts and documents always keep the original, as proof
  /// for a warranty claim. Ignored when [includeFiles] is false.
  final bool thumbnailsOnly;
}

class BackupFileRef {
  const BackupFileRef({
    required this.id,
    required this.size,
    required this.blobPath,
    this.thumbPath,
    this.thumbnail = false,
  });

  /// Whether the backup holds the thumbnail rather than the original.
  final bool thumbnail;

  final String id;

  /// Size of the original file, as recorded when it was attached.
  final int size;
  final String blobPath;
  final String? thumbPath;
}

/// Everything small enough to hold at once. Attachment bytes are not here:
/// they are read one at a time through a [BackupFileReader].
class BackupData {
  const BackupData({
    required this.schemaVersion,
    required this.tables,
    required this.files,
    this.skippedFields = 0,
  });

  final int schemaVersion;

  /// Table name to JSON lines, one entity per line, fields decrypted.
  final Map<String, List<String>> tables;
  final List<BackupFileRef> files;

  /// Encrypted fields that could not be decrypted and are empty in the backup.
  final int skippedFields;

  Map<String, int> get counts => {
    for (final e in tables.entries) e.key: e.value.length,
  };

  /// ZIP entries of the backup: one per table and file, and the manifest.
  int get entryCount => tables.length + files.length + 1;
}

class BackupEstimate {
  const BackupEstimate({
    required this.items,
    required this.files,
    required this.bytes,
  });

  final int items;
  final int files;
  final int bytes;

  bool get exceedsSoftLimit => bytes > backupSoftLimitBytes;
}

/// Reads attachment bytes for a backup. It is sent to the worker isolate and
/// runs there, so it may hold only what an isolate can be sent.
abstract interface class BackupFileReader {
  /// Bytes of one attachment, or its thumbnail when [BackupFileRef.thumbnail]
  /// says so, in pieces.
  Stream<List<int>> open(BackupFileRef file);
}

abstract interface class BackupSource {
  Future<Result<BackupData>> read(BackupOptions options);

  Future<BackupFileReader> fileReader();
}

/// What `manifest.json` holds. [files] are the attachments that made it in.
Map<String, Object> backupManifest({
  required BackupData data,
  required String appVersion,
  required DateTime createdAt,
  required bool attachmentsIncluded,
  required List<Map<String, Object>> files,
}) => {
  'format': backupFormat,
  'formatVersion': backupFormatVersion,
  'schemaVersion': data.schemaVersion,
  'appVersion': appVersion,
  'createdAt': createdAt.toUtc().toIso8601String(),
  'counts': data.counts,
  'attachmentsIncluded': attachmentsIncluded,
  // Each file says whether it is a thumbnail; this summary is what app
  // versions before the per-file flag read.
  'thumbnailsOnly': files.any((f) => f['thumbnail'] == true),
  'files': files,
};

sealed class BackupEvent {
  const BackupEvent();
}

class BackupProgress extends BackupEvent {
  const BackupProgress(this.done, this.total);

  final int done;
  final int total;
}

class BackupReady extends BackupEvent {
  const BackupReady(
    this.path, {
    this.skippedFiles = 0,
    this.skippedFields = 0,
    this.bytes = 0,
  });

  final String path;

  /// Size of the finished file.
  final int bytes;

  /// Attachment files that could not be read and are not in the backup.
  final int skippedFiles;

  /// Item fields that could not be decrypted and were left empty.
  final int skippedFields;
}

class BackupFailed extends BackupEvent {
  const BackupFailed(this.failure);

  final AppFailure failure;
}

abstract interface class BackupJob {
  Stream<BackupEvent> get events;

  /// Stops the work and removes the partial file. Does nothing once done.
  Future<void> cancel();
}

/// Copies a finished backup to a place the user picks.
abstract interface class BackupSaver {
  /// The URI it was saved to, or null when the user backed out of the picker.
  Future<Result<String?>> save(File file, String fileName);
}
