import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/widgets/confetti_burst.dart';

Future<void> pumpIt(
  WidgetTester tester, {
  bool reduce = false,
  VoidCallback? onTap,
}) => tester.pumpWidget(
  MaterialApp(
    theme: buildTheme(Brightness.light),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
      child: child!,
    ),
    home: Scaffold(
      body: Stack(
        children: [
          Center(
            child: TextButton(onPressed: onTap, child: const Text('Under')),
          ),
          Positioned.fill(child: ConfettiBurst(random: Random(1))),
        ],
      ),
    ),
  ),
);

void main() {
  final drawing = find.descendant(
    of: find.byType(ConfettiBurst),
    matching: find.byType(CustomPaint),
  );

  testWidgets('bursts once for 1200 ms, then draws nothing', (tester) async {
    await pumpIt(tester);
    expect(drawing, findsOneWidget);
    expect(tester.getSize(drawing), tester.getSize(find.byType(Stack).first));
    await tester.pump(const Duration(milliseconds: 1100));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump();
    expect(drawing, findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('taps go through to what is under it', (tester) async {
    var taps = 0;
    await pumpIt(tester, onTap: () => taps++);
    await tester.tap(find.text('Under'), warnIfMissed: false);
    expect(taps, 1);
  });

  testWidgets('Reduce motion draws nothing', (tester) async {
    await pumpIt(tester, reduce: true);
    expect(drawing, findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
