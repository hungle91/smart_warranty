import 'package:flutter/services.dart' show TextInput;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/confetti_burst.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../application/backup_wizard_controller.dart';
import '../domain/password_strength.dart';
import '../providers.dart';
import '../../../core/widgets/step_progress.dart';
import '../../../core/widgets/toggle_icon.dart';
import 'backup_widgets.dart';

const _tabular = [FontFeature.tabularFigures()];

/// Design 13, 13b, 14 and 15.
/// Saved with nothing left out: only then it celebrates and vibrates
/// (design 4.4).
bool _savedClean(BackupWizardState s) {
  final saved = s.phase == SavePhase.done ? s.saved : null;
  return saved != null && saved.skippedFiles == 0 && saved.skippedFields == 0;
}

class BackupWizardPage extends ConsumerWidget {
  const BackupWizardPage({super.key});

  Future<void> _confirmStop(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final stop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.backupStopTitle),
        content: Text(l.backupStopBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.backupKeepGoing),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.backupStopConfirm),
          ),
        ],
      ),
    );
    if (stop != true) return;
    await ref.read(backupWizardProvider.notifier).cancel();
  }

  Future<void> _share(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final text = AppLocalizations.of(context).errGeneric;
    final ok = await ref.read(backupWizardProvider.notifier).share();
    if (!ok) showAppSnackBar(messenger, text);
  }

  Widget? _bar(
    BuildContext context,
    WidgetRef ref,
    BackupWizardState state,
    AppLocalizations l,
  ) {
    final controller = ref.read(backupWizardProvider.notifier);
    return switch (state.stage) {
      BackupStage.content => PrimaryBar(
        docked: true,
        saving: false,
        label: l.backupContinue,
        onPressed: state.loading ? null : controller.next,
        secondaryLabel: l.actionCancel,
        onSecondary: () => context.pop(),
      ),
      BackupStage.password => PrimaryBar(
        docked: true,
        saving: false,
        label: l.backupContinue,
        onPressed: state.canLeavePassword ? controller.next : null,
        secondaryLabel: l.backupBack,
        onSecondary: controller.back,
      ),
      BackupStage.save => switch (state.phase) {
        SavePhase.done => PrimaryBar(
          docked: true,
          saving: false,
          even: true,
          label: l.backupDone,
          onPressed: () => context.pop(),
          secondaryLabel: l.viewerActionShare,
          secondaryIcon: AppIcons.shareNetwork,
          onSecondary: () => _share(context, ref),
        ),
        SavePhase.notSaved => PrimaryBar(
          docked: true,
          saving: false,
          label: l.backupChooseLocation,
          onPressed: controller.saveToPicker,
          secondaryLabel: l.backupLeave,
          onSecondary: () => context.pop(),
        ),
        SavePhase.failed => PrimaryBar(
          docked: true,
          saving: false,
          label: l.backupTryAgain,
          onPressed: controller.back,
        ),
        SavePhase.picking => null,
        _ => PrimaryBar(
          docked: true,
          saving: false,
          outlined: true,
          label: l.actionCancel,
          onPressed: () => _confirmStop(context, ref),
        ),
      },
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(backupWizardProvider);
    final controller = ref.read(backupWizardProvider.notifier);
    ref.listen(backupWizardProvider.select(_savedClean), (_, clean) {
      if (clean) AppHaptics.success();
    });
    final labels = [
      l.backupStepContent,
      l.backupStepPassword,
      l.backupStepSave,
    ];
    final canPop =
        state.stage == BackupStage.content ||
        state.phase == SavePhase.done ||
        state.phase == SavePhase.notSaved;
    final celebrate = _savedClean(state);
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (state.busy) {
          _confirmStop(context, ref);
        } else {
          controller.back();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l.backupTitle)),
        body: Stack(
          children: [
            ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                Space.lg,
                Space.sm,
                Space.lg,
                Space.xl,
              ),
              children: [
                StepProgress(
                  current: state.stage.index + 1,
                  total: 3,
                  label: labels[state.stage.index],
                ),
                const SizedBox(height: Space.lg),
                switch (state.stage) {
                  BackupStage.content => _ContentStep(state: state),
                  BackupStage.password => const _PasswordStep(),
                  BackupStage.save => _SaveStep(state: state),
                },
              ],
            ),
            if (celebrate) const Positioned.fill(child: ConfettiBurst()),
          ],
        ),
        bottomNavigationBar: _bar(context, ref, state, l),
      ),
    );
  }
}

class _ContentStep extends ConsumerWidget {
  const _ContentStep({required this.state});

  final BackupWizardState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(backupWizardProvider.notifier);
    if (state.loading) {
      if (state.phase == SavePhase.failed) {
        return WarningCard(text: l.backupFailedGeneric);
      }
      return const Center(child: CircularProgressIndicator());
    }
    final estimate = state.estimate!;
    final full = state.full!;
    final locale = Localizations.localeOf(context).toString();
    final bytes = state.bytes;
    // Zero means nothing was counted (database rows never are), not "empty".
    final size = bytes == null || bytes == 0 ? null : formatSize(bytes, locale);
    final last = ref.watch(lastBackupAtProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.backupContentHeading, style: theme.textTheme.titleLarge),
        const SizedBox(height: Space.lg),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StatGroup([
                  _Stat(value: '${estimate.items}', label: l.backupStatItems),
                  _Stat(value: '${estimate.files}', label: l.backupStatFiles),
                  // "180 MB" splits into the number and its unit.
                  _Stat(
                    value: size == null ? '—' : '~${size.split(' ').first}',
                    label: size?.split(' ').last ?? l.backupNotEstimated,
                  ),
                ]),
                if (last.hasValue) ...[
                  const SizedBox(height: Space.lg),
                  Divider(height: 1, color: theme.colorScheme.outlineVariant),
                  const SizedBox(height: Space.md),
                  Row(
                    children: [
                      Icon(
                        AppIcons.clock,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: Space.sm),
                      Expanded(
                        child: Text(
                          l.backupLastAt(
                            backupAgeText(
                              l,
                              last.value,
                              ref.read(clockProvider)(),
                            ),
                          ),
                          style: theme.textTheme.bodyMedium!.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.lg),
        if (full && estimate.files > 0) ...[
          CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: const EdgeInsets.symmetric(horizontal: Space.sm),
            shape: RoundedRectangleBorder(
              side: BorderSide(color: theme.colorScheme.outline),
              borderRadius: BorderRadius.circular(Radii.lg),
            ),
            title: Text(l.backupThumbsOnly),
            subtitle: Text(
              l.backupThumbsOnlyBody(
                formatSize(state.thumbBytes ?? estimate.bytes, locale),
              ),
            ),
            value: state.thumbnailsOnly,
            onChanged: (v) => controller.setThumbnailsOnly(v ?? false),
          ),
          if (state.exceedsSoftLimit) ...[
            const SizedBox(height: Space.lg),
            WarningCard(
              tone: WarningTone.caution,
              text: state.thumbnailsOnly
                  ? l.backupTooLargeThumbs
                  : l.backupTooLarge,
            ),
          ],
        ] else if (!full && estimate.files > 0)
          WarningCard(
            tone: WarningTone.caution,
            text: l.backupFreeWarning(estimate.files),
            action: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.secondary,
                foregroundColor: theme.colorScheme.onSecondary,
              ),
              onPressed: () async {
                final premium = await openPaywall(
                  context,
                  BlockReason.backupFull,
                );
                if (premium) ref.invalidate(backupWizardProvider);
              },
              child: Text(l.paywallCardAction),
            ),
          ),
        const SizedBox(height: Space.lg),
        NoteCard(icon: AppIcons.lock, text: l.backupEncryptedNote),
        const SizedBox(height: Space.sm),
        NoteCard(icon: AppIcons.info, text: l.backupDoneTip),
      ],
    );
  }
}

/// Three columns, or one when large text would break their words.
class _StatGroup extends StatelessWidget {
  const _StatGroup(this.stats);

  final List<Widget> stats;

  @override
  Widget build(BuildContext context) {
    if (textScaleAtLeast(context, 1.3)) {
      return Column(spacing: Space.md, children: stats);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.sm,
      children: [for (final stat in stats) Expanded(child: stat)],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Column(
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall!.copyWith(
              fontFeatures: _tabular,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordStep extends ConsumerStatefulWidget {
  const _PasswordStep();

  @override
  ConsumerState<_PasswordStep> createState() => _PasswordStepState();
}

class _PasswordStepState extends ConsumerState<_PasswordStep> {
  late final TextEditingController _password;
  late final TextEditingController _confirm;
  late final ProviderContainer _container;
  var _visible = false;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    final state = ref.read(backupWizardProvider);
    _password = TextEditingController(text: state.password);
    _confirm = TextEditingController(text: state.confirm);
  }

  @override
  void dispose() {
    if (_container.read(backupWizardProvider).stage == BackupStage.save) {
      TextInput.finishAutofillContext();
    }
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(backupWizardProvider);
    final controller = ref.read(backupWizardProvider.notifier);
    final showTooShort = state.password.isNotEmpty && !state.passwordLongEnough;
    final showMismatch = state.confirm.isNotEmpty && !state.passwordsMatch;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.backupPasswordHeading, style: theme.textTheme.titleLarge),
        const SizedBox(height: Space.lg),
        WarningCard(
          tone: WarningTone.caution,
          strong: true,
          text: l.backupPasswordWarning,
        ),
        const SizedBox(height: Space.lg),
        AutofillGroup(
          onDisposeAction: AutofillContextAction.cancel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabeledField(
                large: true,
                label: l.backupPasswordLabel,
                child: TextField(
                  key: const Key('backup-password'),
                  controller: _password,
                  obscureText: !_visible,
                  autofillHints: const [AutofillHints.newPassword],
                  enableSuggestions: false,
                  autocorrect: false,
                  onChanged: controller.setPassword,
                  decoration:
                      boxDecoration(
                        context,
                        large: true,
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
                        helperText: l.backupPasswordHelp,
                        errorText: showTooShort
                            ? l.backupPasswordTooShort
                            : null,
                      ),
                ),
              ),
              const SizedBox(height: Space.sm),
              _StrengthMeter(password: state.password),
              const SizedBox(height: Space.lg),
              LabeledField(
                large: true,
                label: l.backupPasswordConfirm,
                child: TextField(
                  key: const Key('backup-password-confirm'),
                  controller: _confirm,
                  obscureText: !_visible,
                  autofillHints: const [AutofillHints.newPassword],
                  enableSuggestions: false,
                  autocorrect: false,
                  onChanged: controller.setConfirm,
                  decoration: boxDecoration(context, large: true).copyWith(
                    errorText: showMismatch ? l.backupPasswordMismatch : null,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.sm),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(l.backupPasswordSaved),
          value: state.acknowledged,
          onChanged: (v) => controller.setAcknowledged(v ?? false),
        ),
        _Requirement(
          met: state.passwordLongEnough,
          text: l.backupMissingLength,
        ),
        _Requirement(
          met: state.confirm.isNotEmpty && state.passwordsMatch,
          text: l.backupMissingConfirm,
        ),
        _Requirement(met: state.acknowledged, text: l.backupMissingTick),
      ],
    );
  }
}

class _Requirement extends StatelessWidget {
  const _Requirement({required this.met, required this.text});

  final bool met;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: Space.xs),
      child: MergeSemantics(
        child: Semantics(
          checked: met,
          child: Row(
            children: [
              ExcludeSemantics(
                child: Icon(
                  met ? AppIcons.checkCircle : AppIcons.circle,
                  size: 20,
                  color: met
                      ? theme.extension<StatusColors>()!.active.fg
                      : muted,
                ),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.bodyMedium!.copyWith(color: muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StrengthMeter extends StatelessWidget {
  const _StrengthMeter({required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = theme.extension<StatusColors>()!;
    final strength = passwordStrength(password);
    final (filled, color, text) = password.isEmpty
        ? (0, theme.colorScheme.outlineVariant, '')
        : switch (strength) {
            PasswordStrength.weak => (
              1,
              status.expired.fg,
              l.backupStrengthWeak,
            ),
            PasswordStrength.fair => (
              2,
              status.expiringSoon.fg,
              l.backupStrengthFair,
            ),
            PasswordStrength.strong => (
              3,
              status.active.fg,
              l.backupStrengthStrong,
            ),
          };
    return Row(
      children: [
        Expanded(
          child: ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: Space.xs),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: i < filled
                            ? color
                            : theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: Space.sm),
        Text(text, style: theme.textTheme.labelLarge!.copyWith(color: color)),
      ],
    );
  }
}

class _SaveStep extends StatelessWidget {
  const _SaveStep({required this.state});

  final BackupWizardState state;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return switch (state.phase) {
      SavePhase.done => _Done(state: state),
      SavePhase.notSaved => Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.backupNotSavedTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: Space.sm),
            Text(
              isStorageFull(state.failure)
                  ? l.backupFailedStorage
                  : l.backupNotSavedBody,
              style: muted,
            ),
          ],
        ),
      ),
      SavePhase.failed => Semantics(
        liveRegion: true,
        child: WarningCard(
          text: isStorageFull(state.failure)
              ? l.backupFailedStorage
              : l.backupFailedGeneric,
        ),
      ),
      SavePhase.picking => Column(
        children: [
          const SizedBox(height: Space.xl),
          const CircularProgressIndicator(),
          const SizedBox(height: Space.md),
          Text(l.backupPicking, style: muted),
        ],
      ),
      _ => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.backupSaving, style: theme.textTheme.titleMedium),
          const SizedBox(height: Space.md),
          LinearProgressIndicator(
            value: state.progress == null || state.progress!.total == 0
                ? null
                : state.progress!.done / state.progress!.total,
          ),
          if (state.progress case final p?) ...[
            const SizedBox(height: Space.xs),
            Text(
              l.backupProgress(p.done, p.total),
              style: muted.copyWith(fontFeatures: _tabular),
            ),
          ],
        ],
      ),
    };
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.state});

  final BackupWizardState state;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final full = state.full ?? false;
    final items = state.estimate?.items ?? 0;
    final saved = state.saved!;
    final size = formatSize(
      saved.bytes,
      Localizations.localeOf(context).toString(),
    );
    final summary = full
        ? l.backupFileSummary(
            items,
            (state.estimate?.files ?? 0) - saved.skippedFiles,
            size,
          )
        : l.backupFileSummaryNoFiles(items, size);
    return ResultHero(
      title: l.backupDoneTitle(items),
      body: full ? l.backupDoneBody : l.backupDoneBodyNoFiles,
      children: [
        if (saved.skippedFields > 0 || saved.skippedFiles > 0) ...[
          const SizedBox(height: Space.lg),
          WarningCard(
            tone: WarningTone.caution,
            text: [
              if (saved.skippedFields > 0)
                l.backupDoneSkippedFields(saved.skippedFields),
              if (saved.skippedFiles > 0)
                l.backupDoneSkippedFiles(saved.skippedFiles),
            ].join('\n'),
          ),
        ],
        const SizedBox(height: Space.xl),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.lg,
              vertical: Space.md,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(Radii.md),
                  ),
                  child: Icon(
                    AppIcons.fileText,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.basename(saved.path),
                        style: theme.textTheme.labelLarge,
                      ),
                      Text(
                        summary,
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontFeatures: _tabular,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.lg),
        NoteCard(icon: AppIcons.info, text: l.backupDoneTip),
      ],
    );
  }
}
