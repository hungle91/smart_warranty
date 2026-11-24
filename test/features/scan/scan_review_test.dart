import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_strip_controller.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_picker.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/scan/application/camera_permission_gate.dart';
import 'package:smart_warranty/features/scan/presentation/scan_review_page.dart';
import 'package:smart_warranty/features/scan/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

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
  late ProviderContainer container;

  Future<void> pumpReview(
    WidgetTester tester, {
    List<String> lines = _receipt,
    bool stageFailure = false,
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    backend = FakeAttachmentBackend();
    if (stageFailure) backend.stageFailure = const UnknownFailure('boom');
    repo = FakeItemRepo();
    ocr = FakeOcrGateway()..lines = lines;
    reporter = FakeUsageReporter();
    camera = FakeCameraPermissionGateway()..state = CameraPermission.granted;
    final overrides = <Override>[
      ...backend.overrides,
      itemRepositoryProvider.overrideWithValue(repo),
      draftStoreProvider.overrideWithValue(FakeDraftStore()),
      classifierRepositoryProvider.overrideWith(
        (ref, kind) => FakeClassifierRepo(),
      ),
      initialSettingsProvider.overrideWithValue(const {}),
      clockProvider.overrideWithValue(() => DateTime(2026, 11, 20, 9)),
      ocrGatewayProvider.overrideWithValue(ocr),
      ocrUsageReporterProvider.overrideWithValue(reporter),
      cameraPermissionGatewayProvider.overrideWithValue(camera),
      receiptParserProvider.overrideWith((ref) async => loadReceiptParser()),
    ];
    container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);
    container
        .read(scanHandoffProvider.notifier)
        .put(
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
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(router.push('/item/scan-review'));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  testWidgets('fields read from the receipt carry the "from receipt" mark', (
    tester,
  ) async {
    await pumpReview(tester);
    expect(find.text('Kiểm tra thông tin'), findsOneWidget);
    expect(find.text('Từ hóa đơn'), findsNWidgets(5));
    expect(find.text('Đã tìm thấy 5 thông tin'), findsOneWidget);
    expect(reporter.reports, [true]);
  });

  testWidgets('an edited field is what Save hands to SaveItem', (tester) async {
    await pumpReview(tester);
    await tester.enterText(field('Model'), 'QA65Q60D');
    await tester.enterText(field('Tên đồ *'), 'Tivi Samsung');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    final saved = repo.created.single;
    expect(saved.model, 'QA65Q60D');
    expect(saved.brand, 'Samsung');
    expect(saved.name, 'Tivi Samsung');
    expect(backend.applied.single.$4, [AttachmentKind.receipt]);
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
    await tester.tap(find.text('Mở camera'));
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
    expect(find.text('QA55Q60D'), findsOneWidget);
  });
}
