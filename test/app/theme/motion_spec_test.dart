import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, int> _durations(String text, RegExp pattern) => {
  for (final m in pattern.allMatches(text)) m[1]!: int.parse(m[2]!),
};

void main() {
  final code = _durations(
    File('lib/app/theme/motion.dart').readAsStringSync(),
    RegExp(r'static const (\w+) = Duration\(milliseconds: (\d+)\)'),
  );
  final row = RegExp(r'^\| `motion\.(\w+)` \| (\d+) ms', multiLine: true);

  for (final doc in ['docs/UI_UX_DESIGN.md', 'docs/design/design-tokens.md']) {
    test('$doc lists the same motion tokens as motion.dart', () {
      expect(_durations(File(doc).readAsStringSync(), row), code);
    });
  }
}
