import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return ((la > lb ? la : lb) + 0.05) / ((la > lb ? lb : la) + 0.05);
}

Color sideOf(InputBorder? border) => border!.borderSide.color;

void main() {
  for (final brightness in Brightness.values) {
    group(brightness.name, () {
      final theme = buildTheme(brightness);
      final s = theme.colorScheme;
      final input = theme.inputDecorationTheme;

      test('fields are boxed, lighter than the page', () {
        expect(input.filled, isTrue);
        expect(
          WidgetStateProperty.resolveAs(input.fillColor!, const {}),
          s.surfaceContainerLowest,
        );
        expect(input.enabledBorder, isA<OutlineInputBorder>());
      });

      test('the border reaches 3:1 against the field, page and dialogs', () {
        final border = sideOf(input.enabledBorder);
        expect(contrast(border, s.surfaceContainerLowest), greaterThan(3));
        expect(contrast(border, s.surface), greaterThan(3));
        expect(contrast(border, s.surfaceContainerHigh), greaterThan(3));
      });

      test('focus and error borders', () {
        expect(sideOf(input.focusedBorder), s.primary);
        expect(input.focusedBorder!.borderSide.width, 2);
        expect(sideOf(input.errorBorder), s.error);
        expect(sideOf(input.focusedErrorBorder), s.error);
        expect(input.focusedErrorBorder!.borderSide.width, 2);
      });

      test('a disabled field looks locked', () {
        expect(
          WidgetStateProperty.resolveAs(input.fillColor!, const {
            WidgetState.disabled,
          }),
          s.surfaceContainer,
        );
        expect(sideOf(input.disabledBorder), s.outlineVariant);
      });
    });
  }
}
