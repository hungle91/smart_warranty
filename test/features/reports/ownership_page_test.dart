import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/application/home_query.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/reports/domain/ownership.dart';
import 'package:smart_warranty/features/reports/domain/report.dart';
import 'package:smart_warranty/features/reports/presentation/ownership_page.dart';
import 'package:smart_warranty/features/reports/providers.dart';

import '../../support/fakes.dart';
import '../../support/golden.dart';

class _Entitlement extends EntitlementNotifier {
  _Entitlement(this.value);

  final Entitlement value;

  @override
  Entitlement build() => value;
}

class _Reports implements ReportRepository {
  _Reports(this.owned);

  final List<OwnedItem> owned;

  @override
  Stream<ReportSnapshot> watch({
    required DateTime today,
    required String primaryCurrency,
  }) => Stream.value(
    ReportSnapshot(
      itemCount: owned.length,
      activeCount: 0,
      totals: const [],
      months: const [],
      owned: owned,
    ),
  );
}

final _owned = [
  OwnedItem(
    id: 'tv',
    name: 'Old TV',
    categoryId: 'sys_cat_television',
    price: const Money(100000, 'USD'),
    purchaseDate: DateTime.utc(2022, 6, 15),
    coverageEnd: DateTime.utc(2027),
    costs: [
      ServiceCost(
        date: DateTime.utc(2025, 3, 1),
        cost: const Money(60000, 'USD'),
        isRepair: true,
      ),
    ],
  ),
  OwnedItem(
    id: 'phone',
    name: 'Phone',
    categoryId: 'sys_cat_mobile',
    price: const Money(90000, 'USD'),
    purchaseDate: DateTime.utc(2025, 12, 15),
  ),
  const OwnedItem(id: 'desk', name: 'Desk', price: Money(2000000, 'VND')),
];

void main() {
  setUpAll(setUpGoldens);
  setUpAll(() => initializeDateFormatting());

  late FakeSettingsStore settings;

  Future<void> pump(
    WidgetTester tester, {
    List<OwnedItem>? owned,
    Entitlement entitlement = Entitlement.premium,
    Size size = const Size(420, 3000),
    double textScale = 1,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    settings = FakeSettingsStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          entitlementProvider.overrideWith(() => _Entitlement(entitlement)),
          primaryCurrencyProvider.overrideWithValue('USD'),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 6, 15)),
          settingsStoreProvider.overrideWithValue(settings),
          reportRepositoryProvider.overrideWithValue(_Reports(owned ?? _owned)),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          locale: locale,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const OwnershipPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('one currency at a time, items by cost per year', (tester) async {
    await pump(tester);
    expect(find.text(r'$2,500.00'), findsOneWidget);
    Finder row(String name) => find.widgetWithText(ListTile, name);
    expect(
      tester.getTopLeft(row('Phone')).dy,
      lessThan(tester.getTopLeft(row('Old TV')).dy),
    );
    expect(row('Desk'), findsNothing);
    expect(
      find.text('53% of the purchase value is still under warranty'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'VND'));
    await tester.pumpAndSettle();
    expect(row('Desk'), findsOneWidget);
    expect(row('Phone'), findsNothing);
    expect(
      find.text('1 item without a purchase date not estimated'),
      findsOneWidget,
    );
  });

  testWidgets('an item opens its money, and says when to weigh a new one', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Old TV'));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    Finder inSheet(String text) =>
        find.descendant(of: sheet, matching: find.textContaining(text));
    expect(inSheet('Purchase · 6/15/2022'), findsOneWidget);
    expect(inSheet('Repair · 3/1/2025'), findsOneWidget);
    expect(inSheet(r'$1,600.00'), findsOneWidget);
    expect(
      inSheet('Repairs have cost 60% of the purchase price.'),
      findsOneWidget,
    );
  });

  testWidgets('a chosen lifetime changes the estimate and is kept', (
    tester,
  ) async {
    await pump(tester, owned: [_owned[0]]);
    // 4 of 7 years used.
    expect(find.text(r'$428.57'), findsOneWidget);
    await tester.tap(find.text('Item lifetimes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 years'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('8 years').last);
    await tester.pumpAndSettle();
    expect(settings.written[ownershipLifetimesKey], contains('8'));
    expect(find.text(r'$500.00'), findsWidgets);
  });

  testWidgets('Free gets the paywall card and no numbers', (tester) async {
    await pump(tester, entitlement: Entitlement.free);
    expect(find.text('See Premium'), findsOneWidget);
    expect(find.text('Old TV'), findsNothing);
    expect(find.text(r'$2,500.00'), findsNothing);
  });

  testWidgets('nothing spent says what is missing', (tester) async {
    await pump(tester, owned: const []);
    expect(
      find.text('Add a purchase price to see total value'),
      findsOneWidget,
    );
  });

  testWidgets('fits a small phone at 200% text in every language', (
    tester,
  ) async {
    for (final locale in AppLocalizations.supportedLocales) {
      await pump(
        tester,
        size: const Size(360, 640),
        textScale: 2,
        locale: locale,
      );
      final scrollable = find.byType(Scrollable).first;
      for (var i = 0; i < 12; i++) {
        await tester.drag(scrollable, const Offset(0, -500));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull, reason: '$locale');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
