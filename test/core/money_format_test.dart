import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smart_warranty/core/utils/money_format.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  group('parseMinor', () {
    final cases = <String, (String, String, String, int?)>{
      'vi VND grouped': ('1.250.000', 'VND', 'vi', 1250000),
      'vi VND plain': ('14990000', 'VND', 'vi', 14990000),
      'vi USD decimal comma': ('1.250,5', 'USD', 'vi', 125050),
      'en USD': ('1,250.50', 'USD', 'en', 125050),
      'en USD whole': ('12', 'USD', 'en', 1200),
      'en JPY ignores fraction': ('1,000', 'JPY', 'en', 1000),
      'negative parses': ('-5', 'USD', 'en', -500),
      'junk': ('abc', 'USD', 'en', null),
      'trailing junk': ('12abc', 'USD', 'en', null),
      'blank': ('  ', 'USD', 'en', null),
    };
    cases.forEach((name, c) {
      test(name, () => expect(parseMinor(c.$1, c.$2, c.$3), c.$4));
    });
  });

  group('formatMinor', () {
    test('vi VND groups with dots', () {
      expect(formatMinor(1250000, 'VND', 'vi'), '1.250.000');
    });
    test('en USD always shows two decimals', () {
      expect(formatMinor(125050, 'USD', 'en'), '1,250.50');
      expect(formatMinor(1200, 'USD', 'en'), '12.00');
    });
    test('parse(format(x)) round-trips', () {
      for (final (minor, cur, loc) in [
        (1250000, 'VND', 'vi'),
        (125050, 'USD', 'en'),
        (99, 'EUR', 'vi'),
      ]) {
        expect(parseMinor(formatMinor(minor, cur, loc), cur, loc), minor);
      }
    });
  });

  test('parseMinor rejects non-finite and over-cap amounts', () {
    expect(parseMinor('9' * 400, 'USD', 'en'), isNull);
    expect(parseMinor('9' * 20, 'USD', 'en'), isNull);
    expect(parseMinor('10000000000.01', 'USD', 'en'), isNull);
    expect(parseMinor('10000000000', 'USD', 'en'), maxPriceMinor);
  });

  test('formatPrice uses the locale currency symbol and digits', () {
    final vnd = formatPrice(14990000, 'VND', 'vi');
    expect(vnd, contains('14.990.000'));
    expect(vnd, contains('₫'));
    expect(formatPrice(125050, 'USD', 'en'), r'$1,250.50');
  });

  test('defaultCurrency prefers a valid configured value, then locale', () {
    expect(defaultCurrency('vi', null), 'VND');
    expect(defaultCurrency('en', null), 'USD');
    expect(defaultCurrency('vi', 'EUR'), 'EUR');
    expect(defaultCurrency('vi', 'XXX'), 'VND');
  });

  test('formatDate: vi is dd/MM/yyyy, others follow the locale', () {
    final d = DateTime.utc(2027, 1, 5);
    expect(formatDate(d, 'vi'), '05/01/2027');
    expect(formatDate(d, 'en'), '1/5/2027');
  });
}
