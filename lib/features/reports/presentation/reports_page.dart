import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../entitlements/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/count_up.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/pro_badge.dart';
import '../../items/application/home_query.dart';
import '../../scan/presentation/quick_add_sheet.dart';
import '../../taxonomy/domain/classifier.dart';
import '../domain/ownership.dart';
import '../domain/report.dart';
import '../providers.dart';
import 'report_bars.dart';

class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final report = ref.watch(reportProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                Space.lg,
                Space.pageTop,
                Space.lg,
                0,
              ),
              child: Semantics(
                header: true,
                namesRoute: true,
                child: Text(
                  l.navReports,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            Expanded(
              child: report.when(
                // A reload (new day, currency) keeps the numbers on screen, so
                // they count from the old value instead of replaying from 0.
                skipLoadingOnReload: true,
                data: (r) => r.itemCount == 0
                    ? EmptyState(
                        icon: AppIcons.chartBar,
                        title: l.reportsEmptyTitle,
                        description: l.reportsEmptyBody,
                        action: FilledButton(
                          onPressed: () => showQuickAdd(context),
                          child: Text(l.emptyHomeAction),
                        ),
                      )
                    : _Content(report: r),
                loading: () => const DelayedProgress(),
                error: (_, _) =>
                    ErrorState(onRetry: () => ref.invalidate(reportProvider)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.report});

  final ReportSnapshot report;

  @override
  Widget build(BuildContext context) {
    // Not a lazy list: that would drop the value card and replay its count.
    return SingleChildScrollView(
      padding: withBottomInset(context, const EdgeInsets.all(Space.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ValueCard(report: report),
          const SizedBox(height: Space.lg),
          _BreakdownCard(report: report),
          const SizedBox(height: Space.lg),
          if (hasOwnershipData(report.owned)) ...[
            _OwnershipCard(owned: report.owned),
            const SizedBox(height: Space.lg),
          ],
          _TimelineCard(months: report.months),
          const SizedBox(height: Space.lg),
          const _ExportButton(),
        ],
      ),
    );
  }
}

class _ValueCard extends StatelessWidget {
  const _ValueCard({required this.report});

  final ReportSnapshot report;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final on = theme.colorScheme.onPrimaryContainer;
    final locale = Localizations.localeOf(context).languageCode;
    final text = theme.textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(Radii.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.reportsTotalTitle,
            style: text.labelLarge?.copyWith(color: on),
          ),
          if (report.totals.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.xs),
              child: Text(
                l.reportsAddPrice,
                style: text.bodyLarge?.copyWith(color: on),
              ),
            )
          else
            for (final (i, t) in report.totals.indexed)
              OneLine(
                key: ValueKey(t.currency),
                CountUp(
                  value: t.minor,
                  format: (v) => formatPrice(v, t.currency, locale),
                  style: (i == 0 ? text.displaySmall : text.headlineSmall)
                      ?.copyWith(color: on),
                ),
              ),
          MergeSemantics(
            child: Wrap(
              children: [
                CountUp(
                  value: report.itemCount,
                  format: (v) => '${l.tileItems(v)} · ',
                  style: text.bodyMedium?.copyWith(color: on),
                ),
                CountUp(
                  value: report.activeCount,
                  format: l.reportsActive,
                  style: text.bodyMedium?.copyWith(color: on),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

typedef _Room = (String Function(AppLocalizations), num);

/// What a Free user sees behind the blur: made-up rooms, never their data.
final List<_Room> _sampleRooms = [
  ((l) => l.roomLiving, 2290),
  ((l) => l.roomOffice, 1850),
  ((l) => l.roomKitchen, 1020),
  ((l) => l.roomBedroom, 680),
];

class _BreakdownCard extends ConsumerStatefulWidget {
  const _BreakdownCard({required this.report});

  final ReportSnapshot report;

  @override
  ConsumerState<_BreakdownCard> createState() => _BreakdownCardState();
}

class _BreakdownCardState extends ConsumerState<_BreakdownCard> {
  var _kind = ClassifierKind.room;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final allowed = ref.watch(valueBreakdownAllowedProvider);
    final primary = ref.watch(primaryCurrencyProvider);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      _kind == ClassifierKind.room
                          ? l.reportsBreakdownTitle
                          : l.reportsBreakdownByCategory,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
                if (!allowed) const ProBadge(),
              ],
            ),
            const SizedBox(height: Space.md),
            if (!allowed)
              _LockedBreakdown(currency: primary)
            else ...[
              SegmentedButton<ClassifierKind>(
                segments: [
                  ButtonSegment(
                    value: ClassifierKind.room,
                    label: Text(l.fieldRoom),
                  ),
                  ButtonSegment(
                    value: ClassifierKind.category,
                    label: Text(l.fieldCategory),
                  ),
                ],
                selected: {_kind},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _kind = s.single),
              ),
              const SizedBox(height: Space.md),
              BreakdownBars(
                kind: _kind,
                breakdown: valueBreakdown(
                  _kind == ClassifierKind.room
                      ? widget.report.rooms
                      : widget.report.categories,
                  primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LockedBreakdown extends StatelessWidget {
  const _LockedBreakdown({required this.currency});

  final String currency;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final money = NumberFormat.compactSimpleCurrency(
      locale: Localizations.localeOf(context).toString(),
      name: currency,
    );
    final widest = _sampleRooms.first.$2;
    // Sized for a major-unit currency; VND prices run about 10,000 times higher.
    final scale = currency == 'VND' ? 10000 : 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
            child: Column(
              children: [
                for (final (i, (name, amount)) in _sampleRooms.indexed) ...[
                  if (i > 0) const SizedBox(height: Space.md),
                  BarRow(
                    name: name(l),
                    amount: money.format(amount * scale),
                    fraction: amount / widest,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.lg),
        Text(
          l.reportsBreakdownLocked,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: Space.sm),
        Center(
          child: FilledButton.tonal(
            onPressed: () => openPaywall(context, BlockReason.valueBreakdown),
            child: Text(l.paywallCardAction),
          ),
        ),
      ],
    );
  }
}

/// The way into the cost of ownership.
class _OwnershipCard extends ConsumerWidget {
  const _OwnershipCard({required this.owned});

  final List<OwnedItem> owned;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final allowed = ref.watch(ownershipAllowedProvider);
    final primary = ref.watch(primaryCurrencyProvider);
    final today = ref.watch(todayProvider);
    final locale = Localizations.localeOf(context).toString();
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l.ownershipTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
                if (!allowed) const ProBadge(),
              ],
            ),
            const SizedBox(height: Space.md),
            if (!allowed) ...[
              Text(l.ownershipLocked, style: theme.textTheme.bodyMedium),
              const SizedBox(height: Space.md),
              FilledButton.tonal(
                onPressed: () => openPaywall(context, BlockReason.ownership),
                child: Text(l.paywallCardAction),
              ),
            ] else ...[
              Text(l.ownershipSpent, style: theme.textTheme.bodyMedium),
              for (final currency in ownershipCurrencies(owned, primary))
                OneLine(
                  Text(
                    formatPrice(
                      ownershipOf(
                        owned,
                        currency: currency,
                        today: today,
                      ).total,
                      currency,
                      locale,
                    ),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontFeatures: tabularFigures,
                    ),
                  ),
                ),
              const SizedBox(height: Space.md),
              FilledButton.tonal(
                onPressed: () => context.push('/reports/ownership'),
                child: Text(l.ownershipOpen),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.months});

  final List<MonthCount> months;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final long = DateFormat.yMMMM(locale);
    final top = months.fold<MonthCount?>(
      null,
      (a, m) => m.count > (a?.count ?? 0) ? m : a,
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l.reportsTimelineTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: Space.xs),
            Text(
              top == null
                  ? l.reportsTimelineNone
                  : l.reportsTimelinePeak(
                      DateFormat.MMMM(locale)
                          .format(DateTime(top.year, top.month)),
                      top.count,
                    ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Space.md),
            Semantics(
              label: l.reportsChartSemantics,
              child: ExcludeSemantics(
                child: _Bars(months: months, peak: top?.count ?? 0),
              ),
            ),
            ExpansionTile(
              expansionAnimationStyle: motionStyle(context),
              tilePadding: EdgeInsets.zero,
              title: Text(l.reportsTableToggle),
              children: [
                ExcludeSemantics(
                  child: _TableRow(
                    l.reportsTableMonth,
                    l.reportsTableCount,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final m in months)
                  MergeSemantics(
                    child: _TableRow(
                      long.format(DateTime(m.year, m.month)),
                      '${m.count}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontFeatures: tabularFigures,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow(this.label, this.value, {this.style});

  final String label;
  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.sm),
    child: SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: Space.md,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    ),
  );
}

class _Bars extends StatelessWidget {
  const _Bars({required this.months, required this.peak});

  final List<MonthCount> months;
  final int peak;

  static const _barArea = 72.0;
  static const _emptyBarHeight = 4.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final small = theme.textTheme.labelSmall;
    final short = DateFormat(
      AppLocalizations.of(context).reportsMonthAxisPattern,
      Localizations.localeOf(context).toString(),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final m in months)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${m.count}',
                    style: small?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFeatures: tabularFigures,
                    ),
                  ),
                  const SizedBox(height: Space.xs),
                  Container(
                    height: m.count == 0 || peak == 0
                        ? _emptyBarHeight
                        : _barArea * m.count / peak,
                    decoration: BoxDecoration(
                      color: m.count == 0
                          ? primary.withValues(alpha: 0.25)
                          : primary,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(Radii.sm / 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: Space.xs),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      short.format(DateTime(m.year, m.month)),
                      style: small?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ExportButton extends ConsumerWidget {
  const _ExportButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFree = ref.watch(entitlementProvider) == Entitlement.free;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return FilledButton(
      onPressed: () => context.push('/reports/export'),
      style: FilledButton.styleFrom(
        backgroundColor: scheme.secondary,
        foregroundColor: scheme.onSecondary,
        textStyle: theme.textTheme.titleMedium,
      ).merge(primaryActionStyle),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              AppLocalizations.of(context).reportsExportPdf,
              textAlign: TextAlign.center,
            ),
          ),
          if (isFree) ...[
            const SizedBox(width: Space.sm),
            const ProBadge(inverted: true),
          ],
        ],
      ),
    );
  }
}
