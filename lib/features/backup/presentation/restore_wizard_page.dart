import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../application/restore_wizard_controller.dart';
import '../domain/restore.dart';
import '../../../core/widgets/confetti_burst.dart';
import '../../../core/widgets/step_progress.dart';
import '../../../core/widgets/toggle_icon.dart';
import 'backup_widgets.dart';
import '../../../core/widgets/form_widgets.dart';

/// Restored with nothing lost: only then it celebrates and vibrates
/// (design 4.4).
bool _restoredClean(RestoreWizardState s) {
  final summary = s.stage == RestoreStage.done ? s.summary : null;
  return summary != null &&
      summary.damaged == 0 &&
      summary.skippedAttachments == 0;
}

class RestoreWizardPage extends ConsumerStatefulWidget {
  const RestoreWizardPage({super.key});

  @override
  ConsumerState<RestoreWizardPage> createState() => _RestoreWizardPageState();
}

class _RestoreWizardPageState extends ConsumerState<RestoreWizardPage> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Widget? _bar(RestoreWizardState state, AppLocalizations l) {
    final controller = ref.read(restoreWizardProvider.notifier);
    void close() => context.pop();
    return switch (state.stage) {
      RestoreStage.pick => PrimaryBar(
        docked: true,
        saving: false,
        label: l.restoreChooseFile,
        onPressed: controller.pickFile,
        secondaryLabel: l.actionCancel,
        onSecondary: close,
      ),
      RestoreStage.password => PrimaryBar(
        docked: true,
        saving: state.opening,
        label: l.restoreOpen,
        onPressed: () => controller.open(_password.text),
        secondaryLabel: l.backupBack,
        onSecondary: state.opening ? null : controller.back,
      ),
      RestoreStage.preview => PrimaryBar(
        docked: true,
        saving: false,
        label: l.restoreAction,
        onPressed: controller.apply,
        secondaryLabel: l.backupBack,
        onSecondary: controller.back,
      ),
      RestoreStage.working => null,
      RestoreStage.done when state.summary != null => PrimaryBar(
        docked: true,
        saving: false,
        label: l.backupDone,
        onPressed: () => state.finishedOnboarding ? context.go('/') : close(),
      ),
      RestoreStage.done => switch (state.recovery ?? RestoreRecovery.none) {
        RestoreRecovery.retry => PrimaryBar(
          docked: true,
          saving: false,
          label: l.actionRetry,
          onPressed: controller.retry,
          secondaryLabel: l.actionClose,
          onSecondary: close,
        ),
        RestoreRecovery.chooseOther => PrimaryBar(
          docked: true,
          saving: false,
          label: l.restoreChooseOther,
          onPressed: controller.chooseOther,
          secondaryLabel: l.actionClose,
          onSecondary: close,
        ),
        RestoreRecovery.none => PrimaryBar(
          docked: true,
          saving: false,
          label: l.actionClose,
          onPressed: close,
        ),
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(restoreWizardProvider);
    ref.listen(restoreWizardProvider.select((s) => s.stage), (prev, next) {
      if (prev == RestoreStage.password && next != RestoreStage.password) {
        _password.clear();
      }
    });
    ref.listen(restoreWizardProvider.select(_restoredClean), (_, clean) {
      if (clean) AppHaptics.success();
    });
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
    final celebrate = _restoredClean(state);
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
        appBar: AppBar(
          title: Text(l.restoreTitle),
          automaticallyImplyLeading: state.stage != RestoreStage.working,
        ),
        body: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(Space.lg),
              children: [
                if (step != null) ...[
                  StepProgress(current: step.$1, total: 4, label: step.$2),
                  const SizedBox(height: Space.lg),
                ],
                switch (state.stage) {
                  RestoreStage.pick => _PickStep(state: state),
                  RestoreStage.password => _PasswordStep(
                    state: state,
                    password: _password,
                  ),
                  RestoreStage.preview => _PreviewStep(state: state),
                  RestoreStage.working => _WorkingStep(state: state),
                  RestoreStage.done => _DoneStep(state: state),
                },
              ],
            ),
            if (celebrate) const Positioned.fill(child: ConfettiBurst()),
          ],
        ),
        bottomNavigationBar: _bar(state, l),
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

class _StepHeading extends StatelessWidget {
  const _StepHeading(this.title, {this.prompt});

  final String title;
  final String? prompt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.titleLarge),
        ),
        if (prompt != null) ...[
          const SizedBox(height: Space.sm),
          Text(
            prompt!,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: Space.lg),
      ],
    );
  }
}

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
        _StepHeading(l.restoreStepFile, prompt: l.restoreChoosePrompt),
      ],
    );
  }
}

class _PasswordStep extends ConsumerStatefulWidget {
  const _PasswordStep({required this.state, required this.password});

  final RestoreWizardState state;
  final TextEditingController password;

  @override
  ConsumerState<_PasswordStep> createState() => _PasswordStepState();
}

class _PasswordStepState extends ConsumerState<_PasswordStep> {
  var _visible = false;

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
        _StepHeading(
          l.backupPasswordLabel,
          prompt: l.restorePasswordPrompt(state.fileName ?? ''),
        ),
        LabeledField(
          large: true,
          label: l.backupPasswordLabel,
          child: TextField(
            key: const Key('restore-password'),
            controller: widget.password,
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
                    icon: ToggleIcon(
                      _visible ? AppIcons.eyeSlash : AppIcons.eye,
                    ),
                    onPressed: () => setState(() => _visible = !_visible),
                  ),
                ).copyWith(
                  errorText: state.wrongPassword
                      ? l.restoreWrongPassword
                      : null,
                ),
          ),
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
        _StepHeading(l.restoreStepReview),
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
        _StepHeading(l.restoring),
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
        const SizedBox(height: Space.lg),
        NoteCard(icon: AppIcons.info, text: l.restoreKeepOpenNote),
      ],
    );
  }
}

class _DoneStep extends StatelessWidget {
  const _DoneStep({required this.state});

  final RestoreWizardState state;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final summary = state.summary;
    if (summary == null) {
      final recovery = state.recovery ?? RestoreRecovery.none;
      return Semantics(
        liveRegion: true,
        child: WarningCard(
          text: isStorageFull(state.failure)
              ? l.restoreFailedStorage
              : recovery == RestoreRecovery.chooseOther
              ? _fileErrorText(l, state.fileError ?? RestoreError.corrupted)
              : l.restoreFailed,
        ),
      );
    }
    final muted = theme.textTheme.bodyMedium!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final lines = [
      if (summary.replaced > 0) l.restoreDoneReplaced(summary.replaced),
      if (summary.repaired > 0) l.restoreDoneRepaired(summary.repaired),
      if (summary.skipped > 0) l.restoreDoneSkipped(summary.skipped),
      if (summary.skippedAttachments > 0)
        l.restoreDoneFiles(summary.skippedAttachments),
      if (summary.damaged > 0) l.restoreDamaged(summary.damaged),
    ];
    return ResultHero(
      title: l.restoreDoneTitle(summary.added),
      children: [
        for (final line in lines) ...[
          const SizedBox(height: Space.sm),
          Text(line, textAlign: TextAlign.center, style: muted),
        ],
      ],
    );
  }
}
