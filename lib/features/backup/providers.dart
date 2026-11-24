import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/files/device_storage.dart';
import '../../core/providers.dart';
import 'application/backup_writer.dart';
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
