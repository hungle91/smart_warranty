import '../../../core/utils/text_fold.dart';
import 'parsed_receipt.dart';
import 'receipt_doc.dart';
import 'receipt_text.dart';

final _tokenRe = RegExp(r'(?<![\d.,])[A-Za-z0-9][A-Za-z0-9\-/._]*');
final _dateLike = RegExp(r'^\d{1,4}[-/.]\d{1,2}[-/.]\d{1,4}$');
final _yearLike = RegExp(r'^(19|20)\d{2}$');

String? _pickToken(String rest, ReceiptDoc d, {required bool needDigit}) {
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

ParsedField<String>? parseToken(
  ReceiptDoc d,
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
