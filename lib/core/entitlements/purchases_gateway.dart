class PremiumSnapshot {
  const PremiumSnapshot({
    required this.isPremium,
    this.productId,
    this.expiresAt,
    this.willRenew = false,
    this.cachedAt,
    this.requestDate,
  });

  final bool isPremium;
  final String? productId;

  /// Null for lifetime purchases.
  final DateTime? expiresAt;
  final bool willRenew;

  /// Device time of the cache write; set only on a snapshot read back from it.
  final DateTime? cachedAt;

  /// Server time of the store's answer this came from; null when unknown.
  final DateTime? requestDate;
}

enum PremiumPlan { monthly, yearly, lifetime }

class PremiumPackage {
  const PremiumPackage({
    required this.plan,
    required this.priceText,
    required this.priceAmount,
    required this.hasTrial,
    this.trialDays,
  });

  final PremiumPlan plan;

  /// Formatted by the store, never built from a hard-coded price.
  final String priceText;

  /// Store price as a number, only for comparing plans (e.g. savings).
  final double priceAmount;
  final bool hasTrial;

  /// Null when the trial is not a whole number of days.
  final int? trialDays;
}

sealed class PurchaseOutcome {
  const PurchaseOutcome();
}

class Purchased extends PurchaseOutcome {
  const Purchased(this.snapshot);
  final PremiumSnapshot snapshot;
}

class PurchaseCancelled extends PurchaseOutcome {
  const PurchaseCancelled();
}

class PurchasePending extends PurchaseOutcome {
  const PurchasePending();
}

/// The store says this account already owns the product.
class PurchaseAlreadyOwned extends PurchaseOutcome {
  const PurchaseAlreadyOwned();
}

class PurchaseFailed extends PurchaseOutcome {
  const PurchaseFailed();
}

/// The only seam to the purchase SDK, so tests can run without it.
abstract interface class PurchasesGateway {
  Future<void> configure(String apiKey);
  Stream<PremiumSnapshot> get customerInfo;
  Future<PremiumSnapshot> restore();
  Future<List<PremiumPackage>> currentOffering();
  Future<PurchaseOutcome> purchase(PremiumPlan plan);
}
