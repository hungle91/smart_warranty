import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/reports/domain/report.dart';
import 'package:smart_warranty/features/reports/presentation/reports_page.dart';
import 'package:smart_warranty/features/reports/providers.dart';

class _FakeReports implements ReportRepository {
  _FakeReports(this.snapshot);

  final ReportSnapshot snapshot;

  @override
  Stream<ReportSnapshot> watch({required DateTime today}) =>
      Stream.value(snapshot);
}

ReportSnapshot _snapshot({
  int itemCount = 3,
  int activeCount = 2,
  List<CurrencyTotal> totals = const [],
  int peak = 4,
}) => ReportSnapshot(
  itemCount: itemCount,
  activeCount: activeCount,
  totals: totals,
  months: [
    for (var k = 0; k < 12; k++)
      MonthCount(2026 + (5 + k) ~/ 12, (5 + k) % 12 + 1, k == 2 ? peak : 0),
  ],
);

Future<void> _pump(WidgetTester tester, ReportSnapshot snapshot) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        reportRepositoryProvider.overrideWithValue(_FakeReports(snapshot)),
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 6, 15)),
      ],
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ReportsPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('no priced item asks for a purchase price', (tester) async {
    await _pump(tester, _snapshot());
    expect(
      find.text('Add a purchase price to see total value'),
      findsOneWidget,
    );
    expect(find.text('3 items · 2 under warranty'), findsOneWidget);
  });

  testWidgets('one big total per currency', (tester) async {
    await _pump(
      tester,
      _snapshot(
        totals: const [
          CurrencyTotal('VND', 1500000),
          CurrencyTotal('USD', 2500),
        ],
      ),
    );
    expect(find.textContaining('1,500,000'), findsOneWidget);
    expect(find.textContaining('25.00'), findsOneWidget);
    expect(find.text('Add a purchase price to see total value'), findsNothing);
  });

  testWidgets('timeline names the busiest month', (tester) async {
    await _pump(tester, _snapshot());
    expect(find.text('Peak: August, 4 items'), findsOneWidget);
  });

  testWidgets('timeline says so when nothing expires', (tester) async {
    await _pump(tester, _snapshot(peak: 0));
    expect(
      find.text('No warranties end in the next 12 months'),
      findsOneWidget,
    );
  });

  testWidgets('room card shows sample rooms with the v1.1 badge', (
    tester,
  ) async {
    await _pump(tester, _snapshot());
    expect(find.text('By room'), findsOneWidget);
    expect(find.text('From v1.1'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNWidgets(4));
  });

  testWidgets('table alternative has 12 month rows', (tester) async {
    await _pump(tester, _snapshot());
    await tester.scrollUntilVisible(
      find.text('Export insurance PDF report'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('View as table'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byType(DataTable),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final table = tester.widget<DataTable>(find.byType(DataTable));
    expect(table.rows.length, 12);
  });

  testWidgets('no items shows the shared empty state only', (tester) async {
    await _pump(tester, _snapshot(itemCount: 0, activeCount: 0));
    expect(find.text('Start with your most expensive item'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Warranties ending in the next 12 months'), findsNothing);
  });

  testWidgets('export button shows the PRO badge', (tester) async {
    await _pump(tester, _snapshot());
    await tester.scrollUntilVisible(
      find.text('Export insurance PDF report'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('PRO'), findsOneWidget);
  });

  testWidgets('a failing report shows an error with a retry', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          reportProvider.overrideWith((ref) {
            calls++;
            return Stream.error(StateError('db'));
          }),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ReportsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(calls, 2);
  });
}
