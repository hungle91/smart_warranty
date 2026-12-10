import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/core/widgets/count_up.dart';

Future<void> pumpIt(WidgetTester tester, int value, {bool reduce = false}) =>
    tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: child!,
        ),
        home: Scaffold(
          body: CountUp(value: value, format: (v) => '$v items'),
        ),
      ),
    );

void main() {
  testWidgets('counts up from 0 to the value, then stops', (tester) async {
    await pumpIt(tester, 40);
    expect(find.text('0 items'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('0 items'), findsNothing);
    expect(find.text('40 items'), findsNothing);
    await tester.pump(const Duration(milliseconds: 170));
    expect(find.text('40 items'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('Reduce motion shows the value at once', (tester) async {
    await pumpIt(tester, 40, reduce: true);
    expect(find.text('40 items'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('after the first count a new value shows at once', (
    tester,
  ) async {
    await pumpIt(tester, 40);
    await tester.pump(const Duration(milliseconds: 400));
    await pumpIt(tester, 40);
    expect(find.text('40 items'), findsOneWidget);
    await pumpIt(tester, 75);
    expect(find.text('75 items'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a value that changes mid-count shows at once', (tester) async {
    await pumpIt(tester, 40);
    await tester.pump(const Duration(milliseconds: 100));
    await pumpIt(tester, 75);
    expect(find.text('75 items'), findsOneWidget);
  });

  testWidgets('turning Reduce motion off later does not count again', (
    tester,
  ) async {
    await pumpIt(tester, 40, reduce: true);
    await pumpIt(tester, 40);
    expect(find.text('40 items'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('TalkBack reads only the final value', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpIt(tester, 40);
    expect(find.bySemanticsLabel('40 items'), findsOneWidget);
    expect(find.bySemanticsLabel('0 items'), findsNothing);
    handle.dispose();
  });
}
