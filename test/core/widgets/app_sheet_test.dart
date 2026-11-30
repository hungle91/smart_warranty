import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sheets open through showAppSheet', () {
    final hits = <String>[];
    for (final e in Directory('lib').listSync(recursive: true)) {
      final path = e.path.replaceAll('\\', '/');
      if (e is! File || !path.endsWith('.dart')) continue;
      if (path.endsWith('lib/core/widgets/app_sheet.dart')) continue;
      final lines = e.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (lines[i].contains('showModalBottomSheet')) {
          hits.add('$path:${i + 1}');
        }
      }
    }
    expect(hits, isEmpty, reason: hits.join('\n'));
  });
}
