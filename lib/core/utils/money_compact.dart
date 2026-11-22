import 'dart:math';

import 'package:intl/intl.dart';

import 'money_format.dart';

/// Short form for tiles: "58,4 tr ₫" in Vietnamese, "$58.4K" elsewhere.
String formatCompactPrice(int minor, String currency, String locale) {
  final digits = currencyDigits[currency] ?? 2;
  final major = minor / pow(10, digits);
  if (locale == 'vi' && currency == 'VND') return _compactDong(major, locale);
  return NumberFormat.compactSimpleCurrency(
    locale: locale,
    name: currency,
    decimalDigits: 0,
  ).format(major);
}

String _compactDong(double dong, String locale) {
  String number(double v, int decimals) => NumberFormat.decimalPatternDigits(
    locale: locale,
    decimalDigits: decimals,
  ).format(double.parse(v.toStringAsFixed(decimals)));

  String trimmed(double v, int decimals) {
    final text = number(v, decimals);
    final separator = NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
    if (!text.contains(separator)) return text;
    return text.replaceFirst(RegExp('${RegExp.escape(separator)}?0+\$'), '');
  }

  final millions = double.parse((dong / 1e6).toStringAsFixed(1));
  if (dong >= 1e9 || millions >= 1000) {
    return '${trimmed(dong / 1e9, 2)} tỷ ₫';
  }
  if (dong >= 1e6) return '${trimmed(dong / 1e6, 1)} tr ₫';
  return '${number(dong, 0)} ₫';
}
