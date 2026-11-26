import 'package:material_ui/material_ui.dart';

import 'color_schemes.dart';
import 'comfort.dart';
import 'spacing.dart';
import 'status_colors.dart';
import 'typography.dart';

/// [dynamicScheme] is the system palette; only the primary colors are taken
/// from it so [StatusColors] and the rest stay stable (design 4.5).
ThemeData buildTheme(
  Brightness brightness, {
  bool comfort = false,
  ColorScheme? dynamicScheme,
}) {
  final dark = brightness == Brightness.dark;
  var scheme = dark ? darkColorScheme : lightColorScheme;
  if (dynamicScheme != null) {
    scheme = scheme.copyWith(
      primary: dynamicScheme.primary,
      onPrimary: dynamicScheme.onPrimary,
      primaryContainer: dynamicScheme.primaryContainer,
      onPrimaryContainer: dynamicScheme.onPrimaryContainer,
    );
  }
  if (comfort) scheme = scheme.copyWith(onSurfaceVariant: scheme.onSurface);
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: scheme.surface,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: comfort
        ? const VisualDensity(horizontal: 1, vertical: 2)
        : VisualDensity.standard,
    navigationBarTheme: const NavigationBarThemeData(
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    extensions: [
      dark ? StatusColors.dark : StatusColors.light,
      ComfortMode(comfort),
    ],
  );
  final target = comfort ? const Size.square(comfortTouchTarget) : null;
  return base.copyWith(
    textTheme: base.textTheme
        .merge(textTheme)
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface),
    filledButtonTheme: _filled(target),
    outlinedButtonTheme: _outlined(target),
    textButtonTheme: _text(target),
    // Card is the "card" token; the M3 default (surfaceContainerLow) is unset and would fall back to the page color.
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shadowColor: const Color(0x290F172A),
      // design-tokens 3.3: no shadows in dark mode.
      elevation: dark ? 0 : 1,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.lg)),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: target == null ? null : IconButton.styleFrom(minimumSize: target),
    ),
    listTileTheme: ListTileThemeData(
      minTileHeight: comfort ? comfortTouchTarget : null,
    ),
  );
}

FilledButtonThemeData _filled(Size? min) => FilledButtonThemeData(
  style: min == null ? null : FilledButton.styleFrom(minimumSize: min),
);

OutlinedButtonThemeData _outlined(Size? min) => OutlinedButtonThemeData(
  style: min == null ? null : OutlinedButton.styleFrom(minimumSize: min),
);

TextButtonThemeData _text(Size? min) => TextButtonThemeData(
  style: min == null ? null : TextButton.styleFrom(minimumSize: min),
);
