import '../../../core/utils/currencies.dart';
import '../../../core/utils/text_fold.dart';
import 'receipt_rules.dart';
import 'receipt_text.dart';

/// A receipt after normalising: every list is indexed by line, and `folded`
/// has the same length as `text` so indexes carry over.
class ReceiptDoc {
  ReceiptDoc(List<String> raw, this.rules)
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
