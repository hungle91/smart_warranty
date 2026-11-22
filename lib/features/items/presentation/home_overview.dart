import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
import '../../../core/utils/money_compact.dart';
import '../../../core/utils/money_format.dart';
import '../application/home_query.dart';
import '../domain/item.dart';
import '../domain/item_query.dart';

class OverviewTiles extends ConsumerWidget {
  const OverviewTiles({super.key, required this.summary});

  final ItemSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final filters = ref.read(homeFiltersProvider.notifier);
    final currency = ref.watch(primaryCurrencyProvider);
    final colors = Theme.of(context).extension<StatusColors>()!;
    final theme = Theme.of(context);
    final stacked = MediaQuery.textScalerOf(context).scale(1) >= 1.5;

    final items = _Tile(
      child: Text(
        l.tileItems(summary.total),
        style: theme.textTheme.titleMedium,
      ),
    );
    final warnings = _Tile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CountRow(
            icon: AppIcons.warningCircle,
            color: colors.expiringSoon.fg,
            text: l.tileExpiringSoon(summary.expiringSoon),
            semanticsLabel: l.tileExpiringSoonSemantics(summary.expiringSoon),
            onTap: () => filters.showStatus(StatusFilter.expiringSoon),
          ),
          _CountRow(
            icon: AppIcons.xCircle,
            color: colors.expired.fg,
            text: l.tileExpired(summary.expired),
            semanticsLabel: l.tileExpiredSemantics(summary.expired),
            onTap: () => filters.showStatus(StatusFilter.expired),
          ),
        ],
      ),
    );
    final value = _Tile(
      semanticsLabel: [
        l.tileValueSemantics(formatPrice(summary.valueMinor, currency, locale)),
        if (summary.otherCurrencies > 0)
          l.tileOtherCurrencies(summary.otherCurrencies),
      ].join(', '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.tileValueLabel, style: theme.textTheme.bodySmall),
          Text(
            formatCompactPrice(summary.valueMinor, currency, locale),
            style: theme.textTheme.titleMedium,
          ),
          if (summary.otherCurrencies > 0)
            Text(
              l.tileOtherCurrencies(summary.otherCurrencies),
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );

    if (stacked) {
      return Column(
        children: [
          items,
          const SizedBox(height: Space.sm),
          warnings,
          const SizedBox(height: Space.sm),
          value,
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: items),
          const SizedBox(width: Space.sm),
          Expanded(flex: 2, child: warnings),
          const SizedBox(width: Space.sm),
          Expanded(child: value),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.child, this.semanticsLabel});

  final Widget child;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.all(Space.md),
      child: Align(alignment: Alignment.centerLeft, child: child),
    );
    return Card(
      margin: EdgeInsets.zero,
      child: semanticsLabel == null
          ? content
          : Semantics(
              label: semanticsLabel,
              excludeSemantics: true,
              child: content,
            ),
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow({
    required this.icon,
    required this.color,
    required this.text,
    required this.semanticsLabel,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String text;
  final String semanticsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticsLabel,
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.xs),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48 - 2 * Space.xs),
          child: Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: Space.xs),
              Flexible(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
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
              onPressed: () => ref
                  .read(homeFiltersProvider.notifier)
                  .showStatus(StatusFilter.attention),
              child: Text(l.seeAll),
            ),
          ],
        ),
        for (final item in items) card(item),
      ],
    );
  }
}
