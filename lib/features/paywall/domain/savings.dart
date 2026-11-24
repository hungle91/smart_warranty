import '../../../core/entitlements/purchases_gateway.dart';

/// How much cheaper the yearly plan is than twelve monthly payments, or null
/// when either plan is missing or the saving rounds below 1%.
int? yearlySavingsPercent(List<PremiumPackage> packages) {
  double? price(PremiumPlan plan) {
    for (final p in packages) {
      if (p.plan == plan && p.priceAmount > 0) return p.priceAmount;
    }
    return null;
  }

  final monthly = price(PremiumPlan.monthly);
  final yearly = price(PremiumPlan.yearly);
  if (monthly == null || yearly == null) return null;
  final percent = ((1 - yearly / (monthly * 12)) * 100).round();
  return percent >= 1 ? percent : null;
}
