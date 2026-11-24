import 'dart:io';
import 'dart:typed_data';

final _stream = RegExp(r'stream\r?\n');

List<Uint8List> _flateStreams(Uint8List pdf) {
  final text = String.fromCharCodes(pdf);
  final out = <Uint8List>[];
  for (final m in _stream.allMatches(text)) {
    if (m.start >= 3 && text.startsWith('end', m.start - 3)) continue;
    final end = text.indexOf('endstream', m.end);
    if (end < 0) break;
    try {
      out.add(Uint8List.fromList(zlib.decode(pdf.sublist(m.end, end))));
    } on Object {
      // Fonts and images are not flate text; skip anything that is not.
    }
  }
  return out;
}

/// Every string the PDF draws, decoded through each embedded font map.
/// A font map that does not belong to a run only produces noise, so a search
/// for text is safe against false hits and a positive hit proves the text.
String extractPdfText(Uint8List pdf) {
  final streams = _flateStreams(pdf).map(String.fromCharCodes).toList();
  final maps = <Map<int, int>>[];
  final contents = <String>[];
  for (final s in streams) {
    if (s.contains('beginbfchar')) {
      final map = <int, int>{};
      for (final m in RegExp(
        r'<([0-9A-Fa-f]{4})>\s*<([0-9A-Fa-f]{4})>',
      ).allMatches(s.substring(s.indexOf('beginbfchar')))) {
        map[int.parse(m[1]!, radix: 16)] = int.parse(m[2]!, radix: 16);
      }
      maps.add(map);
    } else if (s.contains(' Tf')) {
      contents.add(s);
    }
  }
  final out = StringBuffer();
  for (final map in maps) {
    final words = <String>[];
    for (final content in contents) {
      for (final run in RegExp(r'\[([^\]]*)\]\s*TJ').allMatches(content)) {
        final word = StringBuffer();
        for (final hex in RegExp(r'<([0-9A-Fa-f]*)>').allMatches(run[1]!)) {
          final h = hex[1]!;
          for (var i = 0; i + 4 <= h.length; i += 4) {
            final code = map[int.parse(h.substring(i, i + 4), radix: 16)];
            if (code != null) word.writeCharCode(code);
          }
        }
        if (word.isNotEmpty) words.add('$word');
      }
    }
    out.writeln(words.join(' '));
  }
  return out.toString();
}

int pdfPageCount(Uint8List pdf) =>
    RegExp(r'/Type\s*/Page(?![s\w])')
        .allMatches(String.fromCharCodes(pdf))
        .length;
