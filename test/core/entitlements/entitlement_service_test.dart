import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/entitlements/entitlement_cache_store.dart';
import 'package:smart_warranty/core/entitlements/entitlement_service.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/purchases_gateway.dart';
import 'package:smart_warranty/core/utils/result.dart';

import '../../support/entitlement_fakes.dart';

void main() {
  late AppDatabase db;
  late FakeGateway gateway;
  late EntitlementCacheStore cache;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    gateway = FakeGateway();
    now = DateTime.utc(2026, 11, 20, 9);
    cache = EntitlementCacheStore(db, () => now);
  });

  EntitlementService service({String key = 'rc_key'}) {
    final s = EntitlementService(
      gateway: gateway,
      cache: cache,
      clock: () => now,
      apiKey: key,
    );
    addTearDown(s.dispose);
    return s;
  }

  Future<void> seed({
    DateTime? expiresAt,
    bool premium = true,
    DateTime? requestDate,
  }) => cache.write(
    PremiumSnapshot(
      isPremium: premium,
      productId: 'yearly',
      expiresAt: expiresAt,
      willRenew: true,
      requestDate: requestDate,
    ),
  );

  group('from cache', () {
    test('offline with a valid cache is Premium', () async {
      await seed(expiresAt: now.add(const Duration(days: 10)));
      gateway.configureError = Exception('offline');
      final s = service();
      await s.init();
      expect(s.current, Entitlement.premium);
    });

    test('expired 2 days ago is still Premium (grace)', () async {
      await seed(expiresAt: now.subtract(const Duration(days: 2)));
      final s = service();
      expect(await s.loadCached(), Entitlement.premium);
    });

    test('expired 4 days ago is Free', () async {
      await seed(expiresAt: now.subtract(const Duration(days: 4)));
      final s = service();
      expect(await s.loadCached(), Entitlement.free);
    });

    test('lifetime never expires', () async {
      await seed();
      now = DateTime.utc(2040);
      final s = service();
      expect(await s.loadCached(), Entitlement.premium);
    });

    test('a cache that says not premium is Free', () async {
      await seed(premium: false);
      final s = service();
      expect(await s.loadCached(), Entitlement.free);
    });

    test('no cache is Free', () async {
      expect(await service().loadCached(), Entitlement.free);
    });

    test('a clock set back before the last online check is Free', () async {
      await seed(expiresAt: now.add(const Duration(days: 10)));
      now = now.subtract(const Duration(minutes: 1));
      expect(await service().loadCached(), Entitlement.free);
    });

    test('the moment of the last online check still counts', () async {
      await seed(expiresAt: now.add(const Duration(days: 10)));
      expect(await service().loadCached(), Entitlement.premium);
    });

    test('live data wins over a clock set back', () async {
      await seed(expiresAt: now.add(const Duration(days: 10)));
      now = now.subtract(const Duration(days: 1));
      final s = service();
      await s.init();
      expect(s.current, Entitlement.free);
      gateway.emit(
        PremiumSnapshot(
          isPremium: true,
          expiresAt: now.add(const Duration(days: 30)),
        ),
      );
      await pumpEventQueue();
      expect(s.current, Entitlement.premium);
    });

    test('refresh drops Premium once the grace has passed', () async {
      await seed(expiresAt: now.add(const Duration(days: 1)));
      final s = service();
      await s.loadCached();
      expect(s.current, Entitlement.premium);
      now = now.add(const Duration(days: 5));
      await s.refresh();
      expect(s.current, Entitlement.free);
    });
  });

  group('live CustomerInfo', () {
    test('configures the SDK once with the key and no user id', () async {
      final s = service();
      await s.init();
      expect(gateway.configured, ['rc_key']);
    });

    test('a new CustomerInfo updates the cache and the stream', () async {
      final s = service();
      await s.init();
      final seen = <Entitlement>[];
      s.stream.listen(seen.add);
      gateway.emit(
        PremiumSnapshot(
          isPremium: true,
          productId: 'monthly',
          expiresAt: now.add(const Duration(days: 30)),
          willRenew: true,
        ),
      );
      await pumpEventQueue();
      expect(seen, [Entitlement.premium]);
      final stored = await cache.read();
      expect(stored?.isPremium, isTrue);
      expect(stored?.productId, 'monthly');

      gateway.emit(const PremiumSnapshot(isPremium: false));
      await pumpEventQueue();
      expect(seen, [Entitlement.premium, Entitlement.free]);
      expect((await cache.read())?.isPremium, isFalse);
    });

    test('live "not premium" drops Premium at once, no grace', () async {
      await seed(expiresAt: now.add(const Duration(days: 10)));
      final s = service();
      await s.init();
      gateway.emit(const PremiumSnapshot(isPremium: false));
      await pumpEventQueue();
      expect(s.current, Entitlement.free);
    });
  });

  group('CustomerInfo the SDK replays from its own cache', () {
    final lastFetch = DateTime.utc(2026, 10, 1);

    test('an old "not premium" keeps Premium within the grace', () async {
      final end = now.subtract(const Duration(days: 1));
      await seed(expiresAt: end, requestDate: lastFetch);
      final s = service();
      await s.init();
      gateway.emit(PremiumSnapshot(isPremium: false, requestDate: lastFetch));
      await pumpEventQueue();
      expect(s.current, Entitlement.premium);
      final stored = await cache.read();
      expect(stored?.isPremium, isTrue);
      expect(stored?.expiresAt, end);
    });

    test('a newer "not premium" drops Premium at once', () async {
      await seed(
        expiresAt: now.add(const Duration(days: 10)),
        requestDate: lastFetch,
      );
      final s = service();
      await s.init();
      gateway.emit(
        PremiumSnapshot(
          isPremium: false,
          requestDate: lastFetch.add(const Duration(seconds: 1)),
        ),
      );
      await pumpEventQueue();
      expect(s.current, Entitlement.free);
      expect((await cache.read())?.isPremium, isFalse);
    });

    test('an old Premium with a later expiry extends the cache', () async {
      await seed(
        expiresAt: now.subtract(const Duration(days: 5)),
        requestDate: lastFetch,
      );
      final s = service();
      await s.init();
      expect(s.current, Entitlement.free);
      final later = now.add(const Duration(days: 20));
      gateway.emit(
        PremiumSnapshot(
          isPremium: true,
          productId: 'monthly',
          expiresAt: later,
          requestDate: lastFetch,
        ),
      );
      await pumpEventQueue();
      expect(s.current, Entitlement.premium);
      final stored = await cache.read();
      expect(stored?.expiresAt, later);
      expect(stored?.requestDate, lastFetch);
    });

    test('an old lifetime Premium outlasts any expiry', () async {
      await seed(
        expiresAt: now.subtract(const Duration(days: 5)),
        requestDate: lastFetch,
      );
      final s = service();
      await s.init();
      gateway.emit(PremiumSnapshot(isPremium: true, requestDate: lastFetch));
      await pumpEventQueue();
      expect(s.current, Entitlement.premium);
      expect((await cache.read())?.expiresAt, isNull);
    });

    test(
      'a cache with no request date takes the first answer as new',
      () async {
        await seed(expiresAt: now.subtract(const Duration(days: 1)));
        final s = service();
        await s.init();
        gateway.emit(PremiumSnapshot(isPremium: false, requestDate: lastFetch));
        await pumpEventQueue();
        expect(s.current, Entitlement.free);
        expect((await cache.read())?.requestDate, lastFetch);
      },
    );

    test('answers are applied in the order they arrive', () async {
      await seed(
        expiresAt: now.subtract(const Duration(days: 5)),
        requestDate: lastFetch,
      );
      final s = service();
      await s.init();
      gateway
        ..emit(
          PremiumSnapshot(
            isPremium: true,
            expiresAt: now.add(const Duration(days: 20)),
            requestDate: lastFetch,
          ),
        )
        ..emit(
          PremiumSnapshot(
            isPremium: false,
            requestDate: lastFetch.add(const Duration(minutes: 1)),
          ),
        );
      await pumpEventQueue();
      expect(s.current, Entitlement.free);
      expect((await cache.read())?.isPremium, isFalse);
    });

    test('an old Premium does not undo a newer "not premium"', () async {
      await seed(
        expiresAt: now.subtract(const Duration(days: 5)),
        requestDate: lastFetch,
      );
      final s = service();
      await s.init();
      gateway
        ..emit(
          PremiumSnapshot(
            isPremium: false,
            requestDate: lastFetch.add(const Duration(minutes: 1)),
          ),
        )
        ..emit(
          PremiumSnapshot(
            isPremium: true,
            expiresAt: now.add(const Duration(days: 20)),
            requestDate: lastFetch,
          ),
        );
      await pumpEventQueue();
      expect(s.current, Entitlement.free);
      expect((await cache.read())?.isPremium, isFalse);
    });

    test('an old Premium with an earlier expiry changes nothing', () async {
      final end = now.add(const Duration(days: 20));
      await seed(expiresAt: end, requestDate: lastFetch);
      final s = service();
      await s.init();
      gateway.emit(
        PremiumSnapshot(
          isPremium: true,
          expiresAt: now.subtract(const Duration(days: 5)),
          requestDate: lastFetch.subtract(const Duration(days: 30)),
        ),
      );
      await pumpEventQueue();
      expect(s.current, Entitlement.premium);
      expect((await cache.read())?.expiresAt, end);
    });
  });

  group('premiumEndedAt', () {
    test(
      'keeps the last expiry once a live snapshot says not premium',
      () async {
        final end = now.subtract(const Duration(days: 10));
        await seed(expiresAt: end);
        final s = service();
        await s.init();
        gateway.emit(const PremiumSnapshot(isPremium: false));
        await pumpEventQueue();
        expect(s.current, Entitlement.free);
        expect(await s.premiumEndedAt(), end);
      },
    );

    test('is null for someone who never had Premium', () async {
      final s = service();
      await s.init();
      expect(await s.premiumEndedAt(), isNull);
    });
  });

  group('empty API key', () {
    test('is Free, ignores the cache, never calls the SDK', () async {
      await seed();
      final s = service(key: '');
      await s.init();
      expect(s.current, Entitlement.free);
      expect(gateway.configured, isEmpty);
      final r = await s.restore();
      expect(r, isA<Ok<Entitlement>>());
      expect((r as Ok<Entitlement>).value, Entitlement.free);
      expect(await s.offerings(), isA<Ok<List<PremiumPackage>>>());
    });
  });

  group('restore', () {
    test('a restored purchase becomes Premium and is cached', () async {
      gateway.restoreResult = PremiumSnapshot(
        isPremium: true,
        productId: 'lifetime',
        expiresAt: null,
      );
      final s = service();
      await s.init();
      final r = await s.restore();
      expect((r as Ok<Entitlement>).value, Entitlement.premium);
      expect(s.current, Entitlement.premium);
      expect((await cache.read())?.productId, 'lifetime');
    });

    test('a failure is returned and the state is kept', () async {
      await seed(expiresAt: now.add(const Duration(days: 10)));
      gateway.restoreError = Exception('network');
      final s = service();
      await s.init();
      expect(await s.restore(), isA<Err<Entitlement>>());
      expect(s.current, Entitlement.premium);
    });
  });

  group('offerings', () {
    test('returns the packages from the store', () async {
      gateway.packages = const [
        PremiumPackage(
          plan: PremiumPlan.yearly,
          priceText: '499.000 ₫',
          priceAmount: 499000,
          hasTrial: true,
          trialDays: 7,
        ),
      ];
      final r = await service().offerings();
      expect((r as Ok<List<PremiumPackage>>).value.single.hasTrial, isTrue);
    });

    test('a failure is returned, not thrown', () async {
      gateway.offeringError = Exception('network');
      expect(await service().offerings(), isA<Err<List<PremiumPackage>>>());
    });
  });

  test('a failed connection is retried on the next refresh', () async {
    gateway.configureError = Exception('sdk');
    final s = service();
    await s.init();
    gateway.configureError = null;
    await s.refresh();
    expect(gateway.configured, ['rc_key', 'rc_key']);
    gateway.emit(const PremiumSnapshot(isPremium: true));
    await pumpEventQueue();
    expect(s.current, Entitlement.premium);
  });

  test('refresh drops live Premium once its grace has passed', () async {
    final s = service();
    await s.init();
    gateway.emit(
      PremiumSnapshot(
        isPremium: true,
        expiresAt: now.add(const Duration(days: 1)),
      ),
    );
    await pumpEventQueue();
    expect(s.current, Entitlement.premium);
    now = now.add(const Duration(days: 5));
    await s.refresh();
    expect(s.current, Entitlement.free);
  });

  group('purchase', () {
    final premium = PremiumSnapshot(
      isPremium: true,
      productId: 'yearly',
      expiresAt: DateTime.utc(2027, 11, 20),
      willRenew: true,
    );

    test('a purchase turns Premium on and is cached', () async {
      gateway.purchaseResult = Purchased(premium);
      final s = service();
      await s.init();
      final out = await s.purchase(PremiumPlan.yearly);
      expect(out, isA<Purchased>());
      expect(gateway.purchased, [PremiumPlan.yearly]);
      expect(s.current, Entitlement.premium);
      expect((await cache.read())?.productId, 'yearly');
    });

    test('cancelled and pending change nothing', () async {
      final s = service();
      await s.init();
      expect(await s.purchase(PremiumPlan.monthly), isA<PurchaseCancelled>());
      gateway.purchaseResult = const PurchasePending();
      expect(await s.purchase(PremiumPlan.monthly), isA<PurchasePending>());
      expect(s.current, Entitlement.free);
      expect(await cache.read(), isNull);
    });

    test('already owned restores the purchase and counts as bought', () async {
      gateway.purchaseResult = const PurchaseAlreadyOwned();
      gateway.restoreResult = premium;
      final s = service();
      await s.init();
      expect(await s.purchase(PremiumPlan.lifetime), isA<Purchased>());
      expect(s.current, Entitlement.premium);
      expect((await cache.read())?.productId, 'yearly');
    });

    test('already owned with nothing to restore stays a failure', () async {
      gateway.purchaseResult = const PurchaseAlreadyOwned();
      final s = service();
      await s.init();
      expect(await s.purchase(PremiumPlan.lifetime), isA<PurchaseFailed>());
      expect(s.current, Entitlement.free);
    });

    test('an SDK error becomes a failed outcome, not an exception', () async {
      gateway.purchaseError = Exception('boom');
      final s = service();
      await s.init();
      expect(await s.purchase(PremiumPlan.yearly), isA<PurchaseFailed>());
    });

    test('with an empty key nothing is bought', () async {
      final s = service(key: '');
      expect(await s.purchase(PremiumPlan.yearly), isA<PurchaseFailed>());
      expect(gateway.purchased, isEmpty);
    });

    test('cachedStatus returns what was stored', () async {
      await seed(expiresAt: DateTime.utc(2027));
      expect((await service().cachedStatus())?.isPremium, isTrue);
    });
  });

  test('a throwing SDK does not stop init', () async {
    gateway.configureError = Exception('sdk');
    final s = service();
    await s.init();
    expect(s.current, Entitlement.free);
  });
}
