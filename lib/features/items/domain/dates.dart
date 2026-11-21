DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

DateTime plusMonths(DateTime d, int months) {
  final total = d.year * 12 + (d.month - 1) + months;
  final year = total ~/ 12;
  final month = total % 12 + 1;
  final lastDay = DateTime.utc(year, month + 1, 0).day;
  return DateTime.utc(year, month, d.day < lastDay ? d.day : lastDay);
}

int toEpochDay(DateTime d) => dateOnly(d).millisecondsSinceEpoch ~/ 86400000;

DateTime fromEpochDay(int day) =>
    DateTime.fromMillisecondsSinceEpoch(day * 86400000, isUtc: true);
