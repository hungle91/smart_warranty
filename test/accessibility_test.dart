import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/app.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/features/lock/presentation/lock_screen.dart';
import 'package:smart_warranty/features/lock/providers.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/default_currency.dart';
import 'package:smart_warranty/core/entitlements/entitlement_cache_store.dart';
import 'package:smart_warranty/core/entitlements/entitlement_service.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/entitlements/purchases_gateway.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/gallery/design_gallery.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/paywall/presentation/paywall_page.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import 'support/attachment_fakes.dart';
import 'support/entitlement_fakes.dart';
import 'support/fakes.dart';
import 'support/golden.dart';
import 'support/lock_fakes.dart';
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
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialSettingsProvider.overrideWithValue(const {
            'app_lock_enabled': 'true',
          }),
          settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
          authGatewayProvider.overrideWithValue(
            FakeAuthGateway()..result = false,
          ),
          secureWindowProvider.overrideWithValue(FakeSecureWindow()),
        ],
        child: goldenApp(home: const LockScreen()),
      ),
    );
    await tester.pumpAndSettle();
    final title = AppLocalizations.of(tester.element(find.byType(LockScreen)))
        .lockScreenTitle;
    final node = tester.getSemantics(find.text(title));
    expect(node.flagsCollection.isHeader, isTrue);
    expect(node.flagsCollection.namesRoute, isTrue);
    handle.dispose();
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
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              ...FakeAttachmentBackend().overrides,
              itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
              draftStoreProvider.overrideWithValue(FakeDraftStore()),
              classifierRepositoryProvider.overrideWith(
                (ref, kind) => FakeClassifierRepo(),
              ),
              initialSettingsProvider.overrideWithValue(const {}),
              deviceLocaleProvider.overrideWithValue('vi_VN'),
            ],
            child: goldenApp(
              brightness: brightness,
              home: const ItemFormPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectAccessible(tester);
      });

      testWidgets('paywall', (tester) async {
        useGoldenSurface(tester, size: const Size(420, 1100));
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final service = EntitlementService(
          gateway: FakeGateway()
            ..packages = const [
              PremiumPackage(
                plan: PremiumPlan.yearly,
                priceText: '299.000 ₫',
                priceAmount: 299000,
                hasTrial: false,
              ),
            ],
          cache: EntitlementCacheStore(db, DateTime.now),
          clock: DateTime.now,
          apiKey: 'key',
        );
        addTearDown(service.dispose);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [entitlementServiceProvider.overrideWithValue(service)],
            child: goldenApp(
              brightness: brightness,
              home: const PaywallPage(reason: BlockReason.ocrLimit),
            ),
          ),
        );
        await tester.pumpAndSettle();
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
