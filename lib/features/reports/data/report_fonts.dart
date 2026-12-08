import 'dart:typed_data';

import '../domain/insurance_report.dart';

const _dir = 'assets/fonts';

/// Noto Sans is cut down to what Be Vietnam Pro lacks of Latin, plus Greek,
/// Cyrillic and the currency signs block; Bengali to the taka sign only.
const _fallback = [
  '$_dir/pdf/NotoSans-Regular.ttf',
  '$_dir/pdf/NotoSansThai-Regular.ttf',
  '$_dir/pdf/NotoSansDevanagari-Regular.ttf',
  '$_dir/pdf/NotoSansBengali-Regular.ttf',
];

/// The fonts a PDF embeds; [read] loads an asset by its path, [cjk] are
/// downloaded fonts, tried last.
Future<ReportFonts> loadReportFonts(
  Future<Uint8List> Function(String asset) read, {
  List<Uint8List> cjk = const [],
}) async => ReportFonts(
  regular: await read('$_dir/BeVietnamPro-Regular.ttf'),
  bold: await read('$_dir/BeVietnamPro-Bold.ttf'),
  fallback: [for (final f in _fallback) await read(f), ...cjk],
  boldFallback: [await read('$_dir/pdf/NotoSans-Bold.ttf')],
  arabic: await read('$_dir/pdf/NotoSansArabic-Regular.ttf'),
);
