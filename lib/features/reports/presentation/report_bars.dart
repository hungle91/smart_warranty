import 'dart:math';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/utils/money_format.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../domain/report.dart';

const tabularFigures = [FontFeature.tabularFigures()];

/// Shrinks a price that does not fit instead of breaking it apart.
class OneLine extends StatelessWidget {
  const OneLine(this.child, {super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: child,
  );
}

class BreakdownBars extends StatelessWidget {
  const BreakdownBars({super.key, required this.kind, required this.breakdown});

  final ClassifierKind kind;
  final Breakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = breakdown.currency;
    if (currency == null || breakdown.bars.isEmpty) {
      return Text(l.reportsAddPrice, style: theme.textTheme.bodyMedium);
    }
    final locale = Localizations.localeOf(context).toString();
    final scale = pow(10, currencyDigits[currency] ?? 2);
    final compact = NumberFormat.compactSimpleCurrency(
      locale: locale,
      name: currency,
    );
    final widest = breakdown.bars.map((b) => b.minor).reduce(max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, bar) in breakdown.bars.indexed) ...[
          if (i > 0) const SizedBox(height: Space.md),
          _row(l, bar, currency, locale, compact, scale, widest),
        ],
        if (breakdown.otherCurrencyItems > 0) ...[
          const SizedBox(height: Space.md),
          Text(
            l.reportsBreakdownOtherCurrency(
              l.tileItems(breakdown.otherCurrencyItems),
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _row(
    AppLocalizations l,
    BreakdownBar bar,
    String currency,
    String locale,
    NumberFormat compact,
    num scale,
    int widest,
  ) {
    final name = switch (bar) {
      GroupBar(:final id, :final name) => classifierNameOf(l, id, name),
      RestBar(:final groups) => l.reportsBreakdownRest(groups),
      UnassignedBar() => unassignedLabel(l, kind),
    };
    return Semantics(
      container: true,
      label: l.reportsBreakdownRow(
        name,
        formatPrice(bar.minor, currency, locale),
        l.tileItems(bar.count),
      ),
      child: ExcludeSemantics(
        child: BarRow(
          name: name,
          amount: compact.format(bar.minor / scale),
          fraction: widest <= 0 ? 0 : bar.minor / widest,
          muted: bar is UnassignedBar,
        ),
      ),
    );
  }
}

class BarRow extends StatelessWidget {
  const BarRow({
    super.key,
    required this.name,
    required this.amount,
    required this.fraction,
    this.muted = false,
  });

  final String name;
  final String amount;
  final double fraction;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: Space.sm,
            children: [
              Text(name, style: theme.textTheme.bodyMedium),
              OneLine(
                Text(
                  amount,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontFeatures: tabularFigures,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(Radii.full),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 10,
            color: muted ? scheme.outline : scheme.primary,
            backgroundColor: scheme.surfaceContainer,
          ),
        ),
      ],
    );
  }
}
