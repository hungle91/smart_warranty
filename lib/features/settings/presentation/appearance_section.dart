import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../domain/appearance_settings.dart';
import '../providers.dart';
import 'comfort_preview.dart';
import 'currency_tile.dart';
import 'language_tile.dart';
import 'settings_group.dart';
import '../../../core/widgets/app_sheet.dart';

class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(appearanceSettingsProvider);
    final ctrl = ref.read(appearanceSettingsProvider.notifier);
    final labels = {
      AppThemeMode.system: l.themeSystem,
      AppThemeMode.light: l.themeLight,
      AppThemeMode.dark: l.themeDark,
    };
    return SettingsGroup(
      title: l.settingsAppearanceSection,
      children: [
        SettingsRow(
          icon: AppIcons.circleHalf,
          title: l.settingsThemeTitle,
          value: labels[settings.themeMode],
          onTap: () async {
            final picked = await _pickTheme(
              context,
              labels,
              settings.themeMode,
            );
            if (picked != null) await ctrl.setThemeMode(picked);
          },
        ),
        SettingsSwitchRow(
          icon: AppIcons.eye,
          title: l.settingsComfortTitle,
          subtitle: l.settingsComfortHint,
          value: settings.comfort,
          onChanged: ctrl.setComfort,
        ),
        Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: ComfortPreview(comfort: settings.comfort),
        ),
        SettingsSwitchRow(
          icon: AppIcons.palette,
          title: l.settingsDynamicColorTitle,
          subtitle: l.settingsDynamicColorHint,
          value: settings.dynamicColor,
          onChanged: ctrl.setDynamicColor,
        ),
        const LanguageTile(),
        const CurrencyTile(),
      ],
    );
  }

  Future<AppThemeMode?> _pickTheme(
    BuildContext context,
    Map<AppThemeMode, String> labels,
    AppThemeMode current,
  ) => showAppSheet<AppThemeMode>(
    context: context,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final e in labels.entries)
            ListTile(
              title: Text(e.value),
              selected: e.key == current,
              trailing: e.key == current ? const Icon(AppIcons.check) : null,
              onTap: () => Navigator.of(sheet).pop(e.key),
            ),
        ],
      ),
    ),
  );
}
