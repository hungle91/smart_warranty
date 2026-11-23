import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'core/crypto/crypto_service.dart';
import 'core/crypto/file_cipher.dart';
import 'core/crypto/key_manager.dart';
import 'core/db/app_database.dart';
import 'core/files/attachment_store.dart';
import 'core/files/device_storage.dart';
import 'core/providers.dart';
import 'core/utils/result.dart';
import 'features/attachments/application/attachment_use_cases.dart';
import 'features/attachments/data/drift_attachment_repository.dart';
import 'features/reminders/data/drift_reminder_sync.dart';
import 'features/reminders/providers.dart';
import 'features/taxonomy/data/seed_defaults.dart';

/// Init order (design section 10): DB/settings first; RevenueCat, Firebase, scheduler after first frame.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    initializeDateFormatting('en'),
    initializeDateFormatting('vi'),
  ]);

  final dir = await getApplicationDocumentsDirectory();
  final dbFile = File(p.join(dir.path, 'db.sqlite'));
  final dbExists = await dbFile.exists();

  final key = await KeyManager(const FlutterSecureStorage())
      .loadOrCreate(dbExists: dbExists);
  // In-memory fallback keeps the app alive without creating a db.sqlite that a
  // later launch would mistake for "DB exists, DEK lost".
  AppFailure? dbFailure;
  var db = AppDatabase(
    key is Err<Uint8List> && !dbExists
        ? NativeDatabase.memory()
        : NativeDatabase.createInBackground(dbFile),
  );
  Map<String, String> settings;
  try {
    await seedDefaults(db, DateTime.now);
    settings = await db.readSettings();
  } catch (e) {
    dbFailure = UnknownFailure('db open failed: $e');
    await db.close().catchError((_) {});
    db = AppDatabase(NativeDatabase.memory());
    await seedDefaults(db, DateTime.now);
    settings = {};
  }

  final Result<CryptoService> crypto = switch (key) {
    Ok(:final value) => Ok(CryptoService(value)),
    Err(:final failure) => Err(failure),
  };
  final Result<AttachmentStore> attachmentStore = switch (crypto) {
    Ok(:final value) => Ok(
      AttachmentStore(
        root: dir,
        cache: Directory(
          p.join((await getTemporaryDirectory()).path, 'attachment_cache'),
        ),
        cipher: FileCipher(value.fileKey),
        storage: const PlatformDeviceStorage(),
      ),
    ),
    Err(:final failure) => Err(failure),
  };
  final reminderSync = DriftReminderSync(db, DateTime.now);
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      await db.reindexSearchKeys();
    } on Object {
      // Search keys are repaired on the next launch.
    }
  });
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      await reminderSync.syncAll();
    } on Object {
      // Reminders are rebuilt on the next launch or the next item save.
    }
  });
  if (attachmentStore case Ok(:final value)) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await value.cleanupOnStart();
      await SweepOrphanAttachments(
        DriftAttachmentRepository(db, DateTime.now),
        attachmentStore,
        DateTime.now,
      )();
    });
  }

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        reminderSyncProvider.overrideWithValue(reminderSync),
        dbFailureProvider.overrideWithValue(dbFailure),
        initialSettingsProvider.overrideWithValue(settings),
        cryptoServiceProvider.overrideWithValue(crypto),
        attachmentStoreProvider.overrideWithValue(attachmentStore),
      ],
      child: const SmartWarrantyApp(),
    ),
  );
}
