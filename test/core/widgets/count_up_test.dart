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

  testWidgets('the same value again does not replay', (tester) async {
    await pumpIt(tester, 40);
    await tester.pumpAndSettle();
    await pumpIt(tester, 40);
    expect(find.text('40 items'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a new value counts from the old one', (tester) async {
    await pumpIt(tester, 40);
    await tester.pumpAndSettle();
    await pumpIt(tester, 80);
    expect(find.text('40 items'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 150));
    final shown = tester.widget<Text>(find.byType(Text)).data!;
    expect(int.parse(shown.split(' ').first), inExclusiveRange(40, 80));
    await tester.pumpAndSettle();
    expect(find.text('80 items'), findsOneWidget);
  });

  testWidgets('Reduce motion shows a new value at once', (tester) async {
    await pumpIt(tester, 40, reduce: true);
    await pumpIt(tester, 80, reduce: true);
    expect(find.text('80 items'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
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
