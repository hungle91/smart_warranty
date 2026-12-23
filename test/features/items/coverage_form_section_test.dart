import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/features/items/domain/coverage.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/presentation/coverage_form_section.dart';

void main() {
  final purchase = DateTime.utc(2026, 6, 10);
  final warrantyEnd = DateTime.utc(2027, 6, 10);

  Future<List<Coverage> Function()> pump(
    WidgetTester tester, [
    List<Coverage> initial = const [],
  ]) async {
    var coverages = initial;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: buildTheme(Brightness.light),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) => CoverageFormSection(
                coverages: coverages,
                onChanged: (list) => setState(() => coverages = list),
                purchaseDate: purchase,
                warrantyEnd: warrantyEnd,
                today: DateTime.utc(2026, 6, 15),
                currency: 'USD',
                locale: 'en',
              ),
            ),
          ),
        ),
      ),
    );
    return () => coverages;
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  testWidgets('a return window counts its days from the purchase', (
    tester,
  ) async {
    final coverages = await pump(tester);
    await tap(tester, 'Add return window');
    await tap(tester, '7 days');
    await tap(tester, 'Save');

    expect(coverages(), [
      Coverage(
        id: '',
        kind: CoverageKind.returnWindow,
        start: purchase,
        end: DateTime.utc(2026, 6, 17),
      ),
    ]);
    expect(find.text('Until 6/17/2026'), findsOneWidget);
    // One return window per item.
    expect(find.text('Add return window'), findsNothing);
    expect(find.text('Add extended warranty'), findsOneWidget);
  });

  testWidgets('an extended warranty starts the day after the warranty', (
    tester,
  ) async {
    final coverages = await pump(tester);
    await tap(tester, 'Add extended warranty');
    await tester.enterText(find.byType(TextField).at(0), ' Care+ ');
    await tap(tester, '24 months');
    await tester.enterText(find.byType(TextField).at(1), 'Shop');
    await tester.enterText(find.byType(TextField).at(2), '49.5');
    await tap(tester, 'Save');

    expect(coverages(), [
      Coverage(
        id: '',
        kind: CoverageKind.extendedWarranty,
        label: 'Care+',
        start: DateTime.utc(2027, 6, 11),
        end: DateTime.utc(2029, 6, 11),
        provider: 'Shop',
        cost: const Money(4950, 'USD'),
      ),
    ]);
    expect(find.text('Care+'), findsOneWidget);
    expect(find.text('6/11/2027 – 6/11/2029'), findsOneWidget);
  });

  testWidgets('saving without an end date is refused', (tester) async {
    final coverages = await pump(tester);
    await tap(tester, 'Add extended warranty');
    await tap(tester, 'Save');

    expect(find.text('Pick an end date'), findsOneWidget);
    expect(coverages(), isEmpty);
  });

  testWidgets('a cost that is not a number is refused', (tester) async {
    final coverages = await pump(tester);
    await tap(tester, 'Add extended warranty');
    await tap(tester, '12 months');
    await tester.enterText(find.byType(TextField).at(2), '1.2.3,4,');
    await tap(tester, 'Save');

    expect(find.text('Enter a valid amount'), findsOneWidget);
    expect(coverages(), isEmpty);
  });

  testWidgets('editing keeps the id and Delete drops the coverage', (
    tester,
  ) async {
    final stored = Coverage(
      id: 'c1',
      kind: CoverageKind.returnWindow,
      start: purchase,
      end: DateTime.utc(2026, 6, 17),
    );
    final coverages = await pump(tester, [stored]);
    await tap(tester, 'Return window');
    await tap(tester, '30 days');
    await tap(tester, 'Save');
    expect(coverages(), [stored.copyWith(end: DateTime.utc(2026, 7, 10))]);

    await tap(tester, 'Return window');
    await tap(tester, 'Delete');
    expect(coverages(), isEmpty);
    expect(find.text('Add return window'), findsOneWidget);
  });

  testWidgets('a full list offers no more', (tester) async {
    final one = Coverage(
      id: '',
      kind: CoverageKind.extendedWarranty,
      start: purchase,
      end: warrantyEnd,
    );
    await pump(tester, List.filled(maxCoveragesPerItem, one));
    expect(find.text('Add extended warranty'), findsNothing);
    expect(find.text('Add return window'), findsNothing);
  });
}
