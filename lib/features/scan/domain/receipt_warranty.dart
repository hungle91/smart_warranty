import 'parsed_receipt.dart';
import 'receipt_doc.dart';
import 'receipt_text.dart';

const maxReadWarrantyMonths = 120;

final _numberRe = RegExp(r'(?<![\d.,/])(\d{1,3})(?![\d]|[.,]\d)');
final _digit = RegExp(r'\d');
const _maxGapAfterLabel = 12;
const _maxGapBeforeLabel = 16;

/// A duration only counts next to a warranty label. Two different durations
/// on the receipt (machine and battery) give nothing, since picking one would
/// set a wrong reminder.
ParsedField<int>? parseWarranty(ReceiptDoc d) {
  final months = <int>{};
  for (var i = 0; i < d.length; i++) {
    final line = d.folded[i];
    final hit = findLabel(line, d.rules.warrantyLabels);
    if (hit == null) continue;
    final onLine = {
      for (final m in _numberRe.allMatches(line)) _read(line, m, d)?.months,
    }..remove(null);
    if (onLine.length > 1) {
      months.addAll(onLine.cast<int>());
      continue;
    }
    final found = _after(line, hit.end, d) ?? _before(line, hit.start, d);
    if (found != null) months.add(found);
  }
  if (months.length != 1) return null;
  return ParsedField(months.first, 0.8);
}

int? _after(String line, int from, ReceiptDoc d) {
  for (final m in _numberRe.allMatches(line, from)) {
    if (m.start - from > _maxGapAfterLabel) return null;
    final value = _duration(line, m, d);
    if (value != null) return value;
  }
  return null;
}

int? _before(String line, int labelStart, ReceiptDoc d) {
  int? best;
  for (final m in _numberRe.allMatches(line.substring(0, labelStart))) {
    final value = _duration(line, m, d);
    if (value == null) continue;
    final end = _unitEnd(line, m, d);
    if (end == null) continue;
    final gap = line.substring(end, labelStart);
    if (gap.length <= _maxGapBeforeLabel && !_digit.hasMatch(gap)) {
      best = value;
    }
  }
  return best;
}

({int months, int end})? _read(String line, RegExpMatch m, ReceiptDoc d) {
  var at = m.end;
  while (at < line.length && (line[at] == ' ' || line[at] == '-')) {
    at++;
  }
  final rest = line.substring(at);
  for (final (units, factor) in [
    (d.rules.warrantyYearUnits, 12),
    (d.rules.warrantyMonthUnits, 1),
  ]) {
    for (final unit in units) {
      if (findWord(rest, unit) != 0) continue;
      final end = at + unit.length;
      if (RegExp(r'^\s*\d').hasMatch(line.substring(end))) return null;
      return (months: int.parse(m.group(1)!) * factor, end: end);
    }
  }
  return null;
}

int? _duration(String line, RegExpMatch m, ReceiptDoc d) {
  final read = _read(line, m, d);
  if (read == null) return null;
  return read.months >= 1 && read.months <= maxReadWarrantyMonths
      ? read.months
      : null;
}

int? _unitEnd(String line, RegExpMatch m, ReceiptDoc d) =>
    _read(line, m, d)?.end;
