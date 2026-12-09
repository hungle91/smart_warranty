import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/widgets/app_segmented_button.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    double scale = 1,
    ValueChanged<bool>? onChanged,
    bool value = false,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: AppSegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('One')),
            ButtonSegment(value: true, label: Text('Two')),
          ],
          selected: value,
          onChanged: onChanged ?? (_) {},
        ),
      ),
    ),
  );

  Axis direction(WidgetTester tester) => tester
      .widget<SegmentedButton<bool>>(find.byType(SegmentedButton<bool>))
      .direction;

  testWidgets('side by side at normal text', (tester) async {
    await pump(tester);
    expect(direction(tester), Axis.horizontal);
  });

  testWidgets('stacked at large text', (tester) async {
    await pump(tester, scale: 2);
    expect(direction(tester), Axis.vertical);
  });

  testWidgets('fills the width and reports a pick', (tester) async {
    bool? picked;
    await pump(tester, onChanged: (v) => picked = v);
    expect(
      tester.getSize(find.byType(SegmentedButton<bool>)).width,
      tester.getSize(find.byType(Scaffold)).width,
    );
    await tester.tap(find.text('Two'));
    expect(picked, isTrue);
  });
}
