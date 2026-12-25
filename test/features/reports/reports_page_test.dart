import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
import 'package:smart_warranty/features/reports/presentation/reports_page.dart';
import 'package:smart_warranty/features/reports/providers.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';

class _FakeReports implements ReportRepository {
  _FakeReports(this.snapshot);

  ReportSnapshot snapshot;

  @override
  Stream<ReportSnapshot> watch({
    required DateTime today,
    required String primaryCurrency,
  }) => Stream.value(snapshot);
}

class _Entitlement extends EntitlementNotifier {
  _Entitlement(this.value);

  final Entitlement value;

  @override
  Entitlement build() => value;
}

GroupTotal _g(String? id, int minor, {String currency = 'VND', int n = 1}) =>
    GroupTotal(id: id, name: id, currency: currency, minor: minor, count: n);

ReportSnapshot _snapshot({
  int itemCount = 3,
  int activeCount = 2,
  List<CurrencyTotal> totals = const [],
  int peak = 4,
  List<GroupTotal> rooms = const [],
  List<GroupTotal> categories = const [],
  List<OwnedItem> owned = const [],
}) => ReportSnapshot(
  itemCount: itemCount,
  activeCount: activeCount,
  totals: totals,
  rooms: rooms,
  categories: categories,
  owned: owned,
  months: [
    for (var k = 0; k < 12; k++)
      MonthCount(2026 + (5 + k) ~/ 12, (5 + k) % 12 + 1, k == 2 ? peak : 0),
  ],
);

Future<void> _pump(
  WidgetTester tester,
  ReportSnapshot snapshot, {
  Entitlement entitlement = Entitlement.free,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  bool settle = true,
  bool reduceMotion = false,
  _FakeReports? reports,
  DateTime Function()? now,
  ValueListenable<bool>? tabActive,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        entitlementProvider.overrideWith(() => _Entitlement(entitlement)),
        primaryCurrencyProvider.overrideWithValue('VND'),
        reportRepositoryProvider.overrideWithValue(
          reports ?? _FakeReports(snapshot),
        ),
        clockProvider.overrideWithValue(now ?? () => DateTime.utc(2026, 6, 15)),
      ],
      child: MaterialApp(
        theme: buildTheme(brightness),
        locale: const Locale('en'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
          ),
          child: child!,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // The same wrapping FadingBranches gives an inactive tab.
        home: ValueListenableBuilder(
          valueListenable: tabActive ?? const AlwaysStoppedAnimation(true),
          builder: (_, on, child) => Offstage(
            offstage: !on,
            child: TickerMode(enabled: on, child: child!),
          ),
          child: const ReportsPage(),
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

void main() {
  testWidgets('no priced item asks for a purchase price', (tester) async {
    await _pump(tester, _snapshot());
    expect(
      find.text('Add a purchase price to see total value'),
      findsOneWidget,
    );
    expect(find.text('3 items · '), findsOneWidget);
    expect(find.text('2 under warranty'), findsOneWidget);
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

  testWidgets('totals and counts count up from 0 on first open', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      _snapshot(totals: const [CurrencyTotal('VND', 1500000)]),
      settle: false,
    );
    expect(find.text('0 items · '), findsOneWidget);
    expect(find.textContaining('1,500,000'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('1,500,000')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.textContaining('1,500,000'), findsOneWidget);
    expect(find.text('3 items · '), findsOneWidget);
    expect(find.text('2 under warranty'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Reduce motion shows the final totals at once', (tester) async {
    await _pump(
      tester,
      _snapshot(totals: const [CurrencyTotal('VND', 1500000)]),
      settle: false,
      reduceMotion: true,
    );
    expect(find.textContaining('1,500,000'), findsOneWidget);
    expect(find.text('2 under warranty'), findsOneWidget);
  });

  testWidgets('a reload does not replay and counts from the old total', (
    tester,
  ) async {
    final reports = _FakeReports(
      _snapshot(totals: const [CurrencyTotal('VND', 1500000)]),
    );
    var now = DateTime.utc(2026, 6, 15);
    await _pump(tester, reports.snapshot, reports: reports, now: () => now);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ReportsPage)),
    );

    now = DateTime.utc(2026, 6, 16);
    container.invalidate(todayProvider);
    await tester.pump();
    expect(find.textContaining('1,500,000'), findsOneWidget);
    await tester.pumpAndSettle();

    reports.snapshot = _snapshot(totals: const [CurrencyTotal('VND', 2500000)]);
    now = DateTime.utc(2026, 6, 17);
    container.invalidate(todayProvider);
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('1,500,000'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.textContaining('2,500,000'), findsOneWidget);
  });

  testWidgets(
    'returning to the tab does not replay, new data counts from old',
    (tester) async {
      final reports = _FakeReports(
        _snapshot(totals: const [CurrencyTotal('VND', 1500000)]),
      );
      final active = ValueNotifier(true);
      addTearDown(active.dispose);
      var now = DateTime.utc(2026, 6, 15);
      await _pump(
        tester,
        reports.snapshot,
        reports: reports,
        now: () => now,
        tabActive: active,
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ReportsPage)),
      );

      active.value = false;
      await tester.pumpAndSettle();
      active.value = true;
      await tester.pump();
      expect(find.textContaining('1,500,000'), findsOneWidget);

      active.value = false;
      await tester.pump();
      reports.snapshot = _snapshot(
        totals: const [CurrencyTotal('VND', 2500000)],
      );
      now = DateTime.utc(2026, 6, 16);
      container.invalidate(todayProvider);
      await tester.pumpAndSettle();
      active.value = true;
      await tester.pump();
      expect(find.text('0 items · '), findsNothing);
      await tester.pumpAndSettle();
      expect(find.textContaining('2,500,000'), findsOneWidget);
    },
  );

  testWidgets('scrolling away and back does not replay', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(
      tester,
      _snapshot(totals: const [CurrencyTotal('VND', 1500000)]),
      textScale: 2,
    );
    final scrollable = find.byType(Scrollable).first;
    await tester.drag(scrollable, const Offset(0, -3000));
    await tester.pumpAndSettle();
    await tester.drag(scrollable, const Offset(0, 3000));
    await tester.pump();
    expect(find.textContaining('1,500,000'), findsOneWidget);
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

  testWidgets('Free sees a locked sample with PRO and a paywall button', (
    tester,
  ) async {
    await _pump(tester, _snapshot(rooms: [_g('secret', 123456789)]));
    expect(find.text('By room'), findsOneWidget);
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text('By room'),
          matching: find.byType(Card),
        ),
        matching: find.text('PRO'),
      ),
      findsOneWidget,
    );
    expect(
      find.text('See what each room is worth with Premium'),
      findsOneWidget,
    );
    expect(find.text('See Premium'), findsOneWidget);
    expect(find.text('secret'), findsNothing);
    expect(find.byType(SegmentedButton<ClassifierKind>), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    for (final brightness in Brightness.values) {
      testWidgets('locked text and button sit below the sample at ${scale}x, '
          '${brightness.name}', (tester) async {
        tester.view.physicalSize = const Size(400, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await _pump(
          tester,
          _snapshot(rooms: [_g('secret', 123456789)]),
          textScale: scale,
          brightness: brightness,
        );
        final sample = tester.getRect(find.byType(ImageFiltered));
        final label = tester.getRect(
          find.text('See what each room is worth with Premium'),
        );
        final button = tester.getRect(find.text('See Premium'));
        expect(label.top, greaterThanOrEqualTo(sample.bottom));
        expect(button.top, greaterThanOrEqualTo(label.bottom));
      });
    }
  }

  testWidgets('Premium sees real rooms, top five, rest, unassigned last', (
    tester,
  ) async {
    await _pump(
      tester,
      _snapshot(
        rooms: [
          for (var i = 1; i <= 7; i++) _g('Room $i', i * 1000000),
          _g(null, 500000, n: 2),
          _g('Abroad', 9900, currency: 'USD', n: 3),
        ],
      ),
      entitlement: Entitlement.premium,
    );
    expect(find.text('PRO'), findsNothing);
    expect(find.text('Room 7'), findsOneWidget);
    expect(find.text('Room 3'), findsOneWidget);
    expect(find.text('Room 2'), findsNothing);
    expect(find.text('Other (2)'), findsOneWidget);
    expect(find.text('No room'), findsOneWidget);
    expect(
      find.text('3 items in other currencies not included'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^No room: .*500,000.*, 2 items$')),
      findsOneWidget,
    );
    final labels = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data)
        .toList();
    expect(labels.indexOf('Room 7'), lessThan(labels.indexOf('Room 6')));
    expect(labels.indexOf('Other (2)'), lessThan(labels.indexOf('No room')));
  });

  testWidgets('Premium switches to categories', (tester) async {
    await _pump(
      tester,
      _snapshot(rooms: [_g('Kitchen', 100)], categories: [_g(null, 100)]),
      entitlement: Entitlement.premium,
    );
    expect(find.text('Kitchen'), findsOneWidget);
    await tester.tap(find.text('Category'));
    await tester.pumpAndSettle();
    expect(find.text('By category'), findsOneWidget);
    expect(find.text('Uncategorized'), findsOneWidget);
    expect(find.text('Kitchen'), findsNothing);
  });

  testWidgets('Premium with no priced item asks for a price', (tester) async {
    await _pump(tester, _snapshot(), entitlement: Entitlement.premium);
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text('By room'),
          matching: find.byType(Card),
        ),
        matching: find.text('Add a purchase price to see total value'),
      ),
      findsOneWidget,
    );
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
    expect(find.byType(DataTable), findsNothing);
    expect(
      find.descendant(
        of: find.byType(ExpansionTile),
        matching: find.byType(MergeSemantics),
      ),
      findsNWidgets(12),
    );
  });

  testWidgets('the timeline title is a heading', (tester) async {
    await _pump(tester, _snapshot());
    await tester.scrollUntilVisible(
      find.text('Export insurance PDF report'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.ancestor(
        of: find.text('Warranties ending in the next 12 months'),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.header == true,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the table fits at 200% on a narrow screen', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(tester, _snapshot(), textScale: 2);
    await tester.scrollUntilVisible(
      find.text('View as table'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('View as table'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View as table'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('no items says what the reports need', (tester) async {
    await _pump(tester, _snapshot(itemCount: 0, activeCount: 0));
    expect(find.text('No report data yet'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Add item'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Warranties ending in the next 12 months'), findsNothing);
  });

  testWidgets('the export button has the PRO badge for Free only', (
    tester,
  ) async {
    await _pump(tester, _snapshot(), entitlement: Entitlement.premium);
    await tester.scrollUntilVisible(
      find.text('Export insurance PDF report'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('PRO'), findsNothing);
  });

  testWidgets('Free sees the PRO badge on the export button', (tester) async {
    await _pump(tester, _snapshot(), entitlement: Entitlement.free);
    await tester.scrollUntilVisible(
      find.text('Export insurance PDF report'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(
        of: find.byType(FilledButton),
        matching: find.text('PRO'),
      ),
      findsOneWidget,
    );
  });

  final owned = [
    OwnedItem(
      id: 'a',
      name: 'A',
      price: const Money(1500000, 'VND'),
      purchaseDate: DateTime.utc(2025),
    ),
  ];

  testWidgets('too little data, no cost of ownership card', (tester) async {
    const undated = OwnedItem(id: 'a', name: 'A', price: Money(1, 'VND'));
    await _pump(
      tester,
      _snapshot(owned: const [undated]),
      entitlement: Entitlement.premium,
    );
    expect(find.text('Cost of ownership'), findsNothing);
  });

  testWidgets('Premium sees what was spent and can open the details', (
    tester,
  ) async {
    await _pump(
      tester,
      _snapshot(owned: owned),
      entitlement: Entitlement.premium,
    );
    expect(find.text('Cost of ownership'), findsOneWidget);
    expect(find.textContaining('1,500,000'), findsOneWidget);
    expect(find.text('See details'), findsOneWidget);
  });

  testWidgets('Free sees the cost of ownership card locked', (tester) async {
    await _pump(tester, _snapshot(owned: owned));
    expect(
      find.text('See what your things really cost with Premium'),
      findsOneWidget,
    );
    expect(find.text('See details'), findsNothing);
    expect(find.textContaining('1,500,000'), findsNothing);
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

  testWidgets('breakdown amounts stay on one line at 360 dp and 200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(
      tester,
      _snapshot(
        totals: const [CurrencyTotal('VND', 1499000000)],
        rooms: [_g('Phòng khách và bếp', 1499000000)],
      ),
      entitlement: Entitlement.premium,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    for (final e in find.textContaining('₫').evaluate()) {
      final box = e.renderObject! as RenderParagraph;
      final lines = box.getBoxesForSelection(
        TextSelection(
          baseOffset: 0,
          extentOffset: box.text.toPlainText().length,
        ),
      );
      expect(
        lines.map((b) => b.top).toSet(),
        hasLength(1),
        reason: box.text.toPlainText(),
      );
    }
  });
}
