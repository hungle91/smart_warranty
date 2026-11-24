import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/entitlements/entitlement_cache_store.dart';
import 'package:smart_warranty/core/entitlements/entitlement_service.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/entitlements/purchases_gateway.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/entitlements/providers.dart';

import '../../support/entitlement_fakes.dart';

void main() {
  test('without a service the user is Free', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(entitlementProvider), Entitlement.free);
  });

  test('follows the service and lifts the Free limits', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final gateway = FakeGateway();
    final service = EntitlementService(
      gateway: gateway,
      cache: EntitlementCacheStore(db, DateTime.now),
      clock: DateTime.now,
      apiKey: 'key',
    );
    addTearDown(service.dispose);
    await service.init();

    final c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        entitlementServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(c.dispose);
    expect(c.read(entitlementProvider), Entitlement.free);

    gateway.emit(const PremiumSnapshot(isPremium: true));
    await pumpEventQueue();
    expect(c.read(entitlementProvider), Entitlement.premium);
    expect(
      await c.read(featureGateProvider)(const FullBackup()),
      isA<Allowed>(),
    );

    gateway.emit(const PremiumSnapshot(isPremium: false));
    await pumpEventQueue();
    expect(c.read(entitlementProvider), Entitlement.free);
  });
}
