import 'package:material_ui/material_ui.dart';

import '../../app/theme/motion.dart';

/// The icon of a button with two states, such as show or hide a password: a
/// new [icon] crossfades in with a slight turn (design 4.4). Reduce motion
/// keeps only the crossfade.
class ToggleIcon extends StatelessWidget {
  const ToggleIcon(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final reduce = reduceMotion(context);
    return AnimatedSwitcher(
      duration: motionDuration(context, Motion.fast),
      switchInCurve: Motion.fastCurve,
      switchOutCurve: Motion.fastCurve,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: reduce || child.key != ValueKey(icon)
            ? child
            : RotationTransition(
                turns: Tween<double>(begin: -0.125, end: 0).animate(animation),
                child: child,
              ),
      ),
      child: Icon(icon, key: ValueKey(icon)),
    );
  }
}
