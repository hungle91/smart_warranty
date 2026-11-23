import '../../../core/utils/text_fold.dart';
import 'brand_catalog.dart';
import 'parsed_receipt.dart';
import 'receipt_doc.dart';
import 'receipt_rules.dart';
import 'receipt_text.dart';

ParsedField<String>? parseBrand(ReceiptDoc d, BrandCatalog catalog) {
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

ParsedField<String>? parseRetailer(ReceiptDoc d) {
  for (final folded in d.folded) {
    for (final name in d.rules.retailers) {
      if (findWord(folded, foldChars(name)) >= 0) return ParsedField(name, 0.7);
    }
  }
  return null;
}

ParsedField<String>? parseCategory(ReceiptDoc d) {
  CategoryRule? best;
  var bestCount = 0;
  for (final c in d.rules.categories) {
    var n = 0;
    for (final folded in d.folded) {
      for (final k in c.keywords) {
        if (_hasKeyword(folded, k)) n++;
      }
    }
    if (n > bestCount) {
      best = c;
      bestCount = n;
    }
  }
  return best == null ? null : ParsedField(best.label, 0.6);
}

ParsedField<String>? suggestName(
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

final _phoneLike = RegExp(r'^\s*[:.]?\s*[+(]?\d[\d\s.\-()]{6,}');

/// `Điện thoại: 028 3822 1234` is a contact line, not a phone for sale.
bool _hasKeyword(String folded, String keyword) {
  var from = 0;
  while (true) {
    final i = findWord(folded, keyword, from);
    if (i < 0) return false;
    if (!_phoneLike.hasMatch(folded.substring(i + keyword.length))) return true;
    from = i + 1;
  }
}
