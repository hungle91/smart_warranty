import 'dart:typed_data';

import '../../../core/utils/result.dart';

/// A CJK font the PDF downloads on demand, too large to ship in the app.
/// The file never changes: a new cut gets a new path and hash.
enum FontPack {
  jp(
    'NotoSansJP-Regular.ttf',
    5766828,
    '23a492a8d6c0c5e126860b4c52285dbb73e68663f507f335931400c42c52029b',
  ),
  kr(
    'NotoSansKR-Regular.ttf',
    6224812,
    'c64837b29bd563d1aee6aa7f94b99f8b77cb7a661c45f97d940698fb7100ff64',
  ),
  sc(
    'NotoSansSC-Regular.ttf',
    10595876,
    'cd885dd5d4ce55217dc48a1579d16202a3b09fe028a5bf0d62c0005da64c72af',
  ),
  tc(
    'NotoSansTC-Regular.ttf',
    7149124,
    '4efbe917d58ab9f07dc37002fb854a8a5d73f1fe31a50ce9976174fe4ecbf34d',
  );

  const FontPack(this.file, this.bytes, this.sha256);

  final String file;
  final int bytes;
  final String sha256;

  /// Served from the support CDN.
  String get path => 'fonts/v1/$file';
}

abstract interface class ReportFontStore {
  /// False when the build has nowhere to download from.
  bool get canDownload;

  Future<bool> has(FontPack pack);

  Future<Uint8List?> read(FontPack pack);

  /// Fetches [pack] and keeps it only when its size and hash match.
  /// [onProgress] gets the bytes received so far; completing [cancel] stops
  /// the transfer. Never throws.
  Future<Result<void>> download(
    FontPack pack, {
    void Function(int received)? onProgress,
    Future<void>? cancel,
  });
}

int fontBytes(Iterable<FontPack> packs) =>
    packs.fold(0, (sum, p) => sum + p.bytes);

/// The font the PDF labels of [locale] need, if they need one.
FontPack? labelFontOf(String locale) => switch (locale) {
  'ja' => FontPack.jp,
  'ko' => FontPack.kr,
  'zh_TW' => FontPack.tc,
  'zh' => FontPack.sc,
  _ => null,
};

bool _in(int r, List<(int, int)> ranges) =>
    ranges.any((x) => r >= x.$1 && r <= x.$2);

const _kana = [(0x3040, 0x30FF), (0x31F0, 0x31FF), (0xFF66, 0xFF9F)];
const _hangul = [
  (0x1100, 0x11FF),
  (0x3130, 0x318F),
  (0xA960, 0xA97F),
  (0xAC00, 0xD7FF),
  (0xFFA0, 0xFFDC),
];

/// Han ideographs plus CJK punctuation and full-width forms, which every
/// CJK font draws.
const _han = [
  (0x2E80, 0x2FDF),
  (0x3000, 0x303F),
  (0x3190, 0x319F),
  (0x31C0, 0x31EF),
  (0x3200, 0x33FF),
  (0x3400, 0x4DBF),
  (0x4E00, 0x9FFF),
  (0xF900, 0xFAFF),
  (0xFE30, 0xFE4F),
  (0xFF00, 0xFF65),
  (0xFFE0, 0xFFEF),
  (0x20000, 0x3134F),
];

/// The CJK fonts a report needs for [texts] and for the labels of [locale]
/// (design: one Han font, picked by locale unless kana asks for Japanese).
/// The label font comes first, so its glyphs win for shared Han.
List<FontPack> cjkFontsFor(Iterable<String> texts, String locale) {
  var kana = false, hangul = false, han = false;
  for (final t in texts) {
    for (final r in t.runes) {
      kana = kana || _in(r, _kana);
      hangul = hangul || _in(r, _hangul);
      han = han || _in(r, _han);
    }
  }
  final label = labelFontOf(locale);
  // Every CJK font draws Han, CJK punctuation and full-width forms, so these
  // add a font only when nothing else brought one.
  final needed = {?label, if (kana) FontPack.jp, if (hangul) FontPack.kr};
  if (han && needed.isEmpty) needed.add(FontPack.sc);
  return [
    ?label,
    ...FontPack.values.where((p) => p != label && needed.contains(p)),
  ];
}
