import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/core/widgets/form_widgets.dart';

Future<void> _pump(WidgetTester tester, double scale) async {
  final controller = TextEditingController();
  addTearDown(controller.dispose);
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: MoneyField(
          controller: controller,
          label: 'Price',
          currency: 'VND',
          onCurrencyChanged: (_) {},
          onChanged: (_) {},
          onBlur: () {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('stacks price and currency at 200% text', (tester) async {
    await _pump(tester, 2);
    final price = tester.getRect(find.byType(TextField));
    final currency = tester.getRect(
      find.byType(DropdownButtonFormField<String>),
    );
    expect(currency.top, greaterThanOrEqualTo(price.bottom));
    expect(currency.width, price.width);
  });

  testWidgets('keeps price and currency side by side at 100% text', (
    tester,
  ) async {
    await _pump(tester, 1);
    final price = tester.getRect(find.byType(TextField));
    final currency = tester.getRect(
      find.byType(DropdownButtonFormField<String>),
    );
    expect(currency.left, greaterThanOrEqualTo(price.right));
  });
}
