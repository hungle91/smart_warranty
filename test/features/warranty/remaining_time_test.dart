import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/warranty/domain/remaining_time.dart';
import 'package:smart_warranty/features/warranty/domain/warranty_status.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

RemainingTime rt(DateTime? end, DateTime today) =>
    remainingTimeOf(warrantyInfoOf(end, today), today);

void main() {
  final today = d(2026, 6, 15);

  test('none', () => expect(rt(null, today).kind, RemainingKind.none));
  test('last day', () => expect(rt(today, today).kind, RemainingKind.lastDay));
  test(
    'yesterday',
    () => expect(rt(d(2026, 6, 14), today).kind, RemainingKind.yesterday),
  );

  test('month-end clamp on the future side', () {
    final r = rt(d(2026, 3, 3), d(2026, 1, 31));
    expect((r.kind, r.years, r.months), (RemainingKind.months, 0, 1));
  });

  final cases = <String, (DateTime, RemainingKind, bool, int, int, int)>{
    '1 day left': (d(2026, 6, 16), RemainingKind.days, false, 0, 0, 1),
    '12 days left': (d(2026, 6, 27), RemainingKind.days, false, 0, 0, 12),
    '30 days left': (d(2026, 7, 15), RemainingKind.days, false, 0, 0, 30),
    '31 days left': (d(2026, 7, 16), RemainingKind.months, false, 0, 1, 0),
    '5 months left': (d(2026, 11, 20), RemainingKind.months, false, 0, 5, 0),
    '365 days left is 12 months': (
      d(2027, 6, 15),
      RemainingKind.months,
      false,
      1,
      0,
      0,
    ),
    '1 year 2 months left': (
      d(2027, 8, 20),
      RemainingKind.months,
      false,
      1,
      2,
      0,
    ),
    '2 days ago': (d(2026, 6, 13), RemainingKind.days, true, 0, 0, 2),
    '30 days ago': (d(2026, 5, 16), RemainingKind.days, true, 0, 0, 30),
    '3 months ago': (d(2026, 3, 10), RemainingKind.months, true, 0, 3, 0),
    '2 years 1 month ago': (d(2024, 5, 1), RemainingKind.months, true, 2, 1, 0),
    'month-end clamp': (d(2026, 2, 28), RemainingKind.months, true, 0, 3, 0),
  };
  cases.forEach((name, c) {
    test(name, () {
      final r = rt(c.$1, today);
      expect(
        (r.kind, r.expired, r.years, r.months, r.days),
        (c.$2, c.$3, c.$4, c.$5, c.$6),
      );
    });
  });
}
