import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/core/widgets/delayed_progress.dart';

Future<void> pumpIt(WidgetTester tester, {bool reduce = false}) =>
    tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: child!,
        ),
        home: const Scaffold(body: DelayedProgress()),
      ),
    );

void main() {
  final spinner = find.byType(CircularProgressIndicator);

  testWidgets('no spinner before 300 ms, one after', (tester) async {
    await pumpIt(tester);
    expect(spinner, findsNothing);
    await tester.pump(const Duration(milliseconds: 299));
    expect(spinner, findsNothing);
    await tester.pump(const Duration(milliseconds: 2));
    expect(spinner, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 120));
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      1,
    );
  });

  testWidgets('removed before 300 ms leaves no pending timer', (tester) async {
    await pumpIt(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    expect(spinner, findsNothing);
  });
}
