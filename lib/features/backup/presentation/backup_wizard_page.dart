import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/widgets/paywall_card.dart';
import '../application/backup_wizard_controller.dart';
import '../domain/password_strength.dart';
import 'backup_widgets.dart';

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(backupWizardProvider);
    final controller = ref.read(backupWizardProvider.notifier);
    final labels = [
      l.backupStepContent,
      l.backupStepPassword,
      l.backupStepSave,
    ];
    final canPop =
        state.stage == BackupStage.content ||
        state.phase == SavePhase.done ||
        state.phase == SavePhase.notSaved;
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
        body: ListView(
          padding: const EdgeInsets.all(Space.lg),
          children: [
            StepProgress(
              current: state.stage.index + 1,
              total: 3,
              label: labels[state.stage.index],
            ),
            const SizedBox(height: Space.xl),
            switch (state.stage) {
              BackupStage.content => _ContentStep(state: state),
              BackupStage.password => const _PasswordStep(),
              BackupStage.save => _SaveStep(
                state: state,
                onStop: () => _confirmStop(context, ref),
              ),
            },
          ],
        ),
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
    final controller = ref.read(backupWizardProvider.notifier);
    final estimate = state.estimate;
    if (state.loading) {
      if (state.phase == SavePhase.failed) {
        return Text(l.backupFailedGeneric);
      }
      return const Center(child: CircularProgressIndicator());
    }
    final full = state.full!;
    final summary = full
        ? l.backupSummary(
            estimate!.items,
            estimate.files,
            formatSize(
              estimate.bytes,
              Localizations.localeOf(context).toString(),
            ),
          )
        : l.backupSummaryNoFiles(estimate!.items);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(summary, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: Space.lg),
        if (full) ...[
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.backupThumbsOnly),
            value: state.thumbnailsOnly,
            onChanged: controller.setThumbnailsOnly,
          ),
          if (estimate.exceedsSoftLimit && !state.thumbnailsOnly)
            WarningCard(text: l.backupTooLarge),
        ] else if (estimate.files > 0) ...[
          WarningCard(text: l.backupFreeWarning(estimate.files)),
          const SizedBox(height: Space.md),
          PaywallCard(
            reason: BlockReason.backupFull,
            title: l.backupFreeCardTitle,
          ),
        ],
        const SizedBox(height: Space.xl),
        FilledButton(onPressed: controller.next, child: Text(l.backupContinue)),
      ],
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
  var _visible = false;

  @override
  void initState() {
    super.initState();
    final state = ref.read(backupWizardProvider);
    _password = TextEditingController(text: state.password);
    _confirm = TextEditingController(text: state.confirm);
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(backupWizardProvider);
    final controller = ref.read(backupWizardProvider.notifier);
    final strength = passwordStrength(state.password);
    final strengthText = switch (strength) {
      PasswordStrength.weak => l.backupStrengthWeak,
      PasswordStrength.fair => l.backupStrengthFair,
      PasswordStrength.strong => l.backupStrengthStrong,
    };
    final showTooShort = state.password.isNotEmpty && !state.passwordLongEnough;
    final showMismatch = state.confirm.isNotEmpty && !state.passwordsMatch;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('backup-password'),
          controller: _password,
          obscureText: !_visible,
          autofillHints: const [AutofillHints.newPassword],
          enableSuggestions: false,
          autocorrect: false,
          onChanged: controller.setPassword,
          decoration: InputDecoration(
            labelText: l.backupPasswordLabel,
            helperText: l.backupPasswordHelp,
            errorText: showTooShort ? l.backupPasswordTooShort : null,
            suffixIcon: IconButton(
              tooltip: _visible ? l.backupPasswordHide : l.backupPasswordShow,
              icon: Icon(_visible ? AppIcons.eyeSlash : AppIcons.eye),
              onPressed: () => setState(() => _visible = !_visible),
            ),
          ),
        ),
        const SizedBox(height: Space.sm),
        Row(
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: state.password.isEmpty
                    ? 0
                    : switch (strength) {
                        PasswordStrength.weak => 0.33,
                        PasswordStrength.fair => 0.66,
                        PasswordStrength.strong => 1,
                      },
              ),
            ),
            const SizedBox(width: Space.md),
            Text(state.password.isEmpty ? '' : strengthText),
          ],
        ),
        const SizedBox(height: Space.lg),
        TextField(
          key: const Key('backup-password-confirm'),
          controller: _confirm,
          obscureText: !_visible,
          autofillHints: const [AutofillHints.newPassword],
          enableSuggestions: false,
          autocorrect: false,
          onChanged: controller.setConfirm,
          decoration: InputDecoration(
            labelText: l.backupPasswordConfirm,
            errorText: showMismatch ? l.backupPasswordMismatch : null,
          ),
        ),
        const SizedBox(height: Space.lg),
        WarningCard(text: l.backupPasswordWarning),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(l.backupPasswordSaved),
          value: state.acknowledged,
          onChanged: (v) => controller.setAcknowledged(v ?? false),
        ),
        const SizedBox(height: Space.lg),
        FilledButton(
          onPressed: state.canLeavePassword ? controller.next : null,
          child: Text(l.backupContinue),
        ),
      ],
    );
  }
}

class _SaveStep extends ConsumerWidget {
  const _SaveStep({required this.state, required this.onStop});

  final BackupWizardState state;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final controller = ref.read(backupWizardProvider.notifier);
    final theme = Theme.of(context);
    return switch (state.phase) {
      SavePhase.done => Column(
        children: [
          Icon(
            AppIcons.checkCircle,
            size: 64,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: Space.md),
          Text(
            l.backupDoneTitle(state.estimate?.items ?? 0),
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Space.sm),
          if (state.saved case final saved?) ...[
            if (saved.skippedFields > 0)
              Text(
                l.backupDoneSkippedFields(saved.skippedFields),
                textAlign: TextAlign.center,
              ),
            if (saved.skippedFiles > 0)
              Text(
                l.backupDoneSkippedFiles(saved.skippedFiles),
                textAlign: TextAlign.center,
              ),
            if (saved.skippedFields > 0 || saved.skippedFiles > 0)
              const SizedBox(height: Space.sm),
          ],
          Text(l.backupDoneTip, textAlign: TextAlign.center),
          const SizedBox(height: Space.xl),
          FilledButton(
            onPressed: () => context.pop(),
            child: Text(l.backupDone),
          ),
        ],
      ),
      SavePhase.notSaved => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.backupNotSavedTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: Space.sm),
          Text(
            isStorageFull(state.failure)
                ? l.backupFailedStorage
                : l.backupNotSavedBody,
          ),
          const SizedBox(height: Space.xl),
          FilledButton(
            onPressed: controller.saveToPicker,
            child: Text(l.backupChooseLocation),
          ),
          TextButton(
            onPressed: () => context.pop(),
            child: Text(l.backupLeave),
          ),
        ],
      ),
      SavePhase.failed => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WarningCard(
            text: isStorageFull(state.failure)
                ? l.backupFailedStorage
                : l.backupFailedGeneric,
          ),
          const SizedBox(height: Space.xl),
          FilledButton(
            onPressed: controller.back,
            child: Text(l.backupTryAgain),
          ),
        ],
      ),
      SavePhase.picking => Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: Space.md),
          Text(l.backupPicking),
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
            Text(l.backupProgress(p.done, p.total)),
          ],
          const SizedBox(height: Space.xl),
          OutlinedButton(onPressed: onStop, child: Text(l.actionCancel)),
        ],
      ),
    };
  }
}
