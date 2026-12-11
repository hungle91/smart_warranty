import 'package:material_ui/material_ui.dart';

import '../../app/theme/motion.dart';

/// Shrinks [child] to 0.95 while a finger is down on it (design 4.4). It only
/// listens to pointers, so the button under it gets every tap. Only for the
/// FAB and the main calls to action, not every button.
class PressScale extends StatefulWidget {
  const PressScale({super.key, this.enabled = true, required this.child});

  /// False for a disabled button, which should not react.
  final bool enabled;
  final Widget child;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && !reduceMotion(context);
    return Listener(
      onPointerDown: active ? (_) => _set(true) : null,
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: active && _down ? 0.95 : 1,
        duration: Motion.fast,
        curve: Motion.fastCurve,
        child: widget.child,
      ),
    );
  }
}
