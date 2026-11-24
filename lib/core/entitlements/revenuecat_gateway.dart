import 'dart:async';

import 'package:purchases_flutter/purchases_flutter.dart';

import 'purchases_gateway.dart';

class RevenueCatGateway implements PurchasesGateway {
  static const _entitlementId = 'premium';

  final _live = StreamController<PremiumSnapshot>.broadcast();

  @override
  Stream<PremiumSnapshot> get customerInfo => _live.stream;

  @override
  Future<void> configure(String apiKey) async {
    await Purchases.configure(PurchasesConfiguration(apiKey));
    Purchases.addCustomerInfoUpdateListener(
      (info) => _live.add(_snapshot(info)),
    );
    // The listener may not fire until something changes, so ask once.
    Purchases.getCustomerInfo().then(
      (info) => _live.add(_snapshot(info)),
      onError: (Object _) {},
    );
  }

  @override
  Future<PremiumSnapshot> restore() async =>
      _snapshot(await Purchases.restorePurchases());

  @override
  Future<List<PremiumPackage>> currentOffering() async {
    final offering = (await Purchases.getOfferings()).current;
    if (offering == null) return const [];
    return [
      for (final (plan, package) in [
        (PremiumPlan.monthly, offering.monthly),
        (PremiumPlan.yearly, offering.annual),
        (PremiumPlan.lifetime, offering.lifetime),
      ])
        if (package != null)
          PremiumPackage(
            plan: plan,
            priceText: package.storeProduct.priceString,
            hasTrial: _hasTrial(package.storeProduct),
          ),
    ];
  }

  bool _hasTrial(StoreProduct product) =>
      product.defaultOption?.freePhase != null ||
      product.introductoryPrice?.price == 0;

  PremiumSnapshot _snapshot(CustomerInfo info) {
    final entitlement = info.entitlements.active[_entitlementId];
    if (entitlement == null) return const PremiumSnapshot(isPremium: false);
    final end = entitlement.expirationDate;
    return PremiumSnapshot(
      isPremium: true,
      productId: entitlement.productIdentifier,
      expiresAt: end == null ? null : DateTime.parse(end).toUtc(),
      willRenew: entitlement.willRenew,
    );
  }
}
