import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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
import '../../core/files/attachment_store.dart';
import '../../core/files/device_storage.dart';
import '../../core/files/temp_dirs.dart';
import '../../core/utils/result.dart';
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
      await runDailyJob();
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
  if (!await file.exists()) return;
  final db = await openDatabaseFile(file);
  try {
    final sync = DriftReminderSync(db, DateTime.now);
    sync.onSynced = buildNotificationScheduler(
      db,
      gateway: createNotificationGateway(db),
    ).run;
    await sync.syncAll();
    await _purgeDeletedItems(db, dir, temp);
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
  final key = await KeyManager(const FlutterSecureStorage())
      .loadOrCreate(dbExists: true);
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
