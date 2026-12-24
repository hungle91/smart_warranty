import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/core/widgets/form_widgets.dart';

Future<List<String>> _pump(
  WidgetTester tester,
  double scale, {
  bool fixedCurrency = false,
}) async {
  final picked = <String>[];
  final controller = TextEditingController();
  addTearDown(controller.dispose);
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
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
          onCurrencyChanged: fixedCurrency ? null : picked.add,
          onChanged: (_) {},
          onBlur: () {},
        ),
      ),
    ),
  );
  return picked;
}

final _currencyBox = find.ancestor(
  of: find.text('VND'),
  matching: find.byType(InputDecorator),
);

void main() {
  testWidgets('stacks price and currency at 200% text', (tester) async {
    await _pump(tester, 2);
    final price = tester.getRect(find.byType(TextField));
    final currency = tester.getRect(_currencyBox);
    expect(currency.top, greaterThanOrEqualTo(price.bottom));
    expect(currency.width, price.width);
  });

  testWidgets('keeps price and currency side by side at 100% text', (
    tester,
  ) async {
    await _pump(tester, 1);
    final price = tester.getRect(find.byType(TextField));
    final currency = tester.getRect(_currencyBox);
    expect(currency.left, greaterThanOrEqualTo(price.right));
    expect(currency.top, price.top);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('labels the currency box at ${scale}x text', (tester) async {
      await _pump(tester, scale);
      expect(find.text('Currency'), findsOneWidget);
      expect(
        tester.getSemantics(_currencyBox),
        matchesSemantics(
          label: 'Currency\nVND',
          isButton: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
        ),
      );
    });
  }

  testWidgets('picks a currency from the searchable sheet', (tester) async {
    final picked = await _pump(tester, 1);
    await tester.tap(_currencyBox);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'us');
    await tester.pumpAndSettle();
    await tester.tap(find.text('USD'));
    await tester.pumpAndSettle();
    expect(picked, ['USD']);
  });

  testWidgets('a fixed currency shows in the empty box, with no picker', (
    tester,
  ) async {
    await _pump(tester, 1, fixedCurrency: true);
    final shown = find.ancestor(
      of: find.text('VND'),
      matching: find.byType(AnimatedOpacity),
    );
    expect(tester.widget<AnimatedOpacity>(shown.first).opacity, 1);
    expect(find.text('Currency'), findsNothing);
  });
}
