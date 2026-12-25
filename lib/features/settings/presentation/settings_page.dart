import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/env.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/pro_badge.dart';
import '../../backup/application/auto_backup_controller.dart';
import '../../backup/presentation/auto_backup_page.dart';
import '../../backup/presentation/backup_widgets.dart';
import '../../backup/providers.dart';
import '../../csv/presentation/csv_export_page.dart';
import '../../lock/presentation/security_section.dart';
import '../../reminders/presentation/offsets_sheet.dart';
import '../../reminders/providers.dart';
import '../../warranty/providers.dart';
import 'appearance_section.dart';
import 'danger_zone.dart';
import 'legal_section.dart';
import 'premium_section.dart';
import 'settings_group.dart';
import 'support_section.dart';
import '../../../core/widgets/app_sheet.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: withBottomInset(
            context,
            const EdgeInsetsDirectional.fromSTEB(
              Space.lg,
              Space.pageTop,
              Space.lg,
              Space.lg,
            ),
          ),
          children: [
            Semantics(
              header: true,
              namesRoute: true,
              child: Text(
                l.settingsTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: Space.lg),
            const PremiumSection(),
            const _ReminderGroup(),
            const SecuritySection(),
            const AppearanceSection(),
            const _DataGroup(),
            const SupportSection(),
            const LegalSection(),
            if (Env.isDevFlavor)
              SettingsGroup(
                title: l.galleryTitle,
                children: [
                  SettingsRow(
                    icon: AppIcons.squaresFour,
                    title: l.galleryTitle,
                    onTap: () => context.push('/design-gallery'),
                  ),
                ],
              ),
            const DangerZone(),
          ],
        ),
      ),
    );
  }
}

class _ReminderGroup extends ConsumerWidget {
  const _ReminderGroup();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final days = ref.watch(expiringSoonDaysProvider);
    final reminders = ref.watch(reminderSettingsProvider);
    final ctrl = ref.read(reminderSettingsProvider.notifier);
    final time = TimeOfDay(
      hour: reminders.timeOfDay ~/ 60,
      minute: reminders.timeOfDay % 60,
    );
    return SettingsGroup(
      title: l.setRemSection,
      children: [
        SettingsSwitchRow(
          icon: AppIcons.bell,
          title: l.setRemEnabled,
          value: reminders.enabled,
          onChanged: ctrl.setEnabled,
        ),
        SettingsRow(
          enabled: reminders.enabled,
          icon: AppIcons.clock,
          title: l.setRemTime,
          value: MaterialLocalizations.of(context).formatTimeOfDay(
            time,
            alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
          ),
          onTap: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: time,
            );
            if (picked != null) {
              await ctrl.setTimeOfDay(picked.hour * 60 + picked.minute);
            }
          },
        ),
        SettingsRow(
          enabled: reminders.enabled,
          icon: AppIcons.calendarBlank,
          title: l.setRemOffsets,
          value: offsetsText(l, reminders.offsets),
          onTap: () async {
            final choice = await showOffsetsSheet(
              context,
              title: l.setRemOffsets,
              current: reminders.offsets,
            );
            final offsets = choice?.offsets;
            if (offsets != null) await ctrl.setOffsets(offsets);
          },
        ),
        SettingsRow(
          icon: AppIcons.warningCircle,
          title: l.settingsExpiringTitle,
          value: l.daysCount(days),
          onTap: () => _pickThreshold(context, ref, days),
        ),
        SettingsSwitchRow(
          icon: AppIcons.envelopeSimple,
          title: l.setDigest,
          subtitle: l.setDigestHint,
          value: reminders.digest,
          onChanged: reminders.enabled ? ctrl.setDigest : null,
        ),
      ],
    );
  }

  Future<void> _pickThreshold(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final l = AppLocalizations.of(context);
    final days = await showAppSheet<int>(
      context: context,
      title: l.settingsExpiringTitle,
      builder: (sheet) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                    onSelected: (_) => Navigator.pop(sheet, n),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    if (days != null && days != current) {
      await ref.read(expiringSoonDaysProvider.notifier).set(days);
    }
  }
}

class _DataGroup extends ConsumerWidget {
  const _DataGroup();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final free = ref.watch(entitlementProvider) == Entitlement.free;
    // Until a restart opens the data, these would read or fill a stand-in.
    final openFailed = ref.watch(openFailureProvider) != null;
    final unavailable = openFailed ? l.dbUnavailableTitle : null;
    final last = ref.watch(lastBackupAtProvider);
    final backupSub = last.hasValue && !openFailed
        ? '${l.settingsBackupSub} · ${backupAgeText(l, last.value, ref.read(clockProvider)())}'
        : l.settingsBackupSub;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsGroup(
          title: l.settingsBackupSection,
          children: [
            SettingsRow(
              icon: AppIcons.cloudArrowUp,
              title: l.backupTitle,
              subtitle: unavailable ?? backupSub,
              enabled: !openFailed,
              onTap: () => context.push('/backup'),
            ),
            SettingsRow(
              icon: AppIcons.clockCounterClockwise,
              title: l.autoBackupTitle,
              subtitle:
                  unavailable ??
                  autoBackupSummary(
                    l,
                    ref.watch(autoBackupProvider).value,
                    ref.read(clockProvider)(),
                  ),
              enabled: !openFailed,
              trailing: free ? const ProBadge() : null,
              onTap: () => openAutoBackup(context, ref),
            ),
            SettingsRow(
              icon: AppIcons.downloadSimple,
              title: l.restoreTitle,
              subtitle: unavailable ?? l.settingsRestoreSub,
              enabled: !openFailed,
              onTap: () => context.push('/restore'),
            ),
            SettingsRow(
              icon: AppIcons.uploadSimple,
              title: l.csvImportTitle,
              subtitle: unavailable ?? l.settingsImportSub,
              enabled: !openFailed,
              onTap: () => context.push('/settings/csv-import'),
            ),
            SettingsRow(
              icon: AppIcons.fileCsv,
              title: l.csvExportTitle,
              subtitle: l.settingsExportSub,
              trailing: free ? const ProBadge() : null,
              onTap: () => openCsvExport(context, ref),
            ),
          ],
        ),
        SettingsGroup(
          title: l.settingsOrganizeSection,
          children: [
            SettingsRow(
              icon: AppIcons.squaresFour,
              title: l.categoriesAndRooms,
              subtitle: unavailable,
              enabled: !openFailed,
              onTap: () => context.push('/settings/categories-rooms'),
            ),
            SettingsRow(
              icon: AppIcons.usersThree,
              title: l.householdTitle,
              subtitle: unavailable,
              enabled: !openFailed,
              onTap: () => context.push('/settings/household'),
            ),
            SettingsRow(
              icon: AppIcons.trash,
              title: l.recentlyDeletedTitle,
              subtitle: unavailable,
              enabled: !openFailed,
              onTap: () => context.push('/settings/recently-deleted'),
            ),
          ],
        ),
      ],
    );
  }
}
