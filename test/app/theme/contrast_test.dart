import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/color_schemes.dart';
import 'package:smart_warranty/app/theme/status_colors.dart';

double _channel(double c) =>
    c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4).toDouble();

double luminance(Color c) =>
    0.2126 * _channel(c.r) + 0.7152 * _channel(c.g) + 0.0722 * _channel(c.b);

double contrast(Color a, Color b) {
  final la = luminance(a);
  final lb = luminance(b);
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

typedef Pair = (String, Color, Color);

List<Pair> textPairs(ColorScheme s, StatusColors status) => [
  ('onSurface/surface', s.onSurface, s.surface),
  ('onSurface/card', s.onSurface, s.surfaceContainerLowest),
  ('onSurfaceVariant/surface', s.onSurfaceVariant, s.surface),
  ('onSurfaceVariant/card', s.onSurfaceVariant, s.surfaceContainerLowest),
  ('onSurfaceVariant/surfaceContainer', s.onSurfaceVariant, s.surfaceContainer),
  ('onPrimary/primary', s.onPrimary, s.primary),
  ('onSecondary/secondary', s.onSecondary, s.secondary),
  ('onError/error', s.onError, s.error),
  (
    'onPrimaryContainer/primaryContainer',
    s.onPrimaryContainer,
    s.primaryContainer,
  ),
  ('primary/surface', s.primary, s.surface),
  ('primary/primaryContainer', s.primary, s.primaryContainer),
  ('error/surface', s.error, s.surface),
  for (final (name, bg) in [
    ('dialog', s.surfaceContainerHigh),
    ('dial', s.surfaceContainerHighest),
  ]) ...[
    ('onSurface/$name', s.onSurface, bg),
    ('onSurfaceVariant/$name', s.onSurfaceVariant, bg),
    ('primary/$name', s.primary, bg),
    ('error/$name', s.error, bg),
  ],
  ('active', status.active.fg, status.active.bg),
  ('expiringSoon', status.expiringSoon.fg, status.expiringSoon.bg),
  ('expired', status.expired.fg, status.expired.bg),
  ('none', status.none.fg, status.none.bg),
];

void main() {
  final modes = {
    'light': (lightColorScheme, StatusColors.light),
    'dark': (darkColorScheme, StatusColors.dark),
  };

  test('contrast helper matches known WCAG ratios', () {
    expect(
      contrast(const Color(0xFF000000), const Color(0xFFFFFFFF)),
      closeTo(21, 0.01),
    );
    expect(
      contrast(const Color(0xFFFFFFFF), const Color(0xFFFFFFFF)),
      closeTo(1, 0.001),
    );
    expect(
      contrast(const Color(0xFF767676), const Color(0xFFFFFFFF)),
      closeTo(4.54, 0.02),
    );
  });

  for (final MapEntry(key: mode, value: (scheme, status)) in modes.entries) {
    test('$mode: every text pair is at least 4.5:1', () {
      for (final (name, fg, bg) in textPairs(scheme, status)) {
        expect(
          contrast(fg, bg),
          greaterThanOrEqualTo(4.5),
          reason: '$mode $name = ${contrast(fg, bg).toStringAsFixed(2)}',
        );
      }
    });

    test('$mode: control outline is at least 3:1 on surface and cards', () {
      for (final bg in [scheme.surface, scheme.surfaceContainerLowest]) {
        expect(
          contrast(scheme.outline, bg),
          greaterThanOrEqualTo(3),
          reason: '$mode outline on $bg',
        );
      }
    });
  }

  for (final brightness in Brightness.values) {
    test('${brightness.name}: bottom bar labels are at least 4.5:1', () {
      final bar = buildTheme(brightness).navigationBarTheme;
      for (final states in [
        <WidgetState>{},
        {WidgetState.selected},
      ]) {
        final fg = bar.labelTextStyle!.resolve(states)!.color!;
        expect(
          contrast(fg, bar.backgroundColor!),
          greaterThanOrEqualTo(4.5),
          reason: '$states = ${contrast(fg, bar.backgroundColor!)}',
        );
      }
    });
  }

  group('dark dialogs and sheets', () {
    const s = darkColorScheme;

    test('stand apart from the page', () {
      expect(s.surfaceContainerHigh, isNot(s.surface));
      expect(s.surfaceContainerHighest, isNot(s.surfaceContainerHigh));
    });

    test('the border is at least 3:1 on the dialog and the dimmed card', () {
      final dimmedCard = Color.alphaBlend(s.scrim, s.surfaceContainerLowest);
      for (final bg in [s.surfaceContainerHigh, dimmedCard]) {
        expect(
          contrast(s.outline, bg),
          greaterThanOrEqualTo(3),
          reason: 'outline on $bg = ${contrast(s.outline, bg)}',
        );
      }
    });
  });
}
