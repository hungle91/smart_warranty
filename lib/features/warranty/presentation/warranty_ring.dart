import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/motion.dart';
import '../../../app/theme/status_colors.dart';
import 'sweep_memory.dart';

const ringSweepDuration = Motion.page;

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
    final target = _Shares.of([active, expiringSoon, expired]);
    final label = centerText.isEmpty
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
                        fontFeatures: const [FontFeature.tabularFigures()],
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
          );
    return Semantics(
      container: true,
      image: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: TweenAnimationBuilder<_Shares>(
        tween: _SharesTween(
          begin: sweepBegin(
            context,
            'warranty-ring',
            from: _Shares.none,
            to: target,
          ),
          end: target,
        ),
        duration: motionDuration(context, ringSweepDuration),
        curve: Motion.curve,
        builder: (context, shares, child) => CustomPaint(
          size: Size.square(size),
          painter: _RingPainter(
            shares: shares,
            colors: [
              colors.ringActive,
              colors.ringExpiring,
              colors.ringExpired,
            ],
            track: theme.colorScheme.surfaceContainer,
            strokeWidth: strokeWidth,
          ),
          child: child,
        ),
        // A small ring leaves the numbers to the text beside it.
        child: SizedBox.square(dimension: size, child: label),
      ),
    );
  }
}

/// Each segment's share of the ring and how present it is (0 or 1 at rest),
/// so a segment that appears or goes away opens or closes its gap smoothly.
@immutable
class _Shares {
  const _Shares(this.fractions, this.presence);

  static const none = _Shares([0, 0, 0], [0, 0, 0]);

  factory _Shares.of(List<int> counts) {
    final total = counts.fold(0, (a, c) => a + c);
    if (total == 0) return none;
    return _Shares(
      [for (final c in counts) c / total],
      [for (final c in counts) c > 0 ? 1.0 : 0.0],
    );
  }

  final List<double> fractions;
  final List<double> presence;

  static _Shares lerp(_Shares a, _Shares b, double t) => _Shares(
    [
      for (var i = 0; i < 3; i++)
        lerpDouble(a.fractions[i], b.fractions[i], t)!,
    ],
    [for (var i = 0; i < 3; i++) lerpDouble(a.presence[i], b.presence[i], t)!],
  );

  @override
  bool operator ==(Object other) =>
      other is _Shares &&
      listEquals(other.fractions, fractions) &&
      listEquals(other.presence, presence);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(fractions), Object.hashAll(presence));
}

class _SharesTween extends Tween<_Shares> {
  _SharesTween({super.begin, super.end});

  @override
  _Shares lerp(double t) => _Shares.lerp(begin!, end!, t);
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.shares,
    required this.colors,
    required this.track,
    required this.strokeWidth,
  });

  final _Shares shares;
  final List<Color> colors;
  final Color track;
  final double strokeWidth;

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

    // A lone segment closes the ring, so gaps fade in between one segment
    // and two.
    final present = shares.presence.fold(0.0, (a, p) => a + p);
    final gapScale = present <= 1
        ? 0.0
        : present < 2
        ? 2 * (present - 1) / present
        : 1.0;
    final gaps = [
      for (final p in shares.presence) _gapPx / radius * p * gapScale,
    ];
    final room = 2 * math.pi - gaps.fold(0.0, (a, g) => a + g);
    var start = -math.pi / 2;
    for (var i = 0; i < colors.length; i++) {
      final sweep = room * shares.fractions[i];
      if (sweep > 0) {
        canvas.drawArc(rect, start, sweep, false, paint..color = colors[i]);
      }
      start += sweep + gaps[i];
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.shares != shares ||
      old.track != track ||
      old.strokeWidth != strokeWidth ||
      !listEquals(old.colors, colors);
}
