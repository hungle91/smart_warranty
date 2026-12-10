import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/motion.dart';

/// Swings [child], the Reminders tab's bell, when something needs a look: on
/// open, on return to the app, on unlock or when [attention] rises. At most
/// [_swings] swings [_every] apart, then it stays still (WCAG 2.2.2). Never on
/// the Reminders tab, while [locked], or with Reduce motion.
class WiggleBell extends StatefulWidget {
  const WiggleBell({
    super.key,
    required this.attention,
    required this.selected,
    required this.locked,
    required this.child,
  });

  final int attention;

  /// The Reminders tab is the current one.
  final bool selected;
  final bool locked;
  final Widget child;

  static const swingKey = ValueKey('bell-wiggle');

  @override
  State<WiggleBell> createState() => _WiggleBellState();
}

class _WiggleBellState extends State<WiggleBell>
    with SingleTickerProviderStateMixin {
  static const _swings = 3;
  static const _delay = Duration(milliseconds: 600);
  static const _every = Duration(seconds: 4);
  static const _maxDegrees = 10.0;

  static final _degrees = TweenSequence<double>([
    for (final (from, to) in const [
      (0.0, _maxDegrees),
      (_maxDegrees, -_maxDegrees),
      (-_maxDegrees, _maxDegrees / 2),
      (_maxDegrees / 2, -_maxDegrees / 2),
      (-_maxDegrees / 2, 0.0),
    ])
      TweenSequenceItem(
        tween: Tween(
          begin: from,
          end: to,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 1,
      ),
  ]);

  late final _swing = AnimationController(vsync: this, duration: Motion.wiggle);
  late final AppLifecycleListener _lifecycle;
  Timer? _next;
  var _swingsLeft = 0;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _start, onHide: _stop);
    _start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) _stop();
  }

  @override
  void didUpdateWidget(WiggleBell old) {
    super.didUpdateWidget(old);
    if (_quiet) {
      _stop();
    } else if (widget.attention > old.attention || old.locked) {
      _start();
    }
  }

  bool get _quiet => widget.attention == 0 || widget.selected || widget.locked;

  void _start() {
    final app = WidgetsBinding.instance.lifecycleState;
    // A rise in the background waits for the resume.
    if (_quiet || (app != null && app != AppLifecycleState.resumed)) return;
    _swingsLeft = _swings;
    _schedule(_delay);
  }

  void _schedule(Duration after) {
    _next?.cancel();
    _next = Timer(after, _swingOnce);
  }

  void _swingOnce() {
    if (_quiet || reduceMotion(context)) return _stop();
    _swing.forward(from: 0);
    if (--_swingsLeft > 0) _schedule(_every);
  }

  void _stop() {
    _next?.cancel();
    _next = null;
    _swingsLeft = 0;
    _swing.reset();
  }

  @override
  void dispose() {
    _next?.cancel();
    _lifecycle.dispose();
    _swing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _swing,
    builder: (context, child) => Transform.rotate(
      key: WiggleBell.swingKey,
      // A bell hangs from its top.
      alignment: Alignment.topCenter,
      angle: _degrees.evaluate(_swing) * math.pi / 180,
      child: child,
    ),
    child: widget.child,
  );
}
