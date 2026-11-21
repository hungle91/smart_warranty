import 'dart:math';

import 'package:intl/intl.dart';

const currencyDigits = <String, int>{
  'VND': 0,
  'JPY': 0,
  'KRW': 0,
  'USD': 2,
  'EUR': 2,
  'GBP': 2,
  'CNY': 2,
  'THB': 2,
  'SGD': 2,
  'AUD': 2,
};

String defaultCurrency(String locale, String? configured) {
  if (configured != null && currencyDigits.containsKey(configured)) {
    return configured;
  }
  return locale == 'vi' ? 'VND' : 'USD';
}

int? parseMinor(String text, String currency, String locale) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  try {
    final value = NumberFormat.decimalPattern(locale).parse(trimmed);
    return (value * pow(10, currencyDigits[currency] ?? 2)).round();
  } on FormatException {
    return null;
  }
}

String formatMinor(int minor, String currency, String locale) {
  final digits = currencyDigits[currency] ?? 2;
  return NumberFormat.decimalPatternDigits(
    locale: locale,
    decimalDigits: digits,
  ).format(minor / pow(10, digits));
}

String formatDate(DateTime date, String locale) => locale == 'vi'
    ? DateFormat('dd/MM/yyyy', locale).format(date)
    : DateFormat.yMd(locale).format(date);

String formatPrice(int minor, String currency, String locale) {
  final digits = currencyDigits[currency] ?? 2;
  return NumberFormat.simpleCurrency(
    locale: locale,
    name: currency,
    decimalDigits: digits,
  ).format(minor / pow(10, digits));
}
