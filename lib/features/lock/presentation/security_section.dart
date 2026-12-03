import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/pro_badge.dart';
import '../../../core/entitlements/providers.dart' show entitlementProvider;
import '../../entitlements/providers.dart';
import '../../settings/presentation/settings_group.dart';
import '../application/lock_controller.dart';
import '../application/lock_ports.dart';
import '../providers.dart';
import 'screen_lock_dialog.dart';
import '../../../core/widgets/app_sheet.dart';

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
    final lock = ref.watch(lockControllerProvider);
    final free = ref.watch(entitlementProvider) == Entitlement.free;
    return SettingsGroup(
      title: l.settingsSecuritySection,
      children: [
        SettingsSwitchRow(
          icon: AppIcons.lock,
          title: l.lockSettingTitle,
          badge: free ? const ProBadge() : null,
          value: lock.enabled,
          onChanged: (on) =>
              on ? _enable(context, ref) : _disable(context, ref),
        ),
        SettingsRow(
          enabled: lock.enabled,
          icon: AppIcons.clock,
          title: l.lockAutoLockTitle,
          value: _timeoutLabel(l, lock.timeoutSec),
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
        if (!lock.enabled)
          // Outside the row, which is faded while it is off.
          Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Text(
              l.lockTimeoutNeedsLock,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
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
    if (await controller.confirm(l.lockAuthReasonEnable) != AuthResult.ok) {
      return;
    }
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
    // With no screen lock left there is nothing to confirm with.
    if (await controller.confirm(reason) != AuthResult.failed) {
      await controller.disable();
    }
  }

  Future<void> _explainNoScreenLock(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return showScreenLockDialog(
      context,
      ref,
      title: l.lockNoScreenLockTitle,
      body: l.lockNoScreenLockBody,
    );
  }
}

Future<int?> _pickTimeout(
  BuildContext context, {
  required String title,
  required int current,
}) {
  final l = AppLocalizations.of(context);
  return showAppSheet<int>(
    context: context,
    title: title,
    builder: (sheet) => ListView(
      shrinkWrap: true,
      children: [
        for (final s in _timeouts)
          ListTile(
            title: Text(_timeoutLabel(l, s)),
            selected: s == current,
            trailing: s == current ? const Icon(AppIcons.check) : null,
            onTap: () => Navigator.of(sheet).pop(s),
          ),
      ],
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
