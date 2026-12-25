import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../entitlements/providers.dart';
import '../../items/application/home_query.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../domain/ownership.dart';
import '../domain/report.dart';
import '../providers.dart';
import 'repair_share_notice.dart';
import 'report_bars.dart';

/// What the items have cost: purchases, repairs and maintenance, one currency
/// at a time.
class OwnershipPage extends ConsumerStatefulWidget {
  const OwnershipPage({super.key});

  @override
  ConsumerState<OwnershipPage> createState() => _OwnershipPageState();
}

class _OwnershipPageState extends ConsumerState<OwnershipPage> {
  String? _currency;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final Widget body;
    // Here too: the route can be opened by its path.
    if (!ref.watch(ownershipAllowedProvider)) {
      body = SingleChildScrollView(
        padding: const EdgeInsets.all(Space.lg),
        child: PaywallCard(
          reason: BlockReason.ownership,
          title: l.ownershipTitle,
          body: l.ownershipLocked,
        ),
      );
    } else {
      body = ref
          .watch(reportProvider)
          .when(
            skipLoadingOnReload: true,
            data: _content,
            loading: () => const DelayedProgress(),
            error: (_, _) =>
                ErrorState(onRetry: () => ref.invalidate(reportProvider)),
          );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.ownershipTitle)),
      body: body,
    );
  }

  Widget _content(ReportSnapshot report) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final primary = ref.watch(primaryCurrencyProvider);
    final currencies = ownershipCurrencies(report.owned, primary);
    if (currencies.isEmpty) {
      return EmptyState(
        icon: AppIcons.chartBar,
        title: l.reportsEmptyTitle,
        description: l.reportsAddPrice,
      );
    }
    final currency = currencies.contains(_currency)
        ? _currency!
        : currencies.first;
    final o = ownershipOf(
      report.owned,
      currency: currency,
      today: ref.watch(todayProvider),
      lifetimes: ref.watch(ownershipLifetimesProvider).value ?? const {},
    );
    final locale = Localizations.localeOf(context).toString();
    final compact = NumberFormat.compactSimpleCurrency(
      locale: locale,
      name: currency,
    );
    final scale = pow(10, currencyDigits[currency] ?? 2);
    final widestYear = o.byYear.fold(0, (w, y) => y.$2 > w ? y.$2 : w);
    return SingleChildScrollView(
      padding: withBottomInset(context, const EdgeInsets.all(Space.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (currencies.length > 1) ...[
            Wrap(
              spacing: Space.sm,
              children: [
                for (final c in currencies)
                  ChoiceChip(
                    label: Text(c),
                    selected: c == currency,
                    onSelected: (_) => setState(() => _currency = c),
                  ),
              ],
            ),
            const SizedBox(height: Space.md),
          ],
          _Summary(ownership: o, owned: report.owned),
          const SizedBox(height: Space.lg),
          _Section(
            title: l.ownershipByYear,
            children: [
              for (final (i, (year, minor)) in o.byYear.indexed) ...[
                if (i > 0) const SizedBox(height: Space.md),
                Semantics(
                  container: true,
                  label:
                      '${year ?? l.ownershipNoDate} · '
                      '${formatPrice(minor, currency, locale)}',
                  child: ExcludeSemantics(
                    child: BarRow(
                      name: year?.toString() ?? l.ownershipNoDate,
                      amount: compact.format(minor / scale),
                      fraction: widestYear <= 0 ? 0 : minor / widestYear,
                      muted: year == null,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: Space.lg),
          _Section(
            title: l.ownershipByCategory,
            children: [
              BreakdownBars(
                kind: ClassifierKind.category,
                breakdown: valueBreakdown(o.categories, currency),
              ),
            ],
          ),
          const SizedBox(height: Space.lg),
          Semantics(
            header: true,
            child: Text(l.ownershipItems, style: theme.textTheme.titleMedium),
          ),
          for (final row in o.rows)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(row.item.name),
              subtitle: Text(
                [
                  if (row.perYear case final perYear?)
                    l.ownershipPerYear(formatPrice(perYear, currency, locale))
                  else
                    l.ownershipNoDate,
                  '${l.ownershipSpent} · '
                      '${formatPrice(row.total, currency, locale)}',
                ].join('\n'),
              ),
              trailing: const Icon(AppIcons.caretRight),
              onTap: () => _showItem(row, currency),
            ),
        ],
      ),
    );
  }

  Future<void> _showItem(ItemOwnership row, String currency) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    String money(int minor) => formatPrice(minor, currency, locale.toString());
    String on(String what, DateTime? date) => date == null
        ? what
        : '$what · ${formatDate(date, locale.languageCode)}';
    final item = row.item;
    final costs = [
      for (final c in item.costs)
        if (c.cost.currency == currency) c,
    ]..sort((a, b) => a.date.compareTo(b.date));
    final share = item.price?.currency != currency
        ? null
        : repairWarning(item.price, [
            for (final c in item.costs)
              if (c.isRepair) c.cost,
          ]);
    return showAppSheet<void>(
      context: context,
      title: item.name,
      isScrollControlled: true,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (item.price?.currency == currency)
              _Line(
                on(l.ownershipPurchase, item.purchaseDate),
                money(row.purchase),
              ),
            for (final c in costs)
              _Line(
                on(c.isRepair ? l.repairTitle : l.maintTitle, c.date),
                money(c.cost.minor),
              ),
            const Divider(),
            _Line(l.ownershipSpent, money(row.total)),
            if (row.perYear case final perYear?)
              Text(l.ownershipPerYear(money(perYear))),
            if (share != null) ...[
              const SizedBox(height: Space.md),
              RepairShareNotice(share),
            ],
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.amount);

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xs),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: Space.md,
        children: [
          Text(label),
          Text(
            amount,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontFeatures: tabularFigures),
          ),
        ],
      ),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: Space.md),
          ...children,
        ],
      ),
    ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary({required this.ownership, required this.owned});

  final Ownership ownership;
  final List<OwnedItem> owned;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final o = ownership;
    final locale = Localizations.localeOf(context).toString();
    Widget money(int minor, TextStyle? style) => OneLine(
      Text(
        formatPrice(minor, o.currency, locale),
        style: style?.copyWith(fontFeatures: tabularFigures),
      ),
    );
    final priced = owned.any((i) => i.price?.currency == o.currency);
    return _Section(
      title: l.ownershipSpent,
      children: [
        money(o.total, theme.textTheme.headlineMedium),
        if (o.coveredPercent case final percent?)
          Text(
            l.ownershipCovered(
              NumberFormat.percentPattern(locale).format(percent / 100),
            ),
          ),
        if (priced) ...[
          const Divider(height: Space.lg * 2),
          if (o.estimated case final estimated?) ...[
            Text(l.ownershipEstimate, style: theme.textTheme.titleSmall),
            money(estimated, theme.textTheme.titleLarge),
            Text(
              l.ownershipEstimateNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (o.undated > 0) Text(l.ownershipUndated(l.tileItems(o.undated))),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => _showLifetimes(context),
              child: Text(l.ownershipLifetimes),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _showLifetimes(BuildContext context) {
    final l = AppLocalizations.of(context);
    final categories = <String?, String>{
      for (final i in owned)
        if (i.price != null)
          i.categoryId: switch (i.categoryId) {
            final id? => classifierNameOf(l, id, i.categoryName),
            null => l.uncategorized,
          },
    };
    return showAppSheet<void>(
      context: context,
      title: l.ownershipLifetimes,
      isScrollControlled: true,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final chosen = ref.watch(ownershipLifetimesProvider).value;
          if (chosen == null) return const DelayedProgress();
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            child: Column(
              children: [
                for (final MapEntry(key: id, value: name) in categories.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.md),
                    child: DropdownButtonFormField<int>(
                      initialValue: lifetimeOf(id, chosen),
                      isExpanded: true,
                      itemHeight: null,
                      decoration: InputDecoration(labelText: name),
                      items: [
                        for (var y = 1; y <= maxLifetimeYears; y++)
                          DropdownMenuItem(
                            value: y,
                            child: Text(l.ownershipYears(y)),
                          ),
                      ],
                      onChanged: (y) => ref
                          .read(ownershipLifetimesProvider.notifier)
                          .choose(id, y!),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
