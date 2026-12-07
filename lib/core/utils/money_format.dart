import 'dart:math';

import 'package:intl/intl.dart';

import 'currencies.dart';

export 'currencies.dart' show currencyDigits, maxPriceMinor;

/// The currency of the region in [localeTag] (`vi_VN` -> VND), from intl's data.
String guessCurrency(String localeTag) {
  String? code;
  try {
    code = NumberFormat.simpleCurrency(locale: localeTag).currencyName;
  } on Object {
    code = null;
  }
  if (code != null && currencyDigits.containsKey(code)) return code;
  return localeTag.startsWith('vi') ? 'VND' : 'USD';
}

String defaultCurrency(String locale, String? configured) {
  if (configured != null && currencyDigits.containsKey(configured)) {
    return configured;
  }
  return guessCurrency(locale);
}

int? parseMinor(String text, String currency, String locale) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  try {
    final value = NumberFormat.decimalPattern(locale).parse(trimmed);
    final minor = value * pow(10, currencyDigits[currency] ?? 2);
    if (!minor.isFinite || minor.abs() > maxPriceMinor) return null;
    return minor.round();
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

/// Vietnamese keeps the zero-padded form its users write; other locales
/// follow intl.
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
