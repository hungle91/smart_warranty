import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../domain/coverage.dart';
import 'coverage_sheet.dart';
import 'coverage_text.dart';

/// The item form's list of coverages, with the buttons that add one.
class CoverageFormSection extends StatelessWidget {
  const CoverageFormSection({
    super.key,
    required this.coverages,
    required this.onChanged,
    required this.purchaseDate,
    required this.warrantyEnd,
    required this.today,
    required this.currency,
    required this.locale,
    this.error,
  });

  final List<Coverage> coverages;
  final ValueChanged<List<Coverage>> onChanged;
  final DateTime? purchaseDate;
  final DateTime? warrantyEnd;
  final DateTime today;
  final String currency;
  final String locale;
  final Widget? error;

  Future<void> _open(
    BuildContext context,
    CoverageKind kind, [
    int? index,
  ]) async {
    final warranty = warrantyEnd;
    final result = await showCoverageSheet(
      context,
      kind: kind,
      existing: index == null ? null : coverages[index],
      // An extended warranty usually takes over the day after the item's own.
      defaultStart: kind == CoverageKind.extendedWarranty && warranty != null
          ? warranty.add(const Duration(days: 1))
          : purchaseDate ?? today,
      currency: currency,
      locale: locale,
    );
    if (result == null) return;
    final next = [...coverages];
    final coverage = result.coverage;
    if (index == null) {
      if (coverage != null) next.add(coverage);
    } else if (coverage == null) {
      next.removeAt(index);
    } else {
      next[index] = coverage;
    }
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final full = coverages.length >= maxCoveragesPerItem;
    final hasReturn = coverages.any((c) => c.kind == CoverageKind.returnWindow);
    final error = this.error;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in coverages.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              c.kind == CoverageKind.returnWindow
                  ? AppIcons.calendarBlank
                  : AppIcons.shieldCheck,
            ),
            title: Text(coverageTitle(l, c)),
            subtitle: Text(
              coverageRangeText(l, c, locale),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            trailing: const Icon(AppIcons.pencilSimple),
            onTap: () => _open(context, c.kind, i),
          ),
        if (!full)
          Wrap(
            spacing: Space.sm,
            children: [
              TextButton.icon(
                onPressed: () => _open(context, CoverageKind.extendedWarranty),
                icon: const Icon(AppIcons.plus),
                label: Text(l.coverageAddExtended),
              ),
              if (!hasReturn)
                TextButton.icon(
                  onPressed: () => _open(context, CoverageKind.returnWindow),
                  icon: const Icon(AppIcons.plus),
                  label: Text(l.coverageAddReturn),
                ),
            ],
          ),
        ?error,
      ],
    );
  }
}
