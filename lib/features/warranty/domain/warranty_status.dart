import '../../items/domain/dates.dart';

enum WarrantyStatus { active, expiringSoon, expired, none }

const defaultExpiringSoonDays = 30;

class WarrantyInfo {
  const WarrantyInfo({required this.status, this.end, this.daysLeft});

  final WarrantyStatus status;
  final DateTime? end;

  /// Negative once expired; null when there is no warranty.
  final int? daysLeft;
}

/// The end date is inclusive: on `end` the item is still under warranty.
WarrantyInfo warrantyInfoOf(
  DateTime? warrantyEnd,
  DateTime today, {
  int expiringSoonDays = defaultExpiringSoonDays,
}) {
  if (warrantyEnd == null) {
    return const WarrantyInfo(status: WarrantyStatus.none);
  }
  final daysLeft = toEpochDay(warrantyEnd) - toEpochDay(today);
  final status = daysLeft < 0
      ? WarrantyStatus.expired
      : daysLeft <= expiringSoonDays
      ? WarrantyStatus.expiringSoon
      : WarrantyStatus.active;
  return WarrantyInfo(status: status, end: warrantyEnd, daysLeft: daysLeft);
}
