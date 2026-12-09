final _labelled = RegExp(
  r'^(?:s\s*/\s*n|sn|serial(?:\s*(?:no|number))?)\s*[:#]?\s*(\S+)$',
  caseSensitive: false,
);
final _digitsOnly = RegExp(r'^\d+$');
final _url = RegExp(r'^https?://', caseSensitive: false);

/// A serial the code suggests, or null for an ordinary product code.
String? serialFromCode(String code) {
  final text = code.trim();
  final labelled = _labelled.firstMatch(text)?.group(1);
  if (labelled != null) return labelled.length <= 64 ? labelled : null;
  if (_url.hasMatch(text) || text.contains(RegExp(r'\s'))) return null;
  if (text.length < 6 || text.length > 32) return null;
  // EAN-8, UPC-A, EAN-13 and ITF-14 identify a product, not one unit.
  if (_digitsOnly.hasMatch(text) && text.length >= 8 && text.length <= 14) {
    return null;
  }
  return text;
}
