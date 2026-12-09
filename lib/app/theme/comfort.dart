import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

const comfortTextFactor = 1.3;
const maxTextScale = 2.0;
const comfortTouchTarget = 56.0;

/// Marks a [Theme] as Comfort View so widgets can adapt without a parameter.
class ComfortMode extends ThemeExtension<ComfortMode> {
  const ComfortMode(this.enabled);

  final bool enabled;

  @override
  ComfortMode copyWith({bool? enabled}) => ComfortMode(enabled ?? this.enabled);

  @override
  ComfortMode lerp(ComfortMode? other, double t) =>
      t < 0.5 ? this : other ?? this;
}

bool isComfort(BuildContext context) =>
    Theme.of(context).extension<ComfortMode>()?.enabled ?? false;

/// Measured at body size: Android 14+ scales small sizes nonlinearly. The slack
/// absorbs Android reporting its 130% setting as the float 1.2999999.
bool textScaleAtLeast(BuildContext context, double scale) =>
    MediaQuery.textScalerOf(context).scale(14) / 14 + 0.01 >= scale;

/// System scale times 1.3, never above the largest system scale.
TextScaler comfortTextScaler(TextScaler system) {
  final scale = system.scale(14) / 14;
  return TextScaler.linear(
    math.min(math.max(scale, 1.0) * comfortTextFactor, maxTextScale),
  );
}
