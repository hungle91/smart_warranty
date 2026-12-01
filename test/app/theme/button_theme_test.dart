import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/spacing.dart';

Future<void> pump(WidgetTester tester, Widget button, {bool comfort = false}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light, comfort: comfort),
        home: Scaffold(body: Center(child: button)),
      ),
    );

double radiusOf(WidgetTester tester) {
  final material = tester.widget<Material>(
    find.descendant(
      of: find.bySubtype<ButtonStyleButton>(),
      matching: find.byType(Material),
    ),
  );
  final shape = material.shape! as RoundedRectangleBorder;
  return (shape.borderRadius as BorderRadius).topLeft.x;
}

void main() {
  final buttons = <String, Widget Function(ButtonStyle?)>{
    'filled': (s) =>
        FilledButton(style: s, onPressed: () {}, child: const Text('Go')),
    'outlined': (s) =>
        OutlinedButton(style: s, onPressed: () {}, child: const Text('Go')),
  };

  for (final MapEntry(key: name, value: make) in buttons.entries) {
    testWidgets('$name button in content is 48 dp with radius 12', (t) async {
      await pump(t, make(null));
      expect(t.getSize(find.bySubtype<ButtonStyleButton>()).height, 48);
      expect(radiusOf(t), Radii.md);
    });

    testWidgets('$name button keeps a 56 dp target in Comfort View', (t) async {
      await pump(t, make(null), comfort: true);
      expect(
        t.getSize(find.bySubtype<ButtonStyleButton>()).height,
        greaterThanOrEqualTo(56),
      );
    });

    testWidgets('$name main action is 56 dp with radius 16', (t) async {
      await pump(t, make(primaryActionStyle));
      expect(t.getSize(find.bySubtype<ButtonStyleButton>()).height, 56);
      expect(radiusOf(t), Radii.lg);
    });
  }
}
