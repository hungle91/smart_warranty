import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/spacing.dart';
import '../application/restore_wizard_controller.dart';
import '../domain/restore.dart';
import '../../../core/widgets/step_progress.dart';
import 'backup_widgets.dart';
import '../../../core/widgets/form_widgets.dart';

class RestoreWizardPage extends ConsumerWidget {
  const RestoreWizardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(restoreWizardProvider);
    final goesHome =
        state.stage == RestoreStage.done && state.finishedOnboarding;
    // While the file is opening, Back leaves the wizard as before.
    final stepsBack =
        !state.opening &&
        (state.stage == RestoreStage.password ||
            state.stage == RestoreStage.preview);
    final step = switch (state.stage) {
      RestoreStage.pick => (1, l.restoreStepFile),
      RestoreStage.password => (2, l.backupPasswordLabel),
      RestoreStage.preview => (3, l.restoreStepReview),
      RestoreStage.working => (4, l.restoreAction),
      RestoreStage.done => null,
    };
    return PopScope(
      canPop: !stepsBack && state.stage != RestoreStage.working && !goesHome,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (goesHome) {
          context.go('/');
        } else if (stepsBack) {
          ref.read(restoreWizardProvider.notifier).back();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l.restoreTitle)),
        body: ListView(
          padding: const EdgeInsets.all(Space.lg),
          children: [
            if (step != null) ...[
              StepProgress(current: step.$1, total: 4, label: step.$2),
              const SizedBox(height: Space.lg),
            ],
            switch (state.stage) {
              RestoreStage.pick => _PickStep(state: state),
              RestoreStage.password => _PasswordStep(state: state),
              RestoreStage.preview => _PreviewStep(state: state),
              RestoreStage.working => _WorkingStep(state: state),
              RestoreStage.done => _DoneStep(state: state),
            },
          ],
        ),
      ),
    );
  }
}

String _fileErrorText(AppLocalizations l, RestoreError error) =>
    switch (error) {
      RestoreError.notABackup => l.restoreErrNotBackup,
      RestoreError.newerVersion => l.restoreErrNewer,
      RestoreError.corrupted => l.restoreErrCorrupted,
      RestoreError.wrongPassword => l.restoreWrongPassword,
    };

class _PickStep extends ConsumerWidget {
  const _PickStep({required this.state});

  final RestoreWizardState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final error = state.fileError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[
          WarningCard(text: _fileErrorText(l, error)),
          const SizedBox(height: Space.lg),
        ] else if (state.failure != null) ...[
          WarningCard(text: l.errGeneric),
          const SizedBox(height: Space.lg),
        ],
        Text(l.restoreChoosePrompt),
        const SizedBox(height: Space.xl),
        FilledButton(
          style: primaryActionStyle,
          onPressed: ref.read(restoreWizardProvider.notifier).pickFile,
          child: Text(l.restoreChooseFile),
        ),
      ],
    );
  }
}

class _PasswordStep extends ConsumerStatefulWidget {
  const _PasswordStep({required this.state});

  final RestoreWizardState state;

  @override
  ConsumerState<_PasswordStep> createState() => _PasswordStepState();
}

class _PasswordStepState extends ConsumerState<_PasswordStep> {
  final _password = TextEditingController();
  var _visible = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = widget.state;
    final controller = ref.read(restoreWizardProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.failure != null) ...[
          WarningCard(
            text: isStorageFull(state.failure)
                ? l.restoreFailedStorage
                : l.restoreRetryNote,
          ),
          const SizedBox(height: Space.lg),
        ],
        Text(l.restorePasswordPrompt(state.fileName ?? '')),
        const SizedBox(height: Space.lg),
        LabeledField(
          large: true,
          label: l.backupPasswordLabel,
          child: TextField(
            key: const Key('restore-password'),
            controller: _password,
            obscureText: !_visible,
            autofillHints: const [AutofillHints.password],
            enableSuggestions: false,
            autocorrect: false,
            onSubmitted: controller.open,
            decoration:
                boxDecoration(
                  context,
                  large: true,
                  suffixIcon: IconButton(
                    tooltip: _visible
                        ? l.backupPasswordHide
                        : l.backupPasswordShow,
                    icon: Icon(_visible ? AppIcons.eyeSlash : AppIcons.eye),
                    onPressed: () => setState(() => _visible = !_visible),
                  ),
                ).copyWith(
                  errorText: state.wrongPassword
                      ? l.restoreWrongPassword
                      : null,
                ),
          ),
        ),
        const SizedBox(height: Space.xl),
        FilledButton(
          onPressed: state.opening
              ? null
              : () => controller.open(_password.text),
          child: state.opening
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l.restoreOpen),
        ),
      ],
    );
  }
}

class _PreviewStep extends ConsumerWidget {
  const _PreviewStep({required this.state});

  final RestoreWizardState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final controller = ref.read(restoreWizardProvider.notifier);
    final preview = state.preview!;
    final missing = preview.missingFiles.length + preview.corruptedFiles.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CountRow(
          icon: AppIcons.plus,
          label: l.restorePreviewNew,
          count: preview.newItems,
        ),
        _CountRow(
          icon: AppIcons.checkCircle,
          label: l.restorePreviewExisting,
          count: preview.existingItems,
          note: state.replaceIfNewer
              ? l.restorePreviewUpdated
              : l.restorePreviewKept,
        ),
        _CountRow(
          icon: AppIcons.warning,
          label: l.restorePreviewMissing,
          count: missing,
        ),
        if (preview.damaged > 0) ...[
          const SizedBox(height: Space.sm),
          Text(l.restoreDamaged(preview.damaged)),
        ],
        if (!preview.attachmentsIncluded) ...[
          const SizedBox(height: Space.sm),
          Text(l.restoreNoFiles),
        ] else if (preview.hasThumbnails) ...[
          const SizedBox(height: Space.sm),
          Text(l.restoreThumbsOnly),
        ],
        const SizedBox(height: Space.lg),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.restoreUpdateExisting),
          value: state.replaceIfNewer,
          onChanged: controller.setReplaceIfNewer,
        ),
        const SizedBox(height: Space.xl),
        FilledButton(
          style: primaryActionStyle,
          onPressed: controller.apply,
          child: Text(l.restoreAction),
        ),
      ],
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow({
    required this.icon,
    required this.label,
    required this.count,
    this.note,
  });

  final IconData icon;
  final String label;
  final int count;
  final String? note;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      subtitle: note == null ? null : Text(note!),
      trailing: Text('$count', style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}

class _WorkingStep extends StatelessWidget {
  const _WorkingStep({required this.state});

  final RestoreWizardState state;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final progress = state.progress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.restoring, textAlign: TextAlign.center),
        const SizedBox(height: Space.md),
        LinearProgressIndicator(
          value: progress == null || progress.total == 0
              ? null
              : progress.done / progress.total,
        ),
        if (progress != null && progress.total > 0) ...[
          const SizedBox(height: Space.xs),
          Text(
            l.backupProgress(progress.done, progress.total),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _DoneStep extends ConsumerWidget {
  const _DoneStep({required this.state});

  final RestoreWizardState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final summary = state.summary;
    if (summary == null) {
      final controller = ref.read(restoreWizardProvider.notifier);
      final recovery = state.recovery ?? RestoreRecovery.none;
      void close() => context.pop();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WarningCard(
            text: isStorageFull(state.failure)
                ? l.restoreFailedStorage
                : recovery == RestoreRecovery.chooseOther
                ? _fileErrorText(l, state.fileError ?? RestoreError.corrupted)
                : l.restoreFailed,
          ),
          const SizedBox(height: Space.xl),
          switch (recovery) {
            RestoreRecovery.retry => FilledButton(
              style: primaryActionStyle,
              onPressed: controller.retry,
              child: Text(l.actionRetry),
            ),
            RestoreRecovery.chooseOther => FilledButton(
              style: primaryActionStyle,
              onPressed: controller.chooseOther,
              child: Text(l.restoreChooseOther),
            ),
            RestoreRecovery.none => FilledButton(
              style: primaryActionStyle,
              onPressed: close,
              child: Text(l.actionClose),
            ),
          },
          if (recovery != RestoreRecovery.none) ...[
            const SizedBox(height: Space.sm),
            OutlinedButton(
              style: primaryActionStyle,
              onPressed: close,
              child: Text(l.actionClose),
            ),
          ],
        ],
      );
    }
    return Column(
      children: [
        Icon(AppIcons.checkCircle, size: 64, color: theme.colorScheme.primary),
        const SizedBox(height: Space.md),
        Text(
          l.restoreDoneTitle(summary.added),
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        if (summary.replaced > 0) Text(l.restoreDoneReplaced(summary.replaced)),
        if (summary.repaired > 0) Text(l.restoreDoneRepaired(summary.repaired)),
        if (summary.skipped > 0) Text(l.restoreDoneSkipped(summary.skipped)),
        if (summary.skippedAttachments > 0)
          Text(l.restoreDoneFiles(summary.skippedAttachments)),
        if (summary.damaged > 0) Text(l.restoreDamaged(summary.damaged)),
        const SizedBox(height: Space.xl),
        FilledButton(
          style: primaryActionStyle,
          onPressed: () =>
              state.finishedOnboarding ? context.go('/') : context.pop(),
          child: Text(l.backupDone),
        ),
      ],
    );
  }
}
