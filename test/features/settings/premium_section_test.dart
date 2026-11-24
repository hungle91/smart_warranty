import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/entitlements/purchases_gateway.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/paywall/providers.dart';
import 'package:smart_warranty/features/settings/presentation/premium_section.dart';

class _Fixed extends EntitlementNotifier {
  _Fixed(this.value);
  final Entitlement value;

  @override
  Entitlement build() => value;
}

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  Future<void> pump(
    WidgetTester tester, {
    required Entitlement entitlement,
    PremiumSnapshot? status,
    RestoreResult restore = RestoreResult.none,
    List<Uri>? opened,
  }) => tester.pumpWidget(
    ProviderScope(
      overrides: [
        entitlementProvider.overrideWith(() => _Fixed(entitlement)),
        premiumStatusProvider.overrideWith((ref) async => status),
        restorePremiumProvider.overrideWithValue(() async => restore),
        urlOpenerProvider.overrideWithValue((u) async => opened?.add(u)),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(child: PremiumSection()),
        ),
      ),
    ),
  );

  testWidgets('Free sees upgrade and restore, and restore reports back', (
    tester,
  ) async {
    await pump(tester, entitlement: Entitlement.free);
    expect(find.text('Upgrade to Premium'), findsOneWidget);
    expect(find.text('Premium is active'), findsNothing);
    await tester.tap(find.text('Restore purchases'));
    await tester.pumpAndSettle();
    expect(find.text('No purchase found to restore.'), findsOneWidget);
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

  testWidgets('Premium shows its expiry and a Play management link', (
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
    expect(find.text('Premium is active'), findsOneWidget);
    expect(find.textContaining('Valid until'), findsOneWidget);
    expect(find.text('Upgrade to Premium'), findsNothing);
    await tester.tap(find.text('Manage on Google Play'));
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
}
