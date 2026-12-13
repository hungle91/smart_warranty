import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/core/files/pdf_rasterizer.dart';
import 'package:smart_warranty/core/default_currency.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_strip_controller.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/providers.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_picker.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/application/item_form_controller.dart';
import 'package:smart_warranty/features/items/application/item_form_state.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/scan/application/scan_review_controller.dart';
import 'package:smart_warranty/features/scan/domain/form_merger.dart';
import 'package:smart_warranty/features/scan/application/camera_permission_gate.dart';
import 'package:smart_warranty/features/scan/presentation/scan_review_page.dart';
import 'package:smart_warranty/features/scan/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';
import 'package:smart_warranty/features/warranty/presentation/warranty_end_preview.dart';

import '../../support/finders.dart';
import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';
import '../../support/receipt_loader.dart';
import '../../support/scan_fakes.dart';

const _receipt = [
  'Samsung',
  'Model: QA55Q60D',
  'Ngày: 12/11/2026',
  'Tổng cộng: 14.990.000 ₫',
];

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeAttachmentBackend backend;
  late FakeItemRepo repo;
  late FakeOcrGateway ocr;
  late FakeUsageReporter reporter;
  late FakeCameraPermissionGateway camera;
  late FakeDraftStore drafts;
  late ProviderContainer container;

  Future<void> pumpReview(
    WidgetTester tester, {
    List<String> lines = _receipt,
    bool stageFailure = false,
    PickedInput? input,
    Completer<void>? gate,
    PdfRasterizer? pdf,
    FakeSettingsStore? store,
    Size size = const Size(800, 2400),
    bool reduceMotion = false,
    List<Item> items = const [],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    backend = FakeAttachmentBackend();
    if (stageFailure) backend.stageFailure = const UnknownFailure('boom');
    repo = FakeItemRepo(items: items);
    ocr = FakeOcrGateway()
      ..lines = lines
      ..gate = gate;
    reporter = FakeUsageReporter();
    camera = FakeCameraPermissionGateway()..state = CameraPermission.granted;
    drafts = FakeDraftStore();
    final overrides = <Override>[
      ...backend.overrides,
      itemRepositoryProvider.overrideWithValue(repo),
      draftStoreProvider.overrideWithValue(drafts),
      classifierRepositoryProvider.overrideWith(
        (ref, kind) => FakeClassifierRepo(),
      ),
      initialSettingsProvider.overrideWithValue(const {}),
      deviceLocaleProvider.overrideWithValue('vi_VN'),
      clockProvider.overrideWithValue(() => DateTime(2026, 11, 20, 9)),
      if (pdf != null) pdfRasterizerProvider.overrideWithValue(pdf),
      ocrGatewayProvider.overrideWithValue(ocr),
      if (store == null)
        ocrUsageReporterProvider.overrideWithValue(reporter)
      else
        settingsStoreProvider.overrideWithValue(store),
      cameraPermissionGatewayProvider.overrideWithValue(camera),
      ocrParseRunnerProvider.overrideWithValue((f) async => f()),
      receiptParserProvider.overrideWith((ref) async => loadReceiptParser()),
    ];
    container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);
    container
        .read(scanHandoffProvider.notifier)
        .put(
          input ??
              PickedInput(
                name: 'receipt.jpg',
                bytes: sampleJpg(),
                source: AttachmentSource.camera,
              ),
        );
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(
          path: '/item/scan-review',
          builder: (_, _) => const ScanReviewPage(),
        ),
        GoRoute(
          path: '/item/new',
          builder: (_, state) => ItemFormPage(
            fromScan: state.uri.queryParameters['source'] == 'scan',
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('vi'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: reduceMotion),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(router.push('/item/scan-review'));
    await tester.pump();
    gate == null
        ? await tester.pumpAndSettle()
        : await tester.pump(const Duration(milliseconds: 500));
  }

  Finder field(String label) => labeledTextField(label);

  testWidgets('the reading text has a backing over the receipt', (
    tester,
  ) async {
    final gate = Completer<void>();
    await pumpReview(tester, gate: gate);
    final backing = tester
        .widgetList<DecoratedBox>(
          find.ancestor(
            of: find.byType(CircularProgressIndicator),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((b) => (b.decoration as BoxDecoration).color?.a ?? 0);
    expect(backing.first, greaterThan(0.8));
    gate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('the skeleton pulses while reading', (tester) async {
    final gate = Completer<void>();
    await pumpReview(tester, gate: gate);
    final pulse = find.descendant(
      of: find.byKey(const ValueKey('reading')),
      matching: find.byType(FadeTransition),
    );
    double opacity() => tester.widget<FadeTransition>(pulse).opacity.value;
    await tester.pump(const Duration(milliseconds: 600));
    expect(opacity(), lessThan(1));
    expect(opacity(), greaterThanOrEqualTo(0.5));
    gate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('the skeleton stays solid with Reduce motion', (tester) async {
    final gate = Completer<void>();
    await pumpReview(tester, gate: gate, reduceMotion: true);
    final pulse = find.descendant(
      of: find.byKey(const ValueKey('reading')),
      matching: find.byType(FadeTransition),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.widget<FadeTransition>(pulse).opacity.value, 1);
    gate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('fields read from the receipt carry the "from receipt" mark', (
    tester,
  ) async {
    await pumpReview(tester);
    expect(find.text('Kiểm tra thông tin'), findsOneWidget);
    expect(find.text('Từ hóa đơn'), findsNWidgets(5));
    expect(find.text('Đã tìm thấy 5 thông tin'), findsOneWidget);
    expect(reporter.reports, [true]);
  });

  testWidgets('the required name comes before the optional fields', (
    tester,
  ) async {
    await pumpReview(tester);
    double top(Finder f) => tester.getTopLeft(f).dy;
    final name = top(field('Tên đồ'));
    expect(name, lessThan(top(find.text('Bảo hành'))));
    expect(name, lessThan(top(find.text('Ngày mua'))));
    expect(name, lessThan(top(field('Model'))));
    expect(name, lessThan(top(field('Hãng'))));
    expect(name, lessThan(top(field('Giá'))));
  });

  testWidgets('the "from receipt" mark goes when the value is edited or '
      'cleared, and returns when it matches again', (tester) async {
    await pumpReview(tester);
    expect(find.text('Từ hóa đơn'), findsNWidgets(5));

    await tester.enterText(field('Model'), 'QA65Q60D');
    await tester.pump();
    expect(find.text('Từ hóa đơn'), findsNWidgets(4));

    await tester.enterText(field('Model'), '');
    await tester.pump();
    expect(find.text('Từ hóa đơn'), findsNWidgets(4));

    await tester.enterText(field('Model'), 'QA55Q60D');
    await tester.pump();
    expect(find.text('Từ hóa đơn'), findsNWidgets(5));
    expect(find.text('Đã tìm thấy 5 thông tin'), findsOneWidget);
  });

  group('warranty chips', () {
    testWidgets('say the unit, once, on each chip', (tester) async {
      await pumpReview(tester);
      expect(find.text('12 tháng'), findsOneWidget);
      expect(find.text('24 tháng'), findsOneWidget);
      expect(find.text('36 tháng'), findsOneWidget);
      expect(find.text('tháng'), findsNothing);
    });

    testWidgets('picking one shows the end date, clearing it hides it', (
      tester,
    ) async {
      await pumpReview(tester);
      expect(find.byType(WarrantyEndPreview), findsNothing);
      await tester.tap(find.text('12 tháng'));
      await tester.pumpAndSettle();
      expect(find.byType(WarrantyEndPreview), findsOneWidget);
      await tester.tap(find.text('12 tháng'));
      await tester.pumpAndSettle();
      expect(find.byType(WarrantyEndPreview), findsNothing);
    });
  });

  testWidgets('found and empty fields line up', (tester) async {
    await pumpReview(tester);
    expect(
      tester.getTopLeft(field('Model')).dx,
      tester.getTopLeft(field('Số serial')).dx,
    );
  });

  group('announcing the result', () {
    late List<String> announced;

    void listen(WidgetTester tester) {
      announced = [];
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
    }

    testWidgets('how many details were found', (tester) async {
      listen(tester);
      await pumpReview(tester);
      expect(announced, ['Đã tìm thấy 5 thông tin']);
    });

    testWidgets('that nothing could be read', (tester) async {
      listen(tester);
      await pumpReview(tester, lines: const []);
      expect(announced, hasLength(1));
      expect(announced.single, startsWith('Không đọc được chữ'));
    });
  });

  testWidgets('a scan that fills fields costs one free scan', (tester) async {
    final store = FakeSettingsStore();
    await pumpReview(tester, store: store);
    await tester.pump();
    expect(await container.read(ocrFreeLeftProvider.future), 9);
  });

  testWidgets('an empty read keeps all ten free scans', (tester) async {
    final store = FakeSettingsStore();
    await pumpReview(tester, lines: const [], store: store);
    await tester.pump();
    expect(await container.read(ocrFreeLeftProvider.future), 10);
  });

  testWidgets('an edited field is what Save hands to SaveItem', (tester) async {
    await pumpReview(tester);
    await tester.enterText(field('Model'), 'QA65Q60D');
    await tester.enterText(field('Tên đồ'), 'Tivi Samsung');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    final saved = repo.created.single;
    expect(saved.model, 'QA65Q60D');
    expect(saved.brand, 'Samsung');
    expect(saved.name, 'Tivi Samsung');
    expect(backend.applied.single.$4, [AttachmentKind.receipt]);
  });

  group('saving with an error off screen', () {
    const phone = Size(400, 560);

    bool focused(WidgetTester tester, Finder f) => tester
        .widget<EditableText>(
          find.descendant(of: f, matching: find.byType(EditableText)),
        )
        .focusNode
        .hasFocus;

    Future<void> scrollToEnd(WidgetTester tester) async {
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
    }

    testWidgets('an empty name scrolls into view with its error and focus', (
      tester,
    ) async {
      await pumpReview(tester, size: phone);
      await tester.enterText(field('Tên đồ'), '');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await scrollToEnd(tester);
      expect(field('Tên đồ').hitTestable(), findsNothing);

      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();

      expect(field('Tên đồ').hitTestable(), findsOneWidget);
      expect(find.text('Cần nhập tên').hitTestable(), findsOneWidget);
      expect(focused(tester, field('Tên đồ')), isTrue);
      expect(repo.created, isEmpty);
    });

    testWidgets('the first error in on-screen order wins', (tester) async {
      await pumpReview(tester, size: phone);
      await tester.enterText(field('Giá'), '--');
      await tester.enterText(field('Tên đồ'), '');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await scrollToEnd(tester);

      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();

      expect(field('Tên đồ').hitTestable(), findsOneWidget);
      expect(focused(tester, field('Tên đồ')), isTrue);
      expect(focused(tester, field('Giá')), isFalse);
      expect(repo.created, isEmpty);
    });
  });

  testWidgets('an empty read says so and still keeps the receipt photo', (
    tester,
  ) async {
    await pumpReview(tester, lines: const []);
    expect(
      find.text(
        'Không đọc được chữ trên hóa đơn. Bạn vẫn có thể nhập tay – ảnh đã được đính kèm.',
      ),
      findsOneWidget,
    );
    expect(reporter.reports, [false]);
    final strip = container.read(attachmentStripProvider(null));
    expect(strip.staged.single.kind, AttachmentKind.receipt);
  });

  testWidgets('Retake opens the camera and reads the new photo', (
    tester,
  ) async {
    await pumpReview(tester, lines: const []);
    await tester.tap(find.text('Chụp lại'));
    await tester.pumpAndSettle();
    expect(backend.picker.requested, [PickSource.camera]);
    expect(ocr.reads, 2);
    expect(reporter.reports.length, 2);
  });

  testWidgets('a photo that cannot be attached is reported', (tester) async {
    await pumpReview(tester, lines: _receipt, stageFailure: true);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('More details keeps one receipt and the filled fields', (
    tester,
  ) async {
    await pumpReview(tester);
    await tester.tap(find.text('Thêm chi tiết'));
    await tester.pumpAndSettle();
    expect(find.text('Thêm đồ'), findsOneWidget);
    expect(container.read(attachmentStripProvider(null)).staged, hasLength(1));
    await tester.tap(find.byKey(const ValueKey('step-3')));
    await tester.pumpAndSettle();
    expect(find.text('QA55Q60D'), findsOneWidget);
  });

  testWidgets('a PDF is read through its rendered first page', (tester) async {
    await pumpReview(
      tester,
      pdf: _OnePagePdf(),
      input: PickedInput(
        name: 'r.pdf',
        bytes: Uint8List.fromList('%PDF-1.4'.codeUnits),
        source: AttachmentSource.file,
      ),
    );
    expect(ocr.reads, 1);
    expect(find.text('Đã tìm thấy 5 thông tin'), findsOneWidget);
  });

  group('Back', () {
    const title = 'Bỏ thông tin đã quét?';
    final discard = find.widgetWithText(TextButton, 'Bỏ');

    Future<void> back(WidgetTester tester) async {
      await tester.tap(find.byType(BackButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('while reading asks, and Discard leaves without a charge', (
      tester,
    ) async {
      final gate = Completer<void>();
      await pumpReview(tester, gate: gate);
      await back(tester);
      expect(find.text(title), findsOneWidget);
      await tester.tap(discard);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(ScanReviewPage), findsNothing);
      gate.complete();
      await tester.pump(const Duration(milliseconds: 100));
      expect(reporter.reports, isEmpty);
    });

    testWidgets('after reading asks, and Keep editing keeps everything', (
      tester,
    ) async {
      await pumpReview(tester);
      await back(tester);
      expect(find.text(title), findsOneWidget);
      await tester.tap(find.text('Tiếp tục sửa'));
      await tester.pumpAndSettle();
      expect(find.byType(ScanReviewPage), findsOneWidget);
      expect(find.text('QA55Q60D'), findsOneWidget);
      expect(
        container.read(attachmentStripProvider(null)).staged,
        hasLength(1),
      );
      expect(backend.discarded, isEmpty);
      expect(reporter.reports, [true]);
    });

    testWidgets('after an edit, Discard clears the draft and the photo', (
      tester,
    ) async {
      await pumpReview(tester);
      await tester.enterText(field('Model'), 'QA65Q60D');
      await tester.pump(const Duration(seconds: 2));
      expect(drafts.drafts['scan']?.model, 'QA65Q60D');
      await back(tester);
      await tester.tap(discard);
      await tester.pumpAndSettle();
      expect(find.byType(ScanReviewPage), findsNothing);
      expect(drafts.drafts, isEmpty);
      expect(backend.discarded, hasLength(1));
      expect(reporter.reports, [true]);
    });

    testWidgets('after Save leaves without asking', (tester) async {
      await pumpReview(tester);
      await tester.enterText(field('Tên đồ'), 'Tivi Samsung');
      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();
      expect(repo.created, hasLength(1));
      expect(find.text(title), findsNothing);
      expect(find.byType(ScanReviewPage), findsNothing);
    });

    testWidgets('while the photo is attached after Save is ignored', (
      tester,
    ) async {
      await pumpReview(tester);
      backend.applyGate = Completer<void>();
      await tester.enterText(field('Tên đồ'), 'Tivi Samsung');
      await tester.tap(find.text('Lưu'));
      await tester.pump();
      await back(tester);
      expect(find.text(title), findsNothing);
      expect(find.byType(ScanReviewPage), findsOneWidget);
      expect(backend.discarded, isEmpty);
      backend.applyGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ScanReviewPage), findsNothing);
      expect(backend.applied, hasLength(1));
    });

    testWidgets('closing the page any way drops the scan draft only', (
      tester,
    ) async {
      await pumpReview(tester);
      drafts.drafts['new'] = const ItemFormValues(name: 'typed by hand');
      await tester.enterText(field('Model'), 'QA65Q60D');
      await tester.pump(const Duration(seconds: 2));
      expect(drafts.drafts, contains('scan'));
      Navigator.of(tester.element(find.byType(ScanReviewPage))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(ScanReviewPage), findsNothing);
      expect(drafts.drafts.keys, ['new']);
      expect(drafts.drafts['new']?.name, 'typed by hand');
    });
  });

  testWidgets('a different reading of a filled field is offered, then used', (
    tester,
  ) async {
    await pumpReview(tester);
    ocr.lines = const ['LG', 'Model: QA55Q60D'];
    final args = (
      form: (
        base: null,
        initial: const ItemFormValues(currency: 'VND'),
        locale: 'vi',
        fromScan: true,
      ),
      input: PickedInput(
        name: 'b.jpg',
        bytes: sampleJpg(),
        source: AttachmentSource.camera,
      ),
    );
    final form = container.read(itemFormProvider(args.form).notifier);
    form.update((v) => v.copyWith(brand: 'Sony'));
    final review = container.read(scanReviewProvider(args).notifier);
    container.listen(scanReviewProvider(args), (_, _) {});
    await review.retake(args.input);
    await tester.pumpAndSettle();
    final proposal = container
        .read(scanReviewProvider(args))
        .proposals
        .singleWhere((p) => p.field == ReceiptField.brand);
    expect(proposal.fromReceipt, 'LG');
    review.acceptProposal(proposal);
    expect(container.read(itemFormProvider(args.form)).values.brand, 'LG');
  });

  group('warranty term from the receipt', () {
    const withTerm = [..._receipt, 'Bảo hành 24 tháng'];

    bool selected(WidgetTester tester, String label) => tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
        .selected;

    testWidgets('is offered, never filled, and used on request', (
      tester,
    ) async {
      await pumpReview(tester, lines: withTerm);
      expect(find.text('Hóa đơn ghi: 24 tháng'), findsOneWidget);
      expect(selected(tester, '24 tháng'), isFalse);

      await tester.tap(find.text('Dùng'));
      await tester.pumpAndSettle();
      expect(selected(tester, '24 tháng'), isTrue);
      expect(find.text('Hóa đơn ghi: 24 tháng'), findsNothing);
      expect(find.byType(WarrantyEndPreview), findsOneWidget);
    });

    testWidgets('goes away once the same months are picked by hand', (
      tester,
    ) async {
      await pumpReview(tester, lines: withTerm);
      await tester.tap(find.text('24 tháng'));
      await tester.pumpAndSettle();
      expect(find.text('Hóa đơn ghi: 24 tháng'), findsNothing);
    });

    testWidgets('two different terms offer nothing', (tester) async {
      await pumpReview(
        tester,
        lines: const [
          ..._receipt,
          'Bảo hành máy 24 tháng',
          'Bảo hành pin 6 tháng',
        ],
      );
      expect(find.textContaining('Hóa đơn ghi: '), findsNothing);
    });
  });

  group('warranty term from history', () {
    final past = Item(
      id: 'old',
      name: 'Tivi cũ',
      brand: 'samsung',
      warranty: const WarrantyMonths(36),
    );

    testWidgets('is offered when the receipt shows none, and used', (
      tester,
    ) async {
      await pumpReview(tester, items: [past]);
      expect(
        find.text('Lần trước bạn nhập 36 tháng cho Samsung'),
        findsOneWidget,
      );
      await tester.tap(find.text('Dùng'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '36 tháng'))
            .selected,
        isTrue,
      );
      expect(find.textContaining('Lần trước'), findsNothing);
    });

    testWidgets('is hidden once the user picks a term', (tester) async {
      await pumpReview(tester, items: [past]);
      await tester.tap(find.text('12 tháng'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Lần trước'), findsNothing);
    });

    testWidgets('yields to a term read from the receipt', (tester) async {
      await pumpReview(
        tester,
        items: [past],
        lines: const [..._receipt, 'Bảo hành 24 tháng'],
      );
      expect(find.textContaining('Lần trước'), findsNothing);
      expect(find.text('Hóa đơn ghi: 24 tháng'), findsOneWidget);
    });

    testWidgets('nothing to match gives no hint', (tester) async {
      await pumpReview(tester, lines: const ['Ngày: 12/11/2026']);
      expect(find.textContaining('Lần trước'), findsNothing);
    });
  });

  testWidgets('a warranty proposal alone does not cost a free scan', (
    tester,
  ) async {
    await pumpReview(tester, lines: const ['Bảo hành 24 tháng']);
    expect(reporter.reports, [false]);
  });

  testWidgets('a category read from the receipt reaches the saved item', (
    tester,
  ) async {
    await pumpReview(
      tester,
      lines: const ['Tivi Samsung 55 inch', 'Ngày: 12/11/2026'],
    );
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(repo.created.single.categoryId, 'sys_cat_television');
  });
}

class _OnePagePdf implements PdfRasterizer {
  @override
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72}) async =>
      sampleJpg();

  @override
  Stream<PdfPageImage> pages(Uint8List pdf, {required int limit}) =>
      const Stream.empty();

  @override
  Future<PdfPageImage?> page(Uint8List pdf, {required int index}) async => null;
}
