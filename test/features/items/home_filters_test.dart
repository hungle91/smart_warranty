import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/router.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/household/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_query.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier_choice.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/presentation/home_filter_bar.dart';
import 'package:smart_warranty/features/items/presentation/home_overview.dart';
import 'package:smart_warranty/features/items/presentation/item_card.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';

const kitchen = Classifier(
  id: 'sys_room_kitchen',
  name: null,
  iconKey: 'cookingPot',
  isSystem: true,
  isHidden: false,
  sortOrder: 0,
);
const living = Classifier(
  id: 'sys_room_living',
  name: null,
  iconKey: 'couch',
  isSystem: true,
  isHidden: false,
  sortOrder: 1,
);

Item item(
  String id,
  String name, {
  String? room,
  String? brand,
  DateTime? end,
  String? responsible,
}) => Item(
  id: id,
  name: name,
  roomId: room,
  responsibleMemberId: responsible,
  brand: brand,
  warranty: end == null ? null : WarrantyUntil(end),
);

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeItemRepo repo;
  late FakeSettingsStore settings;
  late FakeMemberRepo members;

  final items = [
    item(
      'a',
      'Tủ lạnh',
      room: 'sys_room_kitchen',
      brand: 'LG',
      end: DateTime.utc(2026, 6, 25),
      responsible: 'm0',
    ),
    item(
      'b',
      'Máy giặt',
      room: 'sys_room_living',
      brand: 'Samsung',
      end: DateTime.utc(2026, 3, 1),
    ),
    item('c', 'Quạt', end: DateTime.utc(2028, 1, 1)),
  ];

  Future<void> pumpHome(
    WidgetTester tester, {
    List<Item>? list,
    Map<String, String> saved = const {},
    String locale = 'vi',
    Brightness brightness = Brightness.light,
    double textScale = 1,
    List<String> household = const [],
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeItemRepo(items: list ?? items);
    settings = FakeSettingsStore();
    members = FakeMemberRepo();
    for (final name in household) {
      await members.create(name, null);
    }
    final overrides = <Override>[
      settingsStoreProvider.overrideWithValue(settings),
      ...FakeAttachmentBackend().overrides,
      itemRepositoryProvider.overrideWithValue(repo),
      memberRepositoryProvider.overrideWithValue(members),
      draftStoreProvider.overrideWithValue(FakeDraftStore()),
      classifierRepositoryProvider.overrideWith(
        (ref, kind) => FakeClassifierRepo(
          kind == ClassifierKind.room ? const [kitchen, living] : const [],
        ),
      ),
      initialSettingsProvider.overrideWithValue(saved),
      clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 9)),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp.router(
          theme: buildTheme(brightness),
          locale: Locale(locale),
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

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(SearchBar), text);
    await tester.pump(searchDebounce + const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
  }

  ItemQuery lastQuery() => repo.queries.last;

  Finder row(String id) => find.byKey(ValueKey(id));

  Finder chip(String label) => find.widgetWithText(ChoiceChip, label);

  /// The status chips sit after category, room and sort, off a narrow row.
  Future<void> tapChip(WidgetTester tester, String label) async {
    await tester.ensureVisible(chip(label));
    await tester.pumpAndSettle();
    await tester.tap(chip(label));
    await tester.pumpAndSettle();
  }

  group('search', () {
    testWidgets('is debounced, then filters the list', (tester) async {
      await pumpHome(tester);
      await tester.enterText(find.byType(SearchBar), 'quạt');
      await tester.pump(const Duration(milliseconds: 100));
      expect(lastQuery().text, '');
      expect(row('a'), findsOneWidget);

      await tester.pump(searchDebounce);
      await tester.pumpAndSettle();
      expect(lastQuery().text, 'quạt');
      expect(row('c'), findsOneWidget);
      expect(row('a'), findsNothing);
    });

    testWidgets('finds by brand without accents', (tester) async {
      await pumpHome(tester);
      await search(tester, 'samsung');
      expect(row('b'), findsOneWidget);
      expect(row('c'), findsNothing);
    });

    testWidgets('the clear button empties the search', (tester) async {
      await pumpHome(tester);
      await search(tester, 'quạt');
      await tester.tap(find.byTooltip('Xóa tìm kiếm'));
      await tester.pumpAndSettle();
      expect(lastQuery().text, '');
      expect(row('a'), findsOneWidget);
      expect(find.byTooltip('Xóa tìm kiếm'), findsNothing);
    });
  });

  group('filters', () {
    testWidgets('a status chip gives a light haptic', (tester) async {
      final haptics = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpHome(tester);
      await tapChip(tester, 'Sắp hết');
      expect(haptics, ['HapticFeedbackType.lightImpact']);
    });

    testWidgets('status chips narrow the list', (tester) async {
      await pumpHome(tester);
      await tapChip(tester, 'Sắp hết');
      expect(lastQuery().status, StatusFilter.expiringSoon);
      expect(row('a'), findsOneWidget);
      expect(row('b'), findsNothing);

      await tapChip(tester, 'Đã hết');
      expect(row('b'), findsOneWidget);
      expect(row('a'), findsNothing);
    });

    testWidgets('tapping the chosen status chip shows everything again', (
      tester,
    ) async {
      await pumpHome(tester);
      await tapChip(tester, 'Đã hết');
      expect(row('c'), findsNothing);

      await tapChip(tester, 'Đã hết');
      expect(lastQuery().status, StatusFilter.all);
      expect(tester.widget<ChoiceChip>(chip('Đã hết')).selected, isFalse);
      expect(row('c'), findsOneWidget);
      expect(chip('Tất cả'), findsNothing);
    });

    testWidgets('category, room and sort come before the status chips', (
      tester,
    ) async {
      await pumpHome(tester);
      double start(Finder f) => tester.getTopLeft(f).dx;
      final category = start(find.widgetWithText(FilterChip, 'Danh mục'));
      final room = start(find.widgetWithText(FilterChip, 'Phòng'));
      final sort = start(find.byTooltip('Sắp xếp'));
      expect(category, lessThan(room));
      expect(room, lessThan(sort));
      expect(sort, lessThan(start(chip('Còn dài hạn'))));
    });

    testWidgets('the status uses the saved threshold', (tester) async {
      await pumpHome(tester, saved: {'expiring_soon_days': '5'});
      expect(lastQuery().expiringSoonDays, 5);
    });

    testWidgets('a room can be chosen from the sheet and cleared again', (
      tester,
    ) async {
      await pumpHome(tester);
      await tester.ensureVisible(find.widgetWithText(FilterChip, 'Phòng'));
      await tester.tap(find.widgetWithText(FilterChip, 'Phòng'));
      await tester.pumpAndSettle();
      expect(find.text('Tạo mới'), findsNothing);
      expect(find.text('Tất cả'), findsWidgets);

      await tester.tap(find.text('Bếp'));
      await tester.pumpAndSettle();
      expect(lastQuery().room, ClassifierChoice.only('sys_room_kitchen'));
      expect(find.widgetWithText(FilterChip, 'Bếp'), findsOneWidget);
      expect(row('b'), findsNothing);

      await tester.ensureVisible(find.widgetWithText(FilterChip, 'Bếp'));
      await tester.tap(find.widgetWithText(FilterChip, 'Bếp'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(ListTile),
          matching: find.text('Tất cả'),
        ),
      );
      await tester.pumpAndSettle();
      expect(lastQuery().room.narrows, isFalse);
      expect(row('b'), findsOneWidget);
    });

    testWidgets('"not classified" filters items without a room', (
      tester,
    ) async {
      await pumpHome(tester);
      await tester.ensureVisible(find.widgetWithText(FilterChip, 'Phòng'));
      await tester.tap(find.widgetWithText(FilterChip, 'Phòng'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chưa có phòng'));
      await tester.pumpAndSettle();
      expect(lastQuery().room, ClassifierChoice.unassigned);
      expect(find.widgetWithText(FilterChip, 'Chưa có phòng'), findsOneWidget);
      expect(row('c'), findsOneWidget);
      expect(row('a'), findsNothing);
    });
  });

  group('responsible person', () {
    Finder filterChip(String label) => find.widgetWithText(FilterChip, label);

    Future<void> open(WidgetTester tester, String label) async {
      await tester.ensureVisible(filterChip(label));
      await tester.pumpAndSettle();
      await tester.tap(filterChip(label));
      await tester.pumpAndSettle();
    }

    Future<void> pick(WidgetTester tester, String label) async {
      await tester.tap(
        find.descendant(of: find.byType(ListTile), matching: find.text(label)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('has no chip while the household is empty', (tester) async {
      await pumpHome(tester);
      expect(filterChip('Người phụ trách'), findsNothing);
    });

    testWidgets('one member can be chosen and cleared again', (tester) async {
      await pumpHome(tester, household: ['Lan']);
      await open(tester, 'Người phụ trách');
      expect(find.text('Tạo mới'), findsNothing);

      await pick(tester, 'Lan');
      expect(lastQuery().responsible, ClassifierChoice.only('m0'));
      expect(filterChip('Lan'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Người phụ trách, Lan')), findsOne);
      expect(row('a'), findsOneWidget);
      expect(row('b'), findsNothing);
      expect(find.byType(OverviewCard), findsNothing);

      await open(tester, 'Lan');
      await pick(tester, 'Tất cả');
      expect(lastQuery().responsible, ClassifierChoice.any);
      expect(row('b'), findsOneWidget);
    });

    testWidgets('filters items with no one assigned', (tester) async {
      await pumpHome(tester, household: ['Lan']);
      await open(tester, 'Người phụ trách');
      await pick(tester, 'Chưa có người phụ trách');
      expect(lastQuery().responsible, ClassifierChoice.unassigned);
      expect(filterChip('Chưa có người phụ trách'), findsOneWidget);
      expect(row('b'), findsOneWidget);
      expect(row('a'), findsNothing);
    });

    testWidgets('deleting the chosen member shows everything again', (
      tester,
    ) async {
      await pumpHome(tester, household: ['Lan', 'Minh']);
      await open(tester, 'Người phụ trách');
      await pick(tester, 'Lan');

      await members.delete('m0');
      await tester.pumpAndSettle();
      expect(lastQuery().responsible, ClassifierChoice.any);
      expect(filterChip('Người phụ trách'), findsOneWidget);
      expect(row('b'), findsOneWidget);
    });

    testWidgets('emptying the household drops a "no one" filter', (
      tester,
    ) async {
      await pumpHome(tester, household: ['Lan']);
      await open(tester, 'Người phụ trách');
      await pick(tester, 'Chưa có người phụ trách');

      await members.delete('m0');
      await tester.pumpAndSettle();
      expect(lastQuery().responsible, ClassifierChoice.any);
      expect(filterChip('Chưa có người phụ trách'), findsNothing);
      expect(row('a'), findsOneWidget);
    });
  });

  group('sorting', () {
    testWidgets('starts by expiry', (tester) async {
      await pumpHome(tester);
      expect(lastQuery().sort, SortMode.expiry);
    });

    testWidgets('the sort chip names the order in use', (tester) async {
      await pumpHome(tester);
      Finder onChip(String text) => find.descendant(
        of: find.byType(HomeFilterChips),
        matching: find.text(text),
      );
      expect(onChip('Hết hạn sớm nhất'), findsOneWidget);
      expect(onChip('Sắp xếp'), findsNothing);

      await tester.tap(find.byTooltip('Sắp xếp'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Giá'));
      await tester.pumpAndSettle();
      expect(onChip('Giá'), findsOneWidget);
    });

    testWidgets('picking a sort saves it', (tester) async {
      await pumpHome(tester);
      await tester.ensureVisible(find.byTooltip('Sắp xếp'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Sắp xếp'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Giá'));
      await tester.pumpAndSettle();
      expect(lastQuery().sort, SortMode.price);
      expect(settings.written, {'sort_mode': 'price'});
    });

    testWidgets('the saved sort is used when the app opens again', (
      tester,
    ) async {
      await pumpHome(tester, saved: {'sort_mode': 'name'});
      expect(lastQuery().sort, SortMode.name);
      await tester.ensureVisible(find.byTooltip('Sắp xếp'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Sắp xếp'));
      await tester.pumpAndSettle();
      final checked = tester
          .widgetList<CheckedPopupMenuItem<SortMode>>(
            find.byType(CheckedPopupMenuItem<SortMode>),
          )
          .where((i) => i.checked)
          .single;
      expect(checked.value, SortMode.name);
    });
  });

  group('empty results', () {
    testWidgets('say so and offer to clear the filters', (tester) async {
      await pumpHome(tester);
      await tapChip(tester, 'Đã hết');
      await search(tester, 'zzz');
      expect(find.text('Không tìm thấy đồ nào'), findsOneWidget);
      expect(find.text('Bắt đầu với món đồ đắt nhất'), findsNothing);
      expect(find.byType(SearchBar), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Xóa bộ lọc'));
      await tester.pumpAndSettle();
      expect(lastQuery().isFiltered, isFalse);
      expect(row('a'), findsOneWidget);
      expect(
        tester.widget<SearchBar>(find.byType(SearchBar)).controller!.text,
        '',
      );
    });

    testWidgets('running out of results and back keeps the search focused', (
      tester,
    ) async {
      await pumpHome(tester);
      bool focused() => tester
          .widget<EditableText>(find.byType(EditableText))
          .focusNode
          .hasFocus;
      await search(tester, 'zzz');
      expect(find.text('Không tìm thấy đồ nào'), findsOneWidget);
      expect(focused(), isTrue);

      await search(tester, 'quạt');
      expect(row('c'), findsOneWidget);
      expect(focused(), isTrue);
    });

    testWidgets('no matches after scrolling down shows the header and chips', (
      tester,
    ) async {
      await pumpHome(
        tester,
        list: [for (var i = 0; i < 40; i++) item('i$i', 'Đồ số $i')],
      );
      await tester.drag(
        find.byKey(const PageStorageKey('home-list')),
        const Offset(0, -1500),
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(const PageStorageKey('home-list')),
        const Offset(0, 100),
      );
      await tester.pumpAndSettle();
      await search(tester, 'zzz');
      expect(find.text('Không tìm thấy đồ nào'), findsOneWidget);
      expect(find.text('Chào buổi sáng').hitTestable(), findsOneWidget);
      expect(
        find.widgetWithText(FilterChip, 'Danh mục').hitTestable(),
        findsOneWidget,
      );
    });

    testWidgets('clearing drops typing that was still waiting', (tester) async {
      await pumpHome(tester);
      await search(tester, 'zzz');
      await tester.enterText(find.byType(SearchBar), 'quạt');
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.widgetWithText(FilledButton, 'Xóa bộ lọc'));
      await tester.pump(searchDebounce * 2);
      await tester.pumpAndSettle();
      expect(lastQuery().text, '');
      expect(
        tester.widget<SearchBar>(find.byType(SearchBar)).controller!.text,
        '',
      );
      expect(row('a'), findsOneWidget);
    });

    testWidgets('clearing keeps the sort order', (tester) async {
      await pumpHome(tester, saved: {'sort_mode': 'price'});
      await search(tester, 'zzz');
      await tester.tap(find.widgetWithText(FilledButton, 'Xóa bộ lọc'));
      await tester.pumpAndSettle();
      expect(lastQuery().sort, SortMode.price);
    });

    testWidgets(
      'no items at all keeps the first-use screen without a search bar',
      (tester) async {
        await pumpHome(tester, list: const []);
        expect(find.text('Bắt đầu với món đồ đắt nhất'), findsOneWidget);
        expect(find.byType(SearchBar), findsNothing);
      },
    );
  });

  group('coming back to the home page', () {
    testWidgets('keeps the search and the filters after opening an item', (
      tester,
    ) async {
      await pumpHome(tester);
      await tapChip(tester, 'Sắp hết');
      await search(tester, 'tủ');
      expect(row('a'), findsOneWidget);

      await tester.tap(row('a'));
      await tester.pumpAndSettle();
      expect(find.byType(SearchBar), findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(
        tester.widget<SearchBar>(find.byType(SearchBar)).controller!.text,
        'tủ',
      );
      expect(tester.widget<ChoiceChip>(chip('Sắp hết')).selected, isTrue);
      expect(row('a'), findsOneWidget);
      expect(row('b'), findsNothing);
    });

    testWidgets('keeps typing that was still waiting for its debounce', (
      tester,
    ) async {
      await pumpHome(tester);
      await tester.enterText(find.byType(SearchBar), 'tủ');
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(row('a'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(
        tester.widget<SearchBar>(find.byType(SearchBar)).controller!.text,
        'tủ',
      );
      expect(lastQuery().text, 'tủ');
    });

    testWidgets('keeps the search after visiting another tab', (tester) async {
      await pumpHome(tester);
      await search(tester, 'quạt');
      await tester.tap(find.text('Cài đặt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Trang chủ'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<SearchBar>(find.byType(SearchBar)).controller!.text,
        'quạt',
      );
      expect(row('b'), findsNothing);
    });

    testWidgets('keeps the scroll position', (tester) async {
      final many = [
        for (var i = 0; i < 40; i++)
          item('i$i', 'Đồ số ${i.toString().padLeft(2, '0')}'),
      ];
      await pumpHome(tester, list: many);
      await tester.drag(
        find.byKey(const PageStorageKey('home-list')),
        const Offset(0, -1500),
      );
      await tester.pumpAndSettle();
      double offset() => tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byKey(const PageStorageKey('home-list')),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position
          .pixels;
      final before = offset();
      expect(before, greaterThan(500));

      await tester.tap(find.byType(ItemCard).at(2));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(offset(), before);
    });
  });
}
