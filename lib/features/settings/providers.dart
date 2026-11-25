import '../../core/analytics/providers.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'domain/appearance_settings.dart';

final appearanceSettingsProvider =
    NotifierProvider<AppearanceSettingsController, AppearanceSettings>(
      AppearanceSettingsController.new,
    );

class AppearanceSettingsController extends Notifier<AppearanceSettings> {
  @override
  AppearanceSettings build() =>
      AppearanceSettings.fromMap(ref.read(initialSettingsProvider));

  Future<void> setThemeMode(AppThemeMode mode) {
    if (mode != state.themeMode) ref.read(analyticsProvider).themeChanged();
    return _apply(
      state.copyWith(themeMode: mode),
      AppearanceSettings.themeModeKey,
      mode.name,
    );
  }

  Future<void> setComfort(bool value) {
    if (value != state.comfort) {
      ref.read(analyticsProvider).comfortViewToggled();
    }
    return _apply(
      state.copyWith(comfort: value),
      AppearanceSettings.comfortKey,
      '$value',
    );
  }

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
