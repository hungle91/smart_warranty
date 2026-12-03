import 'package:material_ui/material_ui.dart';

// Source: docs/design/design-tokens.md sections 1.1 and 1.2. No hex in widgets.

const lightColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF0F766E),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFE3F4F1),
  onPrimaryContainer: Color(0xFF0B4F4A),
  secondary: Color(0xFFC2410C),
  onSecondary: Color(0xFFFFFFFF),
  // M3 selected chips and the nav indicator use secondaryContainer; unset it falls back to orange secondary.
  secondaryContainer: Color(0xFFE3F4F1),
  onSecondaryContainer: Color(0xFF0B4F4A),
  error: Color(0xFFB91C1C),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFEE2E2),
  onErrorContainer: Color(0xFF7F1D1D),
  surface: Color(0xFFF6FAF9),
  onSurface: Color(0xFF0F172A),
  onSurfaceVariant: Color(0xFF475569),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainer: Color(0xFFEEF4F3),
  // Dialogs, pickers and sheets; light keeps them white and lifts them with e3.
  surfaceContainerHigh: Color(0xFFFFFFFF),
  surfaceContainerHighest: Color(0xFFE3ECEA),
  outline: Color(0xFF6B7F7C),
  outlineVariant: Color(0xFFCBD5D3),
  scrim: Color(0x660F172A),
);

const darkColorScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF5EEAD4),
  onPrimary: Color(0xFF042F2E),
  primaryContainer: Color(0xFF14352F),
  onPrimaryContainer: Color(0xFFB5F3EA),
  secondary: Color(0xFFFDBA74),
  onSecondary: Color(0xFF2B1404),
  secondaryContainer: Color(0xFF14352F),
  onSecondaryContainer: Color(0xFFB5F3EA),
  error: Color(0xFFFCA5A5),
  onError: Color(0xFF3B1A1A),
  errorContainer: Color(0xFF3B1A1A),
  onErrorContainer: Color(0xFFFECACA),
  surface: Color(0xFF0B1514),
  onSurface: Color(0xFFE6F2F0),
  onSurfaceVariant: Color(0xFF9FB3B0),
  surfaceContainerLowest: Color(0xFF13201F),
  surfaceContainer: Color(0xFF1A2B29),
  // Unset, dialogs, pickers and sheets fall back to surface and vanish into the scrim.
  surfaceContainerHigh: Color(0xFF223533),
  surfaceContainerHighest: Color(0xFF2C4340),
  outline: Color(0xFF6E8C88),
  outlineVariant: Color(0xFF2A3D3B),
  scrim: Color(0x660F172A),
);
