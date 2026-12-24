import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

import '../domain/insurance_report.dart';

final _arabicScript = RegExp(
  r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]',
);

/// The fonts of a PDF, parsed once, and how user data is set with them.
class ReportType {
  ReportType(ReportFonts fonts)
    : _regular = _ttf(fonts.regular),
      _bold = _ttf(fonts.bold),
      _arabic = fonts.arabic == null ? null : _ttf(fonts.arabic!),
      _fallback = [for (final f in fonts.fallback) _ttf(f)],
      _boldFallback = [for (final f in fonts.boldFallback) _ttf(f)];

  final pw.Font _regular;
  final pw.Font _bold;
  final pw.Font? _arabic;
  final List<pw.Font> _fallback;
  final List<pw.Font> _boldFallback;

  static pw.Font _ttf(Uint8List bytes) =>
      pw.Font.ttf(ByteData.sublistView(bytes));

  pw.ThemeData get theme => pw.ThemeData.withFont(
    base: _regular,
    bold: _bold,
    fontFallback: _fallback,
  );

  /// A fallback font replaces the weight, so bold text needs its own first.
  pw.TextStyle get bold =>
      pw.TextStyle(fontWeight: pw.FontWeight.bold, fontFallback: _boldFallback);

  /// For user data. `pdf` joins Arabic letters only within one span of
  /// right-to-left text, and every glyph found through `fontFallback` becomes
  /// a span of its own, so Arabic text gets the Arabic font as its main font.
  pw.Text text(String s, [pw.TextStyle? style]) {
    final arabic = _arabic;
    if (arabic == null || !_arabicScript.hasMatch(s)) {
      return pw.Text(s, style: style);
    }
    final latin = style?.fontWeight == pw.FontWeight.bold ? _bold : _regular;
    return pw.Text(
      s,
      textDirection: pw.TextDirection.rtl,
      style: (style ?? const pw.TextStyle()).copyWith(
        font: arabic,
        fontNormal: arabic,
        fontBold: arabic,
        fontFallback: [latin, ...?style?.fontFallback],
      ),
    );
  }
}
