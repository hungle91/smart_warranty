import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/router.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_query.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/presentation/home_overview.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';
import 'package:smart_warranty/features/warranty/presentation/warranty_ring.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';

Item item(
  String id,
  String name, {
  DateTime? end,
  int? price,
  String currency = 'VND',
}) => Item(
  id: id,
  name: name,
  warranty: end == null ? null : WarrantyUntil(end),
  price: price == null ? null : Money(price, currency),
);

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeItemRepo repo;
  late FakeSettingsStore settings;

  final items = [
    item('a', 'Tủ lạnh', end: DateTime.utc(2026, 6, 25), price: 14990000),
    item('b', 'Máy giặt', end: DateTime.utc(2026, 3, 1), price: 43410000),
    item('c', 'Quạt', end: DateTime.utc(2028, 1, 1)),
    item('d', 'Điện thoại', price: 1000, currency: 'USD'),
  ];

  Future<void> pumpHome(
    WidgetTester tester, {
    List<Item>? list,
    Map<String, String> saved = const {},
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeItemRepo(items: list ?? items);
    settings = FakeSettingsStore();
    final overrides = <Override>[
      settingsStoreProvider.overrideWithValue(settings),
      ...FakeAttachmentBackend().overrides,
      itemRepositoryProvider.overrideWithValue(repo),
      draftStoreProvider.overrideWithValue(FakeDraftStore()),
      classifierRepositoryProvider.overrideWith(
        (ref, kind) => FakeClassifierRepo(const <Classifier>[]),
      ),
      initialSettingsProvider.overrideWithValue({'currency': 'VND', ...saved}),
      clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 9)),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp.router(
          theme: buildTheme(Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: createRouter(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  ItemQuery lastQuery() => repo.queries.lastWhere((q) => q.limit == null);

  Finder row(String id) => find.byKey(ValueKey(id));
  Finder sectionTitle() => find.descendant(
    of: find.byType(AttentionSection),
    matching: find.text('Cần chú ý'),
  );

  Finder attentionRow(String id) => find.byKey(ValueKey('attention-$id'));

  Finder card() => find.byType(OverviewCard);
  Finder legend(String label) =>
      find.descendant(of: card(), matching: find.text(label));
  String legendCount(WidgetTester tester, String label) {
    final row = find.ancestor(of: legend(label), matching: find.byType(Row));
    return tester
        .widgetList<Text>(
          find.descendant(of: row.first, matching: find.byType(Text)),
        )
        .last
        .data!;
  }

  group('overview card', () {
    testWidgets('shows the ring, the counts and the total value', (
      tester,
    ) async {
      await pumpHome(tester);
      expect(find.text('Tổng quan bảo hành'), findsOneWidget);
      expect(find.text('33%'), findsOneWidget);
      expect(legendCount(tester, 'Còn bảo hành'), '1');
      expect(legendCount(tester, 'Sắp hết'), '1');
      expect(legendCount(tester, 'Đã hết'), '1');
      expect(find.textContaining('4 đồ vật'), findsOneWidget);
      expect(find.textContaining('Tổng giá trị 58,4 tr ₫'), findsOneWidget);
      expect(find.textContaining('+ 1 tiền tệ khác'), findsOneWidget);
    });

    testWidgets('omit the other-currency note when there is none', (
      tester,
    ) async {
      await pumpHome(tester, list: [items[0]]);
      expect(find.textContaining('15 tr ₫'), findsOneWidget);
      expect(find.textContaining('tiền tệ khác'), findsNothing);
    });

    testWidgets('tapping "Còn bảo hành" lists exactly those items', (
      tester,
    ) async {
      await pumpHome(tester);
      await tester.tap(legend('Còn bảo hành'));
      await tester.pumpAndSettle();
      expect(repo.queries.last.status, StatusFilter.active);
      expect(row('c'), findsOneWidget);
      expect(row('a'), findsNothing);
      expect(row('b'), findsNothing);
    });

    testWidgets('tapping "Sắp hết" lists exactly those items', (tester) async {
      await pumpHome(tester);
      await tester.tap(legend('Sắp hết'));
      await tester.pumpAndSettle();
      expect(repo.queries.last.status, StatusFilter.expiringSoon);
      expect(row('a'), findsOneWidget);
      expect(row('b'), findsNothing);
      expect(row('c'), findsNothing);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Sắp hết'))
            .selected,
        isTrue,
      );
    });

    testWidgets('tapping "Đã hết" lists the expired ones', (tester) async {
      await pumpHome(tester);
      await tester.tap(legend('Đã hết'));
      await tester.pumpAndSettle();
      expect(row('b'), findsOneWidget);
      expect(row('a'), findsNothing);
    });

    testWidgets('stays visible with a status filter, the tapped row marked', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpHome(tester);
      await tester.tap(legend('Đã hết'));
      await tester.pumpAndSettle();
      expect(card(), findsOneWidget);
      final selected = tester.getSemantics(
        find.bySemanticsLabel('Đã hết: 1, nhấn để lọc'),
      );
      expect(selected.flagsCollection.isSelected.name, "isTrue");
      final other = tester.getSemantics(
        find.bySemanticsLabel('Sắp hết: 1, nhấn để lọc'),
      );
      expect(other.flagsCollection.isSelected.name, isNot("isTrue"));
      handle.dispose();
    });

    testWidgets('tapping the marked row again shows everything', (
      tester,
    ) async {
      await pumpHome(tester);
      await tester.tap(legend('Sắp hết'));
      await tester.pumpAndSettle();
      expect(row('c'), findsNothing);

      await tester.tap(legend('Sắp hết'));
      await tester.pumpAndSettle();
      expect(repo.queries.last.status, StatusFilter.all);
      expect(row('c'), findsOneWidget);
    });

    testWidgets('switching rows replaces the status', (tester) async {
      await pumpHome(tester);
      await tester.tap(legend('Sắp hết'));
      await tester.pumpAndSettle();
      await tester.tap(legend('Đã hết'));
      await tester.pumpAndSettle();
      expect(repo.queries.last.status, StatusFilter.expired);
      expect(row('b'), findsOneWidget);
      expect(row('a'), findsNothing);
    });

    testWidgets('is hidden while searching and back once cleared', (
      tester,
    ) async {
      await pumpHome(tester);
      await tester.enterText(find.byType(SearchBar), 'quạt');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(card(), findsNothing);

      await tester.tap(find.byTooltip('Xóa tìm kiếm'));
      await tester.pumpAndSettle();
      expect(card(), findsOneWidget);
    });

    testWidgets('the attention section gives way to a status filter', (
      tester,
    ) async {
      await pumpHome(tester);
      expect(sectionTitle(), findsOneWidget);
      await tester.tap(legend('Đã hết'));
      await tester.pumpAndSettle();
      expect(sectionTitle(), findsNothing);
    });

    testWidgets('"Báo cáo" opens the reports tab', (tester) async {
      await pumpHome(tester);
      await tester.tap(find.text('Báo cáo ›'));
      await tester.pumpAndSettle();
      expect(card(), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('says so when no item has a price', (tester) async {
      await pumpHome(
        tester,
        list: [item('c', 'Quạt', end: DateTime.utc(2028, 1, 1))],
      );
      expect(find.textContaining('Chưa có giá'), findsOneWidget);
      expect(find.textContaining('0 ₫'), findsNothing);
    });

    testWidgets('says so too when only other currencies have prices', (
      tester,
    ) async {
      await pumpHome(
        tester,
        list: [item('d', 'Điện thoại', price: 1000, currency: 'USD')],
      );
      expect(find.textContaining('Chưa có giá'), findsOneWidget);
      expect(find.textContaining('+ 1 tiền tệ khác'), findsOneWidget);
    });

    testWidgets('drops the ring when no item has a warranty date', (
      tester,
    ) async {
      await pumpHome(tester, list: [item('d', 'Điện thoại')]);
      expect(find.byType(WarrantyRing), findsNothing);
      expect(find.text('Còn bảo hành'), findsNothing);
      expect(find.textContaining('1 đồ vật'), findsOneWidget);
    });

    testWidgets('is not shown without any item', (tester) async {
      await pumpHome(tester, list: const []);
      expect(card(), findsNothing);
    });

    testWidgets('stacks and still fits at a large text size', (tester) async {
      await pumpHome(tester, textScale: 2);
      expect(find.text('Tổng quan bảo hành'), findsOneWidget);
      expect(legend('Sắp hết'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reads out in full to a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHome(tester);
      expect(
        find.bySemanticsLabel(
          '33% đồ còn bảo hành: 1 còn hạn, 1 sắp hết, 1 đã hết',
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Sắp hết: 1, nhấn để lọc'), findsOneWidget);
      handle.dispose();
    });
  });

  group('needs attention', () {
    testWidgets('lists the items expiring soon or just expired', (
      tester,
    ) async {
      await pumpHome(
        tester,
        list: [
          item('a', 'Tủ lạnh', end: DateTime.utc(2026, 6, 25)),
          item('r', 'Vừa hết', end: DateTime.utc(2026, 6, 1)),
          item('o', 'Hết lâu', end: DateTime.utc(2026, 1, 1)),
          item('c', 'Quạt', end: DateTime.utc(2028, 1, 1)),
        ],
      );
      expect(sectionTitle(), findsOneWidget);
      expect(attentionRow('r'), findsOneWidget);
      expect(attentionRow('a'), findsOneWidget);
      expect(attentionRow('o'), findsNothing);
      expect(attentionRow('c'), findsNothing);
      expect(
        tester.getTopLeft(attentionRow('a')).dy,
        lessThan(tester.getTopLeft(attentionRow('r')).dy),
      );
    });

    testWidgets('shows at most three', (tester) async {
      await pumpHome(
        tester,
        list: [
          for (var i = 1; i <= 5; i++)
            item('s$i', 'Đồ $i', end: DateTime.utc(2026, 6, 15 + i)),
        ],
      );
      expect(
        find.byWidgetPredicate((w) => w.key.toString().contains('attention-')),
        findsNWidgets(3),
      );
      expect(attentionRow('s1'), findsOneWidget);
      expect(attentionRow('s4'), findsNothing);
    });

    testWidgets('is absent when nothing needs attention', (tester) async {
      await pumpHome(
        tester,
        list: [item('c', 'Quạt', end: DateTime.utc(2028, 1, 1))],
      );
      expect(sectionTitle(), findsNothing);
      expect(find.text('Xem tất cả'), findsNothing);
    });

    testWidgets('"Xem tất cả" lists them in the order of the preview', (
      tester,
    ) async {
      await pumpHome(
        tester,
        saved: {'sort_mode': 'name'},
        list: [
          item('a', 'Zeta', end: DateTime.utc(2026, 6, 25)),
          item('r', 'Alpha', end: DateTime.utc(2026, 6, 1)),
          item('s', 'Mid', end: DateTime.utc(2026, 6, 18)),
        ],
      );
      await tester.tap(find.text('Xem tất cả'));
      await tester.pumpAndSettle();
      expect(lastQuery().sort, SortMode.expiry);
      expect(
        tester.getTopLeft(row('s')).dy,
        lessThan(tester.getTopLeft(row('a')).dy),
      );
      expect(
        tester.getTopLeft(row('a')).dy,
        lessThan(tester.getTopLeft(row('r')).dy),
      );

      await tester.tap(find.widgetWithText(ChoiceChip, 'Tất cả'));
      await tester.pumpAndSettle();
      expect(lastQuery().sort, SortMode.name);
      expect(settings.written, isEmpty);
    });

    testWidgets('"Xem tất cả" filters to the same items', (tester) async {
      await pumpHome(tester);
      await tester.tap(find.text('Xem tất cả'));
      await tester.pumpAndSettle();
      expect(repo.queries.last.status, StatusFilter.attention);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Cần chú ý'))
            .selected,
        isTrue,
      );
      expect(row('a'), findsOneWidget);
      expect(row('b'), findsNothing);
    });

    testWidgets('has a heading for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHome(tester);
      expect(
        tester.getSemantics(sectionTitle()).flagsCollection.isHeader,
        isTrue,
      );
      handle.dispose();
    });
  });

  group('threshold', () {
    Future<void> setThreshold(WidgetTester tester, String days) async {
      await tester.tap(find.text('Cài đặt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ngưỡng "Sắp hết"'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, days));
      await tester.pumpAndSettle();
    }

    testWidgets('shows the current value in the settings', (tester) async {
      await pumpHome(tester);
      await tester.tap(find.text('Cài đặt'));
      await tester.pumpAndSettle();
      expect(find.text('30 ngày'), findsOneWidget);
    });

    testWidgets('changing it updates the counts, chips and badges at once', (
      tester,
    ) async {
      await pumpHome(tester);
      expect(legendCount(tester, 'Sắp hết'), '1');

      await setThreshold(tester, '7 ngày');
      expect(settings.written['expiring_soon_days'], '7');
      expect(find.text('7 ngày'), findsOneWidget);

      await tester.tap(find.text('Trang chủ'));
      await tester.pumpAndSettle();
      expect(legendCount(tester, 'Sắp hết'), '0');
      expect(repo.queries.last.expiringSoonDays, 7);
      expect(sectionTitle(), findsNothing);
    });

    testWidgets('a wider threshold brings more items in', (tester) async {
      await pumpHome(
        tester,
        list: [item('x', 'Máy lạnh', end: DateTime.utc(2026, 7, 20))],
      );
      expect(legendCount(tester, 'Sắp hết'), '0');
      await setThreshold(tester, '60 ngày');
      await tester.tap(find.text('Trang chủ'));
      await tester.pumpAndSettle();
      expect(legendCount(tester, 'Sắp hết'), '1');
    });

    testWidgets('an unusual saved value stays selectable in the sheet', (
      tester,
    ) async {
      await pumpHome(tester, saved: {'expiring_soon_days': '45'});
      await tester.tap(find.text('Cài đặt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ngưỡng "Sắp hết"'));
      await tester.pumpAndSettle();
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, '45 ngày'),
      );
      expect(chip.selected, isTrue);
    });

    testWidgets('the saved value is used on the next start', (tester) async {
      await pumpHome(tester, saved: {'expiring_soon_days': '14'});
      expect(repo.queries.last.expiringSoonDays, 14);
      await tester.tap(find.text('Cài đặt'));
      await tester.pumpAndSettle();
      expect(find.text('14 ngày'), findsOneWidget);
    });
  });
}
