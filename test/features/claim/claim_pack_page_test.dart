import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/claim/application/claim_pack_exporter.dart';
import 'package:smart_warranty/features/claim/domain/claim_pack.dart';
import 'package:smart_warranty/features/claim/presentation/claim_pack_page.dart';
import 'package:smart_warranty/features/claim/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reports/application/report_export_controller.dart';
import 'package:smart_warranty/features/reports/domain/cjk_fonts.dart';
import 'package:smart_warranty/features/reports/providers.dart';
import 'package:smart_warranty/features/service_history/domain/claim.dart';
import 'package:smart_warranty/features/service_history/providers.dart';

import '../../support/claim_fakes.dart';
import '../../support/fakes.dart';

class _FakeEntitlement extends EntitlementNotifier {
  _FakeEntitlement(this.initial);

  final Entitlement initial;

  @override
  Entitlement build() => initial;

  void grant() => state = Entitlement.premium;
}

class _FakeExporter implements ClaimPackExporter {
  static final png = Uint8List.fromList(
    img.encodePng(img.Image(width: 4, height: 6)),
  );

  final builds = <(Item, Claim, ClaimPackOptions, ClaimPackStrings)>[];
  final shared = <ClaimPack>[];
  final saved = <ClaimPack>[];
  var failBuild = false;
  var skipped = 0;
  Result<bool> saveAnswer = const Ok(true);
  Result<void> shareAnswer = const Ok(null);

  @override
  Future<Result<ClaimPack>> build(
    Item item,
    Claim claim,
    ClaimPackOptions options,
    ClaimPackStrings strings, {
    double previewDpi = 110,
  }) async {
    builds.add((item, claim, options, strings));
    if (failBuild) return const Err(UnknownFailure('boom'));
    return Ok(
      ClaimPack(
        pdf: Uint8List.fromList([1]),
        preview: png,
        fileName: 'SmartWarranty-claim-20261224.pdf',
        skippedImages: skipped,
        faultPhotos: 2,
        receipts: 1,
        warrantyCards: 0,
        hasSerial: true,
      ),
    );
  }

  @override
  Future<Result<void>> shareFile(ClaimPack pack) async {
    shared.add(pack);
    return shareAnswer;
  }

  @override
  Future<Result<bool>> saveFile(ClaimPack pack) async {
    saved.add(pack);
    return saveAnswer;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFontStore implements ReportFontStore {
  final on = <FontPack>{};
  final downloads = <FontPack>[];
  var cdn = true;

  @override
  bool get canDownload => cdn;

  @override
  Future<bool> has(FontPack pack) async => on.contains(pack);

  @override
  Future<Uint8List?> read(FontPack pack) async =>
      on.contains(pack) ? Uint8List(0) : null;

  @override
  Future<Result<void>> download(
    FontPack pack, {
    void Function(int received)? onProgress,
    Future<void>? cancel,
  }) async {
    downloads.add(pack);
    onProgress?.call(pack.bytes);
    on.add(pack);
    return const Ok(null);
  }
}

/// Decoding the preview needs real event-loop turns, which `pumpAndSettle`
/// cannot give while a spinner animates.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  // Long enough for a page transition to finish.
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUpAll(() => initializeDateFormatting());

  late _FakeExporter exporter;
  late _FakeFontStore fonts;
  late FakeSettingsStore settings;

  setUp(() {
    exporter = _FakeExporter();
    fonts = _FakeFontStore();
    settings = FakeSettingsStore();
  });

  Claim claim({String description = 'Màn hình sọc'}) => Claim(
    id: 'c1',
    itemId: 'i1',
    date: DateTime.utc(2026, 12, 20),
    status: ClaimStatus.submitted,
    description: description,
    createdAt: DateTime.utc(2026, 12, 20),
    updatedAt: DateTime.utc(2026, 12, 20),
  );

  Future<void> pump(
    WidgetTester tester, {
    Entitlement entitlement = Entitlement.premium,
    List<Claim>? claims,
    String claimId = 'c1',
    Locale locale = const Locale('vi'),
    double textScale = 1,
    Size size = const Size(420, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/item/i1/claim-pack/$claimId'),
              child: const Text('home'),
            ),
          ),
        ),
        GoRoute(
          path: '/item/:id/claim-pack/:claimId',
          builder: (_, state) => ClaimPackPage(
            itemId: state.pathParameters['id']!,
            claimId: state.pathParameters['claimId']!,
          ),
        ),
        GoRoute(
          path: '/paywall',
          builder: (context, state) => Consumer(
            builder: (context, ref, _) => Scaffold(
              body: Column(
                children: [
                  Text('paywall:${state.uri.queryParameters['reason']}'),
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
        key: UniqueKey(),
        overrides: [
          claimPackExporterProvider.overrideWithValue(exporter),
          reportFontStoreProvider.overrideWithValue(fonts),
          claimRepositoryProvider.overrideWithValue(
            FakeClaimRepository(claims ?? [claim()]),
          ),
          itemRepositoryProvider.overrideWithValue(
            FakeItemRepo(
              items: [Item(id: 'i1', name: 'Tivi Sony', serial: 'SN-1')],
            ),
          ),
          entitlementProvider.overrideWith(() => _FakeEntitlement(entitlement)),
          initialSettingsProvider.overrideWithValue(const {}),
          settingsStoreProvider.overrideWithValue(settings),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 24, 9)),
        ],
        child: MaterialApp.router(
          locale: locale,
          theme: buildTheme(Brightness.light),
          localizationsDelegates: const [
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
    await tester.tap(find.text('home'));
    await settle(tester);
  }

  Finder share() => find.widgetWithText(FilledButton, 'Chia sẻ');
  Finder save() => find.widgetWithText(OutlinedButton, 'Lưu vào máy');

  testWidgets('shows page 1, what is inside and a warning before anything '
      'leaves the app', (tester) async {
    settings.written[reportOwnerNameKey] = 'An';
    await pump(tester);
    expect(find.text('Hồ sơ yêu cầu bảo hành'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(
      find.textContaining('số serial, hóa đơn và ảnh lỗi'),
      findsOneWidget,
    );
    expect(find.text('Đã có'), findsNWidgets(3));
    expect(find.text('Còn thiếu'), findsOneWidget);
    expect(exporter.shared, isEmpty);
    expect(exporter.saved, isEmpty);

    final (item, built, options, strings) = exporter.builds.single;
    expect((item.id, built.id), ('i1', 'c1'));
    expect((options.locale, options.ownerName), ('vi', 'An'));
    expect(options.cjkFonts, isEmpty);
    expect(strings.title, 'Hồ sơ yêu cầu bảo hành');
  });

  testWidgets('Share and Save hand the same file over', (tester) async {
    await pump(tester);
    await tester.tap(share());
    await settle(tester);
    expect(exporter.shared, hasLength(1));
    expect(find.text('Đã lưu'), findsNothing);

    await tester.tap(save());
    await settle(tester);
    expect(exporter.saved.single, same(exporter.shared.single));
    expect(find.text('Đã lưu'), findsOneWidget);
  });

  testWidgets('leaving the save picker says nothing, a failure does', (
    tester,
  ) async {
    await pump(tester);
    exporter.saveAnswer = const Ok(false);
    await tester.tap(save());
    await settle(tester);
    expect(find.text('Đã lưu'), findsNothing);

    exporter.saveAnswer = const Err(StorageFullFailure('full'));
    await tester.tap(save());
    await settle(tester);
    expect(find.textContaining('Bộ nhớ đầy'), findsOneWidget);
  });

  testWidgets('Free is stopped at the paywall and sent back', (tester) async {
    await pump(tester, entitlement: Entitlement.free);
    expect(find.text('paywall:pdf_report'), findsOneWidget);
    expect(exporter.builds, isEmpty);

    await tester.tap(find.text('close'));
    await settle(tester);
    expect(find.byType(ClaimPackPage), findsNothing);
    expect(exporter.builds, isEmpty);
  });

  testWidgets('buying on the paywall carries on with the file', (tester) async {
    await pump(tester, entitlement: Entitlement.free);
    await tester.tap(find.text('buy'));
    await settle(tester);
    expect(exporter.builds, hasLength(1));
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('a file that cannot be made offers Try again', (tester) async {
    exporter.failBuild = true;
    await pump(tester);
    expect(find.byType(Image), findsNothing);
    expect(tester.widget<FilledButton>(share()).onPressed, isNull);

    exporter.failBuild = false;
    await tester.tap(find.text('Thử lại'));
    await settle(tester);
    expect(find.byType(Image), findsOneWidget);
    expect(tester.widget<FilledButton>(share()).onPressed, isNotNull);
  });

  testWidgets('a claim that is gone says so and offers nothing', (
    tester,
  ) async {
    await pump(tester, claimId: 'nope');
    expect(exporter.builds, isEmpty);
    expect(share(), findsNothing);
  });

  testWidgets('images left out are mentioned', (tester) async {
    exporter.skipped = 2;
    await pump(tester);
    expect(find.textContaining('2'), findsWidgets);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('text in Japanese asks for its font first, then embeds it', (
    tester,
  ) async {
    await pump(tester, claims: [claim(description: 'がめんにせんがでる')]);
    expect(exporter.builds, isEmpty);
    await tester.tap(find.widgetWithText(FilledButton, 'Tải về'));
    await settle(tester);
    expect(fonts.downloads, [FontPack.jp]);
    expect(exporter.builds.single.$3.cjkFonts, [FontPack.jp]);
    expect(exporter.builds.single.$3.locale, 'vi');
  });

  testWidgets('declining the font leaves the page', (tester) async {
    await pump(tester, claims: [claim(description: 'がめんにせんがでる')]);
    await tester.tap(find.text('Hủy'));
    await settle(tester);
    expect(find.byType(ClaimPackPage), findsNothing);
    expect(exporter.builds, isEmpty);
  });

  testWidgets('a Japanese phone gets Japanese labels once the font is there, '
      'English ones for Hindi', (tester) async {
    fonts.on.add(FontPack.jp);
    await pump(tester, locale: const Locale('ja'));
    expect(exporter.builds.single.$3.locale, 'ja');
    expect(exporter.builds.single.$3.cjkFonts, [FontPack.jp]);

    exporter.builds.clear();
    await pump(tester, locale: const Locale('hi'));
    expect(exporter.builds.single.$3.locale, 'en');
    expect(exporter.builds.single.$4.title, 'Warranty claim file');
  });

  testWidgets('fits a small phone at 200% text in every language', (
    tester,
  ) async {
    fonts.on.addAll(FontPack.values);
    for (final locale in AppLocalizations.supportedLocales) {
      exporter.builds.clear();
      await pump(
        tester,
        size: const Size(360, 640),
        textScale: 2,
        locale: locale,
      );
      expect(tester.takeException(), isNull, reason: '$locale');
      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await settle(tester);
      expect(tester.takeException(), isNull, reason: '$locale');
    }
  });
}
