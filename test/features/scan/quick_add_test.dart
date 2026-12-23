import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/router.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_strip_controller.dart';
import 'package:smart_warranty/features/attachments/application/pending_capture_store.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_picker.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/scan/application/camera_permission_gate.dart';
import 'package:smart_warranty/features/scan/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/finders.dart';
import '../../support/fakes.dart';
import '../../support/receipt_loader.dart';
import '../../support/scan_fakes.dart';

const fridge = Item(id: 'i1', name: 'Tủ lạnh LG');

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeAttachmentBackend backend;
  late FakeCameraPermissionGateway gateway;

  Future<void> pumpHome(
    WidgetTester tester, {
    List<Item> items = const [fridge],
    Size size = const Size(800, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    backend = FakeAttachmentBackend();
    gateway = FakeCameraPermissionGateway();
    final overrides = <Override>[
      settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
      ...backend.overrides,
      cameraPermissionGatewayProvider.overrideWithValue(gateway),
      ocrGatewayProvider.overrideWithValue(FakeOcrGateway()),
      ocrParseRunnerProvider.overrideWithValue((f) async => f()),
      receiptParserProvider.overrideWith((ref) async => loadReceiptParser()),
      itemRepositoryProvider.overrideWithValue(FakeItemRepo(items: items)),
      draftStoreProvider.overrideWithValue(FakeDraftStore()),
      classifierRepositoryProvider.overrideWith(
        (ref, kind) => FakeClassifierRepo(const []),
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

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
  }

  /// A running flow keeps its spinner turning behind the permission dialogs,
  /// so pumpAndSettle would never return.
  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Finder inDialog(String text) =>
      find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

  bool enabled(WidgetTester tester, String title) =>
      tester
          .widget<InkWell>(
            find
                .ancestor(of: find.text(title), matching: find.byType(InkWell))
                .first,
          )
          .onTap !=
      null;

  Finder nameField() => labeledTextField('Tên đồ');

  AttachmentStripState strip(WidgetTester tester) {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    return container.read(attachmentStripProvider(null));
  }

  void expectReceiptForm(WidgetTester tester, AttachmentSource source) {
    expect(find.text('Kiểm tra thông tin'), findsOneWidget);
    final staged = strip(tester).staged.single;
    expect(staged.kind, AttachmentKind.receipt);
    expect(staged.source, source);
  }

  group('the sheet', () {
    testWidgets('it leads to adding room by room', (tester) async {
      await pumpHome(tester);
      await openSheet(tester);
      await tester.tap(find.text('Thêm nhanh theo phòng'));
      await tester.pumpAndSettle();
      expect(find.text('Bạn đang ở phòng nào?'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Quét hóa đơn'), findsNothing);
    });

    testWidgets('the FAB opens it with the entry points', (tester) async {
      await pumpHome(tester);
      await openSheet(tester);
      expect(find.text('Thêm đồ mới'), findsOneWidget);
      expect(find.text('Quét hóa đơn'), findsOneWidget);
      expect(find.text('Tự điền tên, ngày, giá'), findsOneWidget);
      expect(find.text('Nhập tay'), findsOneWidget);
      expect(find.text('Ảnh'), findsOneWidget);
      expect(find.text('PDF'), findsOneWidget);
      expect(find.text('Chọn ảnh/PDF có sẵn'), findsNothing);
      expect(find.text('Đặt hóa đơn trên nền tối, đủ sáng'), findsOneWidget);
      expect(find.text('Tệp sẽ được đính kèm, không tự đọc'), findsNothing);
      expect(nameField(), findsNothing);
    });

    testWidgets('the empty-state button opens it too', (tester) async {
      await pumpHome(tester, items: const []);
      await tester.tap(find.widgetWithText(FilledButton, 'Thêm đồ mới'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Thêm đồ mới'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('enter manually opens a blank form', (tester) async {
      await pumpHome(tester);
      await openSheet(tester);
      await tapText(tester, 'Nhập tay');
      expect(nameField(), findsOneWidget);
      expect(strip(tester).staged, isEmpty);
      expect(backend.picker.requested, isEmpty);
    });

    testWidgets('fits a 360 dp phone with 200% text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpHome(tester, size: const Size(360, 640));
      await openSheet(tester);
      expect(tester.takeException(), isNull);

      final photo = tester.getTopLeft(find.text('Ảnh'));
      final pdf = tester.getTopLeft(find.text('PDF'));
      final manual = tester.getTopLeft(find.text('Nhập tay'));
      expect(pdf.dy, greaterThan(photo.dy));
      expect(manual.dy, greaterThan(pdf.dy));
      expect(
        tester.getTopLeft(find.text('Còn 10 lượt')).dy,
        greaterThan(tester.getTopLeft(find.text('Tự điền tên, ngày, giá')).dy),
      );

      await tester.scrollUntilVisible(
        find.text('Nhập tay'),
        100,
        scrollable: find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('Thêm đồ mới').hitTestable(), findsOneWidget);
      expect(find.byTooltip('Đóng').hitTestable(), findsOneWidget);
    });

    testWidgets('stacks at Android 130% text, reported as 1.2999999', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.2999999;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpHome(tester, size: const Size(360, 640));
      await openSheet(tester);
      expect(
        tester.getTopLeft(find.text('Nhập tay')).dy,
        greaterThan(tester.getTopLeft(find.text('PDF')).dy),
      );
    });

    testWidgets('Photo and PDF sit side by side at 100% text', (tester) async {
      await pumpHome(tester, size: const Size(360, 640));
      await openSheet(tester);
      final photo = tester.getTopLeft(find.text('Ảnh'));
      final pdf = tester.getTopLeft(find.text('PDF'));
      expect(pdf.dy, photo.dy);
      expect(tester.getTopLeft(find.text('Nhập tay')).dy, greaterThan(pdf.dy));
    });
  });

  group('scan a receipt', () {
    testWidgets('permission granted: camera at once, then the form', (
      tester,
    ) async {
      await pumpHome(tester);
      gateway.state = CameraPermission.granted;
      PendingCapture? markerWhileOpen;
      final next = backend.picker.next;
      backend.picker.next = (source) {
        markerWhileOpen = backend.captures.value;
        return next(source);
      };
      await openSheet(tester);
      await tapText(tester, 'Quét hóa đơn');
      expect(find.byType(AlertDialog), findsNothing);
      expect(backend.picker.requested, [PickSource.camera]);
      expect(markerWhileOpen?.formKey, 'new');
      expect(markerWhileOpen?.kind, AttachmentKind.receipt);
      expect(backend.captures.value, isNull);
      expectReceiptForm(tester, AttachmentSource.camera);
      expect(gateway.requests, 0);
    });

    testWidgets('cancelling the camera stays on the sheet', (tester) async {
      await pumpHome(tester);
      gateway.state = CameraPermission.granted;
      backend.picker.next = (_) => const Ok(null);
      await openSheet(tester);
      await tapText(tester, 'Quét hóa đơn');
      expect(nameField(), findsNothing);
      expect(find.text('Thêm đồ mới'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(enabled(tester, 'Quét hóa đơn'), isTrue);
    });

    testWidgets('a picker failure is shown on the home page', (tester) async {
      await pumpHome(tester);
      gateway.state = CameraPermission.granted;
      backend.picker.next = (_) => const Err(UnknownFailure('boom'));
      await openSheet(tester);
      await tapText(tester, 'Quét hóa đơn');
      expect(nameField(), findsNothing);
      expect(find.text('Thêm đồ mới'), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('a double tap opens the camera once', (tester) async {
      await pumpHome(tester);
      gateway.state = CameraPermission.granted;
      await openSheet(tester);
      await tester.tap(find.text('Quét hóa đơn'));
      await tester.tap(find.text('Quét hóa đơn'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(backend.picker.requested, [PickSource.camera]);
    });

    group('never asked', () {
      testWidgets('allow: system dialog, camera, form', (tester) async {
        await pumpHome(tester);
        await openSheet(tester);
        await tapText(tester, 'Quét hóa đơn');
        expect(inDialog('Chọn ảnh'), findsOneWidget);
        expect(inDialog('Cho phép'), findsOneWidget);
        expect(gateway.requests, 0);

        await tapText(tester, 'Cho phép');
        expect(gateway.requests, 1);
        expect(backend.picker.requested, [PickSource.camera]);
        expectReceiptForm(tester, AttachmentSource.camera);
      });

      testWidgets('choose photo skips the camera', (tester) async {
        await pumpHome(tester);
        await openSheet(tester);
        await tapText(tester, 'Quét hóa đơn');
        await tapText(tester, 'Chọn ảnh');
        expect(gateway.requests, 0);
        expect(backend.picker.requested, [PickSource.gallery]);
        expectReceiptForm(tester, AttachmentSource.gallery);
      });

      testWidgets('denied in the system dialog: photos still work', (
        tester,
      ) async {
        await pumpHome(tester);
        gateway.onRequest = CameraPermission.denied;
        await openSheet(tester);
        await tapText(tester, 'Quét hóa đơn');
        await tapText(tester, 'Cho phép');
        expect(backend.picker.requested, isEmpty);
        expect(
          inDialog('Chưa có quyền camera. Bạn vẫn có thể chọn ảnh có sẵn.'),
          findsOneWidget,
        );

        await tapText(tester, 'Chọn ảnh');
        expect(backend.picker.requested, [PickSource.gallery]);
        expectReceiptForm(tester, AttachmentSource.gallery);
      });

      testWidgets('denied then closed: back on the sheet, asks again later', (
        tester,
      ) async {
        await pumpHome(tester);
        gateway.onRequest = CameraPermission.denied;
        await openSheet(tester);
        await tapText(tester, 'Quét hóa đơn');
        await tapText(tester, 'Cho phép');
        await tester.tap(inDialog('Đóng'));
        await tester.pumpAndSettle();
        expect(find.text('Thêm đồ mới'), findsOneWidget);

        await tapText(tester, 'Quét hóa đơn');
        expect(inDialog('Cho phép'), findsOneWidget);
      });
    });

    group('blocked for good', () {
      testWidgets('instructions with a way to system settings', (tester) async {
        await pumpHome(tester);
        gateway.state = CameraPermission.permanentlyDenied;
        await openSheet(tester);
        await tapText(tester, 'Quét hóa đơn');
        expect(find.textContaining('Cài đặt hệ thống'), findsOneWidget);
        expect(gateway.requests, 0);

        await tapText(tester, 'Mở cài đặt');
        expect(gateway.settingsOpened, 1);
        expect(backend.picker.requested, isEmpty);
        expect(find.text('Thêm đồ mới'), findsOneWidget);
      });

      testWidgets('photos still work', (tester) async {
        await pumpHome(tester);
        gateway.state = CameraPermission.permanentlyDenied;
        await openSheet(tester);
        await tapText(tester, 'Quét hóa đơn');
        await tapText(tester, 'Chọn ảnh');
        expect(backend.picker.requested, [PickSource.gallery]);
        expectReceiptForm(tester, AttachmentSource.gallery);
      });
    });
  });

  group('choose an existing file', () {
    testWidgets('photo needs no camera permission', (tester) async {
      await pumpHome(tester);
      gateway.state = CameraPermission.permanentlyDenied;
      await openSheet(tester);
      await tapText(tester, 'Ảnh');
      expect(backend.picker.requested, [PickSource.gallery]);
      expect(gateway.requests, 0);
      expectReceiptForm(tester, AttachmentSource.gallery);
    });

    testWidgets('PDF goes through the file picker', (tester) async {
      await pumpHome(tester);
      await openSheet(tester);
      await tapText(tester, 'PDF');
      expect(backend.picker.requested, [PickSource.pdf]);
      expect(find.text('Kiểm tra thông tin'), findsOneWidget);
      expect(strip(tester).staged.single.kind, AttachmentKind.receipt);
    });

    testWidgets('cancelling the chooser stays on the sheet', (tester) async {
      await pumpHome(tester);
      backend.picker.next = (_) => const Ok(null);
      await openSheet(tester);
      await tapText(tester, 'Ảnh');
      expect(nameField(), findsNothing);
      expect(find.text('Thêm đồ mới'), findsOneWidget);
    });
  });

  group('while a flow runs', () {
    Finder spinnerIn(String title) => find.descendant(
      of: find.ancestor(of: find.text(title), matching: find.byType(InkWell)),
      matching: find.byType(CircularProgressIndicator),
    );

    testWidgets('the tapped tile shows a spinner and the others are off', (
      tester,
    ) async {
      await pumpHome(tester);
      await openSheet(tester);
      backend.picker.gate = Completer<void>();
      await tester.tap(find.text('Ảnh'));
      await tester.pump();
      await tester.pump();
      expect(spinnerIn('Ảnh'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(enabled(tester, 'PDF'), isFalse);
      expect(enabled(tester, 'Nhập tay'), isFalse);
      expect(enabled(tester, 'Quét hóa đơn'), isFalse);

      backend.picker.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Kiểm tra thông tin'), findsOneWidget);
    });

    testWidgets('cancelling the picker brings the tiles back', (tester) async {
      await pumpHome(tester);
      backend.picker.next = (_) => const Ok(null);
      await openSheet(tester);
      await tapText(tester, 'PDF');
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(enabled(tester, 'Ảnh'), isTrue);
      expect(enabled(tester, 'Nhập tay'), isTrue);
    });
  });
}
