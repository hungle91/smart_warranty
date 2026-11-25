import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../domain/appearance_settings.dart';
import '../providers.dart';
import 'currency_tile.dart';
import 'language_tile.dart';
import 'comfort_preview.dart';

class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(appearanceSettingsProvider);
    final ctrl = ref.read(appearanceSettingsProvider.notifier);
    final labels = {
      AppThemeMode.system: l.themeSystem,
      AppThemeMode.light: l.themeLight,
      AppThemeMode.dark: l.themeDark,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            Space.lg,
            Space.lg,
            Space.lg,
            Space.xs,
          ),
          child: Semantics(
            header: true,
            child: Text(
              l.settingsAppearanceSection,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
        ListTile(
          leading: const Icon(AppIcons.circleHalf),
          title: Text(l.settingsThemeTitle),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: Space.sm),
            child: Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final e in labels.entries)
                  ChoiceChip(
                    label: Text(e.value),
                    selected: settings.themeMode == e.key,
                    onSelected: (_) => ctrl.setThemeMode(e.key),
                  ),
              ],
            ),
          ),
        ),
        SwitchListTile(
          secondary: const Icon(AppIcons.eye),
          title: Text(l.settingsComfortTitle),
          subtitle: Text(l.settingsComfortHint),
          value: settings.comfort,
          onChanged: ctrl.setComfort,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: ComfortPreview(comfort: settings.comfort),
        ),
        const LanguageTile(),
        const CurrencyTile(),
        SwitchListTile(
          secondary: const Icon(AppIcons.palette),
          title: Text(l.settingsDynamicColorTitle),
          subtitle: Text(l.settingsDynamicColorHint),
          value: settings.dynamicColor,
          onChanged: ctrl.setDynamicColor,
        ),
      ],
    );
  }
}
