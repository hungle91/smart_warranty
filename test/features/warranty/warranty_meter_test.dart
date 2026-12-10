import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/features/warranty/domain/warranty_status.dart';
import 'package:smart_warranty/features/warranty/presentation/warranty_meter.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  final shown = ValueNotifier<Widget?>(null);
  final theme = buildTheme(Brightness.light);

  Widget meter(int daysLeft) => WarrantyMeter(
    info: WarrantyInfo(
      status: WarrantyStatus.active,
      end: DateTime.utc(2027, 1, 1),
      daysLeft: daysLeft,
    ),
    purchaseDate: DateTime.utc(2026, 1, 1),
    locale: 'en',
  );

  Future<void> pumpMeter(WidgetTester tester, Widget? child) async {
    shown.value = child;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: shown,
            builder: (_, child, _) => child ?? const SizedBox(),
          ),
        ),
      ),
    );
  }

  double value(WidgetTester tester) => tester
      .widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator))
      .value!;

  testWidgets('sweeps from empty when first shown', (tester) async {
    await pumpMeter(tester, meter(200));
    expect(value(tester), 0);
    await tester.pumpAndSettle();
    expect(value(tester), closeTo(200 / 365, 1e-9));
  });

  testWidgets('a rebuild with the same numbers does not move', (tester) async {
    await pumpMeter(tester, meter(200));
    await tester.pumpAndSettle();
    await pumpMeter(tester, meter(200));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('shown again on the same route, it does not replay', (
    tester,
  ) async {
    await pumpMeter(tester, meter(200));
    await tester.pumpAndSettle();
    await pumpMeter(tester, null);
    await pumpMeter(tester, meter(200));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a new end date slides from the old value', (tester) async {
    await pumpMeter(tester, meter(200));
    await tester.pumpAndSettle();
    await pumpMeter(tester, meter(100));
    expect(value(tester), closeTo(200 / 365, 1e-9));
    await tester.pumpAndSettle();
    expect(value(tester), closeTo(100 / 365, 1e-9));
  });
}
