import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/ocr_quota_counter.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/widgets/pro_badge.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_picker.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/scan/application/camera_permission_gate.dart';
import 'package:smart_warranty/features/scan/presentation/quick_add_sheet.dart';
import 'package:smart_warranty/features/scan/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';
import '../../support/scan_fakes.dart';

class _FakeEntitlement extends EntitlementNotifier {
  _FakeEntitlement(this.initial);

  final Entitlement initial;

  @override
  Entitlement build() => initial;

  void grant() => state = Entitlement.premium;
}

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeAttachmentBackend backend;
  late FakeSettingsStore settings;

  FakeSettingsStore storeWithUses(int used) => FakeSettingsStore()
    ..written[OcrQuotaCounter.monthKey] = '2026-06'
    ..written[OcrQuotaCounter.usesKey] = '$used';

  Future<void> pumpHome(
    WidgetTester tester, {
    int used = 0,
    Entitlement entitlement = Entitlement.free,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    backend = FakeAttachmentBackend();
    settings = storeWithUses(used);
    final gateway = FakeCameraPermissionGateway()
      ..state = CameraPermission.granted;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => showQuickAdd(context),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          path: '/item/new',
          builder: (_, state) =>
              Scaffold(body: Text('form ${state.uri.query}')),
        ),
        GoRoute(
          path: '/item/scan-review',
          builder: (_, _) => const Scaffold(body: Text('review')),
        ),
        GoRoute(
          path: '/paywall',
          builder: (context, state) => Consumer(
            builder: (context, ref, _) => Scaffold(
              body: Column(
                children: [
                  Text('paywall ${state.uri.queryParameters['reason']}'),
                  TextButton(
                    onPressed: () {
                      (ref.read(
                        entitlementProvider.notifier,
                      ) as _FakeEntitlement).grant();
                      context.pop(true);
                    },
                    child: const Text('buy'),
                  ),
                  TextButton(
                    onPressed: () => context.pop(false),
                    child: const Text('close'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...backend.overrides,
          settingsStoreProvider.overrideWithValue(settings),
          cameraPermissionGatewayProvider.overrideWithValue(gateway),
          entitlementProvider.overrideWith(() => _FakeEntitlement(entitlement)),
          itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
          clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 9)),
        ],
        child: MaterialApp.router(
          theme: buildTheme(Brightness.light),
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
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  group('Quick Add', () {
    testWidgets('Free shows how many scans are left', (tester) async {
      await pumpHome(tester, used: 1);
      expect(find.text('Còn 9 lượt'), findsOneWidget);
      expect(find.byType(ProBadge), findsNothing);
    });

    testWidgets('a new month starts at 10', (tester) async {
      await pumpHome(tester);
      expect(find.text('Còn 10 lượt'), findsOneWidget);
    });

    testWidgets('Premium shows no count', (tester) async {
      await pumpHome(tester, used: 3, entitlement: Entitlement.premium);
      expect(find.textContaining('lượt'), findsNothing);
      expect(find.byType(ProBadge), findsNothing);
    });

    testWidgets('no scans left: note and PRO badge, tap opens the paywall', (
      tester,
    ) async {
      await pumpHome(tester, used: 10);
      expect(find.text('Hết lượt miễn phí tháng này'), findsOneWidget);
      expect(find.byType(ProBadge), findsOneWidget);
      await tapText(tester, 'Quét hóa đơn');
      expect(find.text('paywall ocr_limit'), findsOneWidget);
      expect(backend.picker.requested, isEmpty);
    });

    testWidgets('closing the paywall leaves the sheet open', (tester) async {
      await pumpHome(tester, used: 10);
      await tapText(tester, 'Quét hóa đơn');
      await tapText(tester, 'close');
      expect(find.text('Thêm đồ mới'), findsOneWidget);
      expect(backend.picker.requested, isEmpty);
    });

    testWidgets('buying Premium continues into the scan', (tester) async {
      await pumpHome(tester, used: 10);
      await tapText(tester, 'Quét hóa đơn');
      await tapText(tester, 'buy');
      expect(backend.picker.requested, [PickSource.camera]);
      expect(find.text('review'), findsOneWidget);
    });

    testWidgets('scans left: scanning goes on without the paywall', (
      tester,
    ) async {
      await pumpHome(tester, used: 9);
      await tapText(tester, 'Quét hóa đơn');
      expect(backend.picker.requested, [PickSource.camera]);
      expect(find.text('review'), findsOneWidget);
    });

    testWidgets('an existing file is read by OCR while scans are left', (
      tester,
    ) async {
      await pumpHome(tester, used: 9);
      await tapText(tester, 'Ảnh');
      expect(find.text('review'), findsOneWidget);
    });

    testWidgets('a PDF is read by OCR while scans are left', (tester) async {
      await pumpHome(tester, used: 9);
      await tapText(tester, 'PDF');
      expect(find.text('review'), findsOneWidget);
    });

    testWidgets('an existing file skips OCR once scans run out', (
      tester,
    ) async {
      await pumpHome(tester, used: 10);
      await tapText(tester, 'Ảnh');
      expect(find.text('form source=scan'), findsOneWidget);
      expect(find.text('paywall ocr_limit'), findsNothing);
    });

    testWidgets('no scans left: Photo and PDF say they will not be read', (
      tester,
    ) async {
      await pumpHome(tester, used: 10);
      expect(find.text('Tệp sẽ được đính kèm, không tự đọc'), findsNWidgets(2));
    });

    testWidgets('scans left: Photo and PDF carry no such note', (tester) async {
      await pumpHome(tester, used: 9);
      expect(find.text('Tệp sẽ được đính kèm, không tự đọc'), findsNothing);
    });

    testWidgets('manual entry stays open with no scans left', (tester) async {
      await pumpHome(tester, used: 10);
      await tapText(tester, 'Nhập tay');
      expect(find.text('form '), findsOneWidget);
    });
  });

  group('usage reporter', () {
    ProviderContainer container(Entitlement entitlement, FakeSettingsStore s) {
      final c = ProviderContainer(
        overrides: [
          settingsStoreProvider.overrideWithValue(s),
          entitlementProvider.overrideWith(() => _FakeEntitlement(entitlement)),
          clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 9)),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    Future<int> used(ProviderContainer c) =>
        c.read(ocrQuotaCounterProvider).used();

    test('a scan that filled fields costs one', () async {
      final c = container(Entitlement.free, FakeSettingsStore());
      c.read(ocrUsageReporterProvider).report(filled: true);
      await pumpEventQueue();
      expect(await used(c), 1);
    });

    test('an empty scan costs nothing', () async {
      final c = container(Entitlement.free, FakeSettingsStore());
      c.read(ocrUsageReporterProvider).report(filled: false);
      await pumpEventQueue();
      expect(await used(c), 0);
    });

    test('Premium is never charged', () async {
      final c = container(Entitlement.premium, FakeSettingsStore());
      c.read(ocrUsageReporterProvider).report(filled: true);
      await pumpEventQueue();
      expect(await used(c), 0);
    });
  });
}
