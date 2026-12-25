import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show TableUpdate;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart'
    show LicenseEntry, LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'app/notification_links.dart';
import 'app/router.dart';
import 'core/crypto/crypto_service.dart';
import 'core/crypto/file_cipher.dart';
import 'core/crypto/key_manager.dart';
import 'core/db/app_database.dart';
import 'core/db/db_change_signal.dart';
import 'core/db/db_open_problem.dart';
import 'core/db/db_snapshots.dart';
import 'core/db/open_database.dart';
import 'core/entitlements/entitlement_cache_store.dart';
import 'core/entitlements/entitlement_service.dart';
import 'core/entitlements/feature_gate.dart';
import 'core/entitlements/providers.dart';
import 'core/entitlements/purchases_gateway.dart';
import 'core/entitlements/revenuecat_gateway.dart';
import 'core/env.dart';
import 'core/error_stamp.dart';
import 'core/files/attachment_store.dart';
import 'core/files/device_storage.dart';
import 'core/files/temp_dirs.dart';
import 'core/providers.dart';
import 'core/settings_store.dart';
import 'core/utils/result.dart';
import 'features/attachments/application/attachment_use_cases.dart';
import 'features/attachments/data/drift_attachment_repository.dart';
import 'features/items/application/home_query.dart';
import 'features/lock/data/platform_secure_window.dart';
import 'features/lock/providers.dart';
import 'features/onboarding/providers.dart';
import 'features/settings/application/diagnostics.dart';
import 'features/reminders/background_task.dart';
import 'features/reminders/data/drift_reminder_sync.dart';
import 'features/reminders/notification_background.dart';
import 'features/reminders/notification_wiring.dart';
import 'features/backup/application/auto_backup_controller.dart';
import 'features/backup/domain/auto_backup.dart';
import 'features/backup/providers.dart';
import 'features/reminders/providers.dart';
import 'features/shortcuts/data/quick_actions_gateway.dart';
import 'features/shortcuts/providers.dart';
import 'features/reports/providers.dart';
import 'features/taxonomy/data/seed_defaults.dart';

Stream<LicenseEntry> _fontLicenses() async* {
  for (final (font, asset) in const [
    ('Be Vietnam Pro', 'assets/fonts/OFL.txt'),
    ('Noto Sans', 'assets/fonts/pdf/OFL.txt'),
  ]) {
    yield LicenseEntryWithLineBreaks([
      font,
    ], await rootBundle.loadString(asset));
  }
}

/// Init order (design section 10): DB/settings first; RevenueCat, scheduler after first frame.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicenses);
  await initializeDateFormatting();

  final dir = await getApplicationDocumentsDirectory();
  final dbFile = File(p.join(dir.path, 'db.sqlite'));
  final snapshots = DbSnapshots(
    dbFile,
    schemaVersion: AppDatabase.latestSchemaVersion,
  );
  final startedFresh = await snapshots.applyPendingRestore(DateTime.now());
  final dbExists = await dbFile.exists();

  final key = await KeyManager().loadOrCreate(dbExists: dbExists);
  // In-memory fallback keeps the app alive without creating a db.sqlite that a
  // later launch would mistake for "DB exists, DEK lost".
  AppFailure? dbFailure;
  var db = key is Err<Uint8List> && !dbExists
      ? AppDatabase(NativeDatabase.memory())
      : await openDatabaseFile(dbFile);
  Map<String, String> settings;
  try {
    await seedDefaults(db, DateTime.now);
    // The user set the app up before the file was damaged.
    if (startedFresh) await SettingsStore(db).write(onboardingDoneKey, 'true');
    settings = await db.readSettings();
  } catch (e) {
    await db.close().catchError((_) {});
    dbFailure = DbOpenFailure(
      classifyOpenError(
        e,
        fileVersion: readUserVersion(dbFile),
        latest: AppDatabase.latestSchemaVersion,
      ),
      'db open failed: $e',
    );
    db = AppDatabase(NativeDatabase.memory());
    await seedDefaults(db, DateTime.now);
    settings = {};
  }

  final settingsStore = SettingsStore(db);
  void recordAppError(Object error) =>
      unawaited(recordErrorStamp(settingsStore, lastAppErrorKey, error));
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    recordAppError(details.exception);
  };
  WidgetsBinding.instance.platformDispatcher.onError = (error, _) {
    recordAppError(error);
    return false;
  };

  final temp = await TempDirs.current();
  final Result<CryptoService> crypto = switch (key) {
    Ok(:final value) => Ok(CryptoService(value)),
    Err(:final failure) => Err(failure),
  };
  final Result<AttachmentStore> attachmentStore = switch (crypto) {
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
  final entitlements = EntitlementService(
    gateway: Env.forcePremium ? DebugPremiumGateway() : RevenueCatGateway(),
    cache: EntitlementCacheStore(db, DateTime.now),
    clock: DateTime.now,
    apiKey: Env.revenueCatApiKey,
  );
  await entitlements.loadCached();
  final reminderSync = DriftReminderSync(
    db,
    DateTime.now,
    isPremium: () async => entitlements.current == Entitlement.premium,
  );
  late final ProviderContainer container;
  const shortcuts = QuickActionsGateway();
  Future<void> openLink(String? payload) async {
    payload = shortcutOrHome(
      payload,
      allowed:
          container.read(onboardingDoneProvider) &&
          !container.read(dataUnreadableProvider) &&
          container.read(openFailureProvider) == null,
    );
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
        isCovered: (id) => itemIsCovered(db, id, DateTime.now()),
        clearHomeFilters: container
            .read(homeFiltersProvider.notifier)
            .clearFilters,
        askHome: container.read(homeRequestProvider.notifier).ask,
      );
    } on Object {
      // Staying on the current screen beats a crash from a bad link.
    }
  }

  final gateway = createNotificationGateway(
    onOpen: (payload) => openLink(payload),
  );
  final scheduler = buildNotificationScheduler(db, gateway: gateway);
  final reschedule = rescheduleOf(dbFailure, scheduler.run);
  reminderSync.onSynced = reschedule;
  // Other isolates write reminders and items, which streams cannot see.
  // A backup made in the background changes what the app says of them. Set
  // once the providers exist: a signal can come before that.
  void Function()? refreshAutoBackup;
  void refreshFromOtherIsolates() {
    db.notifyUpdates({
      TableUpdate.onTable(db.reminders),
      TableUpdate.onTable(db.items),
    });
    refreshAutoBackup?.call();
  }

  listenForDbChanges(refreshFromOtherIsolates);
  // Automatic backups (design section 6.6). A run is asked for whenever the
  // app is left. The system may put that off for long, or never run it, so a
  // backup that is due is also made here while the app is open, at most once
  // an hour: finding nothing new still means reading everything.
  DateTime? autoBackupTried;
  Future<void> backUpIfDue() async {
    final now = DateTime.now();
    final tried = autoBackupTried;
    if (dbFailure != null ||
        (tried != null && now.difference(tried) < const Duration(hours: 1))) {
      return;
    }
    autoBackupTried = now;
    try {
      final outcome = await container.read(autoBackupRunnerProvider).run();
      // Data that needs no new backup may still end a run of failures.
      if (outcome case AutoBackupSkipped(:final reason)
          when reason != AutoBackupSkip.unchanged) {
        return;
      }
      container.invalidate(autoBackupProvider);
      container.invalidate(lastBackupAtProvider);
      await reschedule();
    } on Object catch (e) {
      recordAppError(e);
    }
  }

  Future<void> askForAutoBackup() async {
    if (dbFailure != null) return;
    try {
      if (await settingsStore.read(AutoBackupConfig.enabledKey) == 'true') {
        await container.read(autoBackupTriggerProvider).request();
      }
    } on Object {
      // The daily job asks again.
    }
  }

  WidgetsBinding.instance.addObserver(
    _LifecycleObserver(
      onResume: () async {
        await entitlements.refresh();
        try {
          refreshFromOtherIsolates();
          await reschedule();
        } on Object {
          // The next sync or the daily job schedules again.
        }
        await backUpIfDue();
      },
      onPause: askForAutoBackup,
    ),
  );
  // After the first screens have settled: it reads every item.
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => Future<void>.delayed(const Duration(seconds: 5), backUpIfDue),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) => entitlements.init());
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      await db.transaction(db.reindexSearchKeys);
    } on Object {
      // Search keys are repaired on the next launch.
    }
  });
  Future<void> syncReminders() async {
    try {
      await reminderSync.syncAll();
    } on Object {
      // Reminders are rebuilt on the next launch or the next item save.
    }
  }

  WidgetsBinding.instance.addPostFrameCallback((_) => syncReminders());
  // Repair warranty reminders come and go with Premium.
  entitlements.stream.listen((_) => syncReminders());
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
      await shortcuts.start((shortcut) => openLink(shortcut.link));
    } on Object {
      // The app works without launcher shortcuts.
    }
  });
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      await registerDailyJob();
    } on Object {
      // Without the job, reminders still refresh whenever the app opens.
    }
  });
  // Each cleanup runs on its own, so one failing does not skip the rest.
  Future<void> runAndRecordError(Future<void> Function() task) async {
    try {
      await task();
    } on Object catch (e) {
      recordAppError(e);
    }
  }

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    await runAndRecordError(() => temp.cleanOnStart(DateTime.now()));
  });
  if (attachmentStore case Ok(:final value)) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await runAndRecordError(value.cleanupOnStart);
      if (!await shouldSweepOrphans(dbFailure, snapshots)) return;
      await runAndRecordError(
        SweepOrphanAttachments(
          DriftAttachmentRepository(db, DateTime.now),
          attachmentStore,
          DateTime.now,
        ).call,
      );
    });
  }

  if (dbFailure == null) await snapshots.recordSuccessfulStart();
  final snapshotRestore = await snapshotRestoreOf(dbFailure, snapshots);

  final dbOpen = dbExists && dbFailure == null;
  final failedBefore =
      int.tryParse(settings[keystoreFailedLaunchesKey] ?? '') ?? 0;
  final failedLaunches = keystoreFailedLaunchesOf(
    dbOpen: dbOpen,
    key: key,
    previous: failedBefore,
  );
  if (failedLaunches != failedBefore) {
    await runAndRecordError(
      () => settingsStore.write(keystoreFailedLaunchesKey, '$failedLaunches'),
    );
  }

  final openFailure = openFailureOf(dbFailure, key);
  // Restore writes nothing while the app runs on the in-memory stand-in.
  if (startedFresh && openFailure == null) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        container.read(routerProvider).push('/restore');
      } on Object catch (e) {
        // Restore stays reachable from Settings.
        recordAppError(e);
      }
    });
  }

  const secureWindow = PlatformSecureWindow();
  if (settings[appLockEnabledKey] == 'true') await secureWindow.setSecure(true);
  container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      appDataDirProvider.overrideWithValue(dir),
      reminderSyncProvider.overrideWithValue(reminderSync),
      rescheduleNotificationsProvider.overrideWithValue(reschedule),
      openFailureProvider.overrideWithValue(openFailure),
      keystoreStuckProvider.overrideWithValue(
        keystoreStuckOf(dbOpen: dbOpen, failedLaunches: failedLaunches),
      ),
      snapshotRestoreProvider.overrideWithValue(snapshotRestore),
      freshStartProvider.overrideWithValue(freshStartOf(dbFailure, snapshots)),
      dataUnreadableProvider.overrideWithValue(
        openFailure != null || crypto is Err,
      ),
      initialSettingsProvider.overrideWithValue(settings),
      cryptoServiceProvider.overrideWithValue(crypto),
      attachmentStoreProvider.overrideWithValue(attachmentStore),
      tempDirsProvider.overrideWithValue(temp),
      reportExportsDirProvider.overrideWithValue(temp.exports),
      backupDirProvider.overrideWithValue(temp.backups),
      restoreDirProvider.overrideWithValue(temp.restore),
      entitlementServiceProvider.overrideWithValue(entitlements),
      secureWindowProvider.overrideWithValue(secureWindow),
      linkOpenerProvider.overrideWithValue(openLink),
      shortcutGatewayProvider.overrideWithValue(shortcuts),
    ],
  );
  refreshAutoBackup = () => container.invalidate(autoBackupProvider);
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const SmartWarrantyApp(),
    ),
  );
}

/// The in-memory stand-in has no reminders, so a run would cancel every alarm
/// the real data scheduled.
Future<void> Function() rescheduleOf(
  AppFailure? dbFailure,
  Future<void> Function() run,
) => dbFailure == null ? run : () async {};

/// What keeps the stored data from opening this launch, when a restart may
/// fix it. A keystore that failed to answer is not a lost key.
AppFailure? openFailureOf(AppFailure? dbFailure, Result<Object?> key) =>
    dbFailure ??
    switch (key) {
      Err(:final failure) when failure is! KeyMissingFailure => failure,
      _ => null,
    };

const _keyResetOfferAfterLaunches = 3;

/// A key reset needs the file DB: it clears the encrypted fields there.
bool keystoreStuckOf({required bool dbOpen, required int failedLaunches}) =>
    dbOpen && failedLaunches >= _keyResetOfferAfterLaunches;

/// Counts launches in a row that could not get the DEK from the keystore.
/// Without the file DB a key reset has nothing to work on, so the count waits.
int keystoreFailedLaunchesOf({
  required bool dbOpen,
  required Result<Object?> key,
  required int previous,
}) => switch (key) {
  _ when !dbOpen => previous,
  Err(:final failure) when failure is! KeyMissingFailure => previous + 1,
  _ => 0,
};

/// Only a damaged file is worth replacing: a failed migration rolled back, so
/// its snapshot holds the same data and would fail the same way.
Future<SnapshotRestore?> snapshotRestoreOf(
  AppFailure? dbFailure,
  DbSnapshots snapshots,
) async {
  if (dbFailure case DbOpenFailure(problem: DbOpenProblem.corrupt)) {
    if (await snapshots.restorable() case final found?) {
      return SnapshotRestore(
        takenAt: found.takenAt,
        request: () => snapshots.requestRestore(found.file),
      );
    }
  }
  return null;
}

/// An in-memory stand-in points to no file, and a file kept aside after a
/// restore may point to files the open one does not.
Future<bool> shouldSweepOrphans(
  AppFailure? dbFailure,
  DbSnapshots snapshots,
) async => dbFailure == null && !await snapshots.holdsFailedFile();

/// A damaged file can always be set aside for a backup, snapshot or not.
Future<void> Function()? freshStartOf(
  AppFailure? dbFailure,
  DbSnapshots snapshots,
) => switch (dbFailure) {
  DbOpenFailure(problem: DbOpenProblem.corrupt) => snapshots.requestFreshStart,
  _ => null,
};

/// Emits a fixed Premium snapshot, for checking Pro-only UI without the store.
class DebugPremiumGateway implements PurchasesGateway {
  final _live = StreamController<PremiumSnapshot>.broadcast();

  @override
  Stream<PremiumSnapshot> get customerInfo => _live.stream;

  @override
  Future<void> configure(String apiKey) async {
    // EntitlementService attaches its listener only after configure returns,
    // so emit on a macrotask (after that await resumes) rather than eagerly.
    Timer.run(() => _live.add(const PremiumSnapshot(isPremium: true)));
  }

  @override
  Future<PremiumSnapshot> restore() async =>
      const PremiumSnapshot(isPremium: true);

  @override
  Future<List<PremiumPackage>> currentOffering() async => const [];

  @override
  Future<PurchaseOutcome> purchase(PremiumPlan plan) async =>
      Purchased(const PremiumSnapshot(isPremium: true));
}

class _LifecycleObserver with WidgetsBindingObserver {
  _LifecycleObserver({required this.onResume, required this.onPause});

  final Future<void> Function() onResume;
  final Future<void> Function() onPause;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) onResume();
    if (state == AppLifecycleState.paused) onPause();
  }
}
