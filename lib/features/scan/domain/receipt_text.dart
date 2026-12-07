import '../../../core/utils/currencies.dart' show maxPriceMinor;

final _wordChar = RegExp(r'[\p{L}\p{N}\p{M}]', unicode: true);

/// Scripts whose words are separated by spaces. CJK and Thai run words
/// together, so labels in those scripts are matched without boundaries.
bool _spacedScript(int cp) =>
    (cp >= 0x30 && cp <= 0x39) ||
    (cp >= 0x41 && cp <= 0x5A) ||
    (cp >= 0x61 && cp <= 0x7A) ||
    (cp >= 0xC0 && cp <= 0x24F) ||
    (cp >= 0x370 && cp <= 0x52F) ||
    (cp >= 0x600 && cp <= 0x6FF) ||
    (cp >= 0x900 && cp <= 0x97F) ||
    (cp >= 0x1E00 && cp <= 0x1EFF) ||
    (cp >= 0xAC00 && cp <= 0xD7AF);

int _digitFor(int r) {
  if (r >= 0x0660 && r <= 0x0669) return r - 0x0660 + 0x30;
  if (r >= 0x06F0 && r <= 0x06F9) return r - 0x06F0 + 0x30;
  if (r >= 0x0966 && r <= 0x096F) return r - 0x0966 + 0x30;
  if (r >= 0x0E50 && r <= 0x0E59) return r - 0x0E50 + 0x30;
  if (r >= 0xFF01 && r <= 0xFF5E) return r - 0xFEE0;
  return switch (r) {
    0x066B => 0x2E,
    0x066C => 0x2C,
    0x3000 || 0x00A0 || 0x202F => 0x20,
    _ => r,
  };
}

/// Digits and fullwidth forms to ASCII, combining marks dropped, whitespace
/// collapsed. Everything downstream indexes into this string.
String normalizeReceiptLine(String s) {
  final out = StringBuffer();
  for (final r in s.runes) {
    if ((r >= 0x0300 && r <= 0x036F) ||
        (r >= 0x064B && r <= 0x065F) ||
        r == 0x0640) {
      continue;
    }
    out.writeCharCode(_digitFor(r));
  }
  return out.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

String lowerChars(String s) {
  final out = StringBuffer();
  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    final lower = ch.toLowerCase();
    out.write(lower.length == ch.length ? lower : ch);
  }
  return out.toString();
}

final _letterChar = RegExp(r'[\p{L}\p{M}]', unicode: true);

bool _isWordAt(String s, int i, bool digitsCount) =>
    (digitsCount ? _wordChar : _letterChar).hasMatch(s[i]);

/// First occurrence of [needle] that is not glued to a neighbouring letter or
/// digit (only checked for scripts that use spaces). With [digitsCount] false
/// only letters glue, so a symbol may touch its amount (`1.299Ft`, `RM12`).
int findWord(
  String hay,
  String needle, [
  int from = 0,
  bool digitsCount = true,
]) {
  if (needle.isEmpty) return -1;
  final guardStart = _spacedScript(needle.runes.first);
  final guardEnd = _spacedScript(needle.runes.last);
  var i = hay.indexOf(needle, from);
  while (i >= 0) {
    final end = i + needle.length;
    final okStart =
        !guardStart || i == 0 || !_isWordAt(hay, i - 1, digitsCount);
    final okEnd =
        !guardEnd || end >= hay.length || !_isWordAt(hay, end, digitsCount);
    if (okStart && okEnd) return i;
    i = hay.indexOf(needle, i + 1);
  }
  return -1;
}

class LabelHit {
  const LabelHit(this.start, this.end);

  final int start;
  final int end;
}

/// Earliest label in [hay]; labels are longest first so ties keep the longest.
LabelHit? findLabel(String hay, List<String> labels) {
  LabelHit? best;
  for (final label in labels) {
    final i = findWord(hay, label);
    if (i >= 0 && (best == null || i < best.start)) {
      best = LabelHit(i, i + label.length);
    }
  }
  return best;
}

String _afterLabel(String s) => s
    .replaceAll(RegExp(r'\([^)]*\)'), ' ')
    .replaceFirst(RegExp(r'^[\s:.\-#*]+'), '');

/// Whether [folded] opens with one of [labels], ignoring a leading separator
/// and any parenthesised qualifier.
bool startsWithLabel(String folded, List<String> labels) {
  final rest = _afterLabel(folded);
  return labels.any((l) => findWord(rest, l) == 0);
}

/// A label made void by a neighbour: "sub total", "total tax", "date printed".
bool labelIgnored(String folded, LabelHit hit, List<String> ignore) {
  final before = folded
      .substring(0, hit.start)
      .replaceAll(RegExp(r'[\s:.\-]+$'), '');
  for (final ig in ignore) {
    if (!before.endsWith(ig)) continue;
    final start = before.length - ig.length;
    if (findWord(before, ig, start) == start) return true;
  }
  return startsWithLabel(folded.substring(hit.end), ignore);
}

class Amount {
  const Amount(this.text, this.start, this.end);

  final String text;
  final int start;
  final int end;
}

final _amountRe = RegExp(
  r"(?<![\d.,])(\d{1,3}(?:[ ']\d{3}(?!\d))+(?:[.,]\d{1,3})?|\d+(?:[.,']\d+)*)(?!\d)",
);

List<Amount> findAmounts(String s, [int offset = 0]) => [
  for (final m in _amountRe.allMatches(s))
    Amount(m.group(1)!, m.start + offset, m.end + offset),
];

int _pow10(int n) {
  var v = 1;
  for (var i = 0; i < n; i++) {
    v *= 10;
  }
  return v;
}

/// Minor units of [token] for a currency with [digits] decimals. With one
/// separator kind, three trailing digits mean thousands unless the currency
/// itself has three decimals.
int? parseAmountMinor(String token, int digits) {
  final t = token.replaceAll(RegExp(r"[ ']"), '');
  final seps = [
    for (final c in t.split(''))
      if (c == '.' || c == ',') c,
  ];
  var intPart = t;
  var frac = '';
  if (seps.isNotEmpty) {
    final last = t.lastIndexOf(seps.last);
    final after = t.length - last - 1;
    final bool decimal;
    if (seps.toSet().length == 2) {
      decimal = true;
    } else if (seps.length > 1) {
      decimal = false;
    } else if (after == 3) {
      decimal = digits == 3;
    } else if (after >= 1 && after <= 2) {
      decimal = true;
    } else {
      return null;
    }
    if (decimal) {
      intPart = t.substring(0, last);
      frac = t.substring(last + 1);
    }
    intPart = intPart.replaceAll(RegExp(r'[.,]'), '');
  }
  final whole = int.tryParse(intPart);
  if (whole == null || whole > maxPriceMinor) return null;
  final fracDigits = frac.padRight(digits, '0').substring(0, digits);
  final fracValue = digits == 0 ? 0 : int.parse(fracDigits);
  final minor = whole * _pow10(digits) + fracValue;
  return minor > maxPriceMinor ? null : minor;
}
