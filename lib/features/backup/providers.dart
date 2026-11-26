import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/files/device_storage.dart';
import '../../core/providers.dart';
import '../attachments/providers.dart';
import '../reminders/providers.dart';
import '../../core/files/attachment_processor.dart';
import 'application/backup_reader.dart';
import 'application/backup_writer.dart';
import 'application/restore_service.dart';
import 'application/finish_backup.dart';
import 'data/drift_backup_source.dart';
import 'data/drift_backup_reminder_source.dart';
import 'data/platform_backup_saver.dart';
import 'domain/backup.dart';
import 'domain/backup_reminder.dart';
import 'data/system_backup_file_picker.dart';
import 'domain/restore.dart';

/// Where a backup is written before it is copied to the place the user
/// picks; set in bootstrap, where the cache path is known.
final backupDirProvider = Provider<Directory>(
  (ref) => throw UnimplementedError('backupDirProvider'),
);

final backupWriterProvider = Provider<BackupWriter>(
  (ref) => BackupWriter(
    source: DriftBackupSource(
      ref.watch(appDatabaseProvider),
      ref.watch(cryptoServiceProvider),
      ref.watch(attachmentStoreProvider),
    ),
    dir: ref.watch(backupDirProvider),
    storage: const PlatformDeviceStorage(),
    clock: ref.watch(clockProvider),
    openFailure: ref.watch(openFailureProvider),
    appVersion: const String.fromEnvironment(
      'APP_VERSION',
      defaultValue: '1.0.0',
    ),
  ),
);

final finishBackupProvider = Provider<FinishBackup>(
  (ref) => FinishBackup(
    saver: const PlatformBackupSaver(),
    settings: ref.watch(settingsStoreProvider),
    clock: ref.watch(clockProvider),
  ),
);

final restoreDirProvider = Provider<Directory>(
  (ref) => throw UnimplementedError('restoreDirProvider'),
);

final backupReaderProvider = Provider<BackupReader>(
  (ref) => BackupReader(
    db: ref.watch(appDatabaseProvider),
    dir: ref.watch(restoreDirProvider),
  ),
);

final restoreServiceProvider = Provider<RestoreService>(
  (ref) => RestoreService(
    db: ref.watch(appDatabaseProvider),
    crypto: ref.watch(cryptoServiceProvider),
    store: ref.watch(attachmentStoreProvider),
    processor: AttachmentProcessor(ref.watch(pdfRasterizerProvider)),
    reminders: ref.watch(reminderSyncProvider),
    openFailure: ref.watch(openFailureProvider),
  ),
);

final backupFilePickerProvider = Provider<BackupFilePicker>(
  (ref) => const SystemBackupFilePicker(),
);

final backupReminderSourceProvider = Provider<BackupReminderSource>(
  (ref) => DriftBackupReminderSource(ref.watch(appDatabaseProvider)),
);

/// When the last backup was saved, or null if never. Watchers refresh it
/// after a backup finishes.
final lastBackupAtProvider = FutureProvider.autoDispose<DateTime?>((ref) async {
  final raw = await ref.watch(settingsStoreProvider).read(backupLastAtKey);
  return raw == null ? null : DateTime.tryParse(raw);
});
