import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/app.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/features/lock/presentation/lock_screen.dart';
import 'package:smart_warranty/features/onboarding/presentation/onboarding_page.dart';
import 'package:smart_warranty/features/paywall/presentation/paywall_page.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/gallery/design_gallery.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import 'support/fakes.dart';
import 'support/golden.dart';
import 'support/screens.dart';
import 'support/reminder_fakes.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  Future<void> expectAccessible(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  Future<void> pumpApp(WidgetTester tester, Brightness brightness) async {
    useGoldenSurface(tester, size: const Size(420, 900));
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...reminderOverrides(FakeReminderStore()),
          itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
          initialSettingsProvider.overrideWithValue({
            'onboarding_done': 'true',
          }),
          settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(),
          ),
        ],
        child: const SmartWarrantyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the guidelines do catch a small unlabeled target', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: GestureDetector(
            onTap: () {},
            child: const SizedBox(width: 20, height: 20),
          ),
        ),
      ),
    );
    final handle = tester.ensureSemantics();
    expect((await androidTapTargetGuideline.evaluate(tester)).passed, isFalse);
    expect((await labeledTapTargetGuideline.evaluate(tester)).passed, isFalse);
    handle.dispose();
  });

  testWidgets('the lock screen title is a header that names the screen', (
    tester,
  ) async {
    useGoldenSurface(tester);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(lockScreen());
    await tester.pumpAndSettle();
    final title = AppLocalizations.of(tester.element(find.byType(LockScreen)))
        .lockScreenTitle;
    final node = tester.getSemantics(find.text(title));
    expect(node.flagsCollection.isHeader, isTrue);
    expect(node.flagsCollection.namesRoute, isTrue);
    handle.dispose();
  });

  List<String> routeNames(WidgetTester tester) {
    final names = <String>[];
    void visit(SemanticsNode node) {
      if (node.flagsCollection.namesRoute) names.add(node.label);
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(tester.getSemantics(find.byType(MaterialApp)));
    return names;
  }

  group('each screen names itself for the screen reader', () {
    testWidgets('reports tab', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, Brightness.light);
      await openTab(tester, 'Reports');
      expect(routeNames(tester), contains('Reports'));
      handle.dispose();
    });

    testWidgets('settings tab', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, Brightness.light);
      await openTab(tester, 'Settings');
      expect(routeNames(tester), contains('Settings'));
      handle.dispose();
    });

    testWidgets('item form', (tester) async {
      final handle = tester.ensureSemantics();
      useGoldenSurface(tester, size: const Size(420, 1100));
      await tester.pumpWidget(itemFormScreen());
      await tester.pumpAndSettle();
      expect(routeNames(tester), contains('Thêm đồ'));
      handle.dispose();
    });

    testWidgets('paywall', (tester) async {
      final handle = tester.ensureSemantics();
      useGoldenSurface(tester, size: const Size(420, 1100));
      await tester.pumpWidget(paywallScreen());
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(tester.element(find.byType(PaywallPage)));
      expect(
        routeNames(tester).any((n) => n.startsWith(l.paywallTitle)),
        isTrue,
      );
      handle.dispose();
    });

    testWidgets('design gallery', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(goldenApp(home: const DesignGalleryPage()));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(DesignGalleryPage)),
      );
      expect(routeNames(tester), contains(l.galleryTitle));
      handle.dispose();
    });

    testWidgets('onboarding', (tester) async {
      final handle = tester.ensureSemantics();
      useGoldenSurface(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...reminderOverrides(FakeReminderStore()),
            itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
            initialSettingsProvider.overrideWithValue(const {}),
            settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
            classifierRepositoryProvider.overrideWith(
              (ref, kind) => FakeClassifierRepo(),
            ),
          ],
          child: const SmartWarrantyApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingPage), findsOneWidget);
      expect(routeNames(tester).where((n) => n.isNotEmpty), isNotEmpty);
      handle.dispose();
    });
  });

  for (final brightness in Brightness.values) {
    group(brightness.name, () {
      testWidgets('Home', (tester) async {
        await pumpApp(tester, brightness);
        await expectAccessible(tester);
      });

      testWidgets('Reminders', (tester) async {
        await pumpApp(tester, brightness);
        await openTab(tester, 'Reminders');
        await expectAccessible(tester);
      });

      testWidgets('Settings', (tester) async {
        await pumpApp(tester, brightness);
        await openTab(tester, 'Settings');
        await expectAccessible(tester);
      });

      testWidgets('item form', (tester) async {
        useGoldenSurface(tester, size: const Size(420, 1100));
        await tester.pumpWidget(itemFormScreen(brightness: brightness));
        await tester.pumpAndSettle();
        await expectAccessible(tester);
      });

      testWidgets('paywall', (tester) async {
        useGoldenSurface(tester, size: const Size(420, 1100));
        await tester.pumpWidget(paywallScreen(brightness: brightness));
        await tester.pumpAndSettle();
        await expectAccessible(tester);
      });

      testWidgets('lock screen', (tester) async {
        useGoldenSurface(tester);
        await tester.pumpWidget(lockScreen(brightness: brightness));
        await tester.pumpAndSettle();
        await expectAccessible(tester);
      });

      testWidgets('automatic backup', (tester) async {
        useGoldenSurface(tester, size: const Size(420, 1300));
        await tester.pumpWidget(autoBackupScreen(brightness: brightness));
        await tester.pumpAndSettle();
        expect(find.byType(Switch), findsNWidgets(2));
        await expectAccessible(tester);
      });

      testWidgets('design gallery', (tester) async {
        useGoldenSurface(tester, size: const Size(420, 2600));
        await tester.pumpWidget(
          goldenApp(brightness: brightness, home: const DesignGalleryPage()),
        );
        await tester.pumpAndSettle();
        expect(find.text('ItemCard'), findsOneWidget);
        await expectAccessible(tester);
      });
    });
  }
}
