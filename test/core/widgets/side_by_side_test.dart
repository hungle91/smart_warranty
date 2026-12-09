import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/core/widgets/side_by_side.dart';

void main() {
  Future<void> pump(WidgetTester tester, double scale) => tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: const Scaffold(
        body: SideBySide(
          gap: 8,
          children: [
            Text('A', key: Key('a')),
            Text('B', key: Key('b')),
          ],
        ),
      ),
    ),
  );

  testWidgets('one row at normal text', (tester) async {
    await pump(tester, 1);
    expect(
      tester.getTopLeft(find.byKey(const Key('a'))).dy,
      tester.getTopLeft(find.byKey(const Key('b'))).dy,
    );
  });

  testWidgets('one under the other at large text', (tester) async {
    await pump(tester, 2);
    expect(
      tester.getTopLeft(find.byKey(const Key('b'))).dy,
      greaterThan(tester.getTopLeft(find.byKey(const Key('a'))).dy),
    );
  });
}
