import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/app.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/color_schemes.dart';
import 'package:smart_warranty/app/theme/comfort.dart';
import 'package:smart_warranty/app/theme/motion.dart';
import 'package:smart_warranty/app/theme/status_colors.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/presentation/item_card.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/fakes.dart';
import '../../support/reminder_fakes.dart';

void main() {
  late FakeSettingsStore store;

  Future<void> pumpApp(
    WidgetTester tester, {
    Map<String, String> saved = const {},
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...reminderOverrides(FakeReminderStore()),
          itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
          initialSettingsProvider.overrideWithValue({
            'onboarding_done': 'true',
            ...saved,
          }),
          settingsStoreProvider.overrideWithValue(store),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(),
          ),
        ],
        child: const SmartWarrantyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  ThemeMode themeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() => store = FakeSettingsStore());

  group('comfort view', () {
    testWidgets('scales text, grows touch targets and keeps nav labels', (
      tester,
    ) async {
      await pumpApp(tester, saved: {'comfort_mode': 'true'});
      final nav = find.byType(NavigationBar);
      expect(
        MediaQuery.textScalerOf(tester.element(nav)).scale(10),
        closeTo(13, 0.001),
      );
      for (final label in ['Home', 'Reminders', 'Reports', 'Settings']) {
        expect(
          find.descendant(of: nav, matching: find.text(label)),
          findsOneWidget,
        );
      }
      final action = find.byType(FilledButton);
      expect(action, findsOneWidget);
      expect(tester.getSize(action).height, greaterThanOrEqualTo(56));
    });

    testWidgets('is off by default', (tester) async {
      await pumpApp(tester);
      final nav = tester.element(find.byType(NavigationBar));
      expect(MediaQuery.textScalerOf(nav).scale(10), 10);
    });

    test('theme raises touch targets, contrast and density', () {
      final off = buildTheme(Brightness.light);
      final on = buildTheme(Brightness.light, comfort: true);
      expect(on.colorScheme.onSurfaceVariant, on.colorScheme.onSurface);
      expect(
        off.colorScheme.onSurfaceVariant,
        isNot(off.colorScheme.onSurface),
      );
      expect(
        on.visualDensity.vertical,
        greaterThan(off.visualDensity.vertical),
      );
      expect(on.filledButtonTheme.style!.minimumSize!.resolve({})!.height, 56);
      expect(
        on.iconButtonTheme.style!.minimumSize!.resolve({}),
        const Size.square(56),
      );
      expect(on.listTileTheme.minTileHeight, 56);
      expect(on.extension<ComfortMode>()!.enabled, isTrue);
    });

    test('text is 1.3 times the system scale, never above 2.0', () {
      double of(double system) =>
          comfortTextScaler(TextScaler.linear(system)).scale(10) / 10;
      expect(of(1), closeTo(1.3, 0.001));
      expect(of(1.5), closeTo(1.95, 0.001));
      expect(of(2), 2);
    });
  });

  group('theme mode', () {
    testWidgets('follows the system by default', (tester) async {
      await pumpApp(tester);
      expect(themeMode(tester), ThemeMode.system);
    });

    testWidgets('is read from the saved setting', (tester) async {
      await pumpApp(tester, saved: {'theme_mode': 'dark'});
      expect(themeMode(tester), ThemeMode.dark);
    });

    testWidgets('changing it applies, saves, and survives a restart', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSettings(tester);
      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(themeMode(tester), ThemeMode.dark);
      expect(store.written['theme_mode'], 'dark');

      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester, saved: Map.of(store.written));
      expect(themeMode(tester), ThemeMode.dark);
    });

    testWidgets('the preview is scaled once while Comfort View is on', (
      tester,
    ) async {
      await pumpApp(tester, saved: {'comfort_mode': 'true'});
      await openSettings(tester);
      final scaler = MediaQuery.textScalerOf(
        tester.element(find.byType(ItemCard)),
      );
      expect(scaler.scale(1), closeTo(1.3, 0.001));
    });

    testWidgets('comfort switch saves and previews a simpler card', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSettings(tester);
      expect(find.textContaining('Samsung'), findsOneWidget);
      await tester.tap(find.widgetWithText(SwitchListTile, 'Comfort View'));
      await tester.pumpAndSettle();
      expect(store.written['comfort_mode'], 'true');
      expect(find.textContaining('Samsung'), findsNothing);
      expect(find.text('Washing machine'), findsOneWidget);
    });
  });

  group('dynamic color', () {
    final system = ColorScheme.fromSeed(seedColor: const Color(0xFFAA3366));

    test('changes only the primary colors, never the status colors', () {
      for (final b in Brightness.values) {
        final base = buildTheme(b);
        final tinted = buildTheme(b, dynamicScheme: system);
        expect(tinted.colorScheme.primary, system.primary);
        expect(tinted.colorScheme.primary, isNot(base.colorScheme.primary));
        expect(tinted.colorScheme.error, base.colorScheme.error);
        expect(tinted.colorScheme.surface, base.colorScheme.surface);
        expect(
          tinted.extension<StatusColors>(),
          same(base.extension<StatusColors>()),
        );
      }
      expect(
        buildTheme(Brightness.light).colorScheme.primary,
        lightColorScheme.primary,
      );
    });

    testWidgets('switch saves the choice', (tester) async {
      await pumpApp(tester);
      await openSettings(tester);
      await tester.tap(find.widgetWithText(SwitchListTile, 'Dynamic color'));
      await tester.pump();
      expect(store.written['dynamic_color'], 'true');
    });
  });

  group('reduce motion', () {
    Future<void> pumpHero(WidgetTester tester, {required bool reduce}) =>
        tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduce),
              child: Builder(
                builder: (context) =>
                    motionHero(context, tag: 'x', child: const SizedBox()),
              ),
            ),
          ),
        );

    testWidgets('keeps the Hero when motion is allowed', (tester) async {
      await pumpHero(tester, reduce: false);
      expect(find.byType(Hero), findsOneWidget);
    });

    testWidgets('drops the Hero when motion is reduced', (tester) async {
      await pumpHero(tester, reduce: true);
      expect(find.byType(Hero), findsNothing);
    });

    testWidgets('a null tag never makes a Hero', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (c) => motionHero(c, tag: null, child: const SizedBox()),
          ),
        ),
      );
      expect(find.byType(Hero), findsNothing);
    });

    testWidgets('crossfade is capped at 100 ms', (tester) async {
      Duration? probe;
      Future<void> pump(bool reduce) => tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduce),
            child: Builder(
              builder: (context) {
                probe = motionDuration(
                  context,
                  const Duration(milliseconds: 220),
                );
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await pump(true);
      expect(probe, const Duration(milliseconds: 100));
      await pump(false);
      expect(probe, const Duration(milliseconds: 220));
    });

    testWidgets('framework widgets enter at base and leave at exit', (
      tester,
    ) async {
      AnimationStyle? probe;
      Future<void> pump(bool reduce) => tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduce),
            child: Builder(
              builder: (context) {
                probe = motionStyle(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await pump(false);
      expect(probe!.duration, const Duration(milliseconds: 220));
      expect(probe!.reverseDuration, const Duration(milliseconds: 150));
      expect(probe!.curve, Curves.easeOutCubic);
      expect(probe!.reverseCurve, Curves.easeIn);
      await pump(true);
      expect(probe!.duration, const Duration(milliseconds: 100));
      expect(probe!.reverseDuration, const Duration(milliseconds: 100));
    });

    group('page transition', () {
      Future<ModalRoute<void>> push(
        WidgetTester tester, {
        required bool reduce,
      }) async {
        final nav = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: nav,
            theme: buildTheme(Brightness.light, reduceMotion: reduce),
            home: const SizedBox(),
          ),
        );
        nav.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const Text('next')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        return ModalRoute.of(tester.element(find.text('next')))!
            as ModalRoute<void>;
      }

      Finder slideOver(String text) => find.ancestor(
        of: find.text(text),
        matching: find.byType(SlideTransition),
      );

      testWidgets('is a 100 ms crossfade with Reduce motion', (tester) async {
        final route = await push(tester, reduce: true);
        expect(slideOver('next'), findsNothing);
        await tester.pump(Motion.reduced);
        expect(route.animation!.status, AnimationStatus.completed);
      });

      testWidgets('keeps the platform slide otherwise', (tester) async {
        final route = await push(tester, reduce: false);
        expect(slideOver('next'), findsWidgets);
        await tester.pump(const Duration(milliseconds: 50));
        expect(route.animation!.status, AnimationStatus.forward);
        await tester.pumpAndSettle();
      });

      testWidgets('follows the system setting in the app', (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await pumpApp(tester);
        final builder = Theme.of(tester.element(find.byType(NavigationBar)))
            .pageTransitionsTheme
            .builders[TargetPlatform.android]!;
        expect(builder.transitionDuration, Motion.reduced);
      });
    });
  });
}
