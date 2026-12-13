import '../../../core/utils/text_fold.dart';

/// How `03/04/2025` is read.
enum DateOrder { dayFirst, monthFirst }

class CategoryRule {
  const CategoryRule(this.label, this.keywords, [this.categoryId]);

  final String label;
  final List<String> keywords;

  /// The system category this label stands for; null when none fits.
  final String? categoryId;
}

/// Labels and keywords are stored folded (see [foldChars]) and longest first, so
/// a longer label always wins over the shorter one it contains.
class ReceiptRules {
  ReceiptRules({
    required this.dateOrder,
    required this.dateLabels,
    required this.ignoreDateLabels,
    required this.totalLabels,
    required this.ignoreTotalLabels,
    required this.modelLabels,
    required this.serialLabels,
    required this.invoiceLabels,
    required this.warrantyLabels,
    required this.warrantyMonthUnits,
    required this.warrantyYearUnits,
    required this.months,
    required this.dateConnectors,
    required this.dateMonthWords,
    required this.dateYearWords,
    required this.symbolCurrency,
    required this.retailers,
    required this.categories,
  });

  factory ReceiptRules.fromJson(Map<String, dynamic> j) {
    List<String> labels(String key) =>
        _foldedLongestFirst((j[key] as List?)?.cast<String>() ?? const []);
    final words = j['dateWords'] as Map<String, dynamic>? ?? const {};
    final units = j['warrantyUnits'] as Map<String, dynamic>? ?? const {};
    List<String> warrantyUnits(String key) =>
        _foldedLongestFirst((units[key] as List?)?.cast<String>() ?? const []);
    List<String> wordList(String key) =>
        _foldedLongestFirst((words[key] as List?)?.cast<String>() ?? const []);
    return ReceiptRules(
      dateOrder: j['dateOrder'] == 'Mdy'
          ? DateOrder.monthFirst
          : DateOrder.dayFirst,
      dateLabels: labels('dateLabels'),
      ignoreDateLabels: labels('ignoreDateLabels'),
      totalLabels: labels('totalLabels'),
      ignoreTotalLabels: labels('ignoreTotalLabels'),
      modelLabels: labels('modelLabels'),
      serialLabels: labels('serialLabels'),
      invoiceLabels: labels('invoiceLabels'),
      warrantyLabels: labels('warrantyLabels'),
      warrantyMonthUnits: warrantyUnits('month'),
      warrantyYearUnits: warrantyUnits('year'),
      months: {
        for (final e
            in (j['months'] as Map<String, dynamic>? ?? const {}).entries)
          foldChars(e.key): e.value as int,
      },
      dateConnectors: _foldedLongestFirst(
        (j['dateConnectors'] as List?)?.cast<String>() ?? const [],
      ),
      dateMonthWords: wordList('month'),
      dateYearWords: wordList('year'),
      symbolCurrency: {
        for (final e
            in (j['symbolCurrency'] as Map<String, dynamic>? ?? const {})
                .entries)
          e.key.toLowerCase(): e.value as String,
      },
      retailers: (j['retailers'] as List?)?.cast<String>() ?? const [],
      categories: [
        for (final c in (j['categories'] as List? ?? const []))
          CategoryRule(
            (c as Map<String, dynamic>)['label'] as String,
            _foldedLongestFirst((c['keywords'] as List).cast<String>()),
            c['categoryId'] as String?,
          ),
      ],
    );
  }

  final DateOrder dateOrder;
  final List<String> dateLabels;
  final List<String> ignoreDateLabels;
  final List<String> totalLabels;
  final List<String> ignoreTotalLabels;
  final List<String> modelLabels;
  final List<String> serialLabels;
  final List<String> invoiceLabels;
  final List<String> warrantyLabels;
  final List<String> warrantyMonthUnits;
  final List<String> warrantyYearUnits;
  final Map<String, int> months;
  final List<String> dateConnectors;
  final List<String> dateMonthWords;
  final List<String> dateYearWords;
  final Map<String, String> symbolCurrency;
  final List<String> retailers;
  final List<CategoryRule> categories;

  /// Compiled once per rules instance, not once per receipt line.
  late final RegExp? wordDateRe =
      dateMonthWords.isEmpty || dateYearWords.isEmpty
      ? null
      : RegExp(
          r'(?<!\d)(\d{1,2})\s*(?:' +
              _alt(dateMonthWords) +
              r')\s*(\d{1,2})\s*(?:' +
              _alt(dateYearWords) +
              r')\s*(\d{4})(?!\d)',
        );

  late final RegExp dayMonthRe = _dayMonthRe(dateConnectors);

  List<List<String>> get labelLists => [
    dateLabels,
    totalLabels,
    modelLabels,
    serialLabels,
    invoiceLabels,
    warrantyLabels,
  ];
}

List<String> _foldedLongestFirst(List<String> raw) =>
    ({for (final s in raw) foldChars(s)}.toList()
      ..sort((a, b) => b.length.compareTo(a.length)));

/// Exact locale, then its language, then `en`. Never throws for a known `en`.
ReceiptRules resolveReceiptRules(
  Map<String, ReceiptRules> byLocale,
  String locale,
) {
  final key = locale.replaceAll('-', '_');
  final language = key.split('_').first;
  final rules = byLocale[key] ?? byLocale[language] ?? byLocale['en'];
  if (rules == null) throw StateError('rules_en.json is required');
  return rules;
}

String _alt(List<String> words) => words.map(RegExp.escape).join('|');

RegExp _dayMonthRe(List<String> connectors) {
  final conn = connectors.isEmpty ? '' : '(?:(?:${_alt(connectors)})\\s+)?';
  return RegExp(
    r'(?<!\d)(\d{1,2})(?:st|nd|rd|th)?\.?\s*' +
        conn +
        r'([\p{L}\p{M}]{2,15})\.?,?\s*' +
        conn +
        r'(\d{4})(?!\d)',
    unicode: true,
  );
}
