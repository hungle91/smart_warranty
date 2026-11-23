import '../../../core/utils/currencies.dart';
import '../../../core/utils/text_fold.dart';
import 'brand_catalog.dart';
import 'parsed_receipt.dart';
import 'receipt_rules.dart';
import 'receipt_text.dart';

class ReceiptParser {
  ReceiptParser({required this.rules, required this.brands}) {
    resolveReceiptRules(rules, 'en');
  }

  final Map<String, ReceiptRules> rules;
  final BrandCatalog brands;

  /// [lines] are in reading order. [fallbackCurrency] is used for a total that
  /// shows no currency of its own.
  ParsedReceipt parse({
    required List<String> lines,
    required String locale,
    required DateTime today,
    required String fallbackCurrency,
  }) {
    final r = resolveReceiptRules(rules, locale);
    final d = _Doc(lines, r);
    final total = _total(d, fallbackCurrency);
    final brand = _brand(d, brands);
    final category = _category(d);
    return ParsedReceipt(
      brand: brand,
      model: _token(d, r.modelLabels, needDigit: false),
      serial: _token(d, r.serialLabels, needDigit: true),
      invoiceNo: _token(d, r.invoiceLabels, needDigit: true),
      date: _date(d, today),
      total: total?.total,
      currency: total?.currency,
      retailer: _retailer(d),
      suggestedName: _name(brand, category),
    );
  }
}

class _Doc {
  _Doc(List<String> raw, this.rules)
    : text = [
        for (final l in raw)
          if (normalizeReceiptLine(l).isNotEmpty) normalizeReceiptLine(l),
      ] {
    folded = [for (final t in text) foldChars(t)];
    lower = [for (final t in text) lowerChars(t)];
    labelWords = {
      for (final list in rules.labelLists)
        for (final label in list) ...[label, ...label.split(' ')],
    };
    symbols = ({
      for (final e in currencyBySymbol.entries) e.key.toLowerCase(): e.value,
      ...rules.symbolCurrency,
    }.entries.toList()..sort((a, b) => b.key.length.compareTo(a.key.length)));
  }

  final ReceiptRules rules;
  final List<String> text;
  late final List<String> folded;
  late final List<String> lower;
  late final Set<String> labelWords;
  late final List<MapEntry<String, String>> symbols;

  int get length => text.length;

  bool hasLabel(int i) =>
      rules.labelLists.any((l) => findLabel(folded[i], l) != null);
}

// ---- date ----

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
    final dayFirst = r.dateOrder != 'Mdy';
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

ParsedField<DateTime>? _date(_Doc d, DateTime today) {
  final r = d.rules;
  for (var i = 0; i < d.length; i++) {
    if (findLabel(d.folded[i], r.dateLabels) == null) continue;
    final same = _datesIn(d.folded[i], r, today);
    if (same.isNotEmpty) return ParsedField(same.first, 0.9);
    if (i + 1 < d.length) {
      final next = _datesIn(d.folded[i + 1], r, today);
      if (next.isNotEmpty) return ParsedField(next.first, 0.75);
    }
  }
  for (var i = 0; i < d.length; i++) {
    final dates = _datesIn(d.folded[i], r, today);
    if (dates.isNotEmpty) return ParsedField(dates.first, 0.6);
  }
  return null;
}

// ---- total and currency ----

final _codeRe = RegExp(r'(?<![A-Za-z])[A-Z]{3}(?![A-Za-z])');

String? _currencyNear(_Doc d, int line, Amount a) {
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

bool _totalIgnored(String folded, LabelHit hit, ReceiptRules r) {
  final before = folded
      .substring(0, hit.start)
      .replaceAll(RegExp(r'[\s:.\-]+$'), '');
  for (final ig in r.ignoreTotalLabels) {
    if (!before.endsWith(ig)) continue;
    final start = before.length - ig.length;
    if (findWord(before, ig, start) == start) return true;
  }
  final rest = folded
      .substring(hit.end)
      .replaceAll(RegExp(r'\([^)]*\)'), ' ')
      .replaceFirst(RegExp(r'^[\s:.\-#*]+'), '');
  return r.ignoreTotalLabels.any((ig) => findWord(rest, ig) == 0);
}

({ParsedField<int> total, ParsedField<String> currency})? _total(
  _Doc d,
  String fallbackCurrency,
) {
  ({int minor, String code, bool detected, bool next})? best;
  for (var i = 0; i < d.length; i++) {
    final hit = findLabel(d.folded[i], d.rules.totalLabels);
    if (hit == null || _totalIgnored(d.folded[i], hit, d.rules)) continue;
    var line = i;
    var next = false;
    var amounts = findAmounts(d.text[i].substring(hit.end), hit.end);
    if (amounts.isEmpty && i + 1 < d.length) {
      line = i + 1;
      next = true;
      amounts = findAmounts(d.text[line]);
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

// ---- model, serial, invoice ----

final _tokenRe = RegExp(r'(?<![\d.,])[A-Za-z0-9][A-Za-z0-9\-/._]*');
final _dateLike = RegExp(r'^\d{1,4}[-/.]\d{1,2}[-/.]\d{1,4}$');
final _yearLike = RegExp(r'^(19|20)\d{2}$');

String? _pickToken(String rest, _Doc d, {required bool needDigit}) {
  final tokens = <String>[];
  for (final m in _tokenRe.allMatches(rest)) {
    final t = m.group(0)!.replaceFirst(RegExp(r'[.\-/_]+$'), '');
    if (t.length < 3 || _dateLike.hasMatch(t) || _yearLike.hasMatch(t)) {
      continue;
    }
    if (d.labelWords.contains(foldChars(t))) continue;
    if (needDigit && !t.contains(RegExp(r'\d'))) continue;
    tokens.add(t);
  }
  if (tokens.isEmpty) return null;
  return tokens.firstWhere(
    (t) => t.contains(RegExp(r'\d')),
    orElse: () => tokens.first,
  );
}

ParsedField<String>? _token(
  _Doc d,
  List<String> labels, {
  required bool needDigit,
}) {
  final values = <(String, bool)>[];
  for (var i = 0; i < d.length; i++) {
    final hit = findLabel(d.folded[i], labels);
    if (hit == null) continue;
    final same = _pickToken(
      d.text[i].substring(hit.end),
      d,
      needDigit: needDigit,
    );
    if (same != null) {
      values.add((same, false));
    } else if (i + 1 < d.length && !d.hasLabel(i + 1)) {
      final next = _pickToken(d.text[i + 1], d, needDigit: needDigit);
      if (next != null) values.add((next, true));
    }
  }
  if (values.isEmpty) return null;
  final conflict = values.map((v) => v.$1).toSet().length > 1;
  final base = values.first.$2 ? 0.7 : 0.9;
  return ParsedField(values.first.$1, conflict ? base - 0.2 : base);
}

// ---- brand, retailer, name ----

ParsedField<String>? _brand(_Doc d, BrandCatalog catalog) {
  final counts = <Brand, int>{};
  for (final b in catalog.brands) {
    var n = 0;
    for (final folded in d.folded) {
      for (final needle in b.needles) {
        var from = 0;
        while (true) {
          final i = findWord(folded, needle, from);
          if (i < 0) break;
          n++;
          from = i + needle.length;
        }
      }
    }
    if (n > 0) counts[b] = n;
  }
  if (counts.isEmpty) return null;
  final best = counts.entries.reduce((a, b) => b.value > a.value ? b : a);
  return ParsedField(best.key.name, counts.length == 1 ? 0.8 : 0.6);
}

ParsedField<String>? _retailer(_Doc d) {
  for (final folded in d.folded) {
    for (final name in d.rules.retailers) {
      if (findWord(folded, foldChars(name)) >= 0) return ParsedField(name, 0.7);
    }
  }
  return null;
}

ParsedField<String>? _category(_Doc d) {
  CategoryRule? best;
  var bestCount = 0;
  for (final c in d.rules.categories) {
    var n = 0;
    for (final folded in d.folded) {
      for (final k in c.keywords) {
        if (findWord(folded, k) >= 0) n++;
      }
    }
    if (n > bestCount) {
      best = c;
      bestCount = n;
    }
  }
  return best == null ? null : ParsedField(best.label, 0.6);
}

ParsedField<String>? _name(
  ParsedField<String>? brand,
  ParsedField<String>? category,
) {
  if (brand == null && category == null) return null;
  final name = [category?.value, brand?.value].whereType<String>().join(' ');
  final conf = [
    brand?.confidence,
    category?.confidence,
  ].whereType<double>().reduce((a, b) => a < b ? a : b);
  return ParsedField(name, conf);
}
