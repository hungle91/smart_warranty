import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/env.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/widgets/pro_badge.dart';
import '../../csv/presentation/csv_export_page.dart';
import '../../reminders/presentation/offsets_sheet.dart';
import '../../lock/presentation/security_section.dart';
import 'appearance_section.dart';
import 'premium_section.dart';
import 'privacy_section.dart';
import 'version_tile.dart';
import '../../reminders/providers.dart';
import '../../warranty/providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final days = ref.watch(expiringSoonDaysProvider);
    final reminders = ref.watch(reminderSettingsProvider);
    final reminderCtrl = ref.read(reminderSettingsProvider.notifier);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        children: [
          const PremiumSection(),
          const AppearanceSection(),
          const SecuritySection(),
          const PrivacySection(),
          ListTile(
            leading: const Icon(AppIcons.squaresFour),
            title: Text(l.categoriesAndRooms),
            trailing: const Icon(AppIcons.caretRight),
            onTap: () => context.push('/settings/categories-rooms'),
          ),
          _SectionHeader(l.settingsDataSection),
          ListTile(
            leading: const Icon(AppIcons.cloudArrowUp),
            title: Text(l.backupTitle),
            subtitle: Text(l.backupSubtitle),
            trailing: const Icon(AppIcons.caretRight),
            onTap: () => context.push('/backup'),
          ),
          ListTile(
            leading: const Icon(AppIcons.downloadSimple),
            title: Text(l.restoreTitle),
            subtitle: Text(l.restoreSubtitle),
            trailing: const Icon(AppIcons.caretRight),
            onTap: () => context.push('/restore'),
          ),
          ListTile(
            leading: const Icon(AppIcons.uploadSimple),
            title: Text(l.csvImportTitle),
            subtitle: Text(l.csvImportSubtitle),
            trailing: const Icon(AppIcons.caretRight),
            onTap: () => context.push('/settings/csv-import'),
          ),
          ListTile(
            leading: const Icon(AppIcons.fileCsv),
            title: Text(l.csvExportTitle),
            subtitle: Text(l.csvExportSubtitle),
            trailing: ref.watch(entitlementProvider) == Entitlement.free
                ? const ProBadge()
                : const Icon(AppIcons.caretRight),
            onTap: () => openCsvExport(context, ref),
          ),
          ListTile(
            leading: const Icon(AppIcons.trash),
            title: Text(l.recentlyDeletedTitle),
            trailing: const Icon(AppIcons.caretRight),
            onTap: () => context.push('/settings/recently-deleted'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.lg,
              Space.lg,
              Space.lg,
              Space.xs,
            ),
            child: Semantics(
              header: true,
              child: Text(
                l.setRemSection,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(AppIcons.bell),
            title: Text(l.setRemEnabled),
            value: reminders.enabled,
            onChanged: reminderCtrl.setEnabled,
          ),
          ListTile(
            enabled: reminders.enabled,
            leading: const Icon(AppIcons.calendarBlank),
            title: Text(l.setRemOffsets),
            subtitle: Text(offsetsText(l, reminders.offsets)),
            trailing: const Icon(AppIcons.caretRight),
            onTap: () async {
              final choice = await showOffsetsSheet(
                context,
                title: l.setRemOffsets,
                current: reminders.offsets,
              );
              final offsets = choice?.offsets;
              if (offsets != null) await reminderCtrl.setOffsets(offsets);
            },
          ),
          ListTile(
            enabled: reminders.enabled,
            leading: const Icon(AppIcons.calendarBlank),
            title: Text(l.setRemTime),
            subtitle: Text(
              MaterialLocalizations.of(context).formatTimeOfDay(
                TimeOfDay(
                  hour: reminders.timeOfDay ~/ 60,
                  minute: reminders.timeOfDay % 60,
                ),
                alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(
                  context,
                ),
              ),
            ),
            trailing: const Icon(AppIcons.caretRight),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(
                  hour: reminders.timeOfDay ~/ 60,
                  minute: reminders.timeOfDay % 60,
                ),
              );
              if (picked != null) {
                await reminderCtrl.setTimeOfDay(
                  picked.hour * 60 + picked.minute,
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(AppIcons.calendarBlank),
            title: Text(l.settingsExpiringTitle),
            subtitle: Text(l.daysCount(days)),
            trailing: const Icon(AppIcons.caretRight),
            onTap: () => _pickThreshold(context, ref, days),
          ),
          const VersionTile(),
          if (Env.isDevFlavor)
            ListTile(
              leading: const Icon(AppIcons.squaresFour),
              title: const Text('Design gallery'),
              onTap: () => context.push('/design-gallery'),
            ),
        ],
      ),
    );
  }

  Future<void> _pickThreshold(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final l = AppLocalizations.of(context);
    final days = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.settingsExpiringTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: Space.xs),
              Text(
                l.settingsExpiringHint,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: Space.lg),
              Wrap(
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [
                  for (final n in {
                    ...ExpiringSoonDaysController.options,
                    current,
                  }.toList()..sort())
                    ChoiceChip(
                      label: Text(l.daysCount(n)),
                      selected: n == current,
                      onSelected: (_) => Navigator.pop(context, n),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (days != null && days != current) {
      await ref.read(expiringSoonDaysProvider.notifier).set(days);
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.lg,
        Space.lg,
        Space.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
