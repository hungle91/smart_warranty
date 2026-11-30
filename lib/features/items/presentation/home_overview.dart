import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
import '../../../core/utils/money_compact.dart';
import '../application/home_query.dart';
import '../domain/item.dart';
import '../domain/item_query.dart';
import '../../warranty/presentation/warranty_ring.dart';

class OverviewCard extends ConsumerWidget {
  const OverviewCard({
    super.key,
    required this.summary,
    this.activeStatus = StatusFilter.all,
  });

  final ItemSummary summary;

  /// The status filter in force, so its legend row can show it is on.
  final StatusFilter activeStatus;

  void _toggle(HomeFiltersController filters, StatusFilter status) =>
      activeStatus == status
      ? filters.setStatus(StatusFilter.all)
      : filters.showStatus(status);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.extension<StatusColors>()!;
    final filters = ref.read(homeFiltersProvider.notifier);
    final stacked = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final tracked = summary.tracked;
    final inWarranty = summary.inWarranty;
    final percent = tracked == 0 ? 0 : (inWarranty * 100 / tracked).round();

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(l.overviewTitle, style: theme.textTheme.titleLarge),
        ),
        // The scope says what the percentage counts, so Comfort keeps it.
        if (tracked > 0 || !isComfort(context))
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              tracked > 0
                  ? l.overviewScope(inWarranty, tracked)
                  : l.overviewSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
    final ring = WarrantyRing(
      active: summary.active,
      expiringSoon: summary.expiringSoon,
      expired: summary.expired,
      centerText: '$percent%',
      caption: l.ringCaption,
      semanticsLabel: l.overviewRingSemantics(
        percent,
        inWarranty,
        tracked,
        summary.active,
        summary.expiringSoon,
        summary.expired,
      ),
    );

    Widget legend(
      String label,
      int count,
      Color dot,
      StatusTone tone,
      StatusFilter status,
    ) => _LegendRow(
      label: label,
      count: count,
      dot: dot,
      selected: activeStatus == status,
      selectedColor: tone.bg,
      semanticsLabel: l.overviewRowSemantics(label, count),
      onTap: () => _toggle(filters, status),
    );

    return Card(
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.xl)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.lg + Space.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (tracked == 0)
              heading
            else if (stacked) ...[
              heading,
              const SizedBox(height: Space.md),
              Center(child: ring),
            ] else
              Row(
                children: [
                  Expanded(child: heading),
                  const SizedBox(width: Space.md),
                  ring,
                ],
              ),
            if (tracked > 0) ...[
              const SizedBox(height: Space.md),
              legend(
                l.overviewLegendActive,
                summary.active,
                colors.ringActive,
                colors.active,
                StatusFilter.active,
              ),
              legend(
                l.statusExpiringSoon,
                summary.expiringSoon,
                colors.ringExpiring,
                colors.expiringSoon,
                StatusFilter.expiringSoon,
              ),
              legend(
                l.statusExpired,
                summary.expired,
                colors.ringExpired,
                colors.expired,
                StatusFilter.expired,
              ),
            ],
            const SizedBox(height: Space.sm),
            const Divider(height: 1),
            const SizedBox(height: Space.md),
            _Footer(summary: summary),
          ],
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.label,
    required this.count,
    required this.dot,
    required this.selected,
    required this.selectedColor,
    required this.semanticsLabel,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color dot;
  final bool selected;
  final Color selectedColor;
  final String semanticsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.xs / 2),
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? selectedColor : null,
            borderRadius: BorderRadius.circular(Radii.md),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(Radii.md),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Space.xxxl),
              child: Row(
                children: [
                  const SizedBox(width: Space.xs),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: dot,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Text(label, style: theme.textTheme.titleMedium),
                  ),
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 36,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: Space.md),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainer,
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                      ),
                      borderRadius: BorderRadius.circular(Radii.md),
                    ),
                    child: Text(
                      '$count',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: Space.xs),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Currency totals shown before the rest fold into "+N other currencies".
const maxValueLines = 3;

class _Footer extends StatelessWidget {
  const _Footer({required this.summary});

  final ItemSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final values = summary.values;
    final shown = values.take(maxValueLines);
    final hidden = values.length - shown.length;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final strong = TextStyle(
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget valueLine(String value) => Text.rich(
      TextSpan(
        style: muted,
        children: [
          TextSpan(text: '${l.tileValueLabel} '),
          TextSpan(text: value, style: strong),
        ],
      ),
    );
    return InkWell(
      borderRadius: BorderRadius.circular(Radii.md),
      onTap: () => context.go('/reports'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Space.xxxl),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Space.xs,
                children: [
                  Text(l.tileItems(summary.total), style: muted),
                  if (values.isEmpty) valueLine(l.tileValueNone),
                  for (final t in shown)
                    valueLine(formatCompactPrice(t.minor, t.currency, locale)),
                  if (hidden > 0)
                    Text(l.tileOtherCurrencies(hidden), style: muted),
                ],
              ),
            ),
            const SizedBox(width: Space.sm),
            Text(
              '${l.navReports} ›',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AttentionSection extends ConsumerWidget {
  const AttentionSection({super.key, required this.items, required this.card});

  final List<Item> items;
  final Widget Function(Item item) card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l.attentionTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            TextButton(
              onPressed: () => context.go('/reminders'),
              child: Text(l.seeAll),
            ),
          ],
        ),
        for (final item in items) card(item),
      ],
    );
  }
}
