import 'package:flutter/services.dart' show TextInput;
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/toggle_icon.dart';
import '../domain/backup.dart';
import '../domain/password_strength.dart';
import 'backup_widgets.dart';

/// Whether [BackupPasswordForm] holds a password that may be used.
bool backupPasswordReady(String password, String confirm, bool acknowledged) =>
    checkBackupPassword(password) == null &&
    password == confirm &&
    acknowledged;

/// Sets the password of a backup (design 13b): the warning that nobody can
/// recover it, the password twice with its strength, and the tick that it is
/// saved somewhere. The backup wizard and automatic backups share it.
class BackupPasswordForm extends StatefulWidget {
  const BackupPasswordForm({
    super.key,
    required this.password,
    required this.confirm,
    required this.acknowledged,
    required this.onPassword,
    required this.onConfirm,
    required this.onAcknowledged,
    required this.committed,
    this.note,
  });

  final String password;
  final String confirm;
  final bool acknowledged;
  final ValueChanged<String> onPassword;
  final ValueChanged<String> onConfirm;
  final ValueChanged<bool> onAcknowledged;

  /// Asked when the form goes away. True lets the password manager offer to
  /// save what was typed; false drops it.
  final bool Function() committed;

  /// Shown under the warning.
  final String? note;

  @override
  State<BackupPasswordForm> createState() => _BackupPasswordFormState();
}

class _BackupPasswordFormState extends State<BackupPasswordForm> {
  late final TextEditingController _password;
  late final TextEditingController _confirm;
  var _visible = false;

  @override
  void initState() {
    super.initState();
    _password = TextEditingController(text: widget.password);
    _confirm = TextEditingController(text: widget.confirm);
  }

  @override
  void dispose() {
    if (widget.committed()) TextInput.finishAutofillContext();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final password = widget.password;
    final longEnough = checkBackupPassword(password) == null;
    final match = password == widget.confirm;
    final showTooShort = password.isNotEmpty && !longEnough;
    final showMismatch = widget.confirm.isNotEmpty && !match;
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
        if (widget.note case final note?) ...[
          const SizedBox(height: Space.md),
          NoteCard(icon: AppIcons.info, text: note),
        ],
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
                  onChanged: widget.onPassword,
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
              _StrengthMeter(password: password),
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
                  onChanged: widget.onConfirm,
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
          value: widget.acknowledged,
          onChanged: (v) => widget.onAcknowledged(v ?? false),
        ),
        _Requirement(met: longEnough, text: l.backupMissingLength),
        _Requirement(
          met: widget.confirm.isNotEmpty && match,
          text: l.backupMissingConfirm,
        ),
        _Requirement(met: widget.acknowledged, text: l.backupMissingTick),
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
