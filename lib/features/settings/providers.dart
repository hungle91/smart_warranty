import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

import '../../app/locale_resolver.dart';
import '../../core/crypto/key_manager.dart';
import '../../core/providers.dart';
import '../../core/utils/result.dart';
import '../backup/providers.dart';
import '../reminders/background_task.dart';
import '../reminders/providers.dart';
import 'application/data_wiper.dart';
import 'application/diagnostics.dart';
import 'application/feedback_mail.dart';
import 'application/key_reset.dart';
import 'domain/appearance_settings.dart';

final appearanceSettingsProvider =
    NotifierProvider<AppearanceSettingsController, AppearanceSettings>(
      AppearanceSettingsController.new,
    );

class AppearanceSettingsController extends Notifier<AppearanceSettings> {
  @override
  AppearanceSettings build() =>
      AppearanceSettings.fromMap(ref.read(initialSettingsProvider));

  Future<void> setThemeMode(AppThemeMode mode) => _apply(
    state.copyWith(themeMode: mode),
    AppearanceSettings.themeModeKey,
    mode.name,
  );

  Future<void> setComfort(bool value) => _apply(
    state.copyWith(comfort: value),
    AppearanceSettings.comfortKey,
    '$value',
  );

  Future<void> setDynamicColor(bool value) => _apply(
    state.copyWith(dynamicColor: value),
    AppearanceSettings.dynamicColorKey,
    '$value',
  );

  Future<void> _apply(AppearanceSettings next, String key, String value) async {
    state = next;
    try {
      await ref.read(settingsStoreProvider).write(key, value);
    } on Object {
      // The choice still applies for this session.
    }
  }
}

final deviceDetailsProvider = FutureProvider<DeviceDetails>((ref) async {
  final info = await DeviceInfoPlugin().androidInfo;
  return (
    model: '${info.manufacturer} ${info.model}',
    android: '${info.version.release} (API ${info.version.sdkInt})',
  );
});

/// Relaunches the app so it boots from nothing after a wipe.
final appRestarterProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    await const MethodChannel('com.xocami.smart_warranty/window')
        .invokeMethod<void>('restartApp');
  },
);

final dataWiperProvider = Provider<DataWiper>((ref) {
  final data = ref.watch(appDataDirProvider)!;
  return DataWiper(
    dataDir: data,
    tempDirs: ref.watch(tempDirsProvider).all,
    cancelNotifications: () => FlutterLocalNotificationsPlugin().cancelAll(),
    cancelDailyJob: () => Workmanager().cancelByUniqueName(dailyTaskName),
    forgetAutoBackup: () async {
      final folder =
          (await ref.read(autoBackupStoreProvider).read()).config.folder;
      await ref.read(autoBackupTriggerProvider).cancel();
      if (folder != null) {
        await ref.read(backupFolderProvider).release(folder.token);
      }
      if (await ref.read(backupKeyVaultProvider).delete() case Err(
        :final failure,
      )) {
        throw StateError('backup key not removed: ${failure.message}');
      }
    },
    closeDb: () => ref.read(appDatabaseProvider).close(),
    deleteKey: () => KeyManager().delete(),
  );
});

/// Drops what a lost DEK encrypted and stores a new key; the app must
/// restart afterwards so every service picks the new key up.
final keyResetProvider = Provider<Future<Result<void>> Function()>(
  (ref) => KeyReset(
    db: ref.watch(appDatabaseProvider),
    dataDir: ref.watch(appDataDirProvider)!,
    replaceKey: () => KeyManager().replace(),
    clock: ref.watch(clockProvider),
  ).call,
);

/// The stored language tag, or null to follow the device.
final localeChoiceProvider = NotifierProvider<LocaleChoiceController, String?>(
  LocaleChoiceController.new,
);

class LocaleChoiceController extends Notifier<String?> {
  @override
  String? build() {
    final stored = ref.read(initialSettingsProvider)[localeKey];
    return stored == null || stored.isEmpty ? null : stored;
  }

  Future<void> set(String? tag) async {
    state = tag;
    try {
      await ref.read(settingsStoreProvider).write(localeKey, tag ?? '');
    } on Object {
      // The choice still applies for this session.
    }
    try {
      await ref.read(rescheduleNotificationsProvider)();
    } on Object {
      // The daily job and the next foreground run schedule again.
    }
  }
}
