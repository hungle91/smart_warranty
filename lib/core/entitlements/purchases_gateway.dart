class PremiumSnapshot {
  const PremiumSnapshot({
    required this.isPremium,
    this.productId,
    this.expiresAt,
    this.willRenew = false,
  });

  final bool isPremium;
  final String? productId;

  /// Null for lifetime purchases.
  final DateTime? expiresAt;
  final bool willRenew;
}

enum PremiumPlan { monthly, yearly, lifetime }

class PremiumPackage {
  const PremiumPackage({
    required this.plan,
    required this.priceText,
    required this.hasTrial,
  });

  final PremiumPlan plan;

  /// Formatted by the store, never built from a hard-coded price.
  final String priceText;
  final bool hasTrial;
}

/// The only seam to the purchase SDK, so tests can run without it.
abstract interface class PurchasesGateway {
  Future<void> configure(String apiKey);
  Stream<PremiumSnapshot> get customerInfo;
  Future<PremiumSnapshot> restore();
  Future<List<PremiumPackage>> currentOffering();
}
