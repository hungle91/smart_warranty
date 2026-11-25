import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show TableUpdate;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'app/notification_links.dart';
import 'app/router.dart';
import 'core/analytics/analytics_hub.dart';
import 'core/analytics/firebase_analytics_gateway.dart';
import 'core/analytics/providers.dart';
import 'core/crypto/crypto_service.dart';
import 'core/crypto/file_cipher.dart';
import 'core/crypto/key_manager.dart';
import 'core/db/app_database.dart';
import 'core/db/db_snapshots.dart';
import 'core/db/open_database.dart';
import 'core/entitlements/entitlement_cache_store.dart';
import 'core/entitlements/feature_gate.dart' show Entitlement;
import 'core/entitlements/entitlement_service.dart';
import 'core/entitlements/providers.dart';
import 'core/entitlements/revenuecat_gateway.dart';
import 'core/env.dart';
import 'core/files/attachment_store.dart';
import 'core/files/device_storage.dart';
import 'core/providers.dart';
import 'core/settings_store.dart';
import 'core/utils/result.dart';
import 'features/attachments/application/attachment_use_cases.dart';
import 'features/attachments/data/drift_attachment_repository.dart';
import 'features/lock/data/platform_secure_window.dart';
import 'features/lock/providers.dart';
import 'features/settings/application/diagnostics.dart';
import 'features/reminders/background_task.dart';
import 'features/reminders/data/drift_reminder_sync.dart';
import 'features/reminders/notification_background.dart';
import 'features/reminders/notification_wiring.dart';
import 'features/backup/application/backup_writer.dart';
import 'features/backup/providers.dart';
import 'features/reminders/providers.dart';
import 'features/reports/application/insurance_report_builder.dart';
import 'features/reports/providers.dart';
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
  var db = key is Err<Uint8List> && !dbExists
      ? AppDatabase(NativeDatabase.memory())
      : await openDatabaseFile(dbFile);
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

  final exportsDir = Directory(
    p.join((await getTemporaryDirectory()).path, 'exports'),
  );
  final backupDir = Directory(
    p.join((await getTemporaryDirectory()).path, 'backups'),
  );
  final restoreDir = Directory(
    p.join((await getTemporaryDirectory()).path, 'restore'),
  );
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
  final analytics = AnalyticsHub(
    gateway: FirebaseAnalyticsGateway(),
    schemaVersion: AppDatabase.latestSchemaVersion,
  );
  final entitlements = EntitlementService(
    gateway: RevenueCatGateway(),
    cache: EntitlementCacheStore(db, DateTime.now),
    clock: DateTime.now,
    apiKey: Env.revenueCatApiKey,
    onPurchased: analytics.purchaseCompleted,
  );
  await entitlements.loadCached();
  analytics.setPremium(entitlements.current == Entitlement.premium);
  entitlements.stream.listen(
    (e) => analytics.setPremium(e == Entitlement.premium),
  );
  final reminderSync = DriftReminderSync(db, DateTime.now);
  late final ProviderContainer container;
  Future<void> openLink(String? payload) async {
    if (container.read(lockControllerProvider).locked) {
      if (payload != null) {
        container.read(pendingLinkProvider.notifier).hold(payload);
      }
      return;
    }
    try {
      await openNotificationLink(
        container.read(routerProvider),
        (id) => itemIsLive(db, id),
        payload,
      );
    } on Object {
      // Staying on the current screen beats a crash from a bad link.
    }
  }

  final gateway = createNotificationGateway(
    db,
    onOpen: (payload) => openLink(payload),
  );
  final scheduler = buildNotificationScheduler(db, gateway: gateway);
  reminderSync.onSynced = scheduler.run;
  WidgetsBinding.instance.addObserver(
    _ResumeObserver(() async {
      await entitlements.refresh();
      try {
        // Other isolates write reminders and items, which streams cannot see.
        db.notifyUpdates({
          TableUpdate.onTable(db.reminders),
          TableUpdate.onTable(db.items),
        });
        await scheduler.run();
      } on Object {
        // The next sync or the daily job schedules again.
      }
    }),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) => entitlements.init());
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    await analytics.setOptIn(settings[analyticsOptInKey] == 'true');
    analytics.appOpen();
  });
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
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      final launch = await gateway.launchedFromNotification();
      if (launch != null) await openLink(launch.payload);
    } on Object {
      // Opening Home is the fallback when the launch link cannot be read.
    }
  });
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      await registerDailyJob();
    } on Object {
      // Without the job, reminders still refresh whenever the app opens.
    }
  });
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    await InsuranceReportBuilder.cleanExports(exportsDir);
    await BackupWriter.cleanDir(backupDir);
    await BackupWriter.cleanDir(restoreDir);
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

  if (dbFailure == null) {
    await DbSnapshots(
      dbFile,
      schemaVersion: AppDatabase.latestSchemaVersion,
    ).recordSuccessfulStart();
  }

  const secureWindow = PlatformSecureWindow();
  if (settings[appLockEnabledKey] == 'true') await secureWindow.setSecure(true);
  container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      analyticsHubProvider.overrideWithValue(analytics),
      appDataDirProvider.overrideWithValue(dir),
      reminderSyncProvider.overrideWithValue(reminderSync),
      rescheduleNotificationsProvider.overrideWithValue(scheduler.run),
      dbFailureProvider.overrideWithValue(dbFailure),
      initialSettingsProvider.overrideWithValue(settings),
      cryptoServiceProvider.overrideWithValue(crypto),
      attachmentStoreProvider.overrideWithValue(attachmentStore),
      reportExportsDirProvider.overrideWithValue(exportsDir),
      backupDirProvider.overrideWithValue(backupDir),
      restoreDirProvider.overrideWithValue(restoreDir),
      entitlementServiceProvider.overrideWithValue(entitlements),
      secureWindowProvider.overrideWithValue(secureWindow),
      linkOpenerProvider.overrideWithValue(openLink),
    ],
  );
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const SmartWarrantyApp(),
    ),
  );
}

class _ResumeObserver with WidgetsBindingObserver {
  _ResumeObserver(this._onResume);

  final Future<void> Function() _onResume;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onResume();
  }
}
