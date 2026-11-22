import '../../items/domain/dates.dart';
import 'warranty_status.dart';

/// Share of the warranty period that is still left, from the purchase date to
/// the end date. Without a purchase date the whole ring is drawn.
double warrantyMeterFraction(WarrantyInfo info, DateTime? purchaseDate) {
  final end = info.end;
  final left = info.daysLeft;
  if (end == null || left == null || info.status == WarrantyStatus.expired) {
    return 0;
  }
  if (purchaseDate == null) return 1;
  final total = toEpochDay(end) - toEpochDay(purchaseDate);
  if (total <= 0) return 1;
  return (left / total).clamp(0.0, 1.0);
}
