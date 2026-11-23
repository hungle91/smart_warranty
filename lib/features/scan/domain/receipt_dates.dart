import 'parsed_receipt.dart';
import 'receipt_doc.dart';
import 'receipt_rules.dart';
import 'receipt_text.dart';

final _isoRe = RegExp(r'(?<!\d)(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})(?!\d)');
final _dmyRe = RegExp(r'(?<!\d)(\d{1,2})[-/.](\d{1,2})[-/.](\d{4})(?!\d)');
final _cjkRe = RegExp(r'(\d{4})\s*[年년]\s*(\d{1,2})\s*[月월]\s*(\d{1,2})');

DateTime? _validDate(int y, int m, int d, DateTime today) {
  final year = y > today.year + 100 ? y - 543 : y;
  if (year < 1990 || m < 1 || m > 12 || d < 1) return null;
  if (d > DateTime(year, m + 1, 0).day) return null;
  final date = DateTime(year, m, d);
  return date.isAfter(DateTime(today.year, today.month, today.day))
      ? null
      : date;
}

String _alt(List<String> words) => words.map(RegExp.escape).join('|');

List<DateTime> _datesIn(String s, ReceiptRules r, DateTime today) {
  final found = <(int, DateTime)>[];
  void add(int pos, int y, int m, int d) {
    final date = _validDate(y, m, d, today);
    if (date != null) found.add((pos, date));
  }

  void addAmbiguous(int pos, int a, int b, int y) {
    final dayFirst = r.dateOrder == DateOrder.dayFirst;
    final first = _validDate(y, dayFirst ? b : a, dayFirst ? a : b, today);
    final second = _validDate(y, dayFirst ? a : b, dayFirst ? b : a, today);
    final date = first ?? second;
    if (date != null) found.add((pos, date));
  }

  int n(RegExpMatch m, int g) => int.parse(m.group(g)!);

  for (final m in _isoRe.allMatches(s)) {
    add(m.start, n(m, 1), n(m, 2), n(m, 3));
  }
  for (final m in _dmyRe.allMatches(s)) {
    addAmbiguous(m.start, n(m, 1), n(m, 2), n(m, 3));
  }
  for (final m in _cjkRe.allMatches(s)) {
    add(m.start, n(m, 1), n(m, 2), n(m, 3));
  }
  if (r.dateMonthWords.isNotEmpty && r.dateYearWords.isNotEmpty) {
    final re = RegExp(
      r'(?<!\d)(\d{1,2})\s*(?:' +
          _alt(r.dateMonthWords) +
          r')\s*(\d{1,2})\s*(?:' +
          _alt(r.dateYearWords) +
          r')\s*(\d{4})(?!\d)',
    );
    for (final m in re.allMatches(s)) {
      add(m.start, n(m, 3), n(m, 2), n(m, 1));
    }
  }
  final conn = r.dateConnectors.isEmpty
      ? ''
      : '(?:(?:${_alt(r.dateConnectors)})\\s+)?';
  final dayMonth = RegExp(
    r'(?<!\d)(\d{1,2})(?:st|nd|rd|th)?\.?\s*' +
        conn +
        r'([\p{L}\p{M}]{2,15})\.?,?\s*' +
        conn +
        r'(\d{4})(?!\d)',
    unicode: true,
  );
  for (final m in dayMonth.allMatches(s)) {
    final month = r.months[m.group(2)!];
    if (month != null) add(m.start, n(m, 3), month, n(m, 1));
  }
  final monthDay = RegExp(
    r'(?<![\p{L}\p{M}])([\p{L}\p{M}]{3,15})\.?\s+(\d{1,2})(?:st|nd|rd|th)?,?\s+(\d{4})(?!\d)',
    unicode: true,
  );
  for (final m in monthDay.allMatches(s)) {
    final month = r.months[m.group(1)!];
    if (month != null) add(m.start, n(m, 3), month, n(m, 2));
  }
  found.sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final f in found) f.$2];
}

ParsedField<DateTime>? parseDate(ReceiptDoc d, DateTime today) {
  final r = d.rules;
  for (var i = 0; i < d.length; i++) {
    final hit = findLabel(d.folded[i], r.dateLabels);
    if (hit == null || labelIgnored(d.folded[i], hit, r.ignoreDateLabels)) {
      continue;
    }
    final same = _datesIn(d.folded[i], r, today);
    if (same.isNotEmpty) return ParsedField(same.first, 0.9);
    if (i + 1 < d.length) {
      final next = _datesIn(d.folded[i + 1], r, today);
      if (next.isNotEmpty) return ParsedField(next.first, 0.75);
    }
  }
  for (var i = 0; i < d.length; i++) {
    if (findLabel(d.folded[i], r.ignoreDateLabels) != null) continue;
    final dates = _datesIn(d.folded[i], r, today);
    if (dates.isNotEmpty) return ParsedField(dates.first, 0.6);
  }
  return null;
}
