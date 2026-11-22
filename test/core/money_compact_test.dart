import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smart_warranty/core/utils/money_compact.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  group('Vietnamese dong', () {
    String vnd(int dong) => formatCompactPrice(dong, 'VND', 'vi');

    test('below a million shows every digit', () {
      expect(vnd(0), '0 ₫');
      expect(vnd(850000), '850.000 ₫');
      expect(vnd(999999), '999.999 ₫');
    });

    test('millions use "tr" with one decimal, dropping a trailing zero', () {
      expect(vnd(1000000), '1 tr ₫');
      expect(vnd(58400000), '58,4 tr ₫');
      expect(vnd(58450000), '58,5 tr ₫');
      expect(vnd(14990000), '15 tr ₫');
      expect(vnd(999000000), '999 tr ₫');
      expect(vnd(999949999), '999,9 tr ₫');
      expect(vnd(999950000), '1 tỷ ₫');
      expect(vnd(999999999), '1 tỷ ₫');
    });

    test('billions use "tỷ" with up to two decimals', () {
      expect(vnd(1000000000), '1 tỷ ₫');
      expect(vnd(1250000000), '1,25 tỷ ₫');
      expect(vnd(12345000000), '12,35 tỷ ₫');
    });
  });

  group('other currencies and languages', () {
    test('use the locale\'s compact form', () {
      expect(formatCompactPrice(5840000, 'USD', 'en'), r'$58.4K');
      expect(formatCompactPrice(150000000, 'USD', 'en'), r'$1.5M');
      expect(formatCompactPrice(1200, 'USD', 'en'), r'$12');
    });

    test('dong in English reads like any other currency', () {
      expect(formatCompactPrice(58400000, 'VND', 'en'), contains('58.4M'));
    });
  });
}
