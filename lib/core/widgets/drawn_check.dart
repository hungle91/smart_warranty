import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/motion.dart';
import '../../app/theme/phosphor_icons.dart';
import '../../app/theme/status_colors.dart';

/// A circle, then a tick, drawn once in [Motion.draw] (design 4.4). With
/// Reduce motion on it is a still [AppIcons.checkCircle] that fades in. It
/// has no semantics of its own and does not vibrate: the caller's text tells
/// TalkBack what happened and the caller calls `AppHaptics.success()`.
class DrawnCheck extends StatefulWidget {
  const DrawnCheck({super.key, this.size = 72, this.color});

  final double size;

  /// Defaults to the active status color.
  final Color? color;

  @override
  State<DrawnCheck> createState() => _DrawnCheckState();
}

class _DrawnCheckState extends State<DrawnCheck>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this);
  bool _reduce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isDismissed && !_controller.isAnimating) {
      _reduce = reduceMotion(context);
      _controller
        ..duration = motionDuration(context, Motion.draw)
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.color ?? Theme.of(context).extension<StatusColors>()!.active.fg;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.size,
        child: _reduce
            ? FadeTransition(
                opacity: _controller,
                child: Icon(
                  AppIcons.checkCircle,
                  size: widget.size,
                  color: color,
                ),
              )
            : CustomPaint(painter: _CheckPainter(_controller, color)),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  static const _circleShare = 0.6;

  @override
  void paint(Canvas canvas, Size size) {
    final t = Motion.drawCurve.transform(progress.value);
    final stroke = size.shortestSide / 12;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final circle = (t / _circleShare).clamp(0.0, 1.0);
    canvas.drawArc(
      (Offset.zero & size).deflate(stroke / 2),
      -math.pi / 2,
      2 * math.pi * circle,
      false,
      paint,
    );

    final tick = ((t - _circleShare) / (1 - _circleShare)).clamp(0.0, 1.0);
    if (tick == 0) return;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.29, h * 0.52)
      ..lineTo(w * 0.44, h * 0.67)
      ..lineTo(w * 0.71, h * 0.38);
    final metric = path.computeMetrics().first;
    canvas.drawPath(metric.extractPath(0, metric.length * tick), paint);
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.color != color;
}
