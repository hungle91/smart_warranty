import 'package:material_ui/material_ui.dart';

/// Durations and curves of design 4.4; pass durations through [motionDuration].
abstract final class Motion {
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 220);
  static const page = Duration(milliseconds: 300);
  static const fastCurve = Curves.easeOut;
  static const curve = Curves.easeOutCubic;
}

const _reducedMax = Duration(milliseconds: 100);

bool reduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// Reduce motion keeps only a short crossfade (design 4.4).
Duration motionDuration(BuildContext context, Duration normal) =>
    reduceMotion(context) && normal > _reducedMax ? _reducedMax : normal;

/// A [Hero] that is dropped when Reduce motion is on or [tag] is null.
Widget motionHero(
  BuildContext context, {
  required Object? tag,
  required Widget child,
}) =>
    tag == null || reduceMotion(context) ? child : Hero(tag: tag, child: child);
