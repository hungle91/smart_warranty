import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/core/widgets/form_widgets.dart';
import 'package:smart_warranty/features/items/application/item_draft_store.dart';
import 'package:smart_warranty/features/items/application/item_form_state.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_repository.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier_repository.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

class FakeItemRepo implements ItemRepository {
  FakeItemRepo([this.existing]);

  final Item? existing;
  final created = <Item>[];
  final updated = <Item>[];

  @override
  Future<Result<Item>> create(Item item) async {
    created.add(item);
    return Ok(item);
  }

  @override
  Future<Result<Item>> update(Item item) async {
    updated.add(item);
    return Ok(item);
  }

  @override
  Future<Result<Item>> get(String id) async =>
      existing == null ? const Err(NotFoundFailure()) : Ok(existing!);

  @override
  Stream<List<Item>> watchAll() => const Stream.empty();

  @override
  Future<Result<void>> softDelete(String id) => throw UnimplementedError();

  @override
  Future<Result<void>> restore(String id) => throw UnimplementedError();

  @override
  Future<int> purgeDeletedBefore(DateTime cutoff) => throw UnimplementedError();
}

class FakeDraftStore implements ItemDraftStore {
  final drafts = <String, ItemFormValues>{};
  Completer<void>? gate;

  @override
  Future<ItemFormValues?> load(String key, String locale) async {
    await gate?.future;
    return drafts[key];
  }

  @override
  Future<void> save(String key, ItemFormValues values, String locale) async =>
      drafts[key] = values;

  @override
  Future<void> clear(String key) async => drafts.remove(key);
}

class FakeClassifierRepo implements ClassifierRepository {
  FakeClassifierRepo([this.items = const []]);

  final List<Classifier> items;

  @override
  Stream<List<Classifier>> watchAll({bool includeHidden = false}) =>
      Stream.value(items);

  @override
  Future<List<Classifier>> list({bool includeHidden = false}) async => items;

  @override
  Future<int> countItems(String id) async => 0;

  @override
  Future<Result<void>> delete(String id) => throw UnimplementedError();

  @override
  Future<Result<Classifier>> get(String id) => throw UnimplementedError();

  @override
  Future<Result<Classifier>> create(String name) => throw UnimplementedError();

  @override
  Future<Result<void>> rename(String id, String name) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> setHidden(String id, {required bool hidden}) =>
      throw UnimplementedError();
}

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeItemRepo repo;
  late FakeDraftStore drafts;

  Future<void> openForm(
    WidgetTester tester, {
    String? itemId,
    Item? existing,
    String locale = 'vi',
    Map<ClassifierKind, List<Classifier>> classifiers = const {},
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeItemRepo(existing);
    final overrides = <Override>[
      itemRepositoryProvider.overrideWithValue(repo),
      draftStoreProvider.overrideWithValue(drafts),
      classifierRepositoryProvider.overrideWith(
        (ref, kind) => FakeClassifierRepo(classifiers[kind] ?? const []),
      ),
      initialSettingsProvider.overrideWithValue(const {}),
      clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 9)),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ItemFormPage(itemId: itemId),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  setUp(() => drafts = FakeDraftStore());

  Finder field(String label) => find.widgetWithText(TextField, label);
  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.enterText(field(label), text);
    await tester.pump();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
    await tester.pumpAndSettle();
  }

  Future<void> flushDraftTimer(WidgetTester tester) =>
      tester.pump(const Duration(seconds: 2));

  testWidgets('empty name shows the required error and saves nothing', (
    tester,
  ) async {
    await openForm(tester);
    await tapSave(tester);
    expect(find.text('Cần nhập tên'), findsOneWidget);
    expect(find.byIcon(AppIcons.warningCircle), findsOneWidget);
    expect(repo.created, isEmpty);
  });

  testWidgets('months without a purchase date shows the exact message', (
    tester,
  ) async {
    await openForm(tester);
    await type(tester, 'Tên đồ *', 'Tủ lạnh');
    await tester.tap(find.widgetWithText(ChoiceChip, '12'));
    await tester.pump();
    expect(find.text('Cần ngày mua để tính hạn'), findsOneWidget);

    await tapSave(tester);
    expect(find.text('Cần ngày mua để tính hạn'), findsOneWidget);
    expect(repo.created, isEmpty);
    await flushDraftTimer(tester);
  });

  testWidgets('an error inside a collapsed section opens that section', (
    tester,
  ) async {
    await openForm(tester);
    expect(field('Hãng'), findsNothing);

    await tester.tap(find.text('Chi tiết sản phẩm'));
    await tester.pumpAndSettle();
    await type(tester, 'Hãng', 'b' * 81);
    await tester.tap(find.text('Chi tiết sản phẩm'));
    await tester.pumpAndSettle();
    expect(field('Hãng'), findsNothing);

    await type(tester, 'Tên đồ *', 'Tivi');
    await tapSave(tester);

    expect(field('Hãng'), findsOneWidget);
    expect(find.text('Quá dài (tối đa 80 ký tự)'), findsOneWidget);
    expect(repo.created, isEmpty);
    await flushDraftTimer(tester);
  });

  testWidgets('leaving with changes asks to discard; keep editing stays', (
    tester,
  ) async {
    await openForm(tester);
    await type(tester, 'Tên đồ *', 'Máy giặt');
    await tester.tap(find.byIcon(AppIcons.x));
    await tester.pumpAndSettle();
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);

    await tester.tap(find.text('Tiếp tục sửa'));
    await tester.pumpAndSettle();
    expect(field('Tên đồ *'), findsOneWidget);

    await flushDraftTimer(tester);
    expect(drafts.drafts['new']?.name, 'Máy giặt');

    await tester.tap(find.byIcon(AppIcons.x));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Bỏ'));
    await tester.pumpAndSettle();
    expect(field('Tên đồ *'), findsNothing);
    expect(drafts.drafts, isEmpty);
  });

  testWidgets('leaving without changes pops without a dialog', (tester) async {
    await openForm(tester);
    await tester.tap(find.byIcon(AppIcons.x));
    await tester.pumpAndSettle();
    expect(find.text('Bỏ thay đổi?'), findsNothing);
    expect(field('Tên đồ *'), findsNothing);
  });

  testWidgets('successful save passes the entered data to SaveItem', (
    tester,
  ) async {
    await openForm(tester);
    await type(tester, 'Tên đồ *', '  Máy giặt  ');
    await tester.tap(find.byType(DateField).first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'OK'));
    await tester.pumpAndSettle();
    await type(tester, 'Giá', '1.250.000');
    await tester.tap(find.widgetWithText(ChoiceChip, '12'));
    await tester.pump();
    await type(tester, 'Nơi mua', 'Điện Máy Xanh');
    expect(find.text('Hết hạn: 15/06/2027'), findsOneWidget);

    await tapSave(tester);

    expect(repo.created, hasLength(1));
    final item = repo.created.single;
    expect(item.id, isNotEmpty);
    expect(item.name, 'Máy giặt');
    expect(item.purchaseDate, DateTime.utc(2026, 6, 15));
    expect(item.price, const Money(1250000, 'VND'));
    expect(item.retailer, 'Điện Máy Xanh');
    expect(item.warranty, const WarrantyMonths(12));
    expect(item.warrantyEnd, DateTime.utc(2027, 6, 15));
    expect(drafts.drafts, isEmpty);
    expect(field('Tên đồ *'), findsNothing);
  });

  testWidgets('warranty preview follows the month chips', (tester) async {
    final existing = Item(
      id: 'i1',
      name: 'Tủ lạnh',
      purchaseDate: DateTime.utc(2026, 1, 31),
      createdAt: DateTime.utc(2026, 1, 31),
    );
    await openForm(tester, itemId: 'i1', existing: existing);
    expect(find.textContaining('Hết hạn:'), findsNothing);

    Future<void> chip(String n) async {
      await tester.tap(find.widgetWithText(ChoiceChip, n));
      await tester.pump();
    }

    await chip('12');
    expect(find.text('Hết hạn: 31/01/2027'), findsOneWidget);
    await chip('24');
    expect(find.text('Hết hạn: 31/01/2028'), findsOneWidget);
    await chip('6');
    expect(find.text('Hết hạn: 31/07/2026'), findsOneWidget);
    await chip('36');
    expect(find.text('Hết hạn: 31/01/2029'), findsOneWidget);
    await chip('36');
    expect(find.textContaining('Hết hạn:'), findsNothing);
    await flushDraftTimer(tester);
  });

  testWidgets('edit mode saves through update and keeps the loaded revision', (
    tester,
  ) async {
    final existing = Item(id: 'i1', name: 'Tủ', rev: 3);
    await openForm(tester, itemId: 'i1', existing: existing);
    expect(find.text('Sửa đồ'), findsOneWidget);
    await type(tester, 'Tên đồ *', 'Tủ lạnh');
    await tapSave(tester);
    expect(repo.updated.single.id, 'i1');
    expect(repo.updated.single.rev, 3);
    expect(repo.updated.single.name, 'Tủ lạnh');
  });

  testWidgets('an unsaved draft is offered and can be restored', (
    tester,
  ) async {
    drafts.drafts['new'] = const ItemFormValues(name: 'Bản nháp', brand: 'LG');
    await openForm(tester);
    expect(find.text('Bạn có bản nháp chưa lưu'), findsOneWidget);

    await tester.tap(find.text('Khôi phục'));
    await tester.pumpAndSettle();
    expect(find.text('Bản nháp'), findsOneWidget);
    expect(field('Hãng'), findsOneWidget);
    await flushDraftTimer(tester);
  });

  testWidgets('a draft can be discarded', (tester) async {
    drafts.drafts['new'] = const ItemFormValues(name: 'Bản nháp');
    await openForm(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Bỏ'));
    await tester.pumpAndSettle();
    expect(drafts.drafts, isEmpty);
    expect(find.text('Bản nháp'), findsNothing);
  });

  testWidgets('missing item shows a not-found message', (tester) async {
    await openForm(tester, itemId: 'nope');
    expect(find.text('Không tìm thấy đồ.'), findsOneWidget);
  });

  testWidgets('category and room are chosen through the picker and saved', (
    tester,
  ) async {
    await openForm(
      tester,
      classifiers: {
        ClassifierKind.category: [
          const Classifier(
            id: 'sys_cat_television',
            name: null,
            iconKey: 'television',
            isSystem: true,
            isHidden: false,
            sortOrder: 0,
          ),
        ],
        ClassifierKind.room: [
          const Classifier(
            id: 'sys_room_living',
            name: null,
            iconKey: 'couch',
            isSystem: true,
            isHidden: false,
            sortOrder: 0,
          ),
        ],
      },
    );
    await type(tester, 'Tên đồ *', 'Tivi phòng khách');
    expect(find.text('Chưa phân loại'), findsNWidgets(2));

    await tester.tap(find.text('Danh mục'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tivi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Phòng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Phòng khách'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa phân loại'), findsNothing);

    await tapSave(tester);
    expect(repo.created.single.categoryId, 'sys_cat_television');
    expect(repo.created.single.roomId, 'sys_room_living');
  });

  String priceText(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).controller!.text;

  testWidgets(
    'price is reformatted on blur and when the currency changes (vi)',
    (tester) async {
      await openForm(tester);
      await type(tester, 'Tên đồ *', 'Tủ');
      await type(tester, 'Giá', '1250000');
      await tester.tap(field('Nơi mua'));
      await tester.pump();
      expect(priceText(tester, 'Giá'), '1.250.000');

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('USD').last);
      await tester.pumpAndSettle();
      expect(priceText(tester, 'Giá'), '1.250.000,00');

      await tapSave(tester);
      expect(repo.created.single.price, const Money(125000000, 'USD'));
    },
  );

  testWidgets('price uses English separators and USD by default (en)', (
    tester,
  ) async {
    await openForm(tester, locale: 'en');
    await type(tester, 'Item name *', 'Fridge');
    await type(tester, 'Price', '1250.5');
    await tester.tap(field('Retailer'));
    await tester.pump();
    expect(priceText(tester, 'Price'), '1,250.50');

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(repo.created.single.price, const Money(125050, 'USD'));
  });

  testWidgets('an invalid price shows an error and blocks saving', (
    tester,
  ) async {
    await openForm(tester);
    await type(tester, 'Tên đồ *', 'Tủ');
    await type(tester, 'Giá', '-');
    await tapSave(tester);
    expect(find.text('Nhập số tiền hợp lệ'), findsOneWidget);
    expect(repo.created, isEmpty);
    await flushDraftTimer(tester);
  });

  testWidgets('a late draft offer is skipped once the user has typed', (
    tester,
  ) async {
    drafts.drafts['new'] = const ItemFormValues(name: 'Bản nháp');
    drafts.gate = Completer<void>();
    await openForm(tester);
    await type(tester, 'Tên đồ *', 'Đang gõ');
    drafts.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Bạn có bản nháp chưa lưu'), findsNothing);
    expect(find.text('Đang gõ'), findsOneWidget);
    await flushDraftTimer(tester);
  });
}
