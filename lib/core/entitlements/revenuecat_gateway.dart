import 'dart:async';

import 'package:flutter/services.dart' show PlatformException;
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
      for (final plan in PremiumPlan.values)
        if (_packageOf(offering, plan) case final package?)
          PremiumPackage(
            plan: plan,
            priceText: package.storeProduct.priceString,
            priceAmount: package.storeProduct.price,
            hasTrial: _trialDays(package.storeProduct).hasTrial,
            trialDays: _trialDays(package.storeProduct).days,
          ),
    ];
  }

  @override
  Future<PurchaseOutcome> purchase(PremiumPlan plan) async {
    final offering = (await Purchases.getOfferings()).current;
    final package = offering == null ? null : _packageOf(offering, plan);
    if (package == null) return const PurchaseFailed();
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      return Purchased(_snapshot(result.customerInfo));
    } on PlatformException catch (e) {
      return switch (PurchasesErrorHelper.getErrorCode(e)) {
        PurchasesErrorCode.purchaseCancelledError => const PurchaseCancelled(),
        PurchasesErrorCode.paymentPendingError => const PurchasePending(),
        PurchasesErrorCode.productAlreadyPurchasedError =>
          const PurchaseAlreadyOwned(),
        _ => const PurchaseFailed(),
      };
    }
  }

  Package? _packageOf(Offering offering, PremiumPlan plan) => switch (plan) {
    PremiumPlan.monthly => offering.monthly,
    PremiumPlan.yearly => offering.annual,
    PremiumPlan.lifetime => offering.lifetime,
  };

  ({bool hasTrial, int? days}) _trialDays(StoreProduct product) {
    final free = product.defaultOption?.freePhase?.billingPeriod;
    if (free != null) {
      return (hasTrial: true, days: _days(free.unit, free.value));
    }
    final intro = product.introductoryPrice;
    if (intro != null && intro.price == 0) {
      return (
        hasTrial: true,
        days: _days(intro.periodUnit, intro.periodNumberOfUnits),
      );
    }
    return (hasTrial: false, days: null);
  }

  int? _days(PeriodUnit unit, int value) => switch (unit) {
    PeriodUnit.day => value,
    PeriodUnit.week => value * 7,
    _ => null,
  };

  PremiumSnapshot _snapshot(CustomerInfo info) {
    final requestDate = DateTime.tryParse(info.requestDate)?.toUtc();
    final entitlement = info.entitlements.active[_entitlementId];
    if (entitlement == null) {
      return PremiumSnapshot(isPremium: false, requestDate: requestDate);
    }
    final end = entitlement.expirationDate;
    return PremiumSnapshot(
      isPremium: true,
      productId: entitlement.productIdentifier,
      expiresAt: end == null ? null : DateTime.parse(end).toUtc(),
      willRenew: entitlement.willRenew,
      requestDate: requestDate,
    );
  }
}
