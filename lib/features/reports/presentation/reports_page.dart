import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/pro_badge.dart';
import '../../scan/presentation/quick_add_sheet.dart';
import '../domain/report.dart';
import '../providers.dart';

const _tabular = [FontFeature.tabularFigures()];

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
                20,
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
                data: (r) => r.itemCount == 0
                    ? EmptyState(
                        icon: AppIcons.package,
                        title: l.emptyHomeTitle,
                        description: l.emptyHomeBody,
                        action: FilledButton(
                          onPressed: () => showQuickAdd(context),
                          child: Text(l.emptyHomeAction),
                        ),
                      )
                    : _Content(report: r),
                loading: () => const Center(child: CircularProgressIndicator()),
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
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        _ValueCard(report: report),
        const SizedBox(height: Space.lg),
        _RoomCard(currency: report.totals.firstOrNull?.currency ?? 'VND'),
        const SizedBox(height: Space.lg),
        _TimelineCard(months: report.months),
        const SizedBox(height: Space.lg),
        const _ExportButton(),
      ],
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
              Text(
                formatPrice(t.minor, t.currency, locale),
                style: (i == 0 ? text.displaySmall : text.headlineSmall)
                    ?.copyWith(color: on, fontFeatures: _tabular),
              ),
          Text(
            '${l.tileItems(report.itemCount)} · '
            '${l.reportsActive(report.activeCount)}',
            style: text.bodyMedium?.copyWith(color: on),
          ),
        ],
      ),
    );
  }
}

typedef _Room = (String Function(AppLocalizations), num);

// shortcut: sample amounts until the room breakdown query lands (v1.1, FR-19);
// then show real per-room totals and add a TalkBack table.
final List<_Room> _sampleRooms = [
  ((l) => l.roomLiving, 22900000),
  ((l) => l.roomOffice, 18500000),
  ((l) => l.roomKitchen, 10200000),
  ((l) => l.roomBedroom, 6800000),
];

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.currency});

  final String currency;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final money = NumberFormat.compactSimpleCurrency(
      locale: Localizations.localeOf(context).toString(),
      name: currency,
    );
    final widest = _sampleRooms.first.$2;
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
                  child: Text(
                    l.reportsBreakdownTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.sm,
                    vertical: Space.xs / 2,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(Radii.sm),
                  ),
                  child: Text(
                    l.reportsFromV11,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.md),
            ExcludeSemantics(
              child: Column(
                children: [
                  for (final (i, (name, amount)) in _sampleRooms.indexed) ...[
                    if (i > 0) const SizedBox(height: Space.md),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name(l),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        Text(
                          money.format(amount),
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontFeatures: _tabular,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.xs),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(Radii.full),
                      child: LinearProgressIndicator(
                        value: amount / widest,
                        minHeight: 10,
                        color: scheme.primary,
                        backgroundColor: scheme.surfaceContainer,
                      ),
                    ),
                  ],
                ],
              ),
            ),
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
            Text(l.reportsTimelineTitle, style: theme.textTheme.titleMedium),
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
              tilePadding: EdgeInsets.zero,
              title: Text(l.reportsTableToggle),
              children: [
                DataTable(
                  columns: [
                    DataColumn(label: Text(l.reportsTableMonth)),
                    DataColumn(label: Text(l.reportsTableCount), numeric: true),
                  ],
                  rows: [
                    for (final m in months)
                      DataRow(
                        cells: [
                          DataCell(
                            Text(long.format(DateTime(m.year, m.month))),
                          ),
                          DataCell(Text('${m.count}')),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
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
                      fontFeatures: _tabular,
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

class _ExportButton extends StatelessWidget {
  const _ExportButton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return FilledButton(
      onPressed: () => context.push('/reports/export'),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        backgroundColor: scheme.secondary,
        foregroundColor: scheme.onSecondary,
        textStyle: theme.textTheme.titleMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              AppLocalizations.of(context).reportsExportPdf,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: Space.sm),
          const ProBadge(inverted: true),
        ],
      ),
    );
  }
}
