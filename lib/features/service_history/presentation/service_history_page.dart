import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/pro_badge.dart';
import '../../claim/presentation/claim_text.dart';
import '../../entitlements/providers.dart';
import '../../items/application/home_query.dart';
import '../../items/presentation/item_detail_widgets.dart';
import '../../items/providers.dart';
import '../../reports/domain/ownership.dart';
import '../../reports/presentation/repair_share_notice.dart';
import '../domain/repair.dart';
import '../domain/service_timeline.dart';
import '../providers.dart';

/// What happened to an item after it was bought: its repairs, its finished
/// maintenance and its closed warranty claims, newest first (design section
/// 6.17).
class ServiceHistoryPage extends ConsumerWidget {
  const ServiceHistoryPage({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final watched = ref.watch(watchedItemProvider(itemId));
    final repairs = ref.watch(itemRepairsProvider(itemId));
    final claims = ref.watch(itemClaimsProvider(itemId));
    final maintenance = ref.watch(itemMaintenanceProvider(itemId));
    final free = ref.watch(entitlementProvider) == Entitlement.free;
    final today = ref.watch(todayProvider);
    void addRepair() => context.push('/item/$itemId/service/repair');
    final Widget body;
    var ready = false;
    if (watched.hasError ||
        repairs.hasError ||
        claims.hasError ||
        maintenance.hasError) {
      body = ErrorState(
        onRetry: () {
          ref.invalidate(watchedItemProvider(itemId));
          ref.invalidate(itemRepairsProvider(itemId));
          ref.invalidate(itemClaimsProvider(itemId));
          ref.invalidate(itemMaintenanceProvider(itemId));
        },
      );
    } else if (!watched.hasValue ||
        !repairs.hasValue ||
        !claims.hasValue ||
        !maintenance.hasValue) {
      body = const DelayedProgress();
    } else if (watched.value case final item?) {
      ready = true;
      final entries = serviceTimeline(
        repairs.value!,
        claims.value!,
        maintenance.value!,
      );
      body = entries.isEmpty
          ? EmptyState(
              icon: AppIcons.wrench,
              title: l.serviceEmptyTitle,
              description: l.serviceEmptyBody,
            )
          : ListView(
              padding: const EdgeInsets.all(Space.lg),
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l.serviceTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: Space.xs),
                Text(item.name, style: theme.textTheme.bodyLarge),
                const SizedBox(height: Space.lg),
                if (ref.watch(ownershipAllowedProvider))
                  if (repairWarning(item.price, [
                        for (final r in repairs.value!) ?r.cost,
                      ])
                      case final share?) ...[
                    RepairShareNotice(share),
                    const SizedBox(height: Space.lg),
                  ],
                DetailInfoCard(
                  padding: EdgeInsets.zero,
                  rows: [
                    for (final entry in entries) ...[
                      switch (entry) {
                        RepairEntry(:final repair) => ListTile(
                          leading: const Icon(AppIcons.wrench),
                          title: Text(
                            repair.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            [
                              [
                                formatDate(repair.date, locale),
                                ?repair.provider,
                                if (repair.cost case final cost?)
                                  formatPrice(
                                    cost.minor,
                                    cost.currency,
                                    locale,
                                  ),
                              ].join(' · '),
                              if (repair.warrantyEnd case final end?)
                                l.repairWarrantyUntil(formatDate(end, locale)),
                            ].join('\n'),
                          ),
                          trailing: const Icon(AppIcons.caretRight),
                          onTap: () => context.push(
                            '/item/$itemId/service/repair?r=${repair.id}',
                          ),
                        ),
                        MaintenanceEntry(:final record) => ListTile(
                          leading: const Icon(AppIcons.calendarBlank),
                          title: Text(
                            record.title.isEmpty ? l.maintTitle : record.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            [
                              formatDate(record.date, locale),
                              ?record.provider,
                              if (record.cost case final cost?)
                                formatPrice(cost.minor, cost.currency, locale),
                            ].join(' · '),
                          ),
                          trailing: const Icon(AppIcons.caretRight),
                          onTap: () => context.push(
                            '/item/$itemId/service/maintenance/${record.id}',
                          ),
                        ),
                        ClaimEntry(:final claim) => ListTile(
                          leading: const Icon(AppIcons.warning),
                          title: Text(
                            l.claimRow(claimStatusText(l, claim.status)),
                          ),
                          subtitle: Text(formatDate(claim.date, locale)),
                          trailing: const Icon(AppIcons.caretRight),
                          onTap: () =>
                              context.push('/item/$itemId/claim?c=${claim.id}'),
                        ),
                      },
                      // Free sees the date; the reminders for it are Premium.
                      if (entry case RepairEntry(:final repair)
                          when free && _covered(repair, today))
                        ListTile(
                          leading: const ProBadge(),
                          title: Text(l.repairRemindPro),
                          trailing: const Icon(AppIcons.caretRight),
                          onTap: () => openPaywall(context, null),
                        ),
                    ],
                  ],
                ),
              ],
            );
    } else {
      body = DeadEndState(message: l.loadErrNotFound);
    }
    return Scaffold(
      appBar: AppBar(),
      body: body,
      bottomNavigationBar: ready
          ? PrimaryBar(
              docked: true,
              label: l.repairAdd,
              saving: false,
              onPressed: addRepair,
            )
          : null,
    );
  }
}

bool _covered(Repair repair, DateTime today) {
  final end = repair.warrantyEnd;
  return end != null && !end.isBefore(today);
}
