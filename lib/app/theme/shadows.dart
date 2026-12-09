import 'package:material_ui/material_ui.dart';

/// Elevation tokens (design-tokens.md 3.3). Dark mode has none: layers are
/// told apart by surface color.
abstract final class Shadows {
  static const e1 = [
    BoxShadow(color: Color(0x0F0F172A), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x0F0F172A), offset: Offset(0, 2), blurRadius: 8),
  ];

  static const e2 = [
    BoxShadow(color: Color(0x1A0F172A), offset: Offset(0, -4), blurRadius: 16),
  ];

  static List<BoxShadow>? e1Of(BuildContext context) => _lightOnly(context, e1);

  static List<BoxShadow>? e2Of(BuildContext context) => _lightOnly(context, e2);

  static List<BoxShadow>? _lightOnly(
    BuildContext context,
    List<BoxShadow> shadow,
  ) => Theme.brightnessOf(context) == Brightness.light ? shadow : null;
}
