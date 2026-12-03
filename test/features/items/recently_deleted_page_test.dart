import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/features/items/presentation/item_card.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/router.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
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

const fridgeName = 'Tủ lạnh LG Inverter';

final fridge = Item(
  id: 'i1',
  name: fridgeName,
  brand: 'LG',
  roomId: 'sys_room_kitchen',
);

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeItemRepo repo;

  Future<void> pumpApp(
    WidgetTester tester, {
    List<Item> items = const [],
    bool failRestore = false,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeItemRepo(items: items, failRestore: failRestore);
    final overrides = <Override>[
      settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
      ...FakeAttachmentBackend().overrides,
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
          theme: buildTheme(Brightness.light),
          locale: const Locale('vi'),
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

  Future<void> openRecentlyDeleted(WidgetTester tester) async {
    await tester.tap(find.text('Cài đặt'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Đã xóa gần đây'), 300);
    await tester.ensureVisible(find.text('Đã xóa gần đây'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đã xóa gần đây'));
    await tester.pumpAndSettle();
  }

  Future<void> deleteFromHome(WidgetTester tester) async {
    await tester.longPress(find.byType(ItemCard).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  }

  testWidgets('a deleted item can be restored and returns to Home', (
    tester,
  ) async {
    await pumpApp(tester, items: [fridge]);
    await deleteFromHome(tester);
    expect(find.text(fridgeName), findsNothing);

    await openRecentlyDeleted(tester);
    expect(find.text(fridgeName), findsOneWidget);
    expect(find.textContaining('LG · Bếp'), findsOneWidget);
    expect(
      find.textContaining('Đã xóa 15/06/2026 · Còn 30 ngày'),
      findsOneWidget,
    );

    await tester.tap(find.text('Khôi phục'));
    await tester.pumpAndSettle();
    expect(find.text('Đã khôi phục $fridgeName'), findsOneWidget);
    expect(find.text('Chưa có đồ nào bị xóa'), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.tap(find.text('Trang chủ'));
    await tester.pumpAndSettle();
    expect(find.text(fridgeName), findsOneWidget);
  });

  testWidgets('with nothing deleted the screen explains the 30 days', (
    tester,
  ) async {
    await pumpApp(tester, items: [fridge]);
    await openRecentlyDeleted(tester);

    expect(find.text('Chưa có đồ nào bị xóa'), findsOneWidget);
    expect(
      find.text('Đồ đã xóa được giữ 30 ngày để bạn khôi phục.'),
      findsOneWidget,
    );
  });

  testWidgets('a failed restore keeps the item listed and says so', (
    tester,
  ) async {
    await pumpApp(tester, items: [fridge], failRestore: true);
    await deleteFromHome(tester);
    await openRecentlyDeleted(tester);

    await tester.tap(find.text('Khôi phục'));
    await tester.pumpAndSettle();

    expect(find.text('Có lỗi xảy ra. Hãy thử lại.'), findsOneWidget);
    expect(find.text(fridgeName), findsOneWidget);
  });

  testWidgets('Restore moves under the item from 130% text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(
      tester,
      items: [fridge.copyWith(deletedAt: DateTime.utc(2026, 6, 1))],
    );
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go('/settings/recently-deleted');
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Khôi phục')).dy,
      greaterThan(tester.getBottomLeft(find.text(fridgeName)).dy),
    );
  });
}
