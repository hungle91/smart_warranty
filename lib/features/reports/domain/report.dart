class CurrencyTotal {
  const CurrencyTotal(this.currency, this.minor);

  final String currency;
  final int minor;

  @override
  bool operator ==(Object other) =>
      other is CurrencyTotal &&
      other.currency == currency &&
      other.minor == minor;

  @override
  int get hashCode => Object.hash(currency, minor);
}

class MonthCount {
  const MonthCount(this.year, this.month, this.count);

  final int year;
  final int month;
  final int count;

  @override
  bool operator ==(Object other) =>
      other is MonthCount &&
      other.year == year &&
      other.month == month &&
      other.count == count;

  @override
  int get hashCode => Object.hash(year, month, count);
}

class ReportSnapshot {
  const ReportSnapshot({
    required this.itemCount,
    required this.activeCount,
    required this.totals,
    required this.months,
  });

  final int itemCount;

  /// Items whose warranty has not ended: ACTIVE plus EXPIRING_SOON.
  final int activeCount;

  /// One entry per currency, largest first. Never converted between currencies.
  final List<CurrencyTotal> totals;

  /// 12 entries starting at the current month.
  final List<MonthCount> months;
}

abstract interface class ReportRepository {
  Stream<ReportSnapshot> watch({required DateTime today});
}
