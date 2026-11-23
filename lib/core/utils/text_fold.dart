const _groups = {
  'a': 'àáạảãâầấậẩẫăằắặẳẵäåāą',
  'e': 'èéẹẻẽêềếệểễëēę',
  'i': 'ìíịỉĩîïī',
  'o': 'òóọỏõôồốộổỗơờớợởỡöøō',
  'u': 'ùúụủũưừứựửữûüū',
  'y': 'ỳýỵỷỹÿ',
  'd': 'đ',
  'c': 'çćč',
  'n': 'ñńň',
  's': 'śš',
  'z': 'źżž',
  'l': 'ł',
};

final _folded = {
  for (final e in _groups.entries)
    for (final rune in e.value.runes) String.fromCharCode(rune): e.key,
};

/// Only [foldChars] uses these: adding them to [_groups] would change the keys
/// the search index already stores.
const _receiptExtra = {
  'ğ': 'g',
  'ş': 's',
  'ș': 's',
  'ı': 'i',
  'İ': 'i',
  'ț': 't',
};

/// Same folding as [foldForSearch] but one code unit in, one code unit out, so
/// an index found in the folded text is valid in the original. Combining marks
/// must be stripped by the caller first.
String foldChars(String text) {
  final out = StringBuffer();
  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    final lower = ch.toLowerCase();
    final base = lower.length == ch.length ? lower : ch;
    out.write(_folded[base] ?? _receiptExtra[base] ?? base);
  }
  return out.toString();
}

/// Lowercase, no accents, single spaces: what the search box and the stored
/// search key are both reduced to, so "tu lanh" finds "Tủ Lạnh".
String foldForSearch(String text) {
  final out = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    if (rune >= 0x0300 && rune <= 0x036F) continue;
    final ch = String.fromCharCode(rune);
    out.write(_folded[ch] ?? ch);
  }
  return out
      .toString()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .join(' ');
}

List<String> searchTokens(String query) {
  final folded = foldForSearch(query);
  return folded.isEmpty ? const [] : folded.split(' ');
}

String buildSearchKey(
  String name,
  String? brand,
  String? model,
  String? retailer,
) => foldForSearch(
  [
    name,
    brand,
    model,
    retailer,
  ].where((s) => s != null && s.isNotEmpty).join(' '),
);
