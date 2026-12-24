import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/router.dart';
import 'package:smart_warranty/app/theme/motion.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/application/home_query.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/items/domain/item_health.dart';
import 'package:smart_warranty/features/items/domain/item_query.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/presentation/home_filter_bar.dart';
import 'package:smart_warranty/features/items/presentation/home_overview.dart';
import 'package:smart_warranty/features/items/application/item_form_state.dart';
import 'package:smart_warranty/features/items/presentation/item_card.dart';
import 'package:smart_warranty/features/items/presentation/missing_info.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';
import 'package:smart_warranty/features/warranty/presentation/warranty_ring.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';
import '../../support/golden.dart' show loadAppFonts;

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
    bool comfort = false,
    Size size = const Size(800, 2400),
    List<Override> extra = const [],
    Map<String, Set<AttachmentKind>> files = const {},
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeItemRepo(items: list ?? items)..fileKinds.addAll(files);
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
      ...extra,
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp.router(
          theme: buildTheme(Brightness.light, comfort: comfort),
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

  Finder row(String id) => find.byKey(ValueKey(id));
  Finder card() => find.byType(OverviewCard);

  /// The status chips sit after category, room and sort, off a narrow row.
  Future<void> tapChip(WidgetTester tester, String label) async {
    final chip = find.widgetWithText(ChoiceChip, label);
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
  }

  Finder legend(String label) =>
      find.descendant(of: card(), matching: find.text(label));

  /// The count shown on the tile (or row) with this label.
  String legendCount(WidgetTester tester, String label) {
    final target = find.ancestor(
      of: legend(label),
      matching: find.byType(InkWell),
    );
    return tester
        .widgetList<Text>(
          find.descendant(of: target.first, matching: find.byType(Text)),
        )
        .map((t) => t.data!)
        .firstWhere((t) => t != label);
  }

  group('overview card', () {
    testWidgets('shows the scope line, a small ring and the counts', (
      tester,
    ) async {
      await pumpHome(tester);
      expect(find.text('2/3 đồ có hạn còn bảo hành'), findsOneWidget);
      expect(tester.getSize(find.byType(WarrantyRing)).height, 48);
      expect(legendCount(tester, 'Còn dài hạn'), '1');
      expect(legendCount(tester, 'Sắp hết'), '1');
      expect(legendCount(tester, 'Đã hết'), '1');
    });

    testWidgets('leaves the total value to the reports tab', (tester) async {
      await pumpHome(tester);
      expect(find.textContaining('Tổng giá trị'), findsNothing);
      expect(find.textContaining('Báo cáo ›'), findsNothing);
    });

    testWidgets('tapping "Còn dài hạn" lists exactly those items', (
      tester,
    ) async {
      await pumpHome(tester);
      await tester.tap(legend('Còn dài hạn'));
      await tester.pumpAndSettle();
      expect(repo.queries.last.status, StatusFilter.active);
      expect(row('c'), findsOneWidget);
      expect(row('a'), findsNothing);
      expect(row('b'), findsNothing);
    });

    testWidgets('a tile and its chip share one filter', (tester) async {
      await pumpHome(tester);
      ChoiceChip chip(String label) =>
          tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label));

      await tester.tap(legend('Còn dài hạn'));
      await tester.pumpAndSettle();
      expect(chip('Còn dài hạn').selected, isTrue);

      await tapChip(tester, 'Sắp hết');
      expect(repo.queries.last.status, StatusFilter.expiringSoon);
      final material = tester.widget<Material>(
        find
            .ancestor(of: legend('Sắp hết'), matching: find.byType(Material))
            .first,
      );
      expect(material.color, isNot(Colors.transparent));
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

    testWidgets('stays visible with a status filter, the tapped tile marked', (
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

    testWidgets('tapping the marked tile again shows everything', (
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

    testWidgets('switching tiles replaces the status', (tester) async {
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

    testWidgets('drops the ring when no item has a warranty date', (
      tester,
    ) async {
      await pumpHome(tester, list: [item('d', 'Điện thoại')]);
      expect(find.byType(WarrantyRing), findsNothing);
      expect(legend('Còn dài hạn'), findsNothing);
      expect(find.text('Mọi bảo hành của bạn trong một chỗ'), findsOneWidget);
      expect(find.textContaining('đồ có hạn'), findsNothing);
    });

    group('counts expiring soon as in warranty, like Reports (#90)', () {
      final mix = [
        for (var i = 0; i < 4; i++)
          item('a$i', 'Dài hạn $i', end: DateTime.utc(2028, 1, 1)),
        for (var i = 0; i < 3; i++)
          item('s$i', 'Sắp hết $i', end: DateTime.utc(2026, 6, 25)),
        for (var i = 0; i < 2; i++)
          item('x$i', 'Đã hết $i', end: DateTime.utc(2026, 1, 1)),
        item('n', 'Không hạn'),
      ];

      testWidgets('scope line and tiles agree on 7 of 9', (tester) async {
        await pumpHome(tester, list: mix);
        expect(find.text('7/9 đồ có hạn còn bảo hành'), findsOneWidget);
        expect(find.text('Mọi bảo hành của bạn trong một chỗ'), findsNothing);
        expect(legendCount(tester, 'Còn dài hạn'), '4');
        expect(legendCount(tester, 'Sắp hết'), '3');
        expect(legendCount(tester, 'Đã hết'), '2');
      });

      testWidgets('the screen reader hears the same numbers', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpHome(tester, list: mix);
        expect(
          find.bySemanticsLabel(
            '78% đồ có hạn còn bảo hành, 7 trên 9: '
            '4 còn dài hạn, 3 sắp hết, 2 đã hết',
          ),
          findsOneWidget,
        );
        handle.dispose();
      });

      testWidgets('the scope line stays in Comfort View', (tester) async {
        await pumpHome(tester, list: mix, comfort: true);
        expect(find.text('7/9 đồ có hạn còn bảo hành'), findsOneWidget);
      });
    });

    testWidgets('is not shown without any item', (tester) async {
      await pumpHome(tester, list: const []);
      expect(card(), findsNothing);
    });

    testWidgets('large text turns the tiles into rows that still fit', (
      tester,
    ) async {
      await pumpHome(tester, textScale: 2);
      final active = tester.getRect(legend('Còn dài hạn'));
      final soon = tester.getRect(legend('Sắp hết'));
      expect(soon.top, greaterThan(active.bottom));
      expect(legendCount(tester, 'Sắp hết'), '1');
      expect(tester.takeException(), isNull);
    });

    testWidgets('Comfort View uses rows too', (tester) async {
      // The app scales the text by 1.3 in Comfort View; this harness does not.
      await pumpHome(tester, comfort: true, textScale: 1.3);
      final active = tester.getRect(legend('Còn dài hạn'));
      final soon = tester.getRect(legend('Sắp hết'));
      expect(soon.top, greaterThan(active.bottom));
    });

    testWidgets('reads out in full to a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHome(tester);
      expect(
        find.bySemanticsLabel(
          '67% đồ có hạn còn bảo hành, 2 trên 3: '
          '1 còn dài hạn, 1 sắp hết, 1 đã hết',
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Sắp hết: 1, nhấn để lọc'), findsOneWidget);
      expect(
        tester
            .getSemantics(find.text('2/3 đồ có hạn còn bảo hành'))
            .flagsCollection
            .isHeader,
        isTrue,
      );
      handle.dispose();
    });
  });

  group('expiry groups', () {
    final mixed = [
      item('o', 'Hết lâu', end: DateTime.utc(2026, 1, 1)),
      item('c', 'Quạt', end: DateTime.utc(2028, 1, 1)),
      item('n', 'Không hạn'),
      item('r', 'Vừa hết', end: DateTime.utc(2026, 6, 1)),
      item('a', 'Tủ lạnh', end: DateTime.utc(2026, 6, 25)),
    ];
    Finder header(String title) => find.byWidgetPredicate(
      (w) =>
          w is Semantics &&
          w.properties.header == true &&
          w.child is Text &&
          (w.child! as Text).data == title,
    );

    testWidgets('one list, each item once, under its group heading', (
      tester,
    ) async {
      await pumpHome(tester, list: mixed);
      for (final id in ['o', 'c', 'n', 'r', 'a']) {
        expect(row(id), findsOneWidget);
      }
      double top(Finder f) => tester.getTopLeft(f).dy;
      final order = [
        header('Cần chú ý'),
        row('a'),
        row('r'),
        header('Còn dài hạn'),
        row('c'),
        header('Chưa có thông tin'),
        row('n'),
        header('Đã hết'),
        row('o'),
      ];
      for (var i = 1; i < order.length; i++) {
        expect(top(order[i]), greaterThan(top(order[i - 1])), reason: '$i');
      }
    });

    testWidgets('a group without items has no heading', (tester) async {
      await pumpHome(
        tester,
        list: [
          item('c', 'Quạt', end: DateTime.utc(2028, 1, 1)),
          item('n', 'Không hạn'),
        ],
      );
      expect(header('Còn dài hạn'), findsOneWidget);
      expect(header('Cần chú ý'), findsNothing);
    });

    testWidgets('a single group needs no heading', (tester) async {
      await pumpHome(tester, list: mixed);
      await tapChip(tester, 'Còn dài hạn');
      expect(row('c'), findsOneWidget);
      expect(header('Còn dài hạn'), findsNothing);
    });

    testWidgets('expired items split into recent and older', (tester) async {
      await pumpHome(tester, list: mixed);
      await tapChip(tester, 'Đã hết');
      expect(header('Cần chú ý'), findsOneWidget);
      expect(header('Đã hết'), findsOneWidget);
    });

    testWidgets('another sort order has no headings', (tester) async {
      await pumpHome(tester, list: mixed, saved: {'sort_mode': 'name'});
      expect(header('Cần chú ý'), findsNothing);
      expect(header('Đã hết'), findsNothing);
    });

    testWidgets('the headings are headings for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHome(tester, list: mixed);
      expect(
        tester
            .getSemantics(
              find.descendant(
                of: header('Cần chú ý'),
                matching: find.text('Cần chú ý'),
              ),
            )
            .flagsCollection
            .isHeader,
        isTrue,
      );
      handle.dispose();
    });
  });

  group('completeness', () {
    const both = {AttachmentKind.receipt, AttachmentKind.photo};

    testWidgets('the row says how complete the records are and filters by '
        'what is missing', (tester) async {
      await pumpHome(tester, files: const {'a': both, 'b': both, 'c': both});
      expect(find.text('Hồ sơ đầy đủ 75%'), findsOne);
      expect(find.text('1 món thiếu bảo hành'), findsOne);
      await tester.tap(find.textContaining('Hồ sơ đầy đủ'));
      await tester.pumpAndSettle();
      expect(repo.queries.last.missing, MissingInfo.warranty);
      expect(row('d'), findsOneWidget);
      expect(row('a'), findsNothing);
      expect(card(), findsNothing);
      expect(find.widgetWithText(FilterChip, 'Thiếu bảo hành'), findsOne);
    });

    testWidgets('the row leaves once nothing is missing, serials aside', (
      tester,
    ) async {
      await pumpHome(tester, list: [items.first], files: const {'a': both});
      expect(card(), findsOneWidget);
      expect(find.textContaining('Hồ sơ đầy đủ'), findsNothing);
    });

    testWidgets('the chip offers every missing detail with its count', (
      tester,
    ) async {
      await pumpHome(tester, files: const {'a': both});
      await tester.tap(find.widgetWithText(FilterChip, 'Còn thiếu'));
      await tester.pumpAndSettle();
      expect(find.text('Thiếu bảo hành · 1'), findsOneWidget);
      expect(find.text('Thiếu ảnh · 3'), findsOneWidget);
      expect(find.text('Thiếu số serial · 4'), findsOneWidget);
      await tester.tap(find.text('Thiếu hóa đơn · 3'));
      await tester.pumpAndSettle();
      expect(repo.queries.last.missing, MissingInfo.receipt);
      expect(row('a'), findsNothing);

      await tester.tap(find.widgetWithText(FilterChip, 'Thiếu hóa đơn'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tất cả'));
      await tester.pumpAndSettle();
      expect(repo.queries.last.missing, isNull);
      expect(row('a'), findsOneWidget);
    });

    testWidgets('an item of that list opens its form at the missing detail', (
      tester,
    ) async {
      await pumpHome(tester);
      await tester.tap(find.widgetWithText(FilterChip, 'Còn thiếu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thiếu hóa đơn · 4'));
      await tester.pumpAndSettle();
      await tester.tap(row('a'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<ItemFormPage>(find.byType(ItemFormPage)).focus,
        ItemField.attachments,
      );
      expect(tester.takeException(), isNull);
    });

    test('a missing warranty starts at the purchase date', () {
      final bare = item('d', 'Điện thoại');
      expect(
        missingInfoField(bare, MissingInfo.warranty),
        ItemField.purchaseDate,
      );
      expect(
        missingInfoField(
          bare.copyWith(purchaseDate: DateTime.utc(2026)),
          MissingInfo.warranty,
        ),
        ItemField.warrantyMonths,
      );
      expect(missingInfoField(bare, MissingInfo.serial), ItemField.serial);
    });
  });

  group('at 360 x 803 dp (#92)', () {
    setUpAll(loadAppFonts);
    const phone = Size(360, 803);
    final many = [
      for (var i = 0; i < 6; i++)
        item('a$i', 'Dài hạn $i', end: DateTime.utc(2028, 1, 1 + i)),
      for (var i = 0; i < 2; i++)
        item('s$i', 'Sắp hết $i', end: DateTime.utc(2026, 6, 20 + i)),
      for (var i = 0; i < 8; i++)
        item('x$i', 'Đã hết $i', end: DateTime.utc(2025, 1, 1 + i)),
    ];

    bool onScreen(WidgetTester tester, Finder f) {
      final bar = tester.getTopLeft(find.byType(NavigationBar)).dy;
      final rect = tester.getRect(f);
      return rect.top >= 0 && rect.bottom <= bar;
    }

    testWidgets('an item card shows on the first screen', (tester) async {
      await pumpHome(tester, list: many, size: phone);
      expect(onScreen(tester, find.byType(ItemCard).first), isTrue);
      // 176 for the overview itself, 56 for the completeness row (#277).
      expect(tester.getSize(card()).height, lessThanOrEqualTo(232));
    });

    testWidgets('a tile with nothing to show cannot empty the list', (
      tester,
    ) async {
      await pumpHome(
        tester,
        list: [item('c', 'Quạt', end: DateTime.utc(2028, 1, 1))],
        size: phone,
      );
      await tester.tap(legend('Đã hết'));
      await tester.pumpAndSettle();
      expect(repo.queries.last.status, StatusFilter.all);
      expect(card(), findsOneWidget);
    });

    testWidgets('a tile with nothing to show is disabled for TalkBack', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpHome(
        tester,
        list: [item('c', 'Quạt', end: DateTime.utc(2028, 1, 1))],
        size: phone,
      );
      String enabled(String label) => tester
          .getSemantics(find.bySemanticsLabel(label))
          .flagsCollection
          .isEnabled
          .name;
      expect(enabled('Đã hết: 0, nhấn để lọc'), 'isFalse');
      expect(enabled('Còn dài hạn: 1, nhấn để lọc'), 'isTrue');
      handle.dispose();
    });

    testWidgets('a tile brings the filtered results into view', (tester) async {
      await pumpHome(tester, list: many, size: phone);
      await tester.tap(legend('Đã hết'));
      await tester.pumpAndSettle();
      expect(onScreen(tester, find.byType(HomeFilterChips)), isTrue);
      expect(onScreen(tester, row('x7')), isTrue);
      final chip = tester.getRect(find.widgetWithText(ChoiceChip, 'Đã hết'));
      expect(chip.right, lessThanOrEqualTo(phone.width));
    });
  });

  group('overview hides and shows', () {
    /// Below 1 while the card fades in or out.
    double cardOpacity(WidgetTester tester) => tester
        .widgetList<FadeTransition>(
          find.ancestor(of: card(), matching: find.byType(FadeTransition)),
        )
        .fold(1.0, (o, f) => o * f.opacity.value);

    Future<void> search(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(SearchBar), text);
      await tester.pump(searchDebounce);
      await tester.pump();
      await tester.pump(Motion.base ~/ 2);
    }

    testWidgets('a search fades the card out instead of dropping it', (
      tester,
    ) async {
      await pumpHome(tester);
      await search(tester, 'quạt');
      expect(card(), findsOneWidget);
      expect(cardOpacity(tester), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(card(), findsNothing);
    });

    testWidgets('a first letter with no match fades it out too', (
      tester,
    ) async {
      await pumpHome(tester);
      await search(tester, 'zzz');
      expect(card(), findsOneWidget);
      expect(cardOpacity(tester), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(card(), findsNothing);
      expect(find.byType(HomeFilterChips), findsOneWidget);
    });

    testWidgets('clearing the search fades it back in', (tester) async {
      await pumpHome(tester);
      await search(tester, 'quạt');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Xóa tìm kiếm'));
      await tester.pump();
      await tester.pump(Motion.base ~/ 2);
      expect(cardOpacity(tester), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(cardOpacity(tester), 1);
    });

    testWidgets('clearing a search that found nothing fades it in too', (
      tester,
    ) async {
      await pumpHome(tester);
      await search(tester, 'zzz');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Xóa tìm kiếm'));
      await tester.pump();
      await tester.pump();
      await tester.pump(Motion.base ~/ 2);
      expect(card(), findsOneWidget);
      expect(cardOpacity(tester), inExclusiveRange(0, 1));
    });

    testWidgets('a summary that arrives after the list shows at once', (
      tester,
    ) async {
      final summaries = StreamController<ItemSummary>();
      addTearDown(summaries.close);
      await pumpHome(
        tester,
        extra: [summaryProvider.overrideWith((ref) => summaries.stream)],
      );
      expect(card(), findsNothing);
      summaries.add(
        const ItemSummary(total: 4, active: 1, expiringSoon: 1, expired: 1),
      );
      await tester.pump();
      await tester.pump();
      expect(card(), findsOneWidget);
      expect(cardOpacity(tester), 1);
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
      expect(find.text('Cần chú ý'), findsNothing);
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
