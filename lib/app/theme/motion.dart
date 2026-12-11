import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Durations and curves of design 4.4; pass durations through [motionDuration].
abstract final class Motion {
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 220);
  static const exit = Duration(milliseconds: 150);
  static const loadingDelay = Duration(milliseconds: 300);
  static const page = Duration(milliseconds: 300);
  static const reduced = Duration(milliseconds: 100);
  static const celebrate = Duration(milliseconds: 2000);
  static const wiggle = Duration(milliseconds: 500);
  static const draw = Duration(milliseconds: 600);
  static const shimmer = Duration(milliseconds: 1200);
  static const shimmerCurve = Curves.easeInOut;
  static const drawCurve = Curves.easeInOutCubic;
  static const fastCurve = Curves.easeOut;
  static const curve = Curves.easeOutCubic;
  static const exitCurve = Curves.easeIn;

  static const reducedStyle = AnimationStyle(
    duration: reduced,
    reverseDuration: reduced,
  );
}

bool reduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// Reduce motion keeps only a short crossfade (design 4.4).
Duration motionDuration(BuildContext context, Duration normal) =>
    reduceMotion(context) && normal > Motion.reduced ? Motion.reduced : normal;

/// For framework widgets that take an [AnimationStyle]: enter at
/// [Motion.base], leave at [Motion.exit].
AnimationStyle motionStyle(BuildContext context) => reduceMotion(context)
    ? Motion.reducedStyle
    : const AnimationStyle(
        duration: Motion.base,
        reverseDuration: Motion.exit,
        curve: Motion.curve,
        reverseCurve: Motion.exitCurve,
      );

/// A [Hero] that is dropped when Reduce motion is on or [tag] is null.
Widget motionHero(
  BuildContext context, {
  required Object? tag,
  required Widget child,
}) =>
    tag == null || reduceMotion(context) ? child : Hero(tag: tag, child: child);

/// Route transition of the theme. Routes read [transitionDuration] from the
/// theme on every push and pop, so [reduced] gives a real 100 ms crossfade
/// (design 4.4) instead of hiding the rest of the platform duration.
class MotionPageTransitionsBuilder extends PageTransitionsBuilder {
  const MotionPageTransitionsBuilder({this.reduced = false});

  final bool reduced;

  static const _platform = PredictiveBackPageTransitionsBuilder();

  @override
  Duration get transitionDuration =>
      reduced ? Motion.reduced : _platform.transitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      reduced ? null : _platform.delegatedTransition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => reduced
      ? FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Motion.fastCurve),
          child: child,
        )
      : _platform.buildTransitions(
          route,
          context,
          animation,
          secondaryAnimation,
          child,
        );
}

/// Haptics of design 4.4, named by what happened.
abstract final class AppHaptics {
  /// A chip or segment picked, a reminder marked done.
  static void select() => HapticFeedback.lightImpact();

  /// A save went through, a scanned code was found.
  static void success() => HapticFeedback.mediumImpact();

  /// Just before something that cannot be undone.
  static void destructive() => HapticFeedback.heavyImpact();
}
