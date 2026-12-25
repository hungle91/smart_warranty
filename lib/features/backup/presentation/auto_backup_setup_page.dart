import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../../core/widgets/step_progress.dart';
import '../application/auto_backup_controller.dart';
import 'backup_password_form.dart';
import 'backup_widgets.dart';

/// Turns automatic backups on in two steps, the password and then the
/// folder (design 8.25). With [passwordOnly] it sets a new password for the
/// backups from now on, and nothing else.
class AutoBackupSetupPage extends ConsumerStatefulWidget {
  const AutoBackupSetupPage({super.key, this.passwordOnly = false});

  final bool passwordOnly;

  @override
  ConsumerState<AutoBackupSetupPage> createState() =>
      _AutoBackupSetupPageState();
}

class _AutoBackupSetupPageState extends ConsumerState<AutoBackupSetupPage> {
  var _password = '';
  var _confirm = '';
  var _acknowledged = false;
  var _onFolder = false;
  var _busy = false;

  /// The password is in use: the password manager may offer to save it.
  var _committed = false;

  Future<void> _run(Future<Result<bool>> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    Result<bool> result;
    try {
      result = await action();
    } on Object catch (e) {
      result = Err(UnknownFailure('$e'));
    }
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(value: true):
        if (widget.passwordOnly) {
          showAppSnackBar(messenger, l.autoBackupPasswordChanged);
        }
        context.pop();
      case Ok():
        // No folder was picked: the step stays, to try again.
        break;
      case Err():
        showAppSnackBar(messenger, l.errGeneric);
    }
  }

  void _next() {
    final controller = ref.read(autoBackupProvider.notifier);
    if (widget.passwordOnly) {
      _committed = true;
      _run(
        () async => switch (await controller.changePassword(_password)) {
          Ok() => const Ok(true),
          Err(:final failure) => Err(failure),
        },
      );
    } else if (_onFolder) {
      _run(() => controller.turnOn(_password));
    } else {
      _committed = true;
      setState(() => _onFolder = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ready = backupPasswordReady(_password, _confirm, _acknowledged);
    return PopScope(
      canPop: !_onFolder && !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) setState(() => _onFolder = false);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.passwordOnly
                ? l.autoBackupChangePassword
                : l.autoBackupTitle,
          ),
        ),
        body: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            Space.lg,
            Space.sm,
            Space.lg,
            Space.xl,
          ),
          children: [
            if (!widget.passwordOnly) ...[
              StepProgress(
                current: _onFolder ? 2 : 1,
                total: 2,
                label: _onFolder ? l.autoBackupFolder : l.backupStepPassword,
              ),
              const SizedBox(height: Space.lg),
            ],
            if (_onFolder)
              const _FolderStep()
            else
              BackupPasswordForm(
                password: _password,
                confirm: _confirm,
                acknowledged: _acknowledged,
                onPassword: (v) => setState(() => _password = v),
                onConfirm: (v) => setState(() => _confirm = v),
                onAcknowledged: (v) => setState(() => _acknowledged = v),
                committed: () => _committed,
                note: widget.passwordOnly
                    ? l.autoBackupChangePasswordNote
                    : null,
              ),
          ],
        ),
        bottomNavigationBar: PrimaryBar(
          docked: true,
          saving: _busy,
          label: widget.passwordOnly
              ? l.actionSave
              : _onFolder
              ? l.autoBackupChooseFolder
              : l.backupContinue,
          onPressed: ready ? _next : null,
          secondaryLabel: _onFolder ? l.backupBack : l.actionCancel,
          onSecondary: _busy
              ? null
              : _onFolder
              ? () => setState(() => _onFolder = false)
              : () => context.pop(),
        ),
      ),
    );
  }
}

class _FolderStep extends StatelessWidget {
  const _FolderStep();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.autoBackupFolderHeading,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: Space.lg),
        NoteCard(icon: AppIcons.folder, text: l.autoBackupFolderHintOwn),
        const SizedBox(height: Space.md),
        NoteCard(icon: AppIcons.shieldCheck, text: l.autoBackupFolderHintSafe),
      ],
    );
  }
}
