import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../items/application/home_query.dart';
import '../../paywall/providers.dart';

final _manageSubscriptionsUri = Uri.parse(
  'https://play.google.com/store/account/subscriptions',
);

/// Plan card at the top of Settings: free usage and Upgrade, or the active
/// plan and Manage.
class PremiumSection extends ConsumerWidget {
  const PremiumSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final on = theme.colorScheme.onPrimaryContainer;
    final premium = ref.watch(entitlementProvider) == Entitlement.premium;
    final String? detail;
    if (premium) {
      detail = _validity(context, ref);
    } else {
      final used = ref.watch(summaryProvider).value?.total;
      detail = used == null
          ? null
          : l.settingsFreeUsage(used, FreeLimits.items);
    }
    final stacked = textScaleAtLeast(context, 1.3);
    final action = premium
        ? Text(
            l.settingsManageShort,
            style: theme.textTheme.labelLarge?.copyWith(
              color: on,
              fontWeight: FontWeight.w700,
            ),
          )
        : DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.secondary,
              borderRadius: BorderRadius.circular(Radii.full),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.sm,
              ),
              child: Text(
                l.settingsUpgradeShort,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSecondary,
                ),
              ),
            ),
          );
    final card = Material(
      color: theme.colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(Radii.xl),
      clipBehavior: Clip.antiAlias,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: premium
                ? () => ref.read(urlOpenerProvider)(_manageSubscriptionsUri)
                : () => openPaywall(context, null),
            child: Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Row(
                children: [
                  Icon(AppIcons.shieldCheck, size: 32, color: on),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.paywallTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: on,
                          ),
                        ),
                        if (detail != null)
                          Text(
                            detail,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: on,
                            ),
                          ),
                        if (stacked) ...[
                          const SizedBox(height: Space.sm),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: action,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!stacked) ...[const SizedBox(width: Space.sm), action],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card,
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: () => restorePurchases(context, ref),
            child: Text(l.paywallRestore),
          ),
        ),
      ],
    );
  }

  String? _validity(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final status = ref.watch(premiumStatusProvider).value;
    if (status == null) return l.settingsPremiumActive;
    final end = status.expiresAt;
    return end == null
        ? l.settingsPremiumLifetime
        : l.settingsPremiumUntil(
            DateFormat.yMd(Localizations.localeOf(context).toString())
                .format(end.toLocal()),
          );
  }
}

Future<void> restorePurchases(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final result = await ref.read(restorePremiumProvider)();
  showAppSnackBar(messenger, switch (result) {
    RestoreResult.restored => l.restoreDone,
    RestoreResult.none => l.restoreNone,
    RestoreResult.failed => l.purchaseRestoreFailed,
  });
}
