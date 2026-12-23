import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/app.dart';
import 'package:smart_warranty/app/router.dart';
import 'package:smart_warranty/core/default_currency.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/money_format.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';
import '../../support/reminder_fakes.dart';

void main() {
  late FakeSettingsStore store;
  final platformCalls = <String>[];

  setUp(() {
    store = FakeSettingsStore();
    platformCalls.clear();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    Map<String, String> saved = const {},
    String deviceLocale = 'en_US',
    double textScale = 1,
    Size size = const Size(800, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final channel in const [
      'flutter.baseflow.com/permissions/methods',
      'dexterous.com/flutter/local_notifications',
    ]) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        MethodChannel(channel),
        (call) async {
          platformCalls.add('$channel ${call.method}');
          return null;
        },
      );
    }
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...reminderOverrides(FakeReminderStore()),
          ...FakeAttachmentBackend().overrides,
          itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
          initialSettingsProvider.overrideWithValue(saved),
          settingsStoreProvider.overrideWithValue(store),
          deviceLocaleProvider.overrideWithValue(deviceLocale),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(),
          ),
        ],
        child: const SmartWarrantyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(FilledButton, label));
    await tester.pumpAndSettle();
  }

  const homeEmpty = 'Start with your most expensive item';
  const firstTitle = 'All your receipts, one place';

  testWidgets('first launch shows onboarding, not Home', (tester) async {
    await pumpApp(tester);
    expect(find.text(firstTitle), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('three steps and quick setup lead to the empty Home', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapButton(tester, 'Continue');
    expect(find.text('Never miss a warranty deadline'), findsOneWidget);
    await tapButton(tester, 'Continue');
    expect(find.text('Private on your phone'), findsOneWidget);
    await tapButton(tester, 'Continue');
    expect(find.text('Quick setup'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    await tapButton(tester, 'Get started');
    expect(find.text(homeEmpty), findsOneWidget);
    expect(store.written['onboarding_done'], 'true');
    expect(store.written['currency'], 'USD');
  });

  testWidgets('skip lands on Home and keeps the guessed currency', (
    tester,
  ) async {
    await pumpApp(tester, deviceLocale: 'vi_VN');
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text(homeEmpty), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(store.written['onboarding_done'], 'true');
    expect(store.written['currency'], 'VND');
  });

  testWidgets('after onboarding the app opens straight on Home', (
    tester,
  ) async {
    await pumpApp(tester, saved: {'onboarding_done': 'true'});
    expect(find.text(firstTitle), findsNothing);
    expect(find.text(homeEmpty), findsOneWidget);
  });

  testWidgets('a notification link before onboarding opens onboarding', (
    tester,
  ) async {
    await pumpApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    container.read(routerProvider).go('/reminders');
    await tester.pumpAndSettle();
    expect(find.text(firstTitle), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a failed save still lets this session reach Home', (
    tester,
  ) async {
    store = _FailingStore();
    await pumpApp(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('quick setup offers a backup; opening it and leaving does not '
      'finish onboarding', (tester) async {
    await pumpApp(tester);
    for (var i = 0; i < 3; i++) {
      await tapButton(tester, 'Continue');
    }
    expect(find.text('Restore a backup'), findsOneWidget);
    await tester.tap(find.text('Restore a backup'));
    await tester.pumpAndSettle();
    expect(find.text('Choose file'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Quick setup'), findsOneWidget);
    expect(store.written['onboarding_done'], isNull);
  });

  testWidgets('quick setup can go straight to adding room by room', (
    tester,
  ) async {
    await pumpApp(tester);
    for (var i = 0; i < 3; i++) {
      await tapButton(tester, 'Continue');
    }
    await tester.tap(find.text('Add room by room'));
    await tester.tap(find.text('Add room by room'));
    await tester.pumpAndSettle();
    expect(store.written['onboarding_done'], 'true');
    expect(find.text('Which room are you in?'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(homeEmpty), findsOneWidget);
  });

  testWidgets('the empty Home opens adding room by room', (tester) async {
    await pumpApp(tester, saved: {'onboarding_done': 'true'});
    await tester.tap(find.text('Add room by room'));
    await tester.pumpAndSettle();
    expect(find.text('Which room are you in?'), findsOneWidget);
  });

  testWidgets('the empty Home offers a backup below Add item', (tester) async {
    await pumpApp(tester, saved: {'onboarding_done': 'true'});
    final add = tester.getTopLeft(find.text('Add item'));
    final restore = tester.getTopLeft(find.text('Restore a backup'));
    expect(restore.dy, greaterThan(add.dy));
    expect(find.widgetWithText(FilledButton, 'Add item'), findsOneWidget);
    await tester.tap(find.text('Restore a backup'));
    await tester.pumpAndSettle();
    expect(find.text('Choose file'), findsOneWidget);
  });

  testWidgets('the lock note on step 3 says it is Premium', (tester) async {
    await pumpApp(tester);
    await tapButton(tester, 'Continue');
    await tapButton(tester, 'Continue');
    expect(find.text('Lock the app with fingerprint or face'), findsOneWidget);
    expect(find.text('PRO'), findsOneWidget);
  });

  testWidgets('Back returns to the previous step', (tester) async {
    await pumpApp(tester);
    await tapButton(tester, 'Continue');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(firstTitle), findsOneWidget);
  });

  testWidgets('quick setup changes currency and comfort', (tester) async {
    await pumpApp(tester);
    for (var i = 0; i < 3; i++) {
      await tapButton(tester, 'Continue');
    }
    await tester.tap(find.text('EUR €'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comfort View'));
    await tester.pumpAndSettle();
    await tapButton(tester, 'Get started');
    expect(store.written['currency'], 'EUR');
    expect(store.written['comfort_mode'], 'true');
  });

  testWidgets('quick setup keeps a guessed currency outside the three chips', (
    tester,
  ) async {
    await pumpApp(tester, deviceLocale: 'ja_JP');
    for (var i = 0; i < 3; i++) {
      await tapButton(tester, 'Continue');
    }
    expect(find.text('JPY'), findsOneWidget);
    expect(find.text('VND ₫'), findsOneWidget);
  });

  testWidgets('the flow asks for no permission at all', (tester) async {
    await pumpApp(tester);
    for (var i = 0; i < 3; i++) {
      await tapButton(tester, 'Continue');
    }
    await tapButton(tester, 'Get started');
    expect(platformCalls, isEmpty);
  });

  testWidgets('currency can be changed later in Settings', (tester) async {
    await pumpApp(tester, saved: {'onboarding_done': 'true'});
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Currency'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('JPY'));
    await tester.pumpAndSettle();
    expect(store.written['currency'], 'JPY');
    expect(find.text('JPY'), findsOneWidget);
  });

  testWidgets('text at 200% does not overflow', (tester) async {
    await pumpApp(tester, textScale: 2, size: const Size(360, 800));
    expect(tester.takeException(), isNull);
    await tapButton(tester, 'Continue');
    await tapButton(tester, 'Continue');
    expect(tester.takeException(), isNull);
    await tapButton(tester, 'Continue');
    expect(tester.takeException(), isNull);
  });

  group('currency guess', () {
    test('follows the region of the device locale', () {
      expect(guessCurrency('vi_VN'), 'VND');
      expect(guessCurrency('en_US'), 'USD');
      expect(guessCurrency('ja_JP'), 'JPY');
      expect(guessCurrency('de_DE'), 'EUR');
    });

    test('falls back on a language alone, then on USD', () {
      expect(guessCurrency('vi'), 'VND');
      expect(guessCurrency('ja'), 'JPY');
      expect(guessCurrency('zz_ZZ'), 'USD');
    });

    test('a saved currency wins over the guess', () {
      expect(defaultCurrency('vi_VN', 'EUR'), 'EUR');
      expect(defaultCurrency('vi_VN', 'XXX'), 'VND');
    });
  });
}

class _FailingStore extends FakeSettingsStore {
  @override
  Future<void> write(String key, String value) =>
      Future.error(StateError('disk full'));
}
