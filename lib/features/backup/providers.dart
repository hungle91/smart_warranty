import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/crypto/backup_key.dart';
import '../../core/files/device_storage.dart';
import '../../core/providers.dart';
import '../../core/utils/result.dart';
import '../attachments/providers.dart';
import '../reminders/providers.dart';
import '../../core/files/attachment_processor.dart';
import 'application/auto_backup_runner.dart';
import 'application/backup_reader.dart';
import 'application/backup_writer.dart';
import 'application/restore_service.dart';
import 'application/finish_backup.dart';
import 'data/drift_backup_source.dart';
import 'data/drift_backup_reminder_source.dart';
import 'auto_backup_wiring.dart';
import 'data/backup_key_isolate.dart';
import 'data/platform_backup_folder.dart';
import 'data/platform_backup_saver.dart';
import 'data/secure_backup_key_vault.dart';
import 'data/settings_auto_backup_store.dart';
import 'data/workmanager_auto_backup_trigger.dart';
import 'domain/auto_backup.dart';
import 'domain/backup.dart';
import 'domain/backup_folder.dart';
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

final backupFolderProvider = Provider<BackupFolder>(
  (ref) => const PlatformBackupFolder(),
);

final autoBackupTriggerProvider = Provider<AutoBackupTrigger>(
  (ref) => const WorkmanagerAutoBackupTrigger(),
);

final autoBackupRunnerProvider = Provider<AutoBackupRunner>(
  (ref) => buildAutoBackupRunner(
    db: ref.watch(appDatabaseProvider),
    source: DriftBackupSource(
      ref.watch(appDatabaseProvider),
      ref.watch(cryptoServiceProvider),
      ref.watch(attachmentStoreProvider),
    ),
    temp: ref.watch(tempDirsProvider),
    openFailure: ref.watch(openFailureProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// One automatic backup, as `AutoBackupRunner.run`.
final autoBackupRunProvider =
    Provider<Future<AutoBackupOutcome> Function({bool asked})>(
      (ref) => ref.watch(autoBackupRunnerProvider).run,
    );

final autoBackupStoreProvider = Provider<AutoBackupStore>(
  (ref) => SettingsAutoBackupStore(ref.watch(settingsStoreProvider)),
);

final backupKeyVaultProvider = Provider<BackupKeyVault>(
  (ref) => SecureBackupKeyVault(),
);

/// The key a password opens, under a new salt.
final backupKeyMakerProvider =
    Provider<Future<BackupKey> Function(String password)>(
      (ref) => deriveBackupKey,
    );

/// Whether a password is the one a key was made from.
final backupKeyCheckProvider =
    Provider<Future<bool> Function(BackupKey key, String password)>(
      (ref) => backupKeyOpens,
    );

/// Size of one automatic backup with or without full-size photos. Only the
/// files are counted, so with none of them there is nothing to tell: null,
/// as when it cannot be read.
final autoBackupEstimateProvider = FutureProvider.autoDispose
    .family<int?, bool>((ref, thumbnailsOnly) async {
      final estimate = await ref
          .watch(backupWriterProvider)
          .estimate(BackupOptions(thumbnailsOnly: thumbnailsOnly));
      return switch (estimate) {
        Ok(:final value) when value.bytes > 0 => value.bytes,
        _ => null,
      };
    });

final backupReminderSourceProvider = Provider<BackupReminderSource>(
  (ref) => DriftBackupReminderSource(ref.watch(appDatabaseProvider)),
);

/// When the last backup was saved, or null if never. Watchers refresh it
/// after a backup finishes.
final lastBackupAtProvider = FutureProvider.autoDispose<DateTime?>((ref) async {
  final raw = await ref.watch(settingsStoreProvider).read(backupLastAtKey);
  return raw == null ? null : DateTime.tryParse(raw);
});
