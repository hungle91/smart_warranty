import 'dart:io';

enum RestoreError { notABackup, newerVersion, corrupted, wrongPassword }

class RestoreOptions {
  const RestoreOptions({this.replaceIfNewer = false});

  /// Replace an existing item with the backup's copy when the backup's
  /// `updatedAt` is later. Nothing is ever deleted either way.
  final bool replaceIfNewer;
}

class RestorePreview {
  const RestorePreview({
    required this.newItems,
    required this.existingItems,
    required this.missingFiles,
    required this.corruptedFiles,
    required this.attachmentsIncluded,
    required this.thumbnailsOnly,
  });

  final int newItems;

  /// Same ID already on this phone, trashed or not.
  final int existingItems;

  /// Attachment ids that have a row but no file in the backup.
  final List<String> missingFiles;

  /// Attachment ids whose file failed its checksum.
  final List<String> corruptedFiles;
  final bool attachmentsIncluded;
  final bool thumbnailsOnly;
}

class RestoreSummary {
  const RestoreSummary({
    required this.added,
    required this.replaced,
    required this.skipped,
    required this.skippedAttachments,
  });

  final int added;
  final int replaced;
  final int skipped;
  final int skippedAttachments;
}

/// A decrypted, verified backup waiting to be applied. Holds a temp file:
/// call [dispose] when the user backs out. `RestoreService.apply` disposes it.
class RestoreSession {
  RestoreSession({
    required this.zip,
    required this.tables,
    required this.usableFiles,
    required this.thumbnailsOnly,
    required this.preview,
  });

  final File zip;

  /// Table name to rows, already migrated to the current schema.
  final Map<String, List<Map<String, dynamic>>> tables;

  /// Attachment id to the verified sha256 of its file in the zip.
  final Map<String, String> usableFiles;
  final bool thumbnailsOnly;
  final RestorePreview preview;

  Future<void> dispose() async {
    try {
      if (await zip.exists()) await zip.delete();
    } on FileSystemException {
      return;
    }
  }
}
