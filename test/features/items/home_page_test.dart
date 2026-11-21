import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/router.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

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

  Future<void> pumpHome(
    WidgetTester tester, {
    List<Item> items = const [],
    String locale = 'vi',
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeItemRepo(items: items);
    final overrides = <Override>[
      itemRepositoryProvider.overrideWithValue(repo),
      draftStoreProvider.overrideWithValue(FakeDraftStore()),
      classifierRepositoryProvider.overrideWith(
        (ref, kind) => FakeClassifierRepo(
          kind == ClassifierKind.room ? const [kitchen] : const [],
        ),
      ),
      initialSettingsProvider.overrideWithValue(const {}),
      clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 9)),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp.router(
          locale: Locale(locale),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: createRouter(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder fab() => find.byType(FloatingActionButton);
  Finder nameField() => find.widgetWithText(TextField, 'Tên đồ *');

  testWidgets('no items shows the empty state with a manual-add button', (
    tester,
  ) async {
    await pumpHome(tester);
    expect(find.text('Bắt đầu với món đồ đắt nhất'), findsOneWidget);
    expect(fab(), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Nhập tay'));
    await tester.pumpAndSettle();
    expect(nameField(), findsOneWidget);
  });

  testWidgets('items are listed with name, brand · room and price', (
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
    expect(find.textContaining('14.990.000'), findsOneWidget);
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
      find.bySemanticsLabel('Tủ lạnh LG Inverter, LG, Bếp'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('delete shows an undo snackbar and undo brings the item back', (
    tester,
  ) async {
    await pumpHome(tester, items: [fridge]);
    await tester.tap(find.byTooltip('Thêm thao tác'));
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
    await tester.tap(find.byTooltip('Thêm thao tác'));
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
      await tester.tap(find.byTooltip('Thêm thao tác').at(index));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa'));
      await tester.pumpAndSettle();
    }

    await deleteAt(0);
    await deleteAt(0);
    expect(find.text('Hoàn tác'), findsOneWidget);
    expect(find.textContaining('Đã xóa Máy giặt'), findsOneWidget);
  });

  testWidgets('the FAB opens the new item form', (tester) async {
    await pumpHome(tester, items: [fridge]);
    await tester.tap(fab());
    await tester.pumpAndSettle();
    expect(nameField(), findsOneWidget);
    expect(find.text('Thêm đồ'), findsWidgets);
  });

  testWidgets('tapping a card or the Edit menu opens the edit form', (
    tester,
  ) async {
    await pumpHome(tester, items: [fridge]);
    await tester.tap(find.text('Tủ lạnh LG Inverter'));
    await tester.pumpAndSettle();
    expect(find.text('Sửa đồ'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.x));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Thêm thao tác'));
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

    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(width(), lessThan(70));

    await tester.drag(find.byType(ListView), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(width(), extended);
  });

  testWidgets('the last card is not hidden behind the FAB', (tester) async {
    await pumpHome(
      tester,
      items: [for (var i = 0; i < 12; i++) Item(id: 'i$i', name: 'Đồ số $i')],
    );
    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();
    final last = tester.getBottomRight(find.text('Đồ số 11'));
    final fabTop = tester.getTopLeft(fab()).dy;
    final card = tester.getBottomRight(find.byType(Card).last);
    expect(card.dy, lessThanOrEqualTo(fabTop));
    expect(last.dy, lessThan(fabTop));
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
      expect(find.widgetWithText(AppBar, 'Nhắc hạn'), findsOneWidget);

      await tester.tap(
        find.descendant(of: bar, matching: find.text('Báo cáo')),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Báo cáo'), findsOneWidget);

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
      await tester.tap(find.text('Danh mục & phòng'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Danh mục & phòng'), findsOneWidget);
      expect(bar, findsOneWidget);
    });

    testWidgets('the form hides the bottom bar', (tester) async {
      await pumpHome(tester, items: [fridge]);
      await tester.tap(fab());
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
    });
  });
}
