import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/widgets/press_scale.dart';

void main() {
  var taps = 0;

  Future<void> pumpIt(
    WidgetTester tester, {
    bool reduce = false,
    bool enabled = true,
  }) {
    taps = 0;
    return tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: child!,
        ),
        home: Scaffold(
          body: Center(
            child: PressScale(
              enabled: enabled,
              child: FilledButton(
                onPressed: enabled ? () => taps++ : null,
                child: const Text('Go'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double scale(WidgetTester tester) =>
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

  testWidgets('shrinks while pressed and comes back on release', (
    tester,
  ) async {
    await pumpIt(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Go')),
    );
    await tester.pump();
    expect(scale(tester), 0.95);
    await gesture.up();
    await tester.pump();
    expect(scale(tester), 1);
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('a cancelled press comes back', (tester) async {
    await pumpIt(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Go')),
    );
    await tester.pump();
    await gesture.cancel();
    await tester.pump();
    expect(scale(tester), 1);
  });

  testWidgets('quick taps in a row all reach the button', (tester) async {
    await pumpIt(tester);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('Go'));
      await tester.pump(const Duration(milliseconds: 30));
    }
    await tester.pumpAndSettle();
    expect(taps, 5);
  });

  testWidgets('a disabled button does not shrink', (tester) async {
    await pumpIt(tester, enabled: false);
    await tester.startGesture(tester.getCenter(find.text('Go')));
    await tester.pump();
    expect(scale(tester), 1);
  });

  testWidgets('Reduce motion does not shrink', (tester) async {
    await pumpIt(tester, reduce: true);
    await tester.startGesture(tester.getCenter(find.text('Go')));
    await tester.pump();
    expect(scale(tester), 1);
  });
}
