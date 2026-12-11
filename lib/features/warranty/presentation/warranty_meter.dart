import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
import '../../../core/utils/money_format.dart';
import '../domain/remaining_time.dart';
import '../domain/warranty_meter.dart';
import '../domain/warranty_status.dart';
import 'remaining_text.dart';
import 'status_presentation.dart';
import 'status_badge.dart';
import 'sweep_memory.dart';

class WarrantyMeter extends StatelessWidget {
  const WarrantyMeter({
    super.key,
    required this.info,
    required this.purchaseDate,
    required this.locale,
    this.onAddWarranty,
    this.popStatus = false,
  });

  final WarrantyInfo info;
  final DateTime? purchaseDate;
  final String locale;
  final VoidCallback? onAddWarranty;

  /// Pops the status chip once, for an item that was just saved.
  final bool popStatus;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.extension<StatusColors>()!;
    final end = info.end;
    final remaining = remainingText(l, remainingTimeOf(info));
    final expires = end == null
        ? null
        : l.warrantyExpires(formatDate(end, locale));
    final (:icon, label: statusLabel) = statusPresentation(l, info.status);
    final fraction = warrantyMeterFraction(info, purchaseDate);
    // The ring takes the badge's tone; ring* colors belong to the home overview (design-tokens 1.4).
    final tone = switch (info.status) {
      WarrantyStatus.active => colors.active,
      WarrantyStatus.expiringSoon => colors.expiringSoon,
      WarrantyStatus.expired => colors.expired,
      WarrantyStatus.none => colors.none,
    };

    return Card(
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.xl)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              container: true,
              label: [statusLabel, remaining, ?expires].join('. '),
              excludeSemantics: true,
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: 88,
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox.expand(
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(
                                begin: sweepBegin(
                                  context,
                                  'warranty-meter',
                                  from: 0.0,
                                  to: fraction,
                                ),
                                end: fraction,
                              ),
                              duration: motionDuration(context, Motion.page),
                              curve: Motion.curve,
                              builder: (context, value, _) =>
                                  CircularProgressIndicator(
                                    value: value,
                                    strokeWidth: 10,
                                    strokeCap: StrokeCap.round,
                                    color: tone.fg,
                                    backgroundColor: tone.bg,
                                  ),
                            ),
                          ),
                          Icon(icon, color: tone.fg, size: 32),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: Space.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(
                            // Stored per route: scrolled back into view, the
                            // chip does not pop again.
                            begin: popStatus && !reduceMotion(context)
                                ? sweepBegin(
                                    context,
                                    'status-pop',
                                    from: 0.0,
                                    to: 1.0,
                                  )
                                : 1.0,
                            end: 1,
                          ),
                          duration: motionDuration(context, Motion.base),
                          builder: (context, t, child) => Transform.scale(
                            scale: 1 + 0.05 * math.sin(math.pi * t),
                            alignment: AlignmentDirectional.centerStart,
                            child: child,
                          ),
                          child: StatusBadge(status: info.status),
                        ),
                        const SizedBox(height: Space.xs),
                        // design-tokens 2: 20/28 so it fits one line at 360 dp.
                        Text(
                          remaining,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 20,
                            height: 28 / 20,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (expires != null)
                          Text(
                            expires,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (info.status == WarrantyStatus.none && onAddWarranty != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: onAddWarranty,
                  child: Text(l.addWarrantyInfo),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
