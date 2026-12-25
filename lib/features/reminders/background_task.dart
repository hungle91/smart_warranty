import 'dart:io';
import 'dart:typed_data';

import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:workmanager/workmanager.dart';

import '../../core/crypto/crypto_service.dart';
import '../../core/crypto/file_cipher.dart';
import '../../core/crypto/key_manager.dart';
import '../../core/db/app_database.dart';
import '../../core/db/db_change_signal.dart';
import '../../core/db/open_database.dart';
import '../../core/env.dart';
import '../../core/files/attachment_store.dart';
import '../../core/files/device_storage.dart';
import '../../core/files/temp_dirs.dart';
import '../../core/utils/result.dart';
import '../backup/auto_backup_wiring.dart';
import '../backup/data/drift_backup_source.dart';
import '../backup/data/workmanager_auto_backup_trigger.dart';
import '../backup/domain/auto_backup.dart';
import '../gallery/backup_folder_probe.dart';
import '../items/application/item_use_cases.dart';
import '../items/data/drift_item_repository.dart';
import '../items/domain/deleted_retention.dart';
import 'data/drift_reminder_sync.dart';
import 'notification_background.dart';
import 'notification_wiring.dart';

const dailyTaskName = 'smart_warranty.daily';

@pragma('vm:entry-point')
void backgroundDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      if (task == autoBackupTaskName) {
        await runAutoBackupJob();
      } else if (Env.isDevFlavor && task == backupProbeTask) {
        await runBackupProbeTask(inputData);
      } else {
        await runDailyJob();
      }
      return true;
    } on Object {
      return false;
    }
  });
}

Future<void> registerDailyJob() async {
  await Workmanager().initialize(backgroundDispatcher);
  await Workmanager().registerPeriodicTask(
    dailyTaskName,
    dailyTaskName,
    frequency: const Duration(hours: 24),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
  );
}

/// Removes stale temp copies, closes reminders whose time has passed,
/// refreshes the scheduled notifications and removes items deleted more than
/// 30 days ago.
Future<void> runDailyJob() async {
  final temp = await TempDirs.current();
  await temp.cleanStale(DateTime.now());
  await initializeDateFormatting();
  final dir = await getApplicationDocumentsDirectory();
  final file = File(p.join(dir.path, 'db.sqlite'));
  final db = await openDatabaseInBackground(file);
  if (db == null) return;
  try {
    final sync = DriftReminderSync(db, DateTime.now);
    sync.onSynced = buildNotificationScheduler(
      db,
      gateway: createNotificationGateway(),
    ).run;
    await sync.syncAll();
    await _purgeDeletedItems(db, dir, temp);
    await _askForAutoBackup(db);
  } finally {
    await db.close();
    notifyDbChanged();
  }
}

/// The daily job does not back up itself: that would eat into the minutes it
/// has for reminders. It asks for the same job as leaving the app does, in
/// case that one never got to run.
Future<void> _askForAutoBackup(AppDatabase db) async {
  try {
    final settings = await db.readSettings();
    if (settings[AutoBackupConfig.enabledKey] != 'true') return;
    await const WorkmanagerAutoBackupTrigger(delay: Duration.zero).request();
  } on Object {
    // Opening the app catches up on a backup that is overdue.
  }
}

/// An automatic backup if one is due, then the notifications again: the run
/// may have begun or ended a spell of failures that the user is told about.
Future<void> runAutoBackupJob() async {
  final temp = await TempDirs.current();
  await initializeDateFormatting();
  final dir = await getApplicationDocumentsDirectory();
  final db = await openDatabaseInBackground(
    File(p.join(dir.path, 'db.sqlite')),
  );
  if (db == null) return;
  try {
    final key = await KeyManager().loadOrCreate(dbExists: true);
    final Result<CryptoService> crypto = switch (key) {
      Ok(:final value) => Ok(CryptoService(value)),
      Err(:final failure) => Err(failure),
    };
    final Result<AttachmentStore> store = switch (crypto) {
      Ok(:final value) => Ok(
        AttachmentStore(
          root: dir,
          cache: temp.attachmentCache,
          cipher: FileCipher(value.fileKey),
          storage: const PlatformDeviceStorage(),
        ),
      ),
      Err(:final failure) => Err(failure),
    };
    await buildAutoBackupRunner(
      db: db,
      source: DriftBackupSource(db, crypto, store),
      temp: temp,
    ).run();
    await buildNotificationScheduler(
      db,
      gateway: createNotificationGateway(),
    ).run();
  } finally {
    await db.close();
    notifyDbChanged();
  }
}

Future<void> _purgeDeletedItems(
  AppDatabase db,
  Directory dir,
  TempDirs temp,
) async {
  final key = await KeyManager().loadOrCreate(dbExists: true);
  if (key is! Ok<Uint8List>) return;
  final crypto = CryptoService(key.value);
  final store = AttachmentStore(
    root: dir,
    cache: temp.attachmentCache,
    cipher: FileCipher(crypto.fileKey),
    storage: const PlatformDeviceStorage(),
  );
  await PurgeDeletedItems(
    DriftItemRepository(db, Ok(crypto), DateTime.now),
    Ok(store),
  )(DateTime.now().subtract(deletedItemRetention));
}
