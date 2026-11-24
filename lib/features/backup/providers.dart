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
import 'data/platform_backup_saver.dart';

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

/// Where an opened backup is decrypted before it is merged; emptied at start.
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
  ),
);
