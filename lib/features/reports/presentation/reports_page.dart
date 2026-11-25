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

class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final report = ref.watch(reportProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.navReports)),
      body: report.when(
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
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.report});

  final ReportSnapshot report;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        _ValueCard(report: report),
        const SizedBox(height: Space.md),
        _TimelineCard(months: report.months),
        const SizedBox(height: Space.md),
        _BreakdownCard(),
        const SizedBox(height: Space.lg),
        FilledButton.icon(
          onPressed: () => context.push('/reports/export'),
          icon: const ProBadge(),
          label: Text(l.reportsExportPdf),
        ),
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
    final locale = Localizations.localeOf(context).languageCode;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.tileValueLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: Space.xs),
            if (report.totals.isEmpty)
              Text(l.reportsAddPrice, style: theme.textTheme.bodyMedium)
            else
              for (final t in report.totals)
                Text(
                  formatPrice(t.minor, t.currency, locale),
                  style: theme.textTheme.headlineSmall,
                ),
            const SizedBox(height: Space.md),
            Wrap(
              spacing: Space.lg,
              children: [
                Text(
                  l.tileItems(report.itemCount),
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  l.reportsActive(report.activeCount),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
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
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.reportsTimelineTitle, style: theme.textTheme.titleSmall),
            Text(l.reportsTimelineHint, style: theme.textTheme.bodySmall),
            const SizedBox(height: Space.md),
            Semantics(
              label: l.reportsChartSemantics,
              child: ExcludeSemantics(child: _Bars(months: months)),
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
  const _Bars({required this.months});

  final List<MonthCount> months;

  static const _barArea = 96.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final short = DateFormat.MMM(locale);
    final peak = months.fold(0, (a, m) => m.count > a ? m.count : a);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < months.length; i++)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${months[i].count}', style: theme.textTheme.labelSmall),
                const SizedBox(height: Space.xs),
                SizedBox(
                  height: _barArea,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: 12,
                      height: peak == 0
                          ? 2
                          : 2 + (_barArea - 2) * months[i].count / peak,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(Radii.sm / 2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Space.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    short.format(DateTime(months[i].year, months[i].month)),
                    style: theme.textTheme.labelSmall,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    i == 0 || months[i].month == 1 ? '${months[i].year}' : ' ',
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l.reportsBreakdownTitle,
                style: theme.textTheme.titleSmall,
              ),
            ),
            Chip(label: Text(l.reportsFromV11)),
          ],
        ),
      ),
    );
  }
}
