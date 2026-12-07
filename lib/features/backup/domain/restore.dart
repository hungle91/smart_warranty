import 'dart:io';

import '../../../core/utils/result.dart';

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
    required this.hasThumbnails,
    this.damaged = 0,
  });

  final int newItems;

  final int existingItems;

  /// Rows left out because their values would break the app once stored.
  final int damaged;

  final List<String> missingFiles;

  final List<String> corruptedFiles;
  final bool attachmentsIncluded;

  /// Some files are thumbnails rather than originals (design section 6.6).
  final bool hasThumbnails;
}

class RestoreSummary {
  const RestoreSummary({
    required this.added,
    required this.replaced,
    required this.skipped,
    required this.skippedAttachments,
    this.repaired = 0,
    this.damaged = 0,
  });

  final int added;
  final int replaced;
  final int skipped;
  final int skippedAttachments;

  /// Rows of the backup left out as damaged (see [RestorePreview.damaged]).
  final int damaged;

  /// Items that lost their encrypted fields in a key reset and got them back.
  final int repaired;
}

/// A decrypted, verified backup waiting to be applied. Holds a temp file:
/// call [dispose] when the user backs out. `RestoreService.apply` disposes it.
class RestoreSession {
  RestoreSession({
    required this.zip,
    required this.tables,
    required this.usableFiles,
    required this.preview,
  });

  final File zip;

  final Map<String, List<Map<String, dynamic>>> tables;

  final Map<String, String> usableFiles;
  final RestorePreview preview;

  Future<void> dispose() async {
    try {
      if (await zip.exists()) await zip.delete();
    } on FileSystemException {
      return;
    }
  }
}

abstract interface class BackupFilePicker {
  /// The chosen file, or null when the user backed out of the picker.
  Future<Result<File?>> pick();

  /// Drops the picker's copy of [file] once the wizard no longer needs it.
  Future<void> discard(File file);
}
