import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../paywall/providers.dart';

final _manageSubscriptionsUri = Uri.parse(
  'https://play.google.com/store/account/subscriptions',
);

class PremiumSection extends ConsumerWidget {
  const PremiumSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final premium = ref.watch(entitlementProvider) == Entitlement.premium;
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
              l.settingsPremiumSection,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
        if (premium) ...[
          ListTile(
            leading: const Icon(AppIcons.shieldCheck),
            title: Text(l.settingsPremiumActive),
            subtitle: _Validity(),
          ),
          ListTile(
            leading: const Icon(AppIcons.arrowSquareOut),
            title: Text(l.settingsManagePlay),
            onTap: () => ref.read(urlOpenerProvider)(_manageSubscriptionsUri),
          ),
        ] else ...[
          ListTile(
            leading: const Icon(AppIcons.shieldCheck),
            title: Text(l.settingsUpgrade),
            trailing: const Icon(AppIcons.caretRight),
            onTap: () => openPaywall(context, null),
          ),
          ListTile(
            leading: const Icon(AppIcons.arrowClockwise),
            title: Text(l.paywallRestore),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              final result = await ref.read(restorePremiumProvider)();
              messenger.showSnackBar(
                SnackBar(
                  content: Text(switch (result) {
                    RestoreResult.restored => l.restoreDone,
                    RestoreResult.none => l.restoreNone,
                    RestoreResult.failed => l.restoreFailed,
                  }),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _Validity extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final status = ref.watch(premiumStatusProvider).value;
    if (status == null) return const SizedBox.shrink();
    final end = status.expiresAt;
    final text = end == null
        ? l.settingsPremiumLifetime
        : l.settingsPremiumUntil(
            DateFormat.yMd(Localizations.localeOf(context).toString())
                .format(end.toLocal()),
          );
    return Text(text);
  }
}
