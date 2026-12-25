import 'dart:io';

import 'package:path/path.dart' as p;

import '../../core/db/app_database.dart';
import '../../core/entitlements/entitlement_cache_store.dart';
import '../../core/entitlements/entitlement_service.dart';
import '../../core/entitlements/feature_gate.dart';
import '../../core/files/device_storage.dart';
import '../../core/files/temp_dirs.dart';
import '../../core/settings_store.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/result.dart';
import 'application/auto_backup_runner.dart';
import 'application/backup_writer.dart';
import 'data/file_auto_backup_lock.dart';
import 'data/platform_backup_folder.dart';
import 'data/secure_backup_key_vault.dart';
import 'data/settings_auto_backup_store.dart';
import 'domain/backup.dart';

/// Shared by the app and the background job, so both run the same backup.
AutoBackupRunner buildAutoBackupRunner({
  required AppDatabase db,
  required BackupSource source,
  required TempDirs temp,
  AppFailure? openFailure,
  Clock clock = DateTime.now,
}) {
  final writer = BackupWriter(
    source: source,
    dir: temp.autoBackup,
    storage: const PlatformDeviceStorage(),
    clock: clock,
    openFailure: openFailure,
    appVersion: const String.fromEnvironment(
      'APP_VERSION',
      defaultValue: '1.0.0',
    ),
  );
  return AutoBackupRunner(
    store: SettingsAutoBackupStore(SettingsStore(db)),
    vault: SecureBackupKeyVault(),
    folder: const PlatformBackupFolder(),
    source: source,
    write: (key, options) async {
      // Only the run that holds the lock gets here: what is in the folder is
      // left from a run that was cut short.
      await cleanDir(temp.autoBackup);
      return writer.startWithKey(key, options);
    },
    allowed: () => autoBackupAllowed(db, clock),
    busy: () => userBackupOrRestoreRunning(temp),
    lock: FileAutoBackupLock(
      // In the cache root, which no sweep empties: a sweep must not let a
      // second run in.
      File(p.join(temp.root.path, 'auto_backup.lock')),
      clock,
    ),
    clock: clock,
  );
}

/// Premium, or the days after it ended in which backups go on. Read from the
/// cache, which is all a background job has.
Future<bool> autoBackupAllowed(AppDatabase db, Clock clock) async {
  final cached = await EntitlementCacheStore(db, clock).read();
  if (cached == null) return false;
  final now = clock();
  final gate = const FeatureGate().check(
    const AutoBackup(),
    FeatureGateContext(
      isPremium: entitlementOfCache(cached, now) == Entitlement.premium,
      premiumEndedAt: cached.expiresAt,
      now: now,
    ),
  );
  return gate is Allowed;
}

/// A backup the user started writes a `.part` file until it is done, and a
/// restore keeps its archive until it ends. Neither has to tell anyone.
Future<bool> userBackupOrRestoreRunning(TempDirs temp) async {
  try {
    if (await temp.backups.exists()) {
      await for (final entry in temp.backups.list()) {
        if (entry.path.endsWith('.part')) return true;
      }
    }
    return await temp.restore.exists() && !await temp.restore.list().isEmpty;
  } on FileSystemException {
    return false;
  }
}
