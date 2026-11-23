import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/utils/currencies.dart';

void main() {
  test('exponents follow ISO 4217', () {
    expect(currencyDigits['VND'], 0);
    expect(currencyDigits['JPY'], 0);
    expect(currencyDigits['KRW'], 0);
    expect(currencyDigits['USD'], 2);
    expect(currencyDigits['EUR'], 2);
    expect(currencyDigits['KWD'], 3);
    expect(currencyDigits['BHD'], 3);
  });

  test('covers the whole active ISO 4217 list with unique codes', () {
    final codes = currencies.map((c) => c.code).toList();
    expect(codes.toSet().length, codes.length);
    expect(codes.length, greaterThanOrEqualTo(150));
    expect(codes, containsAll(['XAF', 'XOF', 'XPF', 'ZWG', 'SLE', 'VES']));
  });

  test('keeps the previous short list first so the picker order is stable', () {
    expect(currencies.take(10).map((c) => c.code), [
      'VND',
      'JPY',
      'KRW',
      'USD',
      'EUR',
      'GBP',
      'CNY',
      'THB',
      'SGD',
      'AUD',
    ]);
  });

  test('unambiguous symbols map to one currency, ambiguous ones to none', () {
    expect(currencyBySymbol['₫'], 'VND');
    expect(currencyBySymbol['€'], 'EUR');
    expect(currencyBySymbol['R\$'], 'BRL');
    expect(currencyBySymbol['\$'], isNull);
    expect(currencyBySymbol['¥'], isNull);
  });
}
