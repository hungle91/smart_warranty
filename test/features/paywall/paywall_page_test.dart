import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/entitlements/entitlement_cache_store.dart';
import 'package:smart_warranty/core/entitlements/entitlement_service.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/entitlements/purchases_gateway.dart';
import 'package:smart_warranty/core/widgets/confetti_burst.dart';
import 'package:smart_warranty/core/widgets/paywall_card.dart';
import 'package:smart_warranty/core/widgets/press_scale.dart';
import 'package:smart_warranty/features/paywall/presentation/paywall_page.dart';

import '../../support/entitlement_fakes.dart';

const _yearly = PremiumPackage(
  plan: PremiumPlan.yearly,
  priceText: '299.000 ₫',
  priceAmount: 299000,
  hasTrial: true,
  trialDays: 7,
);
const _monthly = PremiumPackage(
  plan: PremiumPlan.monthly,
  priceText: '39.000 ₫',
  priceAmount: 39000,
  hasTrial: false,
);
const _lifetime = PremiumPackage(
  plan: PremiumPlan.lifetime,
  priceText: '699.000 ₫',
  priceAmount: 699000,
  hasTrial: false,
);

void main() {
  late AppDatabase db;
  late FakeGateway gateway;
  late bool? result;
  late List<String> opened;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    gateway = FakeGateway()..packages = [_yearly, _monthly, _lifetime];
    result = null;
    opened = [];
  });

  Future<void> open(
    WidgetTester tester, {
    String? reason = 'ocr_limit',
    bool settle = true,
    bool reduceMotion = false,
  }) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final service = EntitlementService(
      gateway: gateway,
      cache: EntitlementCacheStore(db, DateTime.now),
      clock: DateTime.now,
      apiKey: 'key',
    );
    addTearDown(service.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () async => result = await openPaywall(
                context,
                BlockReason.fromCode(reason),
              ),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          path: '/legal/:doc',
          builder: (context, state) {
            opened.add(state.pathParameters['doc']!);
            return const Scaffold();
          },
        ),
        GoRoute(
          path: '/paywall',
          builder: (context, state) => PaywallPage(
            reason: BlockReason.fromCode(state.uri.queryParameters['reason']),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [entitlementServiceProvider.overrideWithValue(service)],
        child: MaterialApp.router(
          theme: buildTheme(Brightness.light),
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
    await tester.tap(find.text('open'));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump();
    }
  }

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  Finder buy(String label) => find.widgetWithText(FilledButton, label);

  testWidgets('ocr_limit puts receipt scanning first, with close and restore', (
    tester,
  ) async {
    await open(tester);
    final first = top(tester, 'Quét hóa đơn không giới hạn');
    for (final other in [
      'Báo cáo PDF cho bảo hiểm',
      'Không giới hạn đồ vật',
      'Sao lưu tự động, giữ nhiều phiên bản',
      'Khóa ứng dụng',
    ]) {
      expect(first, lessThan(top(tester, other)));
    }
    expect(find.byTooltip('Đóng'), findsOneWidget);
    expect(find.text('Khôi phục giao dịch'), findsOneWidget);
  });

  testWidgets('an unknown reason shows the default list', (tester) async {
    await open(tester, reason: 'whatever');
    expect(
      top(tester, 'Báo cáo PDF cho bảo hiểm'),
      lessThan(top(tester, 'Quét hóa đơn không giới hạn')),
    );
  });

  testWidgets('attachments_limit and csv_export put their own line first', (
    tester,
  ) async {
    await open(tester, reason: 'attachments_limit');
    expect(
      top(tester, 'Không giới hạn tệp mỗi đồ'),
      lessThan(top(tester, 'Báo cáo PDF cho bảo hiểm')),
    );
  });

  testWidgets('csv_export puts the CSV line first', (tester) async {
    await open(tester, reason: 'csv_export');
    expect(
      top(tester, 'Xuất dữ liệu CSV'),
      lessThan(top(tester, 'Báo cáo PDF cho bảo hiểm')),
    );
  });

  testWidgets('a pending purchase explains Premium turns on later', (
    tester,
  ) async {
    gateway.purchaseResult = const PurchasePending();
    await open(tester);
    await tester.tap(buy('Dùng thử miễn phí 7 ngày'));
    await tester.pumpAndSettle();
    expect(
      find.text('Giao dịch đang chờ xử lý. Premium sẽ bật khi hoàn tất.'),
      findsOneWidget,
    );
    expect(find.byType(PaywallPage), findsOneWidget);
  });

  testWidgets('prices, trial and savings come from the offering', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('299.000 ₫/năm'), findsOneWidget);
    expect(find.text('Tiết kiệm 36%'), findsOneWidget);
    expect(find.text('699.000 ₫'), findsOneWidget);
    final price = tester.widget<Text>(find.text('299.000 ₫/năm'));
    expect(
      price.style?.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
    expect(buy('Dùng thử miễn phí 7 ngày'), findsOneWidget);
    expect(
      find.text(
        'Sau 7 ngày dùng thử, tự động gia hạn với giá 299.000 ₫/năm cho đến '
        'khi bạn hủy. Hủy bất cứ lúc nào trên Google Play.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a trial without a day count still states the renewal', (
    tester,
  ) async {
    gateway.packages = [
      const PremiumPackage(
        plan: PremiumPlan.yearly,
        priceText: '299.000 ₫',
        priceAmount: 299000,
        hasTrial: true,
      ),
    ];
    await open(tester);
    expect(
      find.text(
        'Sau thời gian dùng thử, tự động gia hạn với giá 299.000 ₫/năm cho '
        'đến khi bạn hủy. Hủy bất cứ lúc nào trên Google Play.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a monthly plan without a trial states price, renewal, cancel', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Gói tháng'));
    await tester.pump();
    expect(buy('Mua'), findsOneWidget);
    expect(
      find.text(
        '39.000 ₫/tháng. Tự động gia hạn cho đến khi bạn hủy. '
        'Hủy bất cứ lúc nào trên Google Play.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a yearly plan without a trial states price, renewal, cancel', (
    tester,
  ) async {
    gateway.packages = [
      const PremiumPackage(
        plan: PremiumPlan.yearly,
        priceText: '299.000 ₫',
        priceAmount: 299000,
        hasTrial: false,
      ),
    ];
    await open(tester);
    expect(
      find.text(
        '299.000 ₫/năm. Tự động gia hạn cho đến khi bạn hủy. '
        'Hủy bất cứ lúc nào trên Google Play.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('lifetime says it is a one-time payment', (tester) async {
    await open(tester);
    await tester.tap(find.text('Trọn đời'));
    await tester.pump();
    expect(
      find.text('Thanh toán một lần, không tự động gia hạn.'),
      findsOneWidget,
    );
    expect(find.textContaining('Hủy bất cứ lúc nào'), findsNothing);
  });

  Finder confetti() => find.descendant(
    of: find.byType(ConfettiBurst),
    matching: find.byType(CustomPaint),
  );

  testWidgets('a successful purchase welcomes, then Continue returns true', (
    tester,
  ) async {
    gateway.purchaseResult = const Purchased(PremiumSnapshot(isPremium: true));
    await open(tester);
    await tester.tap(buy('Dùng thử miễn phí 7 ngày'));
    await tester.pump();
    await tester.pump();
    expect(gateway.purchased, [PremiumPlan.yearly]);
    expect(find.text('Chào mừng đến với Premium'), findsOneWidget);
    expect(confetti(), findsOneWidget);
    expect(find.text('Quét hóa đơn không giới hạn'), findsOneWidget);
    expect(find.byTooltip('Đóng'), findsNothing);
    expect(find.text('Khôi phục giao dịch'), findsNothing);
    expect(result, isNull);
    expect(
      tester.getSemantics(find.text('Chào mừng đến với Premium')),
      isSemantics(isLiveRegion: true, isHeader: true),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Tiếp tục'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(find.byType(PaywallPage), findsNothing);
  });

  testWidgets('going back from the welcome returns true', (tester) async {
    gateway.purchaseResult = const Purchased(PremiumSnapshot(isPremium: true));
    await open(tester);
    await tester.tap(buy('Dùng thử miễn phí 7 ngày'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(find.byType(PaywallPage), findsNothing);
  });

  testWidgets('with Reduce motion the welcome has no confetti', (tester) async {
    gateway.purchaseResult = const Purchased(PremiumSnapshot(isPremium: true));
    await open(tester, reduceMotion: true);
    await tester.tap(buy('Dùng thử miễn phí 7 ngày'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Chào mừng đến với Premium'), findsOneWidget);
    expect(confetti(), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a purchase already owned keeps the paywall', (tester) async {
    gateway.purchaseResult = const PurchaseAlreadyOwned();
    await open(tester);
    await tester.tap(buy('Dùng thử miễn phí 7 ngày'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa mua được. Thử lại sau.'), findsOneWidget);
    expect(find.text('Chào mừng đến với Premium'), findsNothing);
  });

  testWidgets('closing returns false', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('cancelling stays on the paywall without a message', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(buy('Dùng thử miễn phí 7 ngày'));
    await tester.pumpAndSettle();
    expect(find.byType(PaywallPage), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(result, isNull);
  });

  testWidgets('a failed purchase shows a friendly message', (tester) async {
    gateway.purchaseResult = const PurchaseFailed();
    await open(tester);
    await tester.tap(buy('Dùng thử miễn phí 7 ngày'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa mua được. Thử lại sau.'), findsOneWidget);
    expect(find.byType(PaywallPage), findsOneWidget);
  });

  Finder shine() => find.descendant(
    of: find.byType(PressScale),
    matching: find.byType(ClipRRect),
  );

  testWidgets('a shine runs across the buy button once, then stops', (
    tester,
  ) async {
    await open(tester, settle: false);
    await tester.pump(const Duration(milliseconds: 100));
    expect(buy('Dùng thử miễn phí 7 ngày'), findsOneWidget);
    expect(shine(), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(shine(), findsNothing);

    await tester.tap(find.textContaining('39.000 ₫').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(shine(), findsNothing);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('with Reduce motion the buy button has no shine', (tester) async {
    await open(tester, settle: false, reduceMotion: true);
    await tester.pump(const Duration(milliseconds: 100));
    expect(buy('Dùng thử miễn phí 7 ngày'), findsOneWidget);
    expect(shine(), findsNothing);
  });

  testWidgets('buttons are locked while a purchase runs', (tester) async {
    gateway.purchaseGate = Completer<void>();
    await open(tester);
    await tester.tap(buy('Dùng thử miễn phí 7 ngày'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, AppIcons.x))
          .onPressed,
      isNull,
    );
    gateway.purchaseGate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('restoring spins on restore, not on buy, and locks both', (
    tester,
  ) async {
    gateway.restoreGate = Completer<void>();
    await open(tester);
    await tester.tap(find.text('Khôi phục giao dịch'));
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(TextButton),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<FilledButton>(buy('Dùng thử miễn phí 7 ngày')).onPressed,
      isNull,
    );
    expect(
      tester
          .widget<TextButton>(
            find.widgetWithText(TextButton, 'Khôi phục giao dịch'),
          )
          .onPressed,
      isNull,
    );
    gateway.restoreGate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('offering failure shows no price and offers a retry', (
    tester,
  ) async {
    gateway.offeringError = Exception('offline');
    await open(tester);
    expect(find.text('Không tải được các gói.'), findsOneWidget);
    expect(find.byIcon(AppIcons.warningCircle), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Thử lại'), findsOneWidget);
    expect(find.textContaining('₫'), findsNothing);
    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.byTooltip('Đóng'), findsOneWidget);
    expect(find.text('Khôi phục giao dịch'), findsOneWidget);

    gateway.offeringError = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('299.000 ₫/năm'), findsOneWidget);
  });

  testWidgets('restoring a purchase welcomes without confetti', (tester) async {
    gateway.restoreResult = const PremiumSnapshot(isPremium: true);
    await open(tester);
    await tester.tap(find.text('Khôi phục giao dịch'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Chào mừng đến với Premium'), findsOneWidget);
    expect(confetti(), findsNothing);
    expect(result, isNull);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Tiếp tục'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('restoring with nothing to restore says so', (tester) async {
    await open(tester);
    await tester.tap(find.text('Khôi phục giao dịch'));
    await tester.pumpAndSettle();
    expect(find.text('Không tìm thấy giao dịch để khôi phục.'), findsOneWidget);
    expect(result, isNull);
  });

  testWidgets('terms and privacy open inside the app', (tester) async {
    await open(tester);
    await tester.tap(find.text('Điều khoản'));
    await tester.pumpAndSettle();
    expect(opened, ['terms']);
    GoRouter.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quyền riêng tư'));
    await tester.pumpAndSettle();
    expect(opened, ['terms', 'privacy']);
  });

  testWidgets('fits 360 dp with 200% text and keeps the plans reachable', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester);
    tester.view.physicalSize = const Size(360, 640);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(ListView)).height, greaterThan(200));
  });

  testWidgets('says that the plans are loading', (tester) async {
    final gate = gateway.offeringGate = Completer<void>();
    await open(tester, settle: false);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Đang tải các gói…'), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Đang tải các gói…'), findsNothing);
  });
}
