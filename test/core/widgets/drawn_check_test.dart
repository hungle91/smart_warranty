import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/widgets/drawn_check.dart';

Future<void> pumpIt(WidgetTester tester, {bool reduce = false}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: child!,
        ),
        home: const Scaffold(body: Center(child: DrawnCheck())),
      ),
    );

void main() {
  final icon = find.byIcon(AppIcons.checkCircle);
  final drawing = find.descendant(
    of: find.byType(DrawnCheck),
    matching: find.byType(CustomPaint),
  );

  testWidgets('draws itself in 600 ms, then stops', (tester) async {
    await pumpIt(tester);
    expect(drawing, findsOneWidget);
    expect(icon, findsNothing);
    expect(tester.getSize(find.byType(DrawnCheck)), const Size(72, 72));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 320));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('Reduce motion fades in a still icon in 100 ms', (tester) async {
    await pumpIt(tester, reduce: true);
    expect(icon, findsOneWidget);
    expect(drawing, findsNothing);
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.hasRunningAnimations, isFalse);
    final fade = tester.widget<FadeTransition>(
      find.ancestor(of: icon, matching: find.byType(FadeTransition)).first,
    );
    expect(fade.opacity.value, 1);
  });
}
