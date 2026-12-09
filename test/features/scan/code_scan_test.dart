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
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/presentation/item_detail_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/scan/application/camera_permission_gate.dart';
import 'package:smart_warranty/features/scan/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/finders.dart';
import '../../support/fakes.dart';
import '../../support/scan_fakes.dart';

const _owned = Item(id: 'i1', name: 'Tủ lạnh LG', barcode: '8930000000011');

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeCameraPermissionGateway gateway;
  late String scanned;

  Future<void> pumpHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = FakeAttachmentBackend();
    gateway = FakeCameraPermissionGateway()..state = CameraPermission.granted;
    final overrides = <Override>[
      settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
      ...backend.overrides,
      cameraPermissionGatewayProvider.overrideWithValue(gateway),
      codeCameraBuilderProvider.overrideWithValue(
        (onCode) => Center(
          child: TextButton(
            onPressed: () => onCode(scanned),
            child: const Text('fake-scan'),
          ),
        ),
      ),
      itemRepositoryProvider.overrideWithValue(FakeItemRepo(items: [_owned])),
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

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> openScanner(WidgetTester tester) async {
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tapText(tester, 'Nhập tay');
    await tester.tap(find.byKey(const ValueKey('step-3')));
    await tester.pumpAndSettle();
    await tapText(tester, 'Quét mã');
  }

  List<Object?> recordHaptics(WidgetTester tester) {
    final calls = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') calls.add(call.arguments);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    return calls;
  }

  Finder field(String label) => labeledTextField(label);

  String textOf(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).controller!.text;

  testWidgets('a code that was looked up vibrates once', (tester) async {
    scanned = '8935001234567';
    final buzzes = recordHaptics(tester);
    await pumpHome(tester);
    await openScanner(tester);
    await tapText(tester, 'fake-scan');
    expect(buzzes, ['HapticFeedbackType.mediumImpact']);
  });

  testWidgets('the viewfinder frame is a white 3 dp line', (tester) async {
    await pumpHome(tester);
    await openScanner(tester);
    final frame = tester.widget<Container>(
      find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.constraints?.maxWidth == 260 &&
            w.decoration is BoxDecoration,
      ),
    );
    final border = (frame.decoration as BoxDecoration).border as Border;
    expect(border.top.color, Colors.white);
    expect(border.top.width, 3);
  });

  testWidgets('a code that matches an item offers to open it', (tester) async {
    scanned = ' 8930000000011 ';
    await pumpHome(tester);
    await openScanner(tester);
    await tapText(tester, 'fake-scan');
    expect(find.text('Bạn đã lưu Tủ lạnh LG'), findsOneWidget);
    await tapText(tester, 'Mở đồ đã có');
    expect(find.byType(ItemDetailPage), findsOneWidget);
  });

  testWidgets('control and bidi characters are dropped, length capped', (
    tester,
  ) async {
    scanned = '\u001dABC${String.fromCharCode(0x202e)}${'9' * 100}';
    await pumpHome(tester);
    await openScanner(tester);
    await tapText(tester, 'fake-scan');
    expect(textOf(tester, 'Mã vạch'), 'ABC${'9' * 61}');
  });

  testWidgets('a matching code can still be used', (tester) async {
    scanned = '8930000000011';
    await pumpHome(tester);
    await openScanner(tester);
    await tapText(tester, 'fake-scan');
    await tapText(tester, 'Vẫn dùng mã này');
    expect(textOf(tester, 'Mã vạch'), '8930000000011');
  });

  testWidgets('a scanned code replaces the barcode already typed', (
    tester,
  ) async {
    scanned = '8935001234567';
    await pumpHome(tester);
    await openScanner(tester);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.enterText(field('Mã vạch'), 'old');
    await tapText(tester, 'Quét mã');
    await tapText(tester, 'fake-scan');
    expect(textOf(tester, 'Mã vạch'), '8935001234567');
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a camera hit under the manual dialog is ignored', (
    tester,
  ) async {
    scanned = '8935001234567';
    await pumpHome(tester);
    await openScanner(tester);
    final camera = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'fake-scan'),
    );
    await tapText(tester, 'Nhập mã thủ công');
    camera.onPressed!();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tapText(tester, 'Hủy');
    await tapText(tester, 'fake-scan');
    expect(textOf(tester, 'Mã vạch'), '8935001234567');
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a new numeric code fills the barcode', (tester) async {
    scanned = '8935001234567';
    await pumpHome(tester);
    await openScanner(tester);
    await tapText(tester, 'fake-scan');
    expect(find.text('Dùng làm số serial?'), findsNothing);
    expect(textOf(tester, 'Mã vạch'), '8935001234567');
  });

  testWidgets('a serial-looking code asks, and Use fills the serial', (
    tester,
  ) async {
    scanned = 'S/N:ABC123';
    await pumpHome(tester);
    await openScanner(tester);
    await tapText(tester, 'fake-scan');
    expect(find.text('Dùng làm số serial?'), findsOneWidget);
    await tapText(tester, 'Dùng');
    expect(textOf(tester, 'Số serial'), 'ABC123');
    expect(textOf(tester, 'Mã vạch'), 'S/N:ABC123');
  });

  testWidgets('declining the serial keeps only the barcode', (tester) async {
    scanned = 'S/N:ABC123';
    await pumpHome(tester);
    await openScanner(tester);
    await tapText(tester, 'fake-scan');
    await tapText(tester, 'Không');
    expect(textOf(tester, 'Số serial'), isEmpty);
    expect(textOf(tester, 'Mã vạch'), 'S/N:ABC123');
  });

  testWidgets('a manually typed code follows the same flow', (tester) async {
    scanned = '';
    await pumpHome(tester);
    await openScanner(tester);
    await tapText(tester, 'Nhập mã thủ công');
    await tester.enterText(find.byType(TextField).last, '8930000000011');
    await tester.pump();
    await tapText(tester, 'Dùng');
    expect(find.text('Bạn đã lưu Tủ lạnh LG'), findsOneWidget);
  });

  testWidgets('the manual dialog refuses an empty code', (tester) async {
    scanned = '';
    await pumpHome(tester);
    await openScanner(tester);
    await tapText(tester, 'Nhập mã thủ công');
    final confirm = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Dùng'),
    );
    expect(confirm.onPressed, isNull);
  });

  testWidgets('a blocked camera explains itself and still takes a typed code', (
    tester,
  ) async {
    scanned = '';
    await pumpHome(tester);
    gateway.state = CameraPermission.permanentlyDenied;
    await openScanner(tester);
    expect(find.textContaining('Quyền camera đang bị tắt'), findsOneWidget);
    expect(find.text('fake-scan'), findsNothing);

    await tapText(tester, 'Mở cài đặt');
    expect(gateway.settingsOpened, 1);

    await tapText(tester, 'Nhập mã thủ công');
    await tester.enterText(find.byType(TextField).last, '8930000000011');
    await tester.pump();
    await tapText(tester, 'Dùng');
    expect(find.text('Bạn đã lưu Tủ lạnh LG'), findsOneWidget);
  });

  testWidgets('before asking, the manual entry is already there', (
    tester,
  ) async {
    scanned = '';
    await pumpHome(tester);
    gateway.state = CameraPermission.denied;
    await openScanner(tester);
    expect(gateway.requests, 0);
    expect(find.text('Nhập mã thủ công'), findsOneWidget);
    expect(find.text('fake-scan'), findsNothing);
  });

  testWidgets('allowing the camera opens the scanner', (tester) async {
    scanned = '';
    await pumpHome(tester);
    gateway.state = CameraPermission.denied;
    await openScanner(tester);
    await tapText(tester, 'Cho phép');
    expect(gateway.requests, 1);
    expect(find.text('fake-scan'), findsOneWidget);
  });

  testWidgets('refusing the request keeps the manual entry', (tester) async {
    scanned = '';
    await pumpHome(tester);
    gateway.state = CameraPermission.denied;
    gateway.onRequest = CameraPermission.denied;
    await openScanner(tester);
    await tapText(tester, 'Cho phép');
    expect(find.textContaining('Chưa có quyền camera'), findsOneWidget);
    expect(find.text('Nhập mã thủ công'), findsOneWidget);
  });
}
