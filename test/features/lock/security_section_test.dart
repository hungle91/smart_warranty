import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/lock/presentation/security_section.dart';
import 'package:smart_warranty/features/lock/providers.dart';
import 'package:smart_warranty/features/reminders/providers.dart';

import '../../support/fakes.dart';
import '../../support/lock_fakes.dart';

class _FakeEntitlement extends EntitlementNotifier {
  _FakeEntitlement(this.initial);

  final Entitlement initial;

  @override
  Entitlement build() => initial;

  void grant() => state = Entitlement.premium;
}

void main() {
  late FakeAuthGateway auth;
  late FakeSecureWindow window;
  late FakeSettingsStore store;
  late ProviderContainer container;
  late var reschedules = 0;

  Future<void> pump(
    WidgetTester tester, {
    Entitlement entitlement = Entitlement.premium,
    bool lockOn = false,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    auth = FakeAuthGateway();
    window = FakeSecureWindow();
    store = FakeSettingsStore();
    reschedules = 0;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: SecuritySection()),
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
    container = ProviderContainer(
      overrides: [
        initialSettingsProvider.overrideWithValue({
          if (lockOn) 'app_lock_enabled': 'true',
        }),
        settingsStoreProvider.overrideWithValue(store),
        authGatewayProvider.overrideWithValue(auth),
        secureWindowProvider.overrideWithValue(window),
        entitlementProvider.overrideWith(() => _FakeEntitlement(entitlement)),
        rescheduleNotificationsProvider.overrideWithValue(() async {
          reschedules++;
        }),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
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
    if (lockOn) {
      container.read(lockControllerProvider.notifier).state = container
          .read(lockControllerProvider)
          .copyWith(locked: false);
    }
  }

  Future<void> tapSwitch(WidgetTester tester) async {
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
  }

  bool enabled() => container.read(lockControllerProvider).enabled;

  group('turning on', () {
    testWidgets('Premium: confirm, explain, pick a timeout, done', (
      tester,
    ) async {
      await pump(tester);
      await tapSwitch(tester);
      expect(auth.reasons, ['Xác nhận để bật khóa ứng dụng']);
      expect(
        find.textContaining('Thông báo sẽ không hiện tên đồ vật'),
        findsOneWidget,
      );
      await tester.tap(find.text('5 phút'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Bật'));
      await tester.pumpAndSettle();
      expect(enabled(), isTrue);
      expect(container.read(lockControllerProvider).timeoutSec, 300);
      expect(store.written['app_lock_enabled'], 'true');
      expect(store.written['lock_timeout_sec'], '300');
      expect(window.on, isTrue);
      expect(reschedules, 1);
    });

    testWidgets(
      'while the lock is off, Lock after is the disabled one, not its header',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pump(tester);
        expect(
          tester.getSemantics(find.bySemanticsLabel(RegExp('^Tự khóa sau'))),
          isSemantics(
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
            hasTapAction: false,
          ),
        );
        expect(
          tester.getSemantics(find.text('Bảo mật')),
          isSemantics(isHeader: true, hasEnabledState: false),
        );
        handle.dispose();
      },
    );

    testWidgets('the default timeout is one minute', (tester) async {
      await pump(tester);
      await tapSwitch(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Bật'));
      await tester.pumpAndSettle();
      expect(store.written['lock_timeout_sec'], '60');
    });

    testWidgets('Free goes to the paywall first and buying carries on', (
      tester,
    ) async {
      await pump(tester, entitlement: Entitlement.free);
      await tapSwitch(tester);
      expect(find.text('paywall app_lock'), findsOneWidget);
      expect(auth.reasons, isEmpty);
      await tester.tap(find.text('buy'));
      await tester.pumpAndSettle();
      expect(auth.reasons, ['Xác nhận để bật khóa ứng dụng']);
      expect(find.text('Bật khóa ứng dụng'), findsOneWidget);
    });

    testWidgets('Free closing the paywall leaves the lock off', (tester) async {
      await pump(tester, entitlement: Entitlement.free);
      await tapSwitch(tester);
      await tester.tap(find.text('close'));
      await tester.pumpAndSettle();
      expect(enabled(), isFalse);
      expect(window.on, isFalse);
    });

    testWidgets('a device with no screen lock cannot turn it on', (
      tester,
    ) async {
      await pump(tester);
      auth.secure = false;
      await tapSwitch(tester);
      expect(find.text('Cần đặt khóa màn hình trước'), findsOneWidget);
      await tester.tap(find.text('Mở cài đặt bảo mật'));
      await tester.pumpAndSettle();
      expect(window.settingsOpened, 1);
      expect(enabled(), isFalse);
      expect(auth.reasons, isEmpty);
    });

    testWidgets('a refused authentication keeps it off', (tester) async {
      await pump(tester);
      auth.result = false;
      await tapSwitch(tester);
      expect(find.text('Bật khóa ứng dụng'), findsNothing);
      expect(enabled(), isFalse);
    });

    testWidgets('cancelling the explanation keeps it off', (tester) async {
      await pump(tester);
      await tapSwitch(tester);
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(enabled(), isFalse);
      expect(store.written, isEmpty);
    });
  });

  group('turning off', () {
    testWidgets('Free with the lock already on can still turn it off', (
      tester,
    ) async {
      await pump(tester, entitlement: Entitlement.free, lockOn: true);
      await tapSwitch(tester);
      expect(auth.reasons, ['Xác nhận để tắt khóa ứng dụng']);
      expect(enabled(), isFalse);
      expect(store.written['app_lock_enabled'], 'false');
      expect(window.on, isFalse);
      expect(reschedules, 1);
      expect(find.text('paywall app_lock'), findsNothing);
    });

    testWidgets('a refused authentication keeps the lock on', (tester) async {
      await pump(tester, lockOn: true);
      auth.result = false;
      await tapSwitch(tester);
      expect(enabled(), isTrue);
    });

    testWidgets('with the screen lock gone it still turns off', (tester) async {
      await pump(tester, lockOn: true);
      auth.secure = false;
      await tapSwitch(tester);
      expect(enabled(), isFalse);
      expect(store.written['app_lock_enabled'], 'false');
    });

    testWidgets('the timeout stays changeable for a lapsed Premium', (
      tester,
    ) async {
      await pump(tester, entitlement: Entitlement.free, lockOn: true);
      await tester.tap(find.text('Tự khóa sau'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ngay lập tức'));
      await tester.pumpAndSettle();
      expect(container.read(lockControllerProvider).timeoutSec, 0);
      expect(store.written['lock_timeout_sec'], '0');
    });
  });

  testWidgets('the auto-lock row says why it is off', (tester) async {
    await pump(tester);
    expect(find.text('Bật khóa ứng dụng để chọn thời gian'), findsOneWidget);
    await pump(tester, lockOn: true);
    expect(find.text('Bật khóa ứng dụng để chọn thời gian'), findsNothing);
  });
}
