import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/providers.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/notice_card.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../../core/widgets/toggle_icon.dart';
import '../../entitlements/providers.dart';
import '../../settings/presentation/settings_group.dart';
import '../application/auto_backup_controller.dart';
import '../domain/auto_backup.dart';
import '../domain/backup_folder.dart';
import '../providers.dart';
import 'backup_widgets.dart';

const autoBackupPath = '/settings/auto-backup';
const autoBackupSetupPath = '/settings/auto-backup-setup';

/// Opens the page. Someone who may not have automatic backups and has none
/// turned on sees the paywall first. [replace] leaves the page this is asked
/// from, for one that is not on the Settings tab.
Future<void> openAutoBackup(
  BuildContext context,
  WidgetRef ref, {
  bool replace = false,
}) async {
  final status = await ref.read(autoBackupProvider.future);
  if (!context.mounted) return;
  if (!status.config.enabled &&
      !status.allowed &&
      !await openPaywall(context, BlockReason.autoBackup)) {
    return;
  }
  if (!context.mounted) return;
  replace ? context.go(autoBackupPath) : await context.push(autoBackupPath);
}

/// The one line the Settings tab has for automatic backups.
String autoBackupSummary(
  AppLocalizations l,
  AutoBackupStatus? status,
  DateTime now,
) {
  if (status == null || !status.config.enabled) return l.autoBackupRowOff;
  return switch (status.haltAt(now)) {
    null => l.backupLastAt(backupAgeText(l, status.state.lastSuccessAt, now)),
    AutoBackupHalt.paused || AutoBackupHalt.noPremium => l.autoBackupRowPaused,
    _ => l.autoBackupRowNotWorking,
  };
}

String _frequencyLabel(AppLocalizations l, AutoBackupFrequency f) =>
    switch (f) {
      AutoBackupFrequency.daily => l.autoBackupDaily,
      AutoBackupFrequency.weekly => l.autoBackupWeekly,
    };

/// Automatic backups: their switch, what the last runs did, and the options
/// (design 8.25).
class AutoBackupPage extends ConsumerWidget {
  const AutoBackupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final status = ref.watch(autoBackupProvider);
    // Kept while it loads again, so a change does not blank the page.
    final value = status.value;
    return Scaffold(
      appBar: AppBar(title: Text(l.autoBackupTitle)),
      body: value != null
          ? _Body(status: value)
          : status.hasError
          ? ErrorState(onRetry: () => ref.invalidate(autoBackupProvider))
          : const DelayedProgress(),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.status});

  final AutoBackupStatus status;

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool on) async {
    final l = AppLocalizations.of(context);
    if (on) {
      final gate = await ref.read(featureGateProvider)(const AutoBackup());
      if (!context.mounted) return;
      if (gate is Blocked && !await openPaywall(context, gate.reason)) return;
      if (!context.mounted) return;
      await context.push(autoBackupSetupPath);
      return;
    }
    final off = await _confirm(
      context,
      title: l.autoBackupOffTitle,
      body: l.autoBackupOffBody,
      action: l.autoBackupOffConfirm,
    );
    if (off) await ref.read(autoBackupProvider.notifier).turnOff();
  }

  Future<void> _backUpNow(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final outcome = await ref.read(autoBackupProvider.notifier).backUpNow();
    final text = switch (outcome) {
      AutoBackupWritten() => l.autoBackupSaved,
      AutoBackupFailed() => l.autoBackupFailed,
      AutoBackupSkipped(reason: AutoBackupSkip.unchanged) =>
        l.autoBackupUpToDate,
      AutoBackupSkipped(reason: AutoBackupSkip.busy) => l.autoBackupBusy,
      AutoBackupSkipped() => null,
    };
    if (text != null) showAppSnackBar(messenger, text);
  }

  Future<void> _changeFolder(
    BuildContext context,
    WidgetRef ref, {
    bool ask = true,
  }) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (ask &&
        !await _confirm(
          context,
          title: l.autoBackupChangeFolderTitle,
          body: l.autoBackupChangeFolderBody,
          action: l.autoBackupChooseFolder,
        )) {
      return;
    }
    final changed = await ref.read(autoBackupProvider.notifier).changeFolder();
    if (changed is Err) showAppSnackBar(messenger, l.errGeneric);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final controller = ref.read(autoBackupProvider.notifier);
    final now = ref.watch(clockProvider)();
    final config = status.config;
    final state = status.state;
    final halt = status.haltAt(now);
    final running = status.running;
    final muted = theme.textTheme.bodyMedium!.copyWith(
      color: scheme.onSurfaceVariant,
    );

    final notice = switch (halt) {
      null => null,
      AutoBackupHalt.paused => NoticeCard(
        icon: AppIcons.warning,
        tone: NoticeTone.caution,
        title: l.autoBackupPausedTitle,
        body: l.autoBackupPausedBody,
        action: FilledButton.tonal(
          onPressed: controller.resume,
          child: Text(l.autoBackupResume),
        ),
      ),
      AutoBackupHalt.noPremium => NoticeCard(
        icon: AppIcons.warning,
        tone: NoticeTone.caution,
        title: l.autoBackupNoPremiumTitle,
        body: l.autoBackupNoPremiumBody,
        action: FilledButton.tonal(
          onPressed: () => openPaywall(context, BlockReason.autoBackup),
          child: Text(l.settingsUpgradeShort),
        ),
      ),
      AutoBackupHalt.folderLost => NoticeCard(
        icon: AppIcons.warningCircle,
        tone: NoticeTone.error,
        title: l.autoBackupFolderLostTitle,
        body: l.autoBackupFolderLostBody,
        action: FilledButton.tonal(
          onPressed: running
              ? null
              : () => _changeFolder(context, ref, ask: false),
          child: Text(l.autoBackupChooseFolder),
        ),
      ),
      AutoBackupHalt.keyLost => NoticeCard(
        icon: AppIcons.warningCircle,
        tone: NoticeTone.error,
        title: l.autoBackupKeyLostTitle,
        body: l.autoBackupKeyLostBody,
        action: FilledButton.tonal(
          onPressed: running
              ? null
              : () => context.push('$autoBackupSetupPath?password=1'),
          child: Text(l.autoBackupChangePassword),
        ),
      ),
      AutoBackupHalt.failing => NoticeCard(
        icon: AppIcons.warningCircle,
        tone: NoticeTone.error,
        title: l.notifAutoBackupTitle,
        body: l.autoBackupFailingBody,
      ),
    };
    final canBackUp =
        !running &&
        halt != AutoBackupHalt.paused &&
        halt != AutoBackupHalt.noPremium;
    // With no files to count, the last backup says how large one is.
    final estimate =
        ref.watch(autoBackupEstimateProvider(config.thumbnailsOnly)).value ??
        (state.lastBytes > 0 ? state.lastBytes : null);
    final thumbs = ref.watch(autoBackupEstimateProvider(true)).value;

    return ListView(
      padding: withBottomInset(context, const EdgeInsets.all(Space.lg)),
      children: [
        if (!config.enabled) ...[
          Text(l.autoBackupIntro, style: theme.textTheme.bodyLarge),
          const SizedBox(height: Space.lg),
        ],
        if (notice != null) ...[notice, const SizedBox(height: Space.md)],
        if (config.enabled && halt == null && state.failingSince != null) ...[
          WarningCard(tone: WarningTone.caution, text: l.autoBackupRetrying),
          const SizedBox(height: Space.md),
        ],
        if (config.enabled && config.folder?.place == BackupPlace.device) ...[
          NoticeCard(
            icon: AppIcons.deviceMobile,
            tone: NoticeTone.caution,
            title: l.autoBackupOnDeviceTitle,
            body: l.autoBackupOnDeviceBody,
          ),
          const SizedBox(height: Space.md),
        ],
        Material(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(Radii.lg),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsSwitchRow(
                icon: AppIcons.clockCounterClockwise,
                title: l.autoBackupTitle,
                value: config.enabled,
                onChanged: running ? null : (on) => _toggle(context, ref, on),
              ),
              if (config.enabled) ...[
                Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
                Padding(
                  padding: const EdgeInsets.all(Space.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          running
                              ? l.autoBackupRunning
                              : l.backupLastAt(
                                  backupAgeText(l, state.lastSuccessAt, now),
                                ),
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      if (state.versions > 0) ...[
                        const SizedBox(height: Space.xs),
                        Text(
                          '${l.autoBackupVersions(state.versions)} · '
                          '${formatSize(state.lastBytes, locale)}',
                          style: muted,
                        ),
                      ],
                      const SizedBox(height: Space.md),
                      FilledButton.tonal(
                        onPressed: canBackUp
                            ? () => _backUpNow(context, ref)
                            : null,
                        child: running
                            ? SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  semanticsLabel: l.autoBackupRunning,
                                ),
                              )
                            : Text(l.autoBackupNow),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (config.enabled) ...[
          SettingsGroup(
            title: l.autoBackupOptions,
            children: [
              SettingsRow(
                icon: AppIcons.clock,
                title: l.autoBackupFrequency,
                value: _frequencyLabel(l, config.frequency),
                onTap: () async {
                  final picked = await _pick<AutoBackupFrequency>(
                    context,
                    title: l.autoBackupFrequency,
                    current: config.frequency,
                    choices: AutoBackupFrequency.values,
                    label: (f) => _frequencyLabel(l, f),
                  );
                  if (picked != null) await controller.setFrequency(picked);
                },
              ),
              SettingsRow(
                icon: AppIcons.stack,
                title: l.autoBackupKeep,
                value: '${config.keep}',
                subtitle: estimate == null
                    ? null
                    : l.autoBackupKeepEstimate(
                        formatSize(estimate, locale),
                        config.keep,
                      ),
                onTap: () async {
                  final picked = await _pick<int>(
                    context,
                    title: l.autoBackupKeep,
                    current: config.keep,
                    choices: autoBackupKeepChoices,
                    label: (n) => '$n',
                  );
                  if (picked != null) await controller.setKeep(picked);
                },
              ),
              SettingsSwitchRow(
                icon: AppIcons.image,
                title: l.backupThumbsOnly,
                subtitle: thumbs == null
                    ? null
                    : l.backupThumbsOnlyBody(formatSize(thumbs, locale)),
                value: config.thumbnailsOnly,
                onChanged: controller.setThumbnailsOnly,
              ),
            ],
          ),
          SettingsGroup(
            title: l.autoBackupFolderSection,
            children: [
              SettingsRow(
                icon: AppIcons.folder,
                title: l.autoBackupFolder,
                value: config.folder?.name,
                enabled: !running,
                onTap: () => _changeFolder(context, ref),
              ),
              SettingsRow(
                icon: AppIcons.shieldCheck,
                title: l.autoBackupCheckPassword,
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => const _CheckPasswordDialog(),
                ),
              ),
              SettingsRow(
                icon: AppIcons.key,
                title: l.autoBackupChangePassword,
                enabled: !running,
                onTap: () => context.push('$autoBackupSetupPath?password=1'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final l = AppLocalizations.of(context);
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.actionCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
}

Future<T?> _pick<T>(
  BuildContext context, {
  required String title,
  required T current,
  required List<T> choices,
  required String Function(T) label,
}) => showAppSheet<T>(
  context: context,
  title: title,
  builder: (sheet) => ListView(
    shrinkWrap: true,
    children: [
      for (final choice in choices)
        ListTile(
          title: Text(label(choice)),
          selected: choice == current,
          trailing: choice == current ? const Icon(AppIcons.check) : null,
          onTap: () => Navigator.of(sheet).pop(choice),
        ),
    ],
  ),
);

/// Lets the user make sure the password is still known, long before a
/// restore needs it.
class _CheckPasswordDialog extends ConsumerStatefulWidget {
  const _CheckPasswordDialog();

  @override
  ConsumerState<_CheckPasswordDialog> createState() =>
      _CheckPasswordDialogState();
}

class _CheckPasswordDialogState extends ConsumerState<_CheckPasswordDialog> {
  final _password = TextEditingController();
  var _visible = false;
  var _busy = false;

  /// Null before the first check and after the password is edited.
  bool? _right;
  String? _problem;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    bool? right;
    String? problem;
    try {
      right = await ref
          .read(autoBackupProvider.notifier)
          .checkPassword(_password.text);
      if (right == null) problem = l.autoBackupKeyLostBody;
    } on Object {
      problem = l.errGeneric;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _right = right;
      _problem = problem;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(l.autoBackupCheckPassword),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('auto-backup-check-password'),
            controller: _password,
            autofocus: true,
            obscureText: !_visible,
            autofillHints: const [AutofillHints.password],
            enableSuggestions: false,
            autocorrect: false,
            onChanged: (_) => setState(() {
              _right = null;
              _problem = null;
            }),
            onSubmitted: (_) =>
                _busy || _password.text.isEmpty ? null : _check(),
            decoration:
                boxDecoration(
                  context,
                  suffixIcon: IconButton(
                    tooltip: _visible
                        ? l.backupPasswordHide
                        : l.backupPasswordShow,
                    icon: ToggleIcon(
                      _visible ? AppIcons.eyeSlash : AppIcons.eye,
                    ),
                    onPressed: () => setState(() => _visible = !_visible),
                  ),
                ).copyWith(
                  labelText: l.backupPasswordLabel,
                  errorText: _right == false
                      ? l.autoBackupCheckWrong
                      : _problem,
                  errorMaxLines: 3,
                ),
          ),
          if (_right ?? false) ...[
            const SizedBox(height: Space.md),
            Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  Icon(AppIcons.checkCircle, color: theme.colorScheme.primary),
                  const SizedBox(width: Space.sm),
                  Expanded(child: Text(l.autoBackupCheckRight)),
                ],
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.actionClose),
        ),
        TextButton(
          onPressed: _busy || _password.text.isEmpty ? null : _check,
          child: _busy
              ? SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    semanticsLabel: l.actionProcessing,
                  ),
                )
              : Text(l.autoBackupCheckPassword),
        ),
      ],
    );
  }
}
