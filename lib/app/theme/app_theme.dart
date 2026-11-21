import 'package:material_ui/material_ui.dart';

import 'color_schemes.dart';
import 'status_colors.dart';
import 'typography.dart';

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = dark ? darkColorScheme : lightColorScheme;
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: scheme.surface,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    extensions: [dark ? StatusColors.dark : StatusColors.light],
  );
  return base.copyWith(
    textTheme: base.textTheme.merge(textTheme).apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        ),
  );
}
