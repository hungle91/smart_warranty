import '../../../core/utils/currencies.dart';
import 'parsed_receipt.dart';
import 'receipt_doc.dart';
import 'receipt_text.dart';

final _codeRe = RegExp(r'(?<![A-Za-z])[A-Z]{3}(?![A-Za-z])');

String? _currencyNear(ReceiptDoc d, int line, Amount a) {
  int gap(int start, int end) {
    if (start >= a.end) return start - a.end;
    if (end <= a.start) return a.start - end;
    return 0;
  }

  String? best;
  var bestGap = 1 << 30;
  void consider(int start, int end, String code) {
    final g = gap(start, end);
    if (g < bestGap) {
      bestGap = g;
      best = code;
    }
  }

  for (final e in d.symbols) {
    var from = 0;
    while (true) {
      final i = findWord(d.lower[line], e.key, from, false);
      if (i < 0) break;
      consider(i, i + e.key.length, e.value);
      from = i + 1;
    }
  }
  for (final m in _codeRe.allMatches(d.text[line])) {
    final code = m.group(0)!;
    if (currencyDigits.containsKey(code) && gap(m.start, m.end) <= 3) {
      consider(m.start, m.end, code);
    }
  }
  return best;
}

/// The first amount after [from] on [line] that is not a percentage; a tender
/// or a count that follows it on the same line is not the total.
List<Amount> _firstAmount(ReceiptDoc d, int line, int from) {
  for (final a in findAmounts(d.text[line].substring(from), from)) {
    if (!d.folded[line].substring(a.end).trimLeft().startsWith('%')) {
      return [a];
    }
  }
  return const [];
}

typedef ReceiptTotal = ({ParsedField<int> total, ParsedField<String> currency});

ReceiptTotal? parseTotal(ReceiptDoc d, String fallbackCurrency) {
  ({int minor, String code, bool detected, bool next})? best;
  for (var i = 0; i < d.length; i++) {
    final hit = findLabel(d.folded[i], d.rules.totalLabels);
    if (hit == null ||
        labelIgnored(d.folded[i], hit, d.rules.ignoreTotalLabels)) {
      continue;
    }
    var line = i;
    var next = false;
    var amounts = _firstAmount(d, i, hit.end);
    if (amounts.isEmpty &&
        i + 1 < d.length &&
        !startsWithLabel(d.folded[i + 1], d.rules.ignoreTotalLabels)) {
      line = i + 1;
      next = true;
      amounts = _firstAmount(d, line, 0);
    }
    for (final a in amounts) {
      final detected = _currencyNear(d, line, a);
      final code = detected ?? fallbackCurrency;
      final minor = parseAmountMinor(a.text, currencyDigits[code] ?? 2);
      if (minor == null) continue;
      if (best == null ||
          minor > best.minor ||
          (minor == best.minor && !best.detected && detected != null)) {
        best = (
          minor: minor,
          code: code,
          detected: detected != null,
          next: next,
        );
      }
    }
  }
  if (best == null) return null;
  final base = best.next ? 0.75 : 0.9;
  return (
    total: ParsedField(best.minor, best.detected ? base : base - 0.2),
    currency: ParsedField(best.code, best.detected ? 0.9 : 0.4),
  );
}
