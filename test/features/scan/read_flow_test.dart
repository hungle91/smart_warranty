import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/default_currency.dart';
import 'package:smart_warranty/core/entitlements/ocr_quota_counter.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_share_controller.dart';
import 'package:smart_warranty/features/attachments/application/attachment_use_cases.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_picker.dart';
import 'package:smart_warranty/features/attachments/presentation/attachment_viewer_page.dart';
import 'package:smart_warranty/features/attachments/providers.dart';
import 'package:smart_warranty/features/items/application/item_form_state.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/presentation/item_detail_page.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/scan/application/camera_permission_gate.dart';
import 'package:smart_warranty/features/scan/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';
import '../../support/receipt_loader.dart';
import '../../support/reminder_fakes.dart';
import '../../support/scan_fakes.dart';

const _label = ['SAMSUNG', 'MODEL: WW90T504', 'S/N: 0B2X5DBR'];
const _receipt = [
  'Điện Máy Xanh',
  'Ngày: 01/06/2026',
  'S/N: 0B2X5DBR',
  'Tổng cộng: 14.990.000 ₫',
];

class _NoShare implements AttachmentShare {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Attachment _file(AttachmentKind kind) => Attachment(
  id: 'a1',
  itemId: 'i1',
  kind: kind,
  mimeType: 'image/jpeg',
  fileName: 'a1.jpg',
  blobPath: 'attachments/a1.enc',
  sizeBytes: 10,
  sha256: 'x',
  source: AttachmentSource.gallery,
  createdAt: DateTime.utc(2026),
);

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeItemRepo repo;
  late FakeAttachmentBackend backend;
  late FakeOcrGateway ocr;
  late FakeSettingsStore settings;

  int used() => int.parse(settings.written[OcrQuotaCounter.usesKey] ?? '0');

  Future<void> pump(
    WidgetTester tester,
    String path, {
    Item item = const Item(id: 'i1', name: 'Máy giặt'),
    List<String> lines = _label,
    AttachmentKind kind = AttachmentKind.receipt,
    int usedBefore = 0,
    Size size = const Size(800, 2400),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeItemRepo(items: [item]);
    backend = FakeAttachmentBackend();
    if (path.startsWith('/attachment')) backend.existing['i1'] = [_file(kind)];
    ocr = FakeOcrGateway()..lines = lines;
    settings = FakeSettingsStore()
      ..written[OcrQuotaCounter.monthKey] = '2026-06'
      ..written[OcrQuotaCounter.usesKey] = '$usedBefore';
    final router = GoRouter(
      initialLocation: path,
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(
          path: '/item/:id',
          builder: (_, s) => ItemDetailPage(itemId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/form',
          builder: (_, _) =>
              const ItemFormPage(itemId: 'i1', focus: ItemField.serial),
        ),
        GoRoute(
          path: '/attachment/:id',
          builder: (_, s) =>
              AttachmentViewerPage(attachmentId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/paywall',
          builder: (_, s) => Scaffold(
            body: Text('paywall ${s.uri.queryParameters['reason']}'),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...backend.overrides,
          ...reminderOverrides(FakeReminderStore()),
          attachmentRepositoryProvider.overrideWithValue(
            FakeAttachmentRepository([_file(kind)]),
          ),
          attachmentContentProvider.overrideWith(
            (ref, id) async => Ok(InMemoryContent(sampleJpg(), 'image/jpeg')),
          ),
          attachmentShareProvider.overrideWithValue(_NoShare()),
          itemRepositoryProvider.overrideWithValue(repo),
          draftStoreProvider.overrideWithValue(FakeDraftStore()),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(),
          ),
          initialSettingsProvider.overrideWithValue(const {}),
          settingsStoreProvider.overrideWithValue(settings),
          deviceLocaleProvider.overrideWithValue('vi_VN'),
          clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 9)),
          cameraPermissionGatewayProvider.overrideWithValue(
            FakeCameraPermissionGateway()..state = CameraPermission.granted,
          ),
          ocrGatewayProvider.overrideWithValue(ocr),
          ocrParseRunnerProvider.overrideWithValue((f) async => f()),
          receiptParserProvider.overrideWith(
            (ref) async => loadReceiptParser(),
          ),
        ],
        child: MaterialApp.router(
          locale: const Locale('vi'),
          theme: buildTheme(Brightness.light),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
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

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> scan(WidgetTester tester, [String source = 'Chụp ảnh']) async {
    await tap(tester, find.text('Quét nhãn máy'));
    await tap(tester, find.text(source));
  }

  Finder box(String label) =>
      find.byWidgetPredicate((w) => w is Checkbox && w.semanticLabel == label);
  bool ticked(WidgetTester tester, String label) =>
      tester.widget<Checkbox>(box(label)).value!;
  Finder input(String text) => find.widgetWithText(TextField, text);

  group('label scan from the item page', () {
    testWidgets('stores what was confirmed and charges one scan', (
      tester,
    ) async {
      await pump(tester, '/item/i1');
      await scan(tester);
      expect(used(), 0);
      expect(ticked(tester, 'Số serial'), isTrue);
      await tester.enterText(input('0B2X5DBR'), 'OB2X5DBR');
      await tap(tester, box('Hãng'));
      await tap(tester, find.text('Áp dụng'));
      final saved = repo.updated.single;
      expect(
        (saved.model, saved.serial, saved.brand),
        ('WW90T504', 'OB2X5DBR', null),
      );
      expect(used(), 1);
      expect(find.text('Đã lưu Máy giặt'), findsOneWidget);
      // The photo is only read.
      expect(backend.added, isEmpty);
      expect(backend.captures.value, isNull);
      expect(find.text('Quét nhãn máy'), findsNothing);
    });

    testWidgets('closing the sheet changes and charges nothing', (
      tester,
    ) async {
      await pump(tester, '/item/i1');
      await scan(tester);
      await tap(tester, find.byTooltip('Đóng'));
      expect(repo.updated, isEmpty);
      expect(used(), 0);
    });

    testWidgets('an unreadable label can be photographed again', (
      tester,
    ) async {
      await pump(tester, '/item/i1', lines: const []);
      await scan(tester);
      expect(find.textContaining('Không đọc được thông tin'), findsOneWidget);
      ocr.lines = _label;
      await tap(tester, find.text('Chụp lại'));
      await tap(tester, find.text('Chọn ảnh từ thư viện'));
      expect(input('0B2X5DBR'), findsOneWidget);
      expect(backend.picker.requested, [PickSource.camera, PickSource.gallery]);
      expect(used(), 0);
    });

    testWidgets('a value that is too long keeps the sheet open', (
      tester,
    ) async {
      await pump(tester, '/item/i1');
      await scan(tester);
      await tester.enterText(input('0B2X5DBR'), '1' * 65);
      await tap(tester, find.text('Áp dụng'));
      expect(find.text('Áp dụng'), findsOneWidget);
      expect(find.textContaining('64'), findsOneWidget);
      expect(repo.updated, isEmpty);
    });

    testWidgets('no free scans left opens the paywall before the camera', (
      tester,
    ) async {
      await pump(tester, '/item/i1', usedBefore: 10);
      await tap(tester, find.text('Quét nhãn máy'));
      expect(find.text('paywall ocr_limit'), findsOneWidget);
      expect(backend.picker.requested, isEmpty);
    });

    testWidgets('no button once the model and serial are known', (
      tester,
    ) async {
      await pump(
        tester,
        '/item/i1',
        item: const Item(id: 'i1', name: 'Tivi', model: 'M1', serial: 'S1'),
      );
      expect(find.text('Quét nhãn máy'), findsNothing);
    });

    testWidgets('the sheet fits a narrow phone at 200% text', (tester) async {
      await pump(tester, '/item/i1', size: const Size(360, 800), textScale: 2);
      await tester.scrollUntilVisible(find.text('Quét nhãn máy'), 200);
      await scan(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Áp dụng'), findsOneWidget);
    });
  });

  testWidgets('a label scan in the form fills it without saving', (
    tester,
  ) async {
    await pump(tester, '/form');
    await scan(tester);
    await tap(tester, find.text('Áp dụng'));
    expect(input('0B2X5DBR'), findsOneWidget);
    expect(input('WW90T504'), findsOneWidget);
    expect(repo.updated, isEmpty);
    expect(used(), 1);
  });

  group('read again', () {
    testWidgets('fills empty fields, and the total only when ticked', (
      tester,
    ) async {
      await pump(tester, '/attachment/a1', lines: _receipt);
      await tap(tester, find.text('Đọc lại'));
      expect(ticked(tester, 'Ngày mua'), isTrue);
      expect(ticked(tester, 'Tổng hóa đơn'), isFalse);
      await tap(tester, find.text('Áp dụng'));
      final saved = repo.updated.single;
      expect(saved.serial, '0B2X5DBR');
      expect(saved.purchaseDate, DateTime(2026, 6));
      expect(saved.price, isNull);
      expect(used(), 1);
    });

    testWidgets('a corrected value is ticked', (tester) async {
      await pump(tester, '/attachment/a1', lines: _receipt);
      await tap(tester, find.text('Đọc lại'));
      await tester.enterText(input('14.990.000'), '9.990.000');
      await tester.pumpAndSettle();
      expect(ticked(tester, 'Tổng hóa đơn'), isTrue);
      await tap(tester, find.text('Áp dụng'));
      expect(repo.updated.single.price, const Money(9990000, 'VND'));
    });

    testWidgets('shows the saved value beside a different one', (tester) async {
      await pump(
        tester,
        '/attachment/a1',
        lines: const ['S/N: 0B2X5DBR'],
        item: const Item(id: 'i1', name: 'Tivi', serial: 'OLD1'),
      );
      await tap(tester, find.text('Đọc lại'));
      expect(find.text('Hiện có: OLD1'), findsOneWidget);
      final apply = find.widgetWithText(FilledButton, 'Áp dụng');
      expect(tester.widget<FilledButton>(apply).onPressed, isNull);
      await tap(tester, box('Số serial'));
      await tap(tester, apply);
      expect(repo.updated.single.serial, '0B2X5DBR');
    });

    testWidgets('a warranty is stored once ticked, with a purchase date', (
      tester,
    ) async {
      await pump(
        tester,
        '/attachment/a1',
        kind: AttachmentKind.warrantyCard,
        lines: const ['Bảo hành: 24 tháng'],
      );
      await tap(tester, find.text('Đọc lại'));
      expect(ticked(tester, 'Bảo hành'), isFalse);
      await tap(tester, box('Bảo hành'));
      await tap(tester, find.text('Áp dụng'));
      expect(find.text('Cần ngày mua để tính hạn'), findsOneWidget);
      expect(repo.updated, isEmpty);

      await tester.pumpWidget(const SizedBox());
      await pump(
        tester,
        '/attachment/a1',
        kind: AttachmentKind.warrantyCard,
        lines: const ['Bảo hành: 24 tháng'],
        item: Item(id: 'i1', name: 'Tivi', purchaseDate: DateTime.utc(2026, 6)),
      );
      await tap(tester, find.text('Đọc lại'));
      await tap(tester, box('Bảo hành'));
      await tap(tester, find.text('Áp dụng'));
      expect(repo.updated.single.warranty, const WarrantyMonths(24));
    });

    testWidgets('says so when everything is saved already', (tester) async {
      await pump(
        tester,
        '/attachment/a1',
        lines: const ['S/N: 0B2X5DBR'],
        item: const Item(id: 'i1', name: 'Tivi', serial: '0B2X5DBR'),
      );
      await tap(tester, find.text('Đọc lại'));
      expect(find.textContaining('Không có gì mới'), findsOneWidget);
      expect(find.text('Chụp lại'), findsNothing);
      expect(used(), 0);
    });

    testWidgets('only for receipts and warranty cards', (tester) async {
      await pump(tester, '/attachment/a1', kind: AttachmentKind.warrantyCard);
      expect(find.text('Đọc lại'), findsOneWidget);
      await pump(tester, '/attachment/a1', kind: AttachmentKind.manual);
      await tester.pumpWidget(const SizedBox());
      await pump(tester, '/attachment/a1', kind: AttachmentKind.photo);
      expect(find.text('Đọc lại'), findsNothing);
    });
  });
}
