import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/motion.dart';
import '../../../app/theme/status_colors.dart';

const ringSweepDuration = Duration(milliseconds: 300);

/// Segmented donut of the warranty statuses (design section 8.2). The
/// caller supplies the centre text and the spoken label, since the segments
/// alone carry no meaning without the legend next to them.
class WarrantyRing extends StatelessWidget {
  const WarrantyRing({
    super.key,
    required this.active,
    required this.expiringSoon,
    required this.expired,
    required this.centerText,
    required this.caption,
    required this.semanticsLabel,
    this.size = 132,
    this.strokeWidth = 14,
  });

  final int active;
  final int expiringSoon;
  final int expired;
  final String centerText;
  final String caption;
  final String semanticsLabel;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<StatusColors>()!;
    return Semantics(
      container: true,
      image: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: motionDuration(context, ringSweepDuration),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) => CustomPaint(
          size: Size.square(size),
          painter: _RingPainter(
            segments: [
              (active, colors.ringActive),
              (expiringSoon, colors.ringExpiring),
              (expired, colors.ringExpired),
            ],
            track: theme.colorScheme.surfaceContainer,
            strokeWidth: strokeWidth,
            progress: progress,
          ),
          child: SizedBox.square(
            dimension: size,
            // A small ring leaves the numbers to the text beside it.
            child: centerText.isEmpty
                ? null
                : Center(
                    child: SizedBox(
                      width: size - 2 * strokeWidth - 16,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              centerText,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontSize: 28,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            Text(
                              caption,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w400,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.segments,
    required this.track,
    required this.strokeWidth,
    required this.progress,
  });

  final List<(int, Color)> segments;
  final Color track;
  final double strokeWidth;
  final double progress;

  static const _gapPx = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(rect.center, radius, paint..color = track);

    final shown = segments.where((s) => s.$1 > 0).toList();
    final total = shown.fold<int>(0, (a, s) => a + s.$1);
    if (total == 0) return;
    final gap = shown.length > 1 ? _gapPx / radius : 0.0;
    final room = 2 * math.pi - gap * shown.length;
    var start = -math.pi / 2;
    for (final (count, color) in shown) {
      final sweep = room * count / total;
      canvas.drawArc(
        rect,
        start,
        sweep * progress,
        false,
        paint..color = color,
      );
      start += sweep + gap;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.track != track ||
      old.strokeWidth != strokeWidth ||
      old.segments.length != segments.length ||
      !_sameSegments(old.segments);

  bool _sameSegments(List<(int, Color)> other) {
    for (var i = 0; i < segments.length; i++) {
      if (segments[i] != other[i]) return false;
    }
    return true;
  }
}
