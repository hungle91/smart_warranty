import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/warranty/domain/warranty_status.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

void main() {
  group('warrantyInfoOf status', () {
    final today = d(2026, 6, 15);
    final cases = <String, (DateTime?, WarrantyStatus, int?)>{
      'no end': (null, WarrantyStatus.none, null),
      'end is today (last day)': (
        d(2026, 6, 15),
        WarrantyStatus.expiringSoon,
        0,
      ),
      'day after end': (d(2026, 6, 14), WarrantyStatus.expired, -1),
      'exactly 30 days left': (d(2026, 7, 15), WarrantyStatus.expiringSoon, 30),
      '31 days left': (d(2026, 7, 16), WarrantyStatus.active, 31),
      'far future': (d(2030, 1, 1), WarrantyStatus.active, 1296),
      'long expired': (d(2020, 1, 1), WarrantyStatus.expired, -2357),
    };
    cases.forEach((name, c) {
      test(name, () {
        final info = warrantyInfoOf(c.$1, today);
        expect(info.status, c.$2);
        expect(info.daysLeft, c.$3);
        expect(info.end, c.$1);
      });
    });

    test('custom threshold', () {
      expect(
        warrantyInfoOf(d(2026, 6, 25), today, expiringSoonDays: 10).status,
        WarrantyStatus.expiringSoon,
      );
      expect(
        warrantyInfoOf(d(2026, 6, 26), today, expiringSoonDays: 10).status,
        WarrantyStatus.active,
      );
    });

    test('month-end and leap year', () {
      expect(
        warrantyInfoOf(d(2028, 2, 29), d(2028, 2, 29)).status,
        WarrantyStatus.expiringSoon,
      );
      expect(
        warrantyInfoOf(d(2028, 2, 29), d(2028, 3, 1)).status,
        WarrantyStatus.expired,
      );
      expect(warrantyInfoOf(d(2029, 3, 1), d(2028, 3, 1)).daysLeft, 365);
      expect(warrantyInfoOf(d(2028, 3, 1), d(2027, 3, 1)).daysLeft, 366);
      expect(warrantyInfoOf(d(2025, 1, 1), d(2024, 12, 31)).daysLeft, 1);
    });
  });
}
