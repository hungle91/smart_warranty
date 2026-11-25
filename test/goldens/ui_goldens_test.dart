@Tags(['golden'])
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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

import '../support/attachment_fakes.dart';
import '../support/entitlement_fakes.dart';
import '../support/fakes.dart';
import '../support/golden.dart';

final _today = DateTime(2026, 6, 15, 9);
final _forced = Platform.environment['GOLDEN_FORCE'] == '1';
final _hasBaselines = Directory('test/goldens')
    .listSync()
    .any((f) => f.path.endsWith('.png'));

/// Goldens only match on the CI platform (Linux). Until the first baselines are
/// committed (Update goldens workflow), there is nothing to compare against.
final _skip = _forced
    ? null
    : !Platform.isLinux
    ? 'goldens are rendered on Linux CI only'
    : !_hasBaselines
    ? 'no baseline images yet: run the Update goldens workflow and commit them'
    : null;

String _name(Brightness b, [double scale = 1]) =>
    '${b.name}${scale == 1 ? '' : '_x${scale.toStringAsFixed(0)}'}';

void main() {
  setUpAll(setUpGoldens);

  Future<void> pump(
    WidgetTester tester,
    Widget body, {
    required Brightness brightness,
    double scale = 1,
    bool comfort = false,
    Size size = const Size(420, 900),
  }) async {
    useGoldenSurface(tester, size: size);
    await tester.pumpWidget(
      goldenApp(
        brightness: brightness,
        textScale: scale,
        comfort: comfort,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: RepaintBoundary(
              key: const ValueKey('shot'),
              child: Builder(
                builder: (context) => ColoredBox(
                  color: Theme.of(context).colorScheme.surface,
                  child: body,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder shot() => find.byKey(const ValueKey('shot'));

  group('ItemCard x 4 statuses', () {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(_name(brightness, scale), skip: _skip != null, (
          tester,
        ) async {
          await pump(
            tester,
            GalleryItemCards(today: _today, locale: 'vi'),
            brightness: brightness,
            scale: scale,
            size: Size(420, scale == 1 ? 700 : 1500),
          );
          await expectLater(
            shot(),
            matchesGoldenFile('item_card_${_name(brightness, scale)}.png'),
          );
        });
      }
    }
  });

  for (final brightness in Brightness.values) {
    testWidgets('StatusBadge ${brightness.name}', skip: _skip != null, (
      tester,
    ) async {
      await pump(tester, const GalleryBadges(), brightness: brightness);
      await expectLater(
        shot(),
        matchesGoldenFile('status_badge_${brightness.name}.png'),
      );
    });

    testWidgets('SummaryTile ${brightness.name}', skip: _skip != null, (
      tester,
    ) async {
      await pump(tester, const GallerySummaryTiles(), brightness: brightness);
      await expectLater(
        shot(),
        matchesGoldenFile('summary_tile_${brightness.name}.png'),
      );
    });

    testWidgets('Comfort View ${brightness.name}', skip: _skip != null, (
      tester,
    ) async {
      await pump(
        tester,
        Column(
          children: [
            GalleryItemCards(today: _today, locale: 'vi'),
            const SizedBox(height: 16),
            const GallerySummaryTiles(),
          ],
        ),
        brightness: brightness,
        comfort: true,
        size: const Size(420, 1400),
      );
      await expectLater(
        shot(),
        matchesGoldenFile('comfort_${brightness.name}.png'),
      );
    });

    testWidgets(
      'item form with errors ${brightness.name}',
      skip: _skip != null,
      (tester) async {
        useGoldenSurface(tester, size: const Size(420, 1100));
        final backend = FakeAttachmentBackend();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              ...backend.overrides,
              itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
              draftStoreProvider.overrideWithValue(FakeDraftStore()),
              classifierRepositoryProvider.overrideWith(
                (ref, kind) => FakeClassifierRepo(),
              ),
              initialSettingsProvider.overrideWithValue(const {}),
              deviceLocaleProvider.overrideWithValue('vi_VN'),
              clockProvider.overrideWithValue(() => _today),
            ],
            child: goldenApp(
              brightness: brightness,
              home: const ItemFormPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(ItemFormPage),
          matchesGoldenFile('item_form_errors_${brightness.name}.png'),
        );
      },
    );

    testWidgets('paywall ${brightness.name}', skip: _skip != null, (
      tester,
    ) async {
      useGoldenSurface(tester, size: const Size(420, 1100));
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final gateway = FakeGateway()
        ..packages = const [
          PremiumPackage(
            plan: PremiumPlan.yearly,
            priceText: '299.000 ₫',
            priceAmount: 299000,
            hasTrial: true,
            trialDays: 7,
          ),
          PremiumPackage(
            plan: PremiumPlan.monthly,
            priceText: '39.000 ₫',
            priceAmount: 39000,
            hasTrial: false,
          ),
          PremiumPackage(
            plan: PremiumPlan.lifetime,
            priceText: '699.000 ₫',
            priceAmount: 699000,
            hasTrial: false,
          ),
        ];
      final service = EntitlementService(
        gateway: gateway,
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
      await expectLater(
        find.byType(PaywallPage),
        matchesGoldenFile('paywall_${brightness.name}.png'),
      );
    });
  }
}
