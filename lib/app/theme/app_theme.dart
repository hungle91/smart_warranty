import 'package:material_ui/material_ui.dart';

import 'color_schemes.dart';
import 'comfort.dart';
import 'motion.dart';
import 'spacing.dart';
import 'status_colors.dart';
import 'typography.dart';

/// [dynamicScheme] is the system palette; only the primary colors are taken
/// from it so [StatusColors] and the rest stay stable (design 4.5).
ThemeData buildTheme(
  Brightness brightness, {
  bool comfort = false,
  ColorScheme? dynamicScheme,
  bool reduceMotion = false,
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
  final navBar = dark
      ? Color.alphaBlend(scheme.primary.withValues(alpha: 0.35), scheme.surface)
      : scheme.primary;
  final onNavBar = dark ? scheme.onSurface : scheme.onPrimary;
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: scheme.surface,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        ...const PageTransitionsTheme().builders,
        TargetPlatform.android: MotionPageTransitionsBuilder(
          reduced: reduceMotion,
        ),
      },
    ),
    visualDensity: comfort
        ? const VisualDensity(horizontal: 1, vertical: 2)
        : VisualDensity.standard,
    // Read by the floating bar of AppShell. A brand fill, since a surface
    // tone vanished over the cards in both modes; dark mixes the bright
    // primary into the page so it does not glare. design-tokens 3.3: no
    // shadows in dark mode. The drop behind the selected tab is indicatorColor.
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      backgroundColor: navBar,
      indicatorColor: onNavBar.withValues(alpha: 0.2),
      elevation: dark ? 0 : 6,
      shadowColor: _shadow,
      surfaceTintColor: Colors.transparent,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStatePropertyAll(IconThemeData(color: onNavBar)),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          height: 16 / 12,
          letterSpacing: 0.5,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: onNavBar,
        );
      }),
    ),
    extensions: [
      dark ? StatusColors.dark : StatusColors.light,
      ComfortMode(comfort),
    ],
  );
  final target = comfort ? const Size.square(comfortTouchTarget) : null;
  final button = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(
      Size(64, comfort ? comfortTouchTarget : 48),
    ),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.md)),
      ),
    ),
  );
  // 6 is the M3 dialog elevation, the closest Material shadow to e3.
  final modalElevation = dark ? 0.0 : 6.0;
  return base.copyWith(
    textTheme: base.textTheme
        .merge(textTheme)
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface),
    filledButtonTheme: FilledButtonThemeData(style: button),
    outlinedButtonTheme: OutlinedButtonThemeData(style: button),
    textButtonTheme: _text(target),
    inputDecorationTheme: _input(scheme),
    // The M3 default tints a scrolled AppBar with primary; a neutral step keeps the cue.
    appBarTheme: AppBarThemeData(
      // Room for an icon over its label at the largest text scale.
      toolbarHeight: comfort ? 72 : null,
      backgroundColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.scrolledUnder)
            ? scheme.surfaceContainer
            : scheme.surface,
      ),
      surfaceTintColor: Colors.transparent,
    ),
    // Card is the "card" token; the M3 default (surfaceContainerLow) is unset and would fall back to the page color.
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shadowColor: _shadow,
      // design-tokens 3.3: no shadows in dark mode.
      elevation: dark ? 0 : 1,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.lg)),
      ),
    ),
    // design-tokens 3.3: modals are lifted by e3 in light and by an outline in
    // dark. The barrier is set because ColorScheme.scrim does not reach it.
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shadowColor: _shadow,
      elevation: modalElevation,
      shape: _modalShape(scheme, dark, BorderRadius.circular(Radii.xl)),
      barrierColor: scheme.scrim,
      // Flutter sets no maximum, so text dialogs would span a tablet.
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 560),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shadowColor: _shadow,
      elevation: modalElevation,
      shape: _modalShape(scheme, dark, BorderRadius.circular(Radii.xl)),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      elevation: modalElevation,
      shape: _modalShape(scheme, dark, BorderRadius.circular(Radii.xl)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      modalBackgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shadowColor: _shadow,
      elevation: modalElevation,
      modalElevation: modalElevation,
      shape: _modalShape(
        scheme,
        dark,
        const BorderRadius.vertical(top: Radius.circular(Radii.xl)),
      ),
      modalBarrierColor: scheme.scrim,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      insetPadding: EdgeInsets.symmetric(
        horizontal: Space.lg,
        vertical: Space.sm,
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

const _shadow = Color(0x290F172A);

/// One field style for every form (design 06-item-form). The fill is the card
/// color so an enabled field does not read as locked; disabled takes the
/// darker step.
InputDecorationThemeData _input(ColorScheme scheme) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecorationThemeData(
    isDense: true,
    filled: true,
    fillColor: WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? scheme.surfaceContainer
          : scheme.surfaceContainerLowest,
    ),
    contentPadding: const EdgeInsets.all(12),
    border: border(scheme.outline),
    enabledBorder: border(scheme.outline),
    disabledBorder: border(scheme.outlineVariant),
    focusedBorder: border(scheme.primary, 2),
    errorBorder: border(scheme.error),
    focusedErrorBorder: border(scheme.error, 2),
  );
}

/// The main action at the bottom of a screen: 56 dp, radius 16. Buttons in
/// content get 48 dp, radius 12 from the theme. The infinite minimum width
/// needs a bounded parent (full-width `SizedBox`, `Expanded`, stretched column).
const primaryActionStyle = ButtonStyle(
  minimumSize: WidgetStatePropertyAll(Size.fromHeight(56)),
  shape: WidgetStatePropertyAll(
    RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(Radii.lg)),
    ),
  ),
);

ShapeBorder _modalShape(
  ColorScheme scheme,
  bool dark,
  BorderRadiusGeometry radius,
) => RoundedRectangleBorder(
  borderRadius: radius,
  side: dark ? BorderSide(color: scheme.outline) : BorderSide.none,
);

TextButtonThemeData _text(Size? min) => TextButtonThemeData(
  style: min == null ? null : TextButton.styleFrom(minimumSize: min),
);
