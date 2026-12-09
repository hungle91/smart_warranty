import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/entitlements/purchases_gateway.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/application/home_query.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_query.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/paywall/providers.dart';
import 'package:smart_warranty/features/settings/presentation/premium_section.dart';

import '../../support/fakes.dart';

class _Fixed extends EntitlementNotifier {
  _Fixed(this.value);
  final Entitlement value;

  @override
  Entitlement build() => value;
}

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  late FakeItemRepo repo;
  late int summaryWatches;

  Future<void> pump(
    WidgetTester tester, {
    required Entitlement entitlement,
    PremiumSnapshot? status,
    RestoreResult restore = RestoreResult.none,
    List<Uri>? opened,
  }) {
    repo = FakeItemRepo(
      items: [for (var i = 0; i < 3; i++) Item(id: '$i', name: 'Item $i')],
    );
    summaryWatches = 0;
    return tester.pumpWidget(
      ProviderScope(
        overrides: [
          entitlementProvider.overrideWith(() => _Fixed(entitlement)),
          premiumStatusProvider.overrideWith((ref) async => status),
          restorePremiumProvider.overrideWithValue(() async => restore),
          urlOpenerProvider.overrideWithValue((u) async => opened?.add(u)),
          itemRepositoryProvider.overrideWithValue(repo),
          summaryProvider.overrideWith((ref) {
            summaryWatches++;
            return Stream.value(const ItemSummary(total: 3));
          }),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: const PremiumSection()),
        ),
      ),
    );
  }

  testWidgets('Free sees how many free items are used and Upgrade', (
    tester,
  ) async {
    await pump(tester, entitlement: Entitlement.free);
    await tester.pumpAndSettle();
    expect(find.text('Smart Warranty Premium'), findsOneWidget);
    expect(find.text('3/25 free items used'), findsOneWidget);
    expect(find.text('Upgrade'), findsOneWidget);
    expect(find.text('Manage'), findsNothing);
    expect(repo.listWatches, 0);
  });

  testWidgets('Upgrade is a pill in the secondary colors', (tester) async {
    await pump(tester, entitlement: Entitlement.free);
    await tester.pumpAndSettle();
    final scheme = Theme.of(tester.element(find.text('Upgrade'))).colorScheme;
    final pill = tester.widget<DecoratedBox>(
      find.ancestor(
        of: find.text('Upgrade'),
        matching: find.byType(DecoratedBox),
      ),
    );
    final box = pill.decoration as BoxDecoration;
    expect(box.color, scheme.secondary);
    expect(box.borderRadius, BorderRadius.circular(999));
    expect(
      tester.widget<Text>(find.text('Upgrade')).style?.color,
      scheme.onSecondary,
    );
  });

  testWidgets('the card is one button TalkBack can tap', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, entitlement: Entitlement.free);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(
        find.bySemanticsLabel(RegExp('^Smart Warranty Premium')),
      ),
      isSemantics(isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('restore reports when nothing was found', (tester) async {
    await pump(tester, entitlement: Entitlement.free);
    await tester.tap(find.text('Restore purchases'));
    await tester.pumpAndSettle();
    expect(find.text('No purchase found to restore.'), findsOneWidget);
  });

  testWidgets('a failed restore blames the purchase, not the data', (
    tester,
  ) async {
    await pump(
      tester,
      entitlement: Entitlement.free,
      restore: RestoreResult.failed,
    );
    await tester.tap(find.text('Restore purchases'));
    await tester.pumpAndSettle();
    expect(find.textContaining("Couldn't restore purchases"), findsOneWidget);
    expect(find.textContaining('Your data was not changed'), findsNothing);
  });

  testWidgets('a restored purchase is confirmed', (tester) async {
    await pump(
      tester,
      entitlement: Entitlement.free,
      restore: RestoreResult.restored,
    );
    await tester.tap(find.text('Restore purchases'));
    await tester.pumpAndSettle();
    expect(find.text('Premium restored.'), findsOneWidget);
  });

  testWidgets('Premium shows its expiry and opens Play from Manage', (
    tester,
  ) async {
    final opened = <Uri>[];
    await pump(
      tester,
      entitlement: Entitlement.premium,
      status: PremiumSnapshot(
        isPremium: true,
        expiresAt: DateTime.utc(2027, 3, 15, 12),
      ),
      opened: opened,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Valid until'), findsOneWidget);
    expect(find.text('Upgrade'), findsNothing);
    await tester.tap(find.text('Manage'));
    expect(opened.single.host, 'play.google.com');
  });

  testWidgets('a lifetime plan says so', (tester) async {
    await pump(
      tester,
      entitlement: Entitlement.premium,
      status: const PremiumSnapshot(isPremium: true),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lifetime'), findsOneWidget);
  });

  testWidgets('Premium reads nothing about the items', (tester) async {
    await pump(tester, entitlement: Entitlement.premium);
    await tester.pumpAndSettle();
    expect(find.text('Manage'), findsOneWidget);
    expect(repo.listWatches, 0);
    expect(summaryWatches, 0);
  });

  testWidgets('Upgrade moves under the plan text at 200%', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester, entitlement: Entitlement.free);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('Upgrade')).dy,
      greaterThan(
        tester.getBottomLeft(find.text('3/25 free items used')).dy - 1,
      ),
    );
  });
}
