import 'receipt_doc.dart';
import 'receipt_text.dart';
import 'receipt_tokens.dart';

enum _Kind { model, serial, imei, other }

/// Words makers print instead of "Model" and "Serial No.": Bosch and Siemens,
/// Dell. Kept out of the receipt rules so receipts read as before.
const _modelWords = ['e-nr', 'e nr'];
const _serialWords = ['service tag'];

/// `220-240V`, `50/60 Hz`, `9 kg`: ratings printed after a code.
final _rating = RegExp(
  r'\s\d{1,5}(?:[.,\-/]\d{1,5})*\s*(?:v|hz|w|kw|kg|mm|btu)(?![a-z\d]).*$',
  caseSensitive: false,
);
final _groupRe = RegExp(r'^\s+([A-Za-z0-9\-]*\d[A-Za-z0-9\-]*)(?=\s|$)');
final _yearRe = RegExp(r'^(19|20)\d{2}(-\d{1,2})?$');

/// The model and serial printed next to, or on the line below, their labels.
/// A code without a label is never guessed.
({String? model, String? serial}) parseLabelCodes(ReceiptDoc d) {
  final found = <_Kind, String>{};
  var pending = <_Kind>[];

  for (var i = 0; i < d.length; i++) {
    final text = d.text[i];
    final hits = _hitsIn(d, i);
    if (hits.isEmpty) {
      _readBelow(d, text, pending, found);
      pending = [];
      continue;
    }
    for (final (n, (kind, hit)) in hits.indexed) {
      final end = n + 1 < hits.length ? hits[n + 1].$2.start : text.length;
      final value = _valueOf(d, kind, text.substring(hit.end, end));
      if (value != null) {
        found.putIfAbsent(kind, () => value);
        pending.remove(kind);
      } else if (!pending.contains(kind)) {
        pending.add(kind);
      }
    }
  }
  return (
    model: found[_Kind.model],
    // A phone box shows both; the serial is what the maker asks for.
    serial: found[_Kind.serial] ?? found[_Kind.imei],
  );
}

/// Values under a row of labels go by position, and only when each label has
/// exactly one.
void _readBelow(
  ReceiptDoc d,
  String text,
  List<_Kind> labels,
  Map<_Kind, String> found,
) {
  if (labels.isEmpty) return;
  final parts = labels.length == 1 ? [text] : text.split(' ');
  if (parts.length != labels.length) return;
  for (final (i, kind) in labels.indexed) {
    final value = _valueOf(d, kind, parts[i]);
    if (value != null) found.putIfAbsent(kind, () => value);
  }
}

String? _valueOf(ReceiptDoc d, _Kind kind, String raw) {
  if (kind == _Kind.other) return null;
  final serial = kind != _Kind.model;
  final rest = raw.replaceFirst(_rating, '');
  final first = pickToken(rest, d, needDigit: serial);
  if (first == null || !serial) return first;
  // Some serials are printed in groups: "45612 00789".
  var end = rest.indexOf(first) + first.length;
  while (true) {
    final group = _groupRe.firstMatch(rest.substring(end));
    if (group == null || _yearRe.hasMatch(group.group(1)!)) break;
    end += group.end;
  }
  return rest.substring(rest.indexOf(first), end);
}

/// Labels of line [i] from left to right; of two that overlap, the one that
/// starts first, then the longer one, wins.
List<(_Kind, LabelHit)> _hitsIn(ReceiptDoc d, int i) {
  final r = d.rules;
  final hits = <(_Kind, LabelHit)>[];
  void add(_Kind kind, Iterable<String> labels) {
    for (final label in labels) {
      var at = findWord(d.folded[i], label);
      while (at >= 0) {
        hits.add((kind, LabelHit(at, at + label.length)));
        at = findWord(d.folded[i], label, at + label.length);
      }
    }
  }

  add(_Kind.model, [...r.modelLabels, ..._modelWords]);
  add(_Kind.serial, [
    ..._serialWords,
    for (final l in r.serialLabels)
      if (l != 'imei') l,
  ]);
  add(_Kind.imei, const ['imei']);
  add(_Kind.other, r.dateLabels);
  hits.sort((a, b) {
    final byStart = a.$2.start.compareTo(b.$2.start);
    return byStart != 0 ? byStart : b.$2.end.compareTo(a.$2.end);
  });
  final kept = <(_Kind, LabelHit)>[];
  for (final h in hits) {
    if (kept.isEmpty || h.$2.start >= kept.last.$2.end) kept.add(h);
  }
  return kept;
}
