import 'dart:async';

import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/default_currency.dart';
import 'package:smart_warranty/core/files/attachment_processor.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/core/widgets/form_widgets.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_picker.dart';
import 'package:smart_warranty/features/scan/application/camera_permission_gate.dart';
import 'package:smart_warranty/features/scan/providers.dart';
import 'package:smart_warranty/features/items/application/item_form_state.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/scan_fakes.dart';
import '../../support/fakes.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeItemRepo repo;
  late FakeDraftStore drafts;
  late FakeAttachmentBackend attachments;

  Future<void> openForm(
    WidgetTester tester, {
    String? itemId,
    Item? existing,
    String locale = 'vi',
    Map<ClassifierKind, List<Classifier>> classifiers = const {},
    FakeAttachmentBackend? backend,
    double textScale = 1,
    Size size = const Size(800, 2400),
    bool disableAnimations = false,
    CameraPermission camera = CameraPermission.granted,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeItemRepo(existing: existing);
    attachments = backend ?? FakeAttachmentBackend();
    final overrides = <Override>[
      ...attachments.overrides,
      cameraPermissionGatewayProvider.overrideWithValue(
        FakeCameraPermissionGateway()..state = camera,
      ),
      itemRepositoryProvider.overrideWithValue(repo),
      draftStoreProvider.overrideWithValue(drafts),
      classifierRepositoryProvider.overrideWith(
        (ref, kind) => FakeClassifierRepo(classifiers[kind] ?? const []),
      ),
      initialSettingsProvider.overrideWithValue(const {}),
      deviceLocaleProvider.overrideWithValue(
        locale == 'vi' ? 'vi_VN' : 'en_US',
      ),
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
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: disableAnimations,
            ),
            child: child!,
          ),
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

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate((w) => w is LabeledField && w.label == label),
    matching: find.byType(TextField),
  );
  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.enterText(field(label), text);
    await tester.pump();
  }

  Future<void> goStep(WidgetTester tester, int step) async {
    await tester.tap(find.byKey(ValueKey('step-$step')));
    await tester.pumpAndSettle();
  }

  /// Accepts the "no warranty" question when it comes up.
  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    final anyway = find.text('Vẫn lưu');
    if (anyway.evaluate().isNotEmpty) {
      await tester.tap(anyway);
      await tester.pumpAndSettle();
    }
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
    await type(tester, 'Tên đồ', 'Tủ lạnh');
    await goStep(tester, 2);
    await tester.tap(find.widgetWithText(InkWell, '12'));
    await tester.pump();
    expect(find.text('Cần ngày mua để tính hạn'), findsOneWidget);
    await goStep(tester, 1);

    await tapSave(tester);
    expect(find.text('Cần ngày mua để tính hạn'), findsOneWidget);
    expect(repo.created, isEmpty);
    await flushDraftTimer(tester);
  });

  testWidgets('an error inside a collapsed section opens that section', (
    tester,
  ) async {
    await openForm(
      tester,
      itemId: 'i1',
      existing: const Item(id: 'i1', name: 'Tủ'),
    );
    expect(field('Hãng'), findsNothing);

    await tester.tap(find.text('Chi tiết sản phẩm'));
    await tester.pumpAndSettle();
    await type(tester, 'Hãng', 'b' * 81);
    await tester.tap(find.text('Chi tiết sản phẩm'));
    await tester.pumpAndSettle();
    expect(field('Hãng'), findsNothing);

    await tapSave(tester);

    expect(field('Hãng'), findsOneWidget);
    expect(find.text('Quá dài (tối đa 80 ký tự)'), findsOneWidget);
    expect(repo.updated, isEmpty);
    await flushDraftTimer(tester);
  });

  group('saving from the bottom of a long form', () {
    const phone = Size(400, 800);

    Future<void> scrollToBottom(WidgetTester tester) async {
      await tester.dragUntilVisible(
        find.text('Chi tiết sản phẩm'),
        find.byType(Scrollable).first,
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chi tiết sản phẩm'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(field('Tên đồ').hitTestable(), findsNothing);
    }

    bool focused(WidgetTester tester, String label) => tester
        .widget<EditableText>(
          find.descendant(
            of: field(label),
            matching: find.byType(EditableText),
          ),
        )
        .focusNode
        .hasFocus;

    testWidgets('an empty name scrolls into view with its error and focus', (
      tester,
    ) async {
      await openForm(
        tester,
        size: phone,
        itemId: 'i1',
        existing: const Item(id: 'i1', name: 'Tủ'),
      );
      await type(tester, 'Tên đồ', '');
      await scrollToBottom(tester);

      await tapSave(tester);

      expect(field('Tên đồ').hitTestable(), findsOneWidget);
      expect(find.text('Cần nhập tên').hitTestable(), findsOneWidget);
      expect(focused(tester, 'Tên đồ'), isTrue);
      expect(repo.updated, isEmpty);
      await flushDraftTimer(tester);
    });

    testWidgets('reduce motion shortens the scroll to the error', (
      tester,
    ) async {
      await openForm(
        tester,
        size: phone,
        disableAnimations: true,
        itemId: 'i1',
        existing: const Item(id: 'i1', name: 'Tủ'),
      );
      await type(tester, 'Tên đồ', '');
      await scrollToBottom(tester);

      await tester.tap(find.text('Lưu'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 110));

      expect(field('Tên đồ').hitTestable(), findsOneWidget);
      await tester.pumpAndSettle();
      await flushDraftTimer(tester);
    });
  });

  group('wizard', () {
    testWidgets('each step shows only its own fields', (tester) async {
      await openForm(tester);
      expect(find.text('1/3 · Cơ bản'), findsNothing);
      expect(find.textContaining('Cơ bản'), findsOneWidget);
      expect(field('Tên đồ'), findsOneWidget);
      expect(field('Giá'), findsOneWidget);
      expect(field('Số hóa đơn'), findsOneWidget);
      expect(find.byType(DateField), findsNothing);

      await tester.tap(find.text('Tiếp'));
      await tester.pumpAndSettle();
      expect(field('Tên đồ'), findsNothing);
      expect(field('Giá'), findsNothing);
      expect(find.byType(DateField), findsOneWidget);
      expect(field('Hãng'), findsNothing);

      await tester.tap(find.text('Tiếp'));
      await tester.pumpAndSettle();
      expect(field('Hãng'), findsOneWidget);
      expect(field('Ghi chú'), findsOneWidget);
      expect(
        find.ancestor(of: field('Hãng'), matching: find.byType(FormCard)),
        findsOneWidget,
      );
      expect(find.text('Tiếp'), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Lưu'), findsOneWidget);
    });

    testWidgets('back goes one step and keeps what was typed', (tester) async {
      await openForm(tester);
      await type(tester, 'Tên đồ', 'Tủ');
      await goStep(tester, 3);
      await type(tester, 'Hãng', 'LG');

      await tester.tap(find.byIcon(AppIcons.arrowLeft));
      await tester.pumpAndSettle();
      expect(find.byType(DateField), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(field('Tên đồ'), findsOneWidget);
      expect(find.text('Bỏ thay đổi?'), findsNothing);

      await goStep(tester, 3);
      expect(find.text('LG'), findsOneWidget);
      await flushDraftTimer(tester);
    });

    testWidgets('a name alone is enough to save from step 1', (tester) async {
      await openForm(tester);
      await type(tester, 'Tên đồ', 'Tủ');
      await tapSave(tester);
      expect(repo.created.single.name, 'Tủ');
    });

    testWidgets('saving without a warranty asks first', (tester) async {
      await openForm(tester);
      await type(tester, 'Tên đồ', 'Tủ');

      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();
      expect(find.text('Chưa có thời hạn bảo hành'), findsOneWidget);
      expect(repo.created, isEmpty);

      await tester.tap(find.text('Thêm bảo hành'));
      await tester.pumpAndSettle();
      expect(find.byType(DateField), findsOneWidget);
      expect(repo.created, isEmpty);
      await flushDraftTimer(tester);
    });

    testWidgets('an item with a warranty saves without asking', (tester) async {
      await openForm(tester);
      await type(tester, 'Tên đồ', 'Tủ');
      await goStep(tester, 2);
      await tester.tap(find.byType(DateField));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(InkWell, '12'));
      await tester.pump();

      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();
      expect(find.text('Chưa có thời hạn bảo hành'), findsNothing);
      expect(repo.created, hasLength(1));
    });

    testWidgets('save jumps to the step holding the error', (tester) async {
      await openForm(tester);
      await type(tester, 'Tên đồ', 'Tủ');
      await goStep(tester, 3);
      await type(tester, 'Hãng', 'b' * 81);
      await goStep(tester, 1);

      await tapSave(tester);

      expect(find.text('Quá dài (tối đa 80 ký tự)'), findsOneWidget);
      expect(repo.created, isEmpty);
      await flushDraftTimer(tester);
    });

    testWidgets('code fields are typed as printed', (tester) async {
      await openForm(tester);
      TextField at(String label) => tester.widget<TextField>(field(label));
      expect(
        at('Số hóa đơn').textCapitalization,
        TextCapitalization.characters,
      );
      expect(at('Số hóa đơn').autocorrect, isFalse);
      expect(at('Tên đồ').autocorrect, isTrue);
      await goStep(tester, 3);
      for (final label in ['Số serial', 'Mã vạch']) {
        expect(at(label).textCapitalization, TextCapitalization.characters);
        expect(at(label).autocorrect, isFalse);
        expect(at(label).enableSuggestions, isFalse);
      }
      expect(at('Model').textCapitalization, TextCapitalization.none);
      expect(at('Model').enableSuggestions, isFalse);
      expect(at('Hãng').textCapitalization, TextCapitalization.sentences);
    });

    testWidgets('editing stays on one page', (tester) async {
      await openForm(
        tester,
        itemId: 'i1',
        existing: const Item(id: 'i1', name: 'Tủ'),
      );
      expect(find.text('Tiếp'), findsNothing);
      expect(field('Tên đồ'), findsOneWidget);
      expect(field('Giá'), findsOneWidget);
    });
  });

  testWidgets('leaving with changes asks to discard; keep editing stays', (
    tester,
  ) async {
    await openForm(tester);
    await type(tester, 'Tên đồ', 'Máy giặt');
    await tester.tap(find.byIcon(AppIcons.x));
    await tester.pumpAndSettle();
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);

    await tester.tap(find.text('Tiếp tục sửa'));
    await tester.pumpAndSettle();
    expect(field('Tên đồ'), findsOneWidget);

    await flushDraftTimer(tester);
    expect(drafts.drafts['new']?.name, 'Máy giặt');

    await tester.tap(find.byIcon(AppIcons.x));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Bỏ'));
    await tester.pumpAndSettle();
    expect(field('Tên đồ'), findsNothing);
    expect(drafts.drafts, isEmpty);
  });

  testWidgets('leaving without changes pops without a dialog', (tester) async {
    await openForm(tester);
    await tester.tap(find.byIcon(AppIcons.x));
    await tester.pumpAndSettle();
    expect(find.text('Bỏ thay đổi?'), findsNothing);
    expect(field('Tên đồ'), findsNothing);
  });

  testWidgets('successful save passes the entered data to SaveItem', (
    tester,
  ) async {
    await openForm(tester);
    await type(tester, 'Tên đồ', '  Máy giặt  ');
    await goStep(tester, 2);
    await tester.tap(find.byType(DateField).first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'OK'));
    await tester.pumpAndSettle();
    await goStep(tester, 1);
    await type(tester, 'Giá', '1.250.000');
    await type(tester, 'Nơi mua', 'Điện Máy Xanh');
    await goStep(tester, 2);
    await tester.tap(find.widgetWithText(InkWell, '12'));
    await tester.pump();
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
    expect(find.byType(ItemFormPage), findsNothing);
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
      await tester.tap(find.widgetWithText(InkWell, n));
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
    await type(tester, 'Tên đồ', 'Tủ lạnh');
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
    await goStep(tester, 3);
    expect(find.text('LG'), findsOneWidget);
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
    await type(tester, 'Tên đồ', 'Tivi phòng khách');
    expect(find.text('Chưa phân loại'), findsOneWidget);
    expect(find.text('Chưa có phòng'), findsOneWidget);

    await tester.tap(find.text('Chưa phân loại'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tivi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chưa có phòng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Phòng khách'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa phân loại'), findsNothing);
    expect(find.text('Chưa có phòng'), findsNothing);

    await tapSave(tester);
    expect(repo.created.single.categoryId, 'sys_cat_television');
    expect(repo.created.single.roomId, 'sys_room_living');
  });

  Finder currencyBox(String code) =>
      find.ancestor(of: find.text(code), matching: find.byType(InputDecorator));

  String priceText(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).controller!.text;

  testWidgets(
    'price is reformatted on blur and when the currency changes (vi)',
    (tester) async {
      await openForm(tester);
      await type(tester, 'Tên đồ', 'Tủ');
      await type(tester, 'Giá', '1250000');
      await tester.tap(field('Nơi mua'));
      await tester.pump();
      expect(priceText(tester, 'Giá'), '1.250.000');

      await tester.tap(currencyBox('VND'));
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
    await type(tester, 'Item name', 'Fridge');
    await type(tester, 'Price', '1250.5');
    await tester.tap(field('Retailer'));
    await tester.pump();
    expect(priceText(tester, 'Price'), '1,250.50');

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save anyway'));
    await tester.pumpAndSettle();
    expect(repo.created.single.price, const Money(125050, 'USD'));
  });

  testWidgets('price box and currency box share the same top and height', (
    tester,
  ) async {
    await openForm(tester);
    final price = tester.getRect(field('Giá'));
    final currency = tester.getRect(currencyBox('VND'));
    expect(find.text('Tiền tệ'), findsOneWidget);
    expect(currency.top, price.top);
    expect(currency.height, price.height);
  });

  testWidgets('an invalid price shows an error and blocks saving', (
    tester,
  ) async {
    await openForm(tester);
    await type(tester, 'Tên đồ', 'Tủ');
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
    await type(tester, 'Tên đồ', 'Đang gõ');
    drafts.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Bạn có bản nháp chưa lưu'), findsNothing);
    expect(find.text('Đang gõ'), findsOneWidget);
    await flushDraftTimer(tester);
  });
  group('attachments', () {
    Future<void> addFile(
      WidgetTester tester,
      String button,
      String source,
    ) async {
      await tester.tap(find.widgetWithText(InkWell, button));
      await tester.pumpAndSettle();
      await tester.tap(find.text(source));
      await tester.pumpAndSettle();
    }

    Finder stagedTile(int n) => find.byKey(ValueKey('staged-staged-$n'));

    testWidgets('adding a photo shows its thumbnail', (tester) async {
      await openForm(tester);
      await addFile(tester, '+ Ảnh', 'Chọn ảnh từ thư viện');
      expect(stagedTile(1), findsOneWidget);
      expect(
        find.descendant(of: stagedTile(1), matching: find.byType(Image)),
        findsOneWidget,
      );
      expect(attachments.staged.single.kind, AttachmentKind.photo);
      expect(attachments.picker.requested, [PickSource.gallery]);
    });

    testWidgets('a blocked camera offers settings or a stored photo', (
      tester,
    ) async {
      await openForm(tester, camera: CameraPermission.permanentlyDenied);
      await addFile(tester, '+ Ảnh', 'Chụp ảnh');
      expect(find.text('Mở cài đặt'), findsOneWidget);
      expect(attachments.picker.requested, isEmpty);
      await tester.tap(find.text('Chọn ảnh'));
      await tester.pumpAndSettle();
      expect(attachments.picker.requested, [PickSource.gallery]);
      expect(attachments.staged, hasLength(1));
    });

    testWidgets('a granted camera opens without a primer', (tester) async {
      await openForm(tester);
      await addFile(tester, '+ Ảnh', 'Chụp ảnh');
      expect(attachments.picker.requested, [PickSource.camera]);
    });

    testWidgets('+ Hóa đơn presets the receipt kind and saves it', (
      tester,
    ) async {
      await openForm(tester);
      await tester.tap(find.widgetWithText(InkWell, '+ Hóa đơn'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Hóa đơn'))
            .selected,
        isTrue,
      );
      await tester.tap(find.text('Chụp ảnh'));
      await tester.pumpAndSettle();
      expect(attachments.staged.single.kind, AttachmentKind.receipt);

      await type(tester, 'Tên đồ', 'Tủ lạnh');
      await tapSave(tester);
      final saved = attachments.applied.single;
      expect(saved.$1, repo.created.single.id);
      expect(saved.$2, ['staged-1']);
      expect(saved.$4, [AttachmentKind.receipt]);
    });

    testWidgets('the kind can be changed in the sheet before picking', (
      tester,
    ) async {
      await openForm(tester);
      await tester.tap(find.widgetWithText(InkWell, '+ Ảnh'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Phiếu bảo hành'));
      await tester.pump();
      await tester.tap(find.text('Chọn tệp PDF'));
      await tester.pumpAndSettle();
      expect(attachments.staged.single.kind, AttachmentKind.warrantyCard);
      expect(attachments.picker.requested, [PickSource.pdf]);
    });

    testWidgets('storage full shows a message and keeps the form', (
      tester,
    ) async {
      await openForm(tester);
      await type(tester, 'Tên đồ', 'Tủ lạnh');
      attachments.stageFailure = const StorageFullFailure();
      await addFile(tester, '+ Ảnh', 'Chọn ảnh từ thư viện');
      expect(
        find.text('Bộ nhớ đầy. Hãy giải phóng dung lượng rồi thử lại.'),
        findsOneWidget,
      );
      expect(
        tester.widget<TextField>(field('Tên đồ')).controller!.text,
        'Tủ lạnh',
      );
      expect(find.byType(Image), findsNothing);
      await flushDraftTimer(tester);
    });

    testWidgets('a file over 25 MB shows a friendly message', (tester) async {
      await openForm(tester);
      attachments.picker.next = (_) =>
          const Err(ValidationFailure('too large', [AttachmentError.tooLarge]));
      await addFile(tester, '+ Ảnh', 'Chọn ảnh từ thư viện');
      expect(find.text('Tệp quá lớn (tối đa 25 MB).'), findsOneWidget);
    });

    testWidgets('an unsupported file gets its own message', (tester) async {
      await openForm(tester);
      attachments.picker.next = (_) =>
          const Err(ValidationFailure('x', [AttachmentError.unsupportedType]));
      await addFile(tester, '+ Ảnh', 'Chọn ảnh từ thư viện');
      expect(
        find.text('Chỉ nhận ảnh JPEG, PNG, WebP hoặc PDF.'),
        findsOneWidget,
      );
    });

    testWidgets('an unreadable file gets its own message', (tester) async {
      await openForm(tester);
      attachments.picker.next = (_) =>
          const Err(ValidationFailure('x', [AttachmentError.corrupt]));
      await addFile(tester, '+ Ảnh', 'Chọn ảnh từ thư viện');
      expect(find.text('Không đọc được tệp này.'), findsOneWidget);
    });

    testWidgets('discarding a new item deletes its staged files', (
      tester,
    ) async {
      await openForm(tester);
      await addFile(tester, '+ Ảnh', 'Chọn ảnh từ thư viện');
      await tester.tap(find.byIcon(AppIcons.x));
      await tester.pumpAndSettle();
      expect(find.text('Bỏ thay đổi?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Bỏ'));
      await tester.pumpAndSettle();
      expect(attachments.discarded, ['staged-1']);
      expect(attachments.applied, isEmpty);
    });

    testWidgets('removing a staged file from the menu deletes it', (
      tester,
    ) async {
      await openForm(tester);
      await addFile(tester, '+ Ảnh', 'Chọn ảnh từ thư viện');
      await tester.tap(
        find.descendant(
          of: stagedTile(1),
          matching: find.byType(PopupMenuButton<void>),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa tệp'));
      await tester.pumpAndSettle();
      expect(stagedTile(1), findsNothing);
      expect(attachments.discarded, ['staged-1']);
    });

    testWidgets('an existing attachment can be removed on save', (
      tester,
    ) async {
      final backend = FakeAttachmentBackend();
      backend.existing['i1'] = [
        Attachment(
          id: 'a1',
          itemId: 'i1',
          kind: AttachmentKind.receipt,
          mimeType: 'application/pdf',
          fileName: 'bill.pdf',
          blobPath: 'attachments/a1.enc',
          sizeBytes: 10,
          sha256: 'x',
          source: AttachmentSource.file,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      ];
      await openForm(
        tester,
        itemId: 'i1',
        existing: const Item(id: 'i1', name: 'Tủ lạnh'),
        backend: backend,
      );
      final tile = find.byKey(const ValueKey('existing-a1'));
      expect(tile, findsOneWidget);
      expect(find.byIcon(AppIcons.filePdf), findsOneWidget);
      expect(find.byTooltip('Thao tác cho bill.pdf'), findsOneWidget);

      await tester.tap(
        find.descendant(of: tile, matching: find.byType(PopupMenuButton<void>)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa tệp'));
      await tester.pumpAndSettle();
      expect(tile, findsNothing);
      expect(backend.applied, isEmpty);

      await tapSave(tester);
      expect(backend.applied.single.$1, 'i1');
      expect(backend.applied.single.$3, ['a1']);
    });

    testWidgets('failed attachments are reported after the item is saved', (
      tester,
    ) async {
      await openForm(tester);
      attachments.applyFailures = 2;
      await addFile(tester, '+ Ảnh', 'Chọn ảnh từ thư viện');
      await type(tester, 'Tên đồ', 'Tủ lạnh');
      await tapSave(tester);
      expect(repo.created, hasLength(1));
      expect(
        find.text('Đã lưu Tủ lạnh\nĐã lưu đồ, nhưng 2 tệp chưa gắn được.'),
        findsOneWidget,
      );
    });

    testWidgets('closing while photos are attached after Save is ignored', (
      tester,
    ) async {
      await openForm(tester);
      await addFile(tester, '+ Ảnh', 'Chọn ảnh từ thư viện');
      await type(tester, 'Tên đồ', 'Tủ lạnh');
      attachments.applyGate = Completer<void>();
      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vẫn lưu'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byIcon(AppIcons.x));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Bỏ thay đổi?'), findsNothing);
      expect(find.byType(ItemFormPage), findsOneWidget);
      expect(attachments.discarded, isEmpty);
      attachments.applyGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ItemFormPage), findsNothing);
      expect(find.text('open'), findsOneWidget);
      expect(attachments.applied, hasLength(1));
    });
  });

  group('semantics', () {
    for (final (locale, label, hint) in [
      ('vi', 'Tên đồ', 'bắt buộc'),
      ('en', 'Item name', 'required'),
    ]) {
      testWidgets('name field reads "$label" with hint "$hint" ($locale)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await openForm(tester, locale: locale);

        final data = tester.getSemantics(field(label)).getSemanticsData();

        expect(data.label, label);
        expect(data.hint, hint);
        expect(data.hasAction(SemanticsAction.focus), isTrue);
        expect(data.hasAction(SemanticsAction.tap), isTrue);
        handle.dispose();
      });
    }

    for (final (locale, hint) in [('vi', 'bắt buộc'), ('en', 'required')]) {
      testWidgets('no other text field is announced as required ($locale)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await openForm(tester, locale: locale);

        final others = find.byType(TextField).evaluate().skip(1);
        expect(others, isNotEmpty);
        for (final element in others) {
          final data = tester
              .getSemantics(find.byElementPredicate((e) => e == element))
              .getSemanticsData();
          expect(data.hint, isNot(contains(hint)));
          expect(data.label, isNot(contains('*')));
        }
        handle.dispose();
      });
    }

    testWidgets('saving without a name announces the error', (tester) async {
      final handle = tester.ensureSemantics();
      final announced = <String>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, (
            message,
          ) async {
            final map = message as Map<Object?, Object?>;
            if (map['type'] == 'announce') {
              announced.add((map['data'] as Map)['message'] as String);
            }
          });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<dynamic>(
              SystemChannels.accessibility,
              null,
            ),
      );
      await openForm(tester);

      await tapSave(tester);

      expect(announced, ['Cần nhập tên']);
      handle.dispose();
    });
  });

  testWidgets('text at 200% does not overflow', (tester) async {
    await openForm(tester, textScale: 2, size: const Size(360, 800));
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView).first, const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('category and room stack from 130% text', (tester) async {
    await openForm(tester, size: const Size(360, 2400), textScale: 1.3);
    expect(
      tester.getTopLeft(find.text('Phòng').first).dy,
      greaterThan(tester.getTopLeft(find.text('Danh mục').first).dy),
    );
  });
}
