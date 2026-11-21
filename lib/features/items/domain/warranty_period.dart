sealed class WarrantyPeriod {
  const WarrantyPeriod();
}

class WarrantyMonths extends WarrantyPeriod {
  const WarrantyMonths(this.months);

  final int months;

  @override
  bool operator ==(Object other) =>
      other is WarrantyMonths && other.months == months;

  @override
  int get hashCode => months.hashCode;
}

class WarrantyUntil extends WarrantyPeriod {
  const WarrantyUntil(this.end);

  final DateTime end;

  @override
  bool operator ==(Object other) => other is WarrantyUntil && other.end == end;

  @override
  int get hashCode => end.hashCode;
}
