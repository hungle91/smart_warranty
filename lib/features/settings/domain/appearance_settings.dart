enum AppThemeMode { system, light, dark }

class AppearanceSettings {
  const AppearanceSettings({
    this.themeMode = AppThemeMode.system,
    this.comfort = false,
    this.dynamicColor = false,
  });

  static const themeModeKey = 'theme_mode';
  static const comfortKey = 'comfort_mode';
  static const dynamicColorKey = 'dynamic_color';

  final AppThemeMode themeMode;
  final bool comfort;
  final bool dynamicColor;

  factory AppearanceSettings.fromMap(Map<String, String> map) =>
      AppearanceSettings(
        themeMode: AppThemeMode.values.firstWhere(
          (m) => m.name == map[themeModeKey],
          orElse: () => AppThemeMode.system,
        ),
        comfort: map[comfortKey] == 'true',
        dynamicColor: map[dynamicColorKey] == 'true',
      );

  AppearanceSettings copyWith({
    AppThemeMode? themeMode,
    bool? comfort,
    bool? dynamicColor,
  }) => AppearanceSettings(
    themeMode: themeMode ?? this.themeMode,
    comfort: comfort ?? this.comfort,
    dynamicColor: dynamicColor ?? this.dynamicColor,
  );
}
