import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Iterable<File> _dartFiles(String root, {bool presentationOnly = false}) sync* {
  for (final e in Directory(root).listSync(recursive: true)) {
    if (e is! File || !e.path.endsWith('.dart')) continue;
    final path = e.path.replaceAll('\\', '/');
    if (path.contains('/l10n/')) continue;
    if (path.endsWith('.g.dart') || path.endsWith('.freezed.dart')) continue;
    if (presentationOnly && !path.contains('/presentation/')) continue;
    yield e;
  }
}

String _stripInterpolation(String literal) => literal
    .replaceAll(RegExp(r'\$\{[^}]*\}'), '')
    .replaceAll(RegExp(r'\$\w+'), '');

/// Why a file may keep a literal. Only the dev-only gallery today.
const _literalAllowlist = {'lib/features/gallery/design_gallery.dart'};

void main() {
  test('presentation code has no hard-coded display strings', () {
    final shown = RegExp(
      r"""(?:Text\(\s*(?:const\s+)?|(?:title|label|labelText|hintText|tooltip|semanticsLabel|helperText|errorText|content|subtitle):\s*(?:const\s+)?(?:Text\(\s*)?)(?:'([^']*)'|"([^"]*)")""",
    );
    final letter = RegExp(r'\p{L}', unicode: true);
    final hits = <String>[];
    for (final f in _dartFiles('lib', presentationOnly: true)) {
      final path = f.path.replaceAll('\\', '/');
      if (_literalAllowlist.any(path.endsWith)) continue;
      final text = f.readAsStringSync();
      for (final m in shown.allMatches(text)) {
        final literal = m.group(1) ?? m.group(2)!;
        if (letter.hasMatch(_stripInterpolation(literal))) {
          final line = text.substring(0, m.start).split('\n').length;
          hits.add(
            '$path:$line: ${m.group(0)!.replaceAll(RegExp(r"\s+"), " ")}',
          );
        }
      }
    }
    expect(hits, isEmpty, reason: hits.join('\n'));
  });

  test('layout code uses start/end instead of left/right', () {
    final physical = [
      RegExp(r'(?<![\w.])EdgeInsets\.fromLTRB\('),
      RegExp(r'(?<![\w.])EdgeInsets\.only\([^)]*\b(?:left|right):'),
      RegExp(r'\bAlignment\.(?:center|top|bottom)(?:Left|Right)\b'),
      RegExp(r'\bTextAlign\.(?:left|right)\b'),
      RegExp(
        r'\bBorderRadius\.only\([^)]*\b(?:topLeft|topRight|bottomLeft|bottomRight):',
      ),
    ];
    final hits = <String>[];
    for (final f in _dartFiles('lib')) {
      final path = f.path.replaceAll('\\', '/');
      final text = f.readAsStringSync();
      for (final re in physical) {
        for (final m in re.allMatches(text)) {
          final line = text.substring(0, m.start).split('\n').length;
          hits.add('$path:$line: ${m.group(0)}');
        }
      }
      final lines = text.split('\n');
      for (var i = 0; i < lines.length; i++) {
        if (!RegExp(r'(?<![\w.])Positioned\(').hasMatch(lines[i])) continue;
        final window = lines
            .skip(i + 1)
            .take(6)
            .takeWhile((l) => !l.contains('child:'));
        final sides = window
            .where((l) => RegExp(r'^\s*(left|right):').hasMatch(l))
            .length;
        if (sides == 1) hits.add('$path:${i + 1}: Positioned with one side');
      }
    }
    expect(hits, isEmpty, reason: hits.join('\n'));
  });
}
