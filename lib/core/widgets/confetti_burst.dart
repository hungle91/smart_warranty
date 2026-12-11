import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/motion.dart';
import '../../app/theme/status_colors.dart';

/// One burst of confetti from the top center of its parent, for rare wins
/// only (design 4.4). It fires once when mounted: give it a new key to fire
/// again. Place it with `Positioned.fill` in a `Stack`; taps pass through.
/// With Reduce motion on it draws nothing.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key, this.random});

  /// Seed it in tests for the same burst every run.
  final math.Random? random;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this);
  late final List<_Piece> _pieces;
  bool _started = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    final random = widget.random ?? math.Random();
    _pieces = List.generate(60, (_) => _Piece.random(random));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotion(context)) {
      _done = true;
      return;
    }
    _controller
      ..duration = motionDuration(context, Motion.celebrate)
      ..forward().whenCompleteOrCancel(() {
        if (mounted) setState(() => _done = true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final colors = [
      scheme.primary,
      scheme.secondary,
      scheme.tertiary,
      Theme.of(context).extension<StatusColors>()!.ringActive,
    ];
    return IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox.expand(
          child: CustomPaint(
            painter: _BurstPainter(_controller, _pieces, colors),
          ),
        ),
      ),
    );
  }
}

class _Piece {
  const _Piece(
    this.vx,
    this.vy,
    this.angle,
    this.spin,
    this.size,
    this.colorIndex,
    this.round,
  );

  /// Speeds in parent widths and heights per second.
  final double vx;
  final double vy;
  final double angle;
  final double spin;
  final double size;
  final int colorIndex;
  final bool round;

  factory _Piece.random(math.Random r) => _Piece(
    (r.nextDouble() - 0.5) * 1.6,
    0.1 + r.nextDouble() * 0.5,
    r.nextDouble() * math.pi,
    (r.nextDouble() - 0.5) * 4 * math.pi,
    6 + r.nextDouble() * 4,
    r.nextInt(4),
    r.nextBool(),
  );
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.progress, this.pieces, this.colors)
    : super(repaint: progress);

  final Animation<double> progress;
  final List<_Piece> pieces;
  final List<Color> colors;

  /// Parent heights per second squared.
  static const _gravity = 0.9;
  static const _fadeFrom = 0.7;

  /// Seconds of flight the burst plays over [Motion.celebrate]: a longer burst
  /// falls slower instead of leaving the screen early.
  static const _flight = 1.2;

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress.value;
    final seconds = p * _flight;
    final opacity = p < _fadeFrom ? 1.0 : (1 - p) / (1 - _fadeFrom);
    final paint = Paint();
    for (final piece in pieces) {
      final x = size.width * (0.5 + piece.vx * seconds);
      final y =
          size.height * (piece.vy * seconds + _gravity * seconds * seconds / 2);
      paint.color = colors[piece.colorIndex].withValues(alpha: opacity);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(piece.angle + piece.spin * seconds);
      if (piece.round) {
        canvas.drawCircle(Offset.zero, piece.size / 2, paint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: piece.size,
            height: piece.size * 0.6,
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => !listEquals(old.colors, colors);
}
