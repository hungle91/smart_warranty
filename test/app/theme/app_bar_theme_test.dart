import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';

Material appBarMaterial(WidgetTester tester) => tester.widget<Material>(
  find.descendant(of: find.byType(AppBar), matching: find.byType(Material)),
);

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('${brightness.name}: scrolled AppBar stays neutral', (
      tester,
    ) async {
      final theme = buildTheme(brightness);
      final s = theme.colorScheme;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            appBar: AppBar(title: const Text('t')),
            body: ListView(
              children: [for (var i = 0; i < 50; i++) Text('row $i')],
            ),
          ),
        ),
      );
      expect(appBarMaterial(tester).color, s.surface);

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      final scrolled = appBarMaterial(tester);
      expect(scrolled.color, s.surfaceContainer);
      expect(
        scrolled.surfaceTintColor ?? Colors.transparent,
        Colors.transparent,
      );
    });
  }
}
