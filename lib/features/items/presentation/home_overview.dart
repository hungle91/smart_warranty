import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
import '../application/home_query.dart';
import '../domain/item_query.dart';
import '../../warranty/presentation/warranty_ring.dart';

typedef _Status = ({
  String label,
  int count,
  Color dot,
  StatusTone tone,
  StatusFilter value,
});

/// Short, so the list starts on the first screen (#92): one line, a small
/// ring and three status tiles that filter the list.
class OverviewCard extends ConsumerWidget {
  const OverviewCard({
    super.key,
    required this.summary,
    this.activeStatus = StatusFilter.all,
    this.onStatusPicked,
  });

  final ItemSummary summary;

  /// The status filter in force, so its tile can show it is on.
  final StatusFilter activeStatus;

  /// Called after a tile changed the filter, so the page can bring the
  /// results into view.
  final VoidCallback? onStatusPicked;

  void _toggle(HomeFiltersController filters, StatusFilter status) {
    if (activeStatus == status) {
      filters.setStatus(StatusFilter.all);
    } else {
      filters.showStatus(status);
    }
    onStatusPicked?.call();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.extension<StatusColors>()!;
    final filters = ref.read(homeFiltersProvider.notifier);
    final rows = textScaleAtLeast(context, comfortTextFactor);
    final tracked = summary.tracked;
    final inWarranty = summary.inWarranty;
    final percent = tracked == 0 ? 0 : (inWarranty * 100 / tracked).round();

    final statuses = <_Status>[
      (
        label: l.overviewLegendActive,
        count: summary.active,
        dot: colors.ringActive,
        tone: colors.active,
        value: StatusFilter.active,
      ),
      (
        label: l.statusExpiringSoon,
        count: summary.expiringSoon,
        dot: colors.ringExpiring,
        tone: colors.expiringSoon,
        value: StatusFilter.expiringSoon,
      ),
      (
        label: l.statusExpired,
        count: summary.expired,
        dot: colors.ringExpired,
        tone: colors.expired,
        value: StatusFilter.expired,
      ),
    ];
    Widget status(_Status s, {required bool asRow}) {
      final (:label, :count, :dot, :tone, :value) = s;
      final selected = activeStatus == value;
      // An empty result would hide this card and the way back with it.
      final enabled = count > 0 || selected;
      return _StatusTarget(
        selected: selected,
        selectedColor: tone.bg,
        semanticsLabel: l.overviewRowSemantics(label, count),
        onTap: enabled ? () => _toggle(filters, value) : null,
        child: asRow
            ? _StatusRow(label: label, count: count, dot: dot, enabled: enabled)
            : _StatusTile(
                label: label,
                count: count,
                dot: dot,
                enabled: enabled,
              ),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.xl)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      tracked > 0
                          ? l.overviewScope(inWarranty, tracked)
                          : l.overviewSubtitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
                if (tracked > 0) ...[
                  const SizedBox(width: Space.md),
                  WarrantyRing(
                    active: summary.active,
                    expiringSoon: summary.expiringSoon,
                    expired: summary.expired,
                    centerText: '',
                    caption: '',
                    size: 48,
                    strokeWidth: 7,
                    semanticsLabel: l.overviewRingSemantics(
                      percent,
                      inWarranty,
                      tracked,
                      summary.active,
                      summary.expiringSoon,
                      summary.expired,
                    ),
                  ),
                ],
              ],
            ),
            if (tracked > 0) ...[
              const SizedBox(height: Space.md),
              if (rows)
                for (final s in statuses) status(s, asRow: true)
              else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: Space.sm,
                    children: [
                      for (final s in statuses)
                        Expanded(child: status(s, asRow: false)),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusTarget extends StatelessWidget {
  const _StatusTarget({
    required this.selected,
    required this.selectedColor,
    required this.semanticsLabel,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final Color selectedColor;
  final String semanticsLabel;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      label: semanticsLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.xs / 2),
        child: Material(
          color: selected ? selectedColor : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.md),
            side: BorderSide(color: selected ? selectedColor : scheme.outline),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, child: child),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

TextStyle? _countStyle(ThemeData theme, {required bool enabled}) =>
    theme.textTheme.titleLarge?.copyWith(
      color: enabled ? null : theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

class _StatusTile extends StatelessWidget {
  const _StatusTile({
    required this.label,
    required this.count,
    required this.dot,
    required this.enabled,
  });

  final String label;
  final int count;
  final Color dot;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Space.xxxl),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.sm,
          vertical: Space.xs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$count', style: _countStyle(theme, enabled: enabled)),
            // The dot rides the label's first line, so tiles whose labels
            // wrap to different heights keep their dots level.
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text.rich(
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: _Dot(dot),
                  ),
                  style: labelStyle,
                ),
                const SizedBox(width: Space.xs),
                Flexible(child: Text(label, style: labelStyle)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A tile as a full-width row, once the text is large (Comfort View too).
class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.count,
    required this.dot,
    required this.enabled,
  });

  final String label;
  final int count;
  final Color dot;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Space.xxxl),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        child: Row(
          children: [
            _Dot(dot),
            const SizedBox(width: Space.md),
            Expanded(child: Text(label, style: theme.textTheme.titleMedium)),
            const SizedBox(width: Space.sm),
            Text('$count', style: _countStyle(theme, enabled: enabled)),
          ],
        ),
      ),
    );
  }
}
