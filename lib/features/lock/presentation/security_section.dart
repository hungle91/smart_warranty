import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../entitlements/providers.dart';
import '../application/lock_controller.dart';
import '../providers.dart';

const _timeouts = [0, 60, 300];

String _timeoutLabel(AppLocalizations l, int seconds) => switch (seconds) {
  0 => l.lockTimeoutImmediate,
  300 => l.lockTimeout5m,
  _ => l.lockTimeout1m,
};

class SecuritySection extends ConsumerWidget {
  const SecuritySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lock = ref.watch(lockControllerProvider);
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
              l.settingsSecuritySection,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
        SwitchListTile(
          secondary: const Icon(AppIcons.lock),
          title: Text(l.lockSettingTitle),
          value: lock.enabled,
          onChanged: (on) =>
              on ? _enable(context, ref) : _disable(context, ref),
        ),
        ListTile(
          enabled: lock.enabled,
          leading: const Icon(AppIcons.shieldCheck),
          title: Text(l.lockAutoLockTitle),
          subtitle: Text(_timeoutLabel(l, lock.timeoutSec)),
          trailing: const Icon(AppIcons.caretRight),
          onTap: () async {
            final picked = await _pickTimeout(
              context,
              title: l.lockAutoLockTitle,
              current: lock.timeoutSec,
            );
            if (picked != null) {
              await ref
                  .read(lockControllerProvider.notifier)
                  .setTimeout(picked);
            }
          },
        ),
      ],
    );
  }

  Future<void> _enable(BuildContext context, WidgetRef ref) async {
    final gate = await ref.read(featureGateProvider)(const EnableAppLock());
    if (!context.mounted) return;
    if (gate is Blocked && !await openPaywall(context, gate.reason)) return;
    if (!context.mounted) return;
    final auth = ref.read(authGatewayProvider);
    if (!await auth.isDeviceSecure()) {
      if (context.mounted) await _explainNoScreenLock(context, ref);
      return;
    }
    if (!context.mounted) return;
    final l = AppLocalizations.of(context);
    final controller = ref.read(lockControllerProvider.notifier);
    if (!await controller.confirm(l.lockAuthReasonEnable)) return;
    if (!context.mounted) return;
    final timeout = await showDialog<int>(
      context: context,
      builder: (_) => const _EnableDialog(),
    );
    if (timeout != null) await controller.enable(timeout);
  }

  Future<void> _disable(BuildContext context, WidgetRef ref) async {
    final reason = AppLocalizations.of(context).lockAuthReasonDisable;
    final controller = ref.read(lockControllerProvider.notifier);
    if (await controller.confirm(reason)) await controller.disable();
  }

  Future<void> _explainNoScreenLock(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.lockNoScreenLockTitle),
        content: Text(l.lockNoScreenLockBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(l.actionClose),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialog).pop();
              ref.read(secureWindowProvider).openSecuritySettings();
            },
            child: Text(l.lockOpenSecuritySettings),
          ),
        ],
      ),
    );
  }
}

Future<int?> _pickTimeout(
  BuildContext context, {
  required String title,
  required int current,
}) {
  final l = AppLocalizations.of(context);
  return showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final s in _timeouts)
            ListTile(
              title: Text(_timeoutLabel(l, s)),
              trailing: s == current ? const Icon(AppIcons.check) : null,
              onTap: () => Navigator.of(sheet).pop(s),
            ),
        ],
      ),
    ),
  );
}

class _EnableDialog extends StatefulWidget {
  const _EnableDialog();

  @override
  State<_EnableDialog> createState() => _EnableDialogState();
}

class _EnableDialogState extends State<_EnableDialog> {
  var _timeout = defaultLockTimeoutSec;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.lockEnableTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.lockEnableBody),
          const SizedBox(height: Space.lg),
          Text(
            l.lockAutoLockTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.sm,
            children: [
              for (final s in _timeouts)
                ChoiceChip(
                  label: Text(_timeoutLabel(l, s)),
                  selected: _timeout == s,
                  onSelected: (_) => setState(() => _timeout = s),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_timeout),
          child: Text(l.lockEnableConfirm),
        ),
      ],
    );
  }
}
