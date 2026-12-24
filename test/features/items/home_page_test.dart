import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/features/items/presentation/item_card.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/l10n/app_localizations_vi.dart';
import 'package:smart_warranty/features/items/presentation/home_header.dart';
import 'package:smart_warranty/app/router.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/settings_store.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/finders.dart';
import '../../support/fakes.dart';

const kitchen = Classifier(
  id: 'sys_room_kitchen',
  name: null,
  iconKey: 'cookingPot',
  isSystem: true,
  isHidden: false,
  sortOrder: 0,
);

final fridge = Item(
  id: 'i1',
  name: 'Tủ lạnh LG Inverter',
  brand: 'LG',
  roomId: 'sys_room_kitchen',
  price: const Money(14990000, 'VND'),
);

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeItemRepo repo;
  late FakeSettingsStore settings;

  Future<void> pumpHome(
    WidgetTester tester, {
    List<Item> items = const [],
    String locale = 'vi',
    Size size = const Size(800, 1600),
    double textScale = 1,
    bool failSoftDelete = false,
    bool failRestore = false,
    Map<String, String> savedSettings = const {},
    Map<String, String> storeValues = const {},
    FakeAttachmentBackend? attachments,
    DateTime Function()? clock,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeItemRepo(
      items: items,
      failSoftDelete: failSoftDelete,
      failRestore: failRestore,
    );
    settings = FakeSettingsStore()..written.addAll(storeValues);
    final overrides = <Override>[
      settingsStoreProvider.overrideWithValue(settings),
      ...(attachments ?? FakeAttachmentBackend()).overrides,
      itemRepositoryProvider.overrideWithValue(repo),
      draftStoreProvider.overrideWithValue(FakeDraftStore()),
      classifierRepositoryProvider.overrideWith(
        (ref, kind) => FakeClassifierRepo(
          kind == ClassifierKind.room ? const [kitchen] : const [],
        ),
      ),
      initialSettingsProvider.overrideWithValue(savedSettings),
      clockProvider.overrideWithValue(clock ?? () => DateTime(2026, 6, 15, 9)),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp.router(
          theme: buildTheme(Brightness.light),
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

  Finder fab() => find.byType(FloatingActionButton);
  Finder homeList() => find.byKey(const PageStorageKey('home-list'));
  Finder nameField() => labeledTextField('Tên đồ');

  testWidgets('no items shows the empty state with an add button', (
    tester,
  ) async {
    await pumpHome(tester);
    expect(find.text('Bắt đầu với món đồ đắt nhất'), findsOneWidget);
    expect(fab(), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Thêm đồ mới'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Thêm đồ mới'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Nhập tay'));
    await tester.pumpAndSettle();
    expect(nameField(), findsOneWidget);
  });

  testWidgets('a card shows the product photo instead of the icon', (
    tester,
  ) async {
    final backend = FakeAttachmentBackend()
      ..existing['i1'] = [
        Attachment(
          id: 'p1',
          itemId: 'i1',
          kind: AttachmentKind.photo,
          mimeType: 'image/jpeg',
          fileName: 'p1.jpg',
          blobPath: 'attachments/p1.enc',
          sizeBytes: 10,
          sha256: 'x',
          source: AttachmentSource.gallery,
          createdAt: DateTime.utc(2026),
        ),
      ]
      ..images['p1'] = sampleJpg(w: 90, h: 90);
    await pumpHome(
      tester,
      items: [
        fridge,
        const Item(id: 'i2', name: 'Quạt'),
      ],
      attachments: backend,
    );
    Finder imageOf(String id) => find.descendant(
      of: find.byKey(ValueKey(id)),
      matching: find.byType(Image),
    );
    expect(imageOf('i1'), findsOneWidget);
    expect(imageOf('i2'), findsNothing);
  });

  testWidgets('header shows the date and greeting', (tester) async {
    await pumpHome(tester);
    expect(find.text('Chào buổi sáng'), findsOneWidget);
    expect(find.text('Thứ Hai, 15/6'), findsOneWidget);
    expect(find.byTooltip('Cài đặt'), findsNothing);
    // 800 dp window: 40 dp reading-width margin plus the 16 dp padding.
    expect(tester.getTopLeft(find.text('Chào buổi sáng')).dx, 56);
  });

  testWidgets('the date and greeting move on while the app stays open', (
    tester,
  ) async {
    var now = DateTime(2026, 6, 15, 23, 30);
    await pumpHome(tester, clock: () => now);
    expect(find.text('Thứ Hai, 15/6'), findsOneWidget);
    expect(find.text('Chào buổi tối'), findsOneWidget);

    now = DateTime(2026, 6, 16, 0, 0, 1);
    await tester.pump(const Duration(minutes: 30, seconds: 1));
    expect(find.text('Thứ Ba, 16/6'), findsOneWidget);

    now = DateTime(2026, 6, 16, 9);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('Chào buổi sáng'), findsOneWidget);
  });

  test('greeting follows the hour of the day', () {
    final l = AppLocalizationsVi();
    String at(int h) => homeGreeting(l, DateTime(2026, 6, 15, h));
    expect(at(4), l.homeGreetingEvening);
    expect(at(5), l.homeGreetingMorning);
    expect(at(10), l.homeGreetingMorning);
    expect(at(11), l.homeGreetingNoon);
    expect(at(12), l.homeGreetingNoon);
    expect(at(13), l.homeGreetingAfternoon);
    expect(at(17), l.homeGreetingAfternoon);
    expect(at(18), l.homeGreetingEvening);
    expect(at(23), l.homeGreetingEvening);
  });

  testWidgets('items are listed with name and brand · room, without price', (
    tester,
  ) async {
    await pumpHome(
      tester,
      items: [
        fridge,
        Item(id: 'i2', name: 'Máy giặt'),
      ],
    );
    expect(find.text('Bắt đầu với món đồ đắt nhất'), findsNothing);
    expect(find.text('Tủ lạnh LG Inverter'), findsOneWidget);
    expect(find.text('LG · Bếp'), findsOneWidget);
    expect(find.textContaining('14.990.000'), findsNothing);
    expect(find.text('Máy giặt'), findsOneWidget);
    expect(fab(), findsOneWidget);
  });

  testWidgets('long names are limited to two lines', (tester) async {
    await pumpHome(
      tester,
      items: [Item(id: 'l', name: 'Rất dài ' * 40)],
    );
    final text = tester.widget<Text>(find.textContaining('Rất dài').first);
    expect(text.maxLines, 2);
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('the card reads name, brand and room to a screen reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpHome(tester, items: [fridge]);
    expect(
      find.bySemanticsLabel(
        'Tủ lạnh LG Inverter, LG, Bếp, Chưa có thông tin, Chưa có thông tin bảo hành',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('delete shows an undo snackbar and undo brings the item back', (
    tester,
  ) async {
    await pumpHome(tester, items: [fridge]);
    await tester.longPress(find.byType(ItemCard).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();

    expect(find.text('Đã xóa Tủ lạnh LG Inverter'), findsOneWidget);
    expect(find.text('Hoàn tác'), findsOneWidget);
    expect(find.text('Bắt đầu với món đồ đắt nhất'), findsOneWidget);

    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(find.text('Tủ lạnh LG Inverter'), findsOneWidget);
    expect(repo.live.single.id, 'i1');
  });

  testWidgets('the undo snackbar goes away after five seconds', (tester) async {
    await pumpHome(tester, items: [fridge]);
    await tester.longPress(find.byType(ItemCard).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Hoàn tác'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Hoàn tác'), findsNothing);
    expect(repo.live, isEmpty);
  });

  testWidgets('a second delete replaces the first snackbar', (tester) async {
    await pumpHome(
      tester,
      items: [
        fridge,
        Item(id: 'i2', name: 'Máy giặt'),
      ],
    );
    Future<void> deleteAt(int index) async {
      await tester.longPress(find.byType(ItemCard).at(index));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa'));
      await tester.pumpAndSettle();
    }

    await deleteAt(0);
    await deleteAt(0);
    expect(find.text('Hoàn tác'), findsOneWidget);
    expect(find.textContaining('Đã xóa Máy giặt'), findsOneWidget);
  });

  testWidgets('the FAB opens Quick Add, manual entry opens the form', (
    tester,
  ) async {
    await pumpHome(tester, items: [fridge]);
    await tester.tap(fab());
    await tester.pumpAndSettle();
    expect(find.text('Thêm đồ mới'), findsOneWidget);
    expect(nameField(), findsNothing);
    await tester.tap(find.text('Nhập tay'));
    await tester.pumpAndSettle();
    expect(nameField(), findsOneWidget);
    expect(find.text('Thêm đồ'), findsWidgets);
  });

  testWidgets('tapping a card opens the detail, the Edit menu opens the form', (
    tester,
  ) async {
    await pumpHome(tester, items: [fridge]);
    await tester.tap(find.text('Tủ lạnh LG Inverter'));
    await tester.pumpAndSettle();
    expect(find.text('Sửa đồ'), findsNothing);
    expect(find.byIcon(AppIcons.pencilSimple), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.longPress(find.byType(ItemCard).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sửa'));
    await tester.pumpAndSettle();
    expect(find.text('Sửa đồ'), findsOneWidget);
  });

  testWidgets('the FAB collapses while scrolling down and expands back', (
    tester,
  ) async {
    await pumpHome(
      tester,
      items: [for (var i = 0; i < 30; i++) Item(id: 'i$i', name: 'Đồ số $i')],
    );
    double width() => tester.getSize(fab()).width;
    final extended = width();
    expect(extended, greaterThan(100));

    await tester.drag(homeList(), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(width(), lessThan(70));

    await tester.drag(homeList(), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(width(), extended);
  });

  bool fabExtended(WidgetTester tester) => find
      .descendant(of: fab(), matching: find.byType(Text))
      .evaluate()
      .isNotEmpty;

  List<Item> manyItems() => [
    for (var i = 0; i < 60; i++) Item(id: 'i$i', name: 'Đồ số $i'),
  ];

  Finder chipRow() => find.byWidgetPredicate(
    (w) => w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
  );

  /// Moves the finger by [moves] without a fling. The first move only wins
  /// the gesture (it must pass the touch slop); the list follows the rest.
  Future<void> slowDrag(WidgetTester tester, List<double> moves) async {
    final g = await tester.startGesture(const Offset(400, 1000));
    for (final dy in moves) {
      await g.moveBy(Offset(0, dy));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 300));
    await g.up();
    await tester.pumpAndSettle();
  }

  testWidgets('steady scrolling down keeps the FAB collapsed', (tester) async {
    await pumpHome(tester, items: manyItems());
    final seen = <bool>[];
    for (var swipe = 0; swipe < 6; swipe++) {
      final g = await tester.startGesture(const Offset(400, 1000));
      for (var step = 0; step < 15; step++) {
        await g.moveBy(const Offset(0, -20));
        await tester.pump(const Duration(milliseconds: 16));
        seen.add(fabExtended(tester));
      }
      await g.up();
      await tester.pumpAndSettle();
      seen.add(fabExtended(tester));
    }
    expect(seen, contains(false));
    expect(seen.skipWhile((e) => e), everyElement(isFalse));
  });

  testWidgets(
    'a finger wobbling back a pixel mid-drag keeps the FAB collapsed',
    (tester) async {
      await pumpHome(tester, items: manyItems());
      final seen = <bool>[];
      final g = await tester.startGesture(const Offset(400, 1000));
      for (final dy in const <double>[-40, -40, -40, 1, -40, -40]) {
        await g.moveBy(Offset(0, dy));
        await tester.pump(const Duration(milliseconds: 16));
        seen.add(fabExtended(tester));
      }
      // The first move only wins the gesture; the list moves from the second.
      expect(seen.skip(1), everyElement(isFalse));
      await g.up();
      await tester.pumpAndSettle();
      expect(fabExtended(tester), isFalse);
    },
  );

  testWidgets('a short drag up does not carry over into the next drag', (
    tester,
  ) async {
    await pumpHome(tester, items: manyItems());
    await slowDrag(tester, [-20, for (var i = 0; i < 10; i++) -60]);
    expect(fabExtended(tester), isFalse);

    await slowDrag(tester, const [20, 12]);
    expect(fabExtended(tester), isFalse, reason: 'under the touch slop');
    await slowDrag(tester, const [20, 8]);
    expect(fabExtended(tester), isFalse, reason: 'a new drag starts at zero');
  });

  testWidgets('scrolling the filter chips mid-list keeps the FAB collapsed', (
    tester,
  ) async {
    await pumpHome(tester, size: const Size(360, 1600), items: manyItems());
    await tester.drag(homeList(), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(fabExtended(tester), isFalse);

    expect(chipRow(), findsOneWidget);
    ScrollPosition chipPosition() => tester
        .state<ScrollableState>(
          find.descendant(of: chipRow(), matching: find.byType(Scrollable)),
        )
        .position;
    await tester.drag(chipRow(), const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(chipPosition().pixels, greaterThan(0));
    expect(fabExtended(tester), isFalse);
    await tester.drag(chipRow(), const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(fabExtended(tester), isFalse);
  });

  testWidgets('the chip row coming back and leaving again keeps the FAB '
      'collapsed while scrolling down', (tester) async {
    await pumpHome(tester, items: manyItems());
    await slowDrag(tester, [-20, for (var i = 0; i < 30; i++) -100]);
    expect(chipRow(), findsNothing);
    expect(fabExtended(tester), isFalse);

    await tester.fling(homeList(), const Offset(0, 5000), 5000);
    await tester.pumpAndSettle();
    expect(chipRow(), findsOneWidget);
    expect(fabExtended(tester), isTrue);

    final seen = <bool>[];
    final g = await tester.startGesture(const Offset(400, 1000));
    for (var step = 0; step < 60; step++) {
      await g.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 16));
      seen.add(fabExtended(tester));
    }
    await g.up();
    await tester.pumpAndSettle();
    expect(chipRow(), findsNothing);
    expect(seen, contains(false));
    expect(seen.skipWhile((e) => e), everyElement(isFalse));
  });

  testWidgets('the last card is not hidden behind the FAB', (tester) async {
    await pumpHome(
      tester,
      items: [for (var i = 0; i < 12; i++) Item(id: 'i$i', name: 'Đồ số $i')],
    );
    await tester.drag(homeList(), const Offset(0, -5000));
    await tester.pumpAndSettle();
    final last = tester.getBottomRight(find.text('Đồ số 11'));
    final fabTop = tester.getTopLeft(fab()).dy;
    final card = tester.getBottomRight(find.byType(Card).last);
    expect(card.dy, lessThanOrEqualTo(fabTop));
    expect(last.dy, lessThan(fabTop));
  });

  testWidgets('a failed delete keeps the item and shows an error', (
    tester,
  ) async {
    await pumpHome(tester, items: [fridge], failSoftDelete: true);
    await tester.longPress(find.byType(ItemCard).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();
    expect(find.text('Có lỗi xảy ra. Hãy thử lại.'), findsOneWidget);
    expect(find.text('Hoàn tác'), findsNothing);
    expect(find.text('Tủ lạnh LG Inverter'), findsOneWidget);
  });

  testWidgets('a failed undo shows an error', (tester) async {
    await pumpHome(tester, items: [fridge], failRestore: true);
    await tester.longPress(find.byType(ItemCard).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(find.text('Có lỗi xảy ra. Hãy thử lại.'), findsOneWidget);
    expect(find.text('Bắt đầu với món đồ đắt nhất'), findsOneWidget);
  });

  testWidgets('at 200% text on a narrow phone the card does not overflow', (
    tester,
  ) async {
    await pumpHome(
      tester,
      items: [
        Item(
          id: 'big',
          name: 'Tủ lạnh LG Inverter 635 lít',
          brand: 'LG',
          roomId: 'sys_room_kitchen',
          price: const Money(1499000000, 'VND'),
        ),
      ],
      size: const Size(360, 800),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Tủ lạnh LG Inverter 635 lít'),
      200,
      scrollable: find
          .descendant(of: homeList(), matching: find.byType(Scrollable))
          .first,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Tủ lạnh LG Inverter 635 lít'), findsOneWidget);
  });

  testWidgets('the greeting and the key reset banner scroll away, the search '
      'comes back on a scroll up', (tester) async {
    await pumpHome(
      tester,
      items: manyItems(),
      size: const Size(360, 800),
      storeValues: const {keyResetNoticeKey: 'true'},
    );
    final greeting = find.text('Chào buổi sáng');
    final banner = find.text('Đã đặt lại khóa mã hóa');
    final search = find.byType(SearchBar);
    final searchTop = tester.getTopLeft(search).dy;
    expect(tester.getTopLeft(greeting).dy, lessThan(searchTop));
    expect(tester.getTopLeft(banner).dy, lessThan(searchTop));

    await tester.drag(homeList(), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(greeting.hitTestable(), findsNothing);
    expect(banner.hitTestable(), findsNothing);
    expect(search.hitTestable(), findsNothing);

    await tester.drag(homeList(), const Offset(0, 100));
    await tester.pumpAndSettle();
    expect(greeting.hitTestable(), findsNothing);
    expect(search.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(search).dy, lessThan(searchTop));
  });

  testWidgets('at 200% text a 360×640 phone shows two whole cards', (
    tester,
  ) async {
    await pumpHome(
      tester,
      items: [for (var i = 0; i < 3; i++) Item(id: 'i$i', name: 'Đồ số $i')],
      size: const Size(360, 640),
      textScale: 2,
    );
    await tester.drag(homeList(), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('i1')));
    await tester.pumpAndSettle();
    final top = tester.getTopLeft(homeList()).dy;
    final bottom = tester.getTopLeft(find.byType(NavigationBar)).dy;
    final cards = find.byType(ItemCard);
    final whole = [
      for (var i = 0; i < cards.evaluate().length; i++)
        tester.getRect(cards.at(i)),
    ].where((r) => r.top >= top && r.bottom <= bottom);
    expect(whole.length, greaterThanOrEqualTo(2));
  });

  group('bottom navigation', () {
    testWidgets('has four tabs and switches between them', (tester) async {
      await pumpHome(tester);
      final bar = find.byType(NavigationBar);
      for (final label in ['Trang chủ', 'Nhắc hạn', 'Báo cáo', 'Cài đặt']) {
        expect(
          find.descendant(of: bar, matching: find.text(label)),
          findsOneWidget,
        );
      }

      await tester.tap(
        find.descendant(of: bar, matching: find.text('Nhắc hạn')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nhắc hạn'), findsNWidgets(2));

      await tester.tap(
        find.descendant(of: bar, matching: find.text('Báo cáo')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Báo cáo'), findsNWidgets(2));

      await tester.tap(
        find.descendant(of: bar, matching: find.text('Trang chủ')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Bắt đầu với món đồ đắt nhất'), findsOneWidget);
    });

    testWidgets('Settings leads to categories and rooms, keeping the bar', (
      tester,
    ) async {
      await pumpHome(tester);
      final bar = find.byType(NavigationBar);
      await tester.tap(
        find.descendant(of: bar, matching: find.text('Cài đặt')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Danh mục & phòng'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Danh mục & phòng'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Danh mục & phòng'), findsOneWidget);
      expect(bar, findsOneWidget);
    });

    testWidgets('system back from another tab returns to Home first', (
      tester,
    ) async {
      await pumpHome(tester);
      final bar = find.byType(NavigationBar);
      await tester.tap(
        find.descendant(of: bar, matching: find.text('Báo cáo')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Báo cáo'), findsNWidgets(2));

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Bắt đầu với món đồ đắt nhất'), findsOneWidget);
    });

    testWidgets(
      'back inside Settings pops the sub page before leaving the tab',
      (tester) async {
        await pumpHome(tester);
        final bar = find.byType(NavigationBar);
        await tester.tap(
          find.descendant(of: bar, matching: find.text('Cài đặt')),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Danh mục & phòng'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Danh mục & phòng'));
        await tester.pumpAndSettle();

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.widgetWithText(AppBar, 'Danh mục & phòng'), findsNothing);
        expect(find.text('Cài đặt'), findsWidgets);
        expect(find.text('Bắt đầu với món đồ đắt nhất'), findsNothing);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Bắt đầu với món đồ đắt nhất'), findsOneWidget);
      },
    );

    testWidgets('the form hides the bottom bar', (tester) async {
      await pumpHome(tester, items: [fridge]);
      await tester.tap(fab());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nhập tay'));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
    });
  });

  testWidgets('filter chips start where the cards do', (tester) async {
    await pumpHome(tester, items: [fridge], size: const Size(360, 1600));
    final chip = find.widgetWithText(FilterChip, 'Danh mục');
    expect(tester.getTopLeft(chip).dx, 16);
  });
}
