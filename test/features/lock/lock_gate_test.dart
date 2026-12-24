import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/notification_links.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/lock/application/lock_ports.dart';
import 'package:smart_warranty/features/lock/presentation/lock_gate.dart';
import 'package:smart_warranty/features/lock/providers.dart';
import 'package:smart_warranty/features/reminders/providers.dart';

import '../../support/fakes.dart';
import '../../support/lock_fakes.dart';

void main() {
  late FakeAuthGateway auth;
  late FakeSettingsStore store;
  late FakeSecureWindow window;
  late DateTime now;
  late List<String> opened;
  late ProviderContainer container;
  late GoRouter router;

  Future<void> pump(
    WidgetTester tester, {
    Map<String, String> settings = const {
      'app_lock_enabled': 'true',
      'lock_timeout_sec': '60',
    },
    bool authResult = true,
    bool screenLock = true,
  }) async {
    auth = FakeAuthGateway()
      ..result = authResult
      ..secure = screenLock;
    store = FakeSettingsStore();
    window = FakeSecureWindow();
    now = DateTime(2026, 6, 15, 9);
    opened = [];
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/item/:id',
          builder: (_, state) =>
              Scaffold(body: Text('detail ${state.pathParameters['id']}')),
        ),
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            body: Column(children: [Text('home content'), TextField()]),
          ),
        ),
      ],
    );
    container = ProviderContainer(
      overrides: [
        initialSettingsProvider.overrideWithValue(settings),
        settingsStoreProvider.overrideWithValue(store),
        authGatewayProvider.overrideWithValue(auth),
        secureWindowProvider.overrideWithValue(window),
        clockProvider.overrideWithValue(() => now),
        linkOpenerProvider.overrideWithValue((payload) async {
          opened.add(payload);
          await openNotificationLink(
            router,
            (_) async => true,
            payload,
            isCovered: (_) async => false,
            clearHomeFilters: () {},
          );
        }),
        rescheduleNotificationsProvider.overrideWithValue(() async {}),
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
          builder: (context, child) => LockGate(
            navigatorKey: router.routerDelegate.navigatorKey,
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> background(WidgetTester tester, {required Duration away}) async {
    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = now.add(away);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  final lockTitle = find.text('Smart Warranty đang khóa');
  final content = find.text('home content');

  testWidgets('cold start with the lock on shows the lock screen only', (
    tester,
  ) async {
    await pump(tester, authResult: false);
    expect(lockTitle, findsOneWidget);
    expect(content, findsNothing);
  });

  testWidgets('the lock screen asks to authenticate by itself', (tester) async {
    await pump(tester, authResult: false);
    expect(auth.reasons, ['Mở khóa Smart Warranty']);
  });

  testWidgets('authenticating opens the app', (tester) async {
    await pump(tester);
    expect(lockTitle, findsNothing);
    expect(content, findsOneWidget);
  });

  testWidgets('Unlock tries again after a refusal', (tester) async {
    await pump(tester, authResult: false);
    auth.result = true;
    await tester.tap(find.text('Mở khóa'));
    await tester.pumpAndSettle();
    expect(auth.reasons, hasLength(2));
    expect(content, findsOneWidget);
  });

  testWidgets('the lock screen explains itself and offers one way in', (
    tester,
  ) async {
    await pump(tester, authResult: false);
    expect(
      find.text(
        'Dùng vân tay, khuôn mặt hoặc mã khóa màn hình để mở. '
        'Nội dung được ẩn khỏi màn hình đa nhiệm.',
      ),
      findsOneWidget,
    );
    final unlock = find.widgetWithText(FilledButton, 'Mở khóa');
    expect(unlock, findsOneWidget);
    expect(
      find.descendant(of: unlock, matching: find.byIcon(AppIcons.fingerprint)),
      findsOneWidget,
    );
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('a refusal keeps the lock on and explains nothing', (
    tester,
  ) async {
    await pump(tester, authResult: false);
    expect(lockTitle, findsOneWidget);
    expect(container.read(lockControllerProvider).enabled, isTrue);
    expect(find.text('Đã tắt khóa ứng dụng'), findsNothing);
  });

  testWidgets('with the lock off nothing is locked', (tester) async {
    await pump(tester, settings: const {});
    expect(lockTitle, findsNothing);
    expect(content, findsOneWidget);
    expect(auth.reasons, isEmpty);
  });

  group('coming back to the app', () {
    testWidgets('before the timeout does not lock', (tester) async {
      await pump(tester);
      await background(tester, away: const Duration(seconds: 30));
      expect(lockTitle, findsNothing);
      expect(content, findsOneWidget);
    });

    testWidgets('after the timeout locks and asks again', (tester) async {
      await pump(tester, authResult: false);
      auth.result = true;
      await tester.tap(find.text('Mở khóa'));
      await tester.pumpAndSettle();
      auth.result = false;
      await background(tester, away: const Duration(seconds: 61));
      expect(lockTitle, findsOneWidget);
      expect(content, findsNothing);
    });

    testWidgets('a clock set back while away locks', (tester) async {
      await pump(tester, authResult: false);
      auth.result = true;
      await tester.tap(find.text('Mở khóa'));
      await tester.pumpAndSettle();
      auth.result = false;
      await background(tester, away: const Duration(minutes: -30));
      expect(lockTitle, findsOneWidget);
      expect(content, findsNothing);
    });

    testWidgets('locking drops the focus so the keyboard goes away', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(FocusManager.instance.primaryFocus?.hasPrimaryFocus, isTrue);
      auth.result = false;
      await background(tester, away: const Duration(seconds: 61));
      expect(lockTitle, findsOneWidget);
      expect(
        FocusManager.instance.primaryFocus?.context?.widget is EditableText,
        isFalse,
      );
    });

    testWidgets('"immediately" locks on every return', (tester) async {
      await pump(
        tester,
        settings: const {'app_lock_enabled': 'true', 'lock_timeout_sec': '0'},
      );
      auth.result = false;
      await background(tester, away: Duration.zero);
      expect(lockTitle, findsOneWidget);
    });

    testWidgets('the system prompt leaving the app does not re-lock', (
      tester,
    ) async {
      await pump(tester);
      final gate = Completer<void>();
      auth.gate = gate;
      final asking = container
          .read(lockControllerProvider.notifier)
          .confirm('turn off');
      await background(tester, away: const Duration(minutes: 10));
      gate.complete();
      expect(await asking, AuthResult.ok);
      await tester.pumpAndSettle();
      expect(lockTitle, findsNothing);
      expect(content, findsOneWidget);
    });
  });

  group('system Back while locked', () {
    testWidgets('leaves the app and keeps the route behind the lock', (
      tester,
    ) async {
      await pump(tester);
      router.push('/item/x');
      await tester.pumpAndSettle();
      auth.result = false;
      await background(tester, away: const Duration(seconds: 61));
      expect(lockTitle, findsOneWidget);

      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(calls, contains('SystemNavigator.pop'));
      auth.result = true;
      await tester.tap(find.text('Mở khóa'));
      await tester.pumpAndSettle();
      expect(find.text('detail x'), findsOneWidget);
    });
  });

  group('privacy cover', () {
    final cover = find.byKey(const Key('privacy-cover'));

    void lifecycle(WidgetTester tester, List<AppLifecycleState> states) {
      for (final st in states) {
        tester.binding.handleAppLifecycleStateChanged(st);
      }
    }

    testWidgets('leaving the app covers it at once', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester);
      expect(find.semantics.byLabel('home content'), findsOneWidget);
      lifecycle(tester, [AppLifecycleState.inactive]);
      await tester.pump();
      expect(cover, findsOneWidget);
      expect(lockTitle, findsNothing);
      expect(find.semantics.byLabel('home content'), findsNothing);
      semantics.dispose();
    });

    testWidgets('the cover goes when the app comes back without locking', (
      tester,
    ) async {
      await pump(tester);
      lifecycle(tester, [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);
      await tester.pumpAndSettle();
      expect(cover, findsNothing);
      expect(content, findsOneWidget);

      await background(tester, away: const Duration(seconds: 30));
      expect(cover, findsNothing);
      expect(lockTitle, findsNothing);
    });

    testWidgets('"immediately" locks as soon as the app is paused', (
      tester,
    ) async {
      await pump(
        tester,
        settings: const {'app_lock_enabled': 'true', 'lock_timeout_sec': '0'},
      );
      auth.result = false;
      lifecycle(tester, [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]);
      expect(container.read(lockControllerProvider).locked, isTrue);
    });

    testWidgets('the system prompt does not cover the app', (tester) async {
      await pump(tester);
      final gate = Completer<void>();
      auth.gate = gate;
      final asking = container
          .read(lockControllerProvider.notifier)
          .confirm('turn off');
      lifecycle(tester, [AppLifecycleState.inactive]);
      await tester.pump();
      expect(cover, findsNothing);
      gate.complete();
      await asking;
    });

    testWidgets('"immediately" asks again only once the app is back', (
      tester,
    ) async {
      await pump(
        tester,
        settings: const {'app_lock_enabled': 'true', 'lock_timeout_sec': '0'},
      );
      final asked = auth.reasons.length;
      lifecycle(tester, [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
      ]);
      await tester.pumpAndSettle();
      expect(lockTitle, findsOneWidget);
      expect(auth.reasons, hasLength(asked));

      lifecycle(tester, [AppLifecycleState.resumed]);
      await tester.pumpAndSettle();
      expect(auth.reasons, hasLength(asked + 1));
      expect(cover, findsNothing);
      expect(content, findsOneWidget);
    });

    testWidgets('a return missed during a prompt still drops the cover', (
      tester,
    ) async {
      await pump(tester);
      lifecycle(tester, [AppLifecycleState.inactive]);
      final gate = Completer<void>();
      auth.gate = gate;
      final asking = container
          .read(lockControllerProvider.notifier)
          .confirm('turn off');
      lifecycle(tester, [AppLifecycleState.resumed]);
      gate.complete();
      await asking;
      await tester.pumpAndSettle();
      expect(cover, findsNothing);
    });

    testWidgets('turning the lock off drops the cover', (tester) async {
      await pump(tester);
      lifecycle(tester, [AppLifecycleState.inactive]);
      await container.read(lockControllerProvider.notifier).disable();
      await tester.pumpAndSettle();
      expect(cover, findsNothing);
    });

    testWidgets('with the lock off nothing covers', (tester) async {
      await pump(tester, settings: const {});
      lifecycle(tester, [AppLifecycleState.inactive]);
      await tester.pump();
      expect(cover, findsNothing);
    });
  });

  group('a phone without a screen lock', () {
    final notice = find.text('Đã tắt khóa ứng dụng');

    testWidgets('opens the app, turns the lock off and says why', (
      tester,
    ) async {
      await pump(tester, screenLock: false);
      expect(lockTitle, findsNothing);
      expect(content, findsOneWidget);
      expect(container.read(lockControllerProvider).enabled, isFalse);
      expect(store.written['app_lock_enabled'], 'false');
      expect(window.on, isFalse);
      expect(notice, findsOneWidget);
    });

    testWidgets('the notice opens the security settings', (tester) async {
      await pump(tester, screenLock: false);
      await tester.tap(find.text('Mở cài đặt bảo mật'));
      await tester.pumpAndSettle();
      expect(window.settingsOpened, 1);
      expect(notice, findsNothing);
    });

    testWidgets('the notice closes', (tester) async {
      await pump(tester, screenLock: false);
      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();
      expect(notice, findsNothing);
      expect(content, findsOneWidget);
    });

    testWidgets('a waiting link still opens', (tester) async {
      await pump(tester, authResult: false);
      container.read(pendingLinkProvider.notifier).hold('item:i1');
      auth.secure = false;
      await tester.tap(find.text('Mở khóa'));
      await tester.pumpAndSettle();
      expect(opened, ['item:i1']);
    });
  });

  group('a notification link', () {
    const id = '0f8fad5b-d9cb-469f-a165-70867728950e';

    testWidgets('lands on the item detail once unlocked', (tester) async {
      await pump(tester, authResult: false);
      container.read(pendingLinkProvider.notifier).hold('sw://item/$id');
      expect(find.text('detail $id'), findsNothing);
      auth.result = true;
      await tester.tap(find.text('Mở khóa'));
      await tester.pumpAndSettle();
      expect(find.text('detail $id'), findsOneWidget);
    });

    testWidgets('waits for the unlock, then opens', (tester) async {
      await pump(tester, authResult: false);
      container.read(pendingLinkProvider.notifier).hold('item:i1');
      expect(opened, isEmpty);
      auth.result = true;
      await tester.tap(find.text('Mở khóa'));
      await tester.pumpAndSettle();
      expect(opened, ['item:i1']);
      expect(container.read(pendingLinkProvider), isNull);
    });
  });
}
