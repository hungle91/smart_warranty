import '../../items/domain/dates.dart';
import 'warranty_status.dart';

enum RemainingKind { none, lastDay, yesterday, days, months }

class RemainingTime {
  const RemainingTime(
    this.kind, {
    this.expired = false,
    this.years = 0,
    this.months = 0,
    this.days = 0,
  });

  final RemainingKind kind;
  final bool expired;
  final int years;
  final int months;
  final int days;
}

const _maxDaysUnit = 30;

/// Rounds down to the largest unit: calendar months/years beyond 30 days.
RemainingTime remainingTimeOf(WarrantyInfo info) {
  final daysLeft = info.daysLeft;
  final end = info.end;
  if (daysLeft == null || end == null) {
    return const RemainingTime(RemainingKind.none);
  }
  if (daysLeft == 0) return const RemainingTime(RemainingKind.lastDay);
  if (daysLeft == -1) {
    return const RemainingTime(RemainingKind.yesterday, expired: true);
  }
  final expired = daysLeft < 0;
  final today = fromEpochDay(toEpochDay(end) - daysLeft);
  if (daysLeft.abs() <= _maxDaysUnit) {
    return RemainingTime(
      RemainingKind.days,
      expired: expired,
      days: daysLeft.abs(),
    );
  }
  final total = expired ? _wholeMonths(end, today) : _wholeMonths(today, end);
  return RemainingTime(
    RemainingKind.months,
    expired: expired,
    years: total ~/ 12,
    months: total % 12,
  );
}

int _wholeMonths(DateTime from, DateTime to) {
  var months = (to.year - from.year) * 12 + to.month - from.month;
  while (months > 0 && plusMonths(from, months).isAfter(to)) {
    months--;
  }
  return months;
}
