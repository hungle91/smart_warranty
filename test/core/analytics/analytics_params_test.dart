import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no AnalyticsService method takes a free-form string', () {
    final source = File('lib/core/analytics/analytics_service.dart')
        .readAsStringSync();
    final start = source.indexOf('abstract interface class AnalyticsService');
    final end = source.indexOf('class NoopAnalytics');
    final methods = source
        .substring(start, end)
        .split('\n')
        .where((l) => l.trim().startsWith('void '))
        .toList();
    expect(methods, hasLength(18));
    for (final line in methods) {
      final params = line.substring(line.indexOf('(') + 1, line.indexOf(')'));
      final type = params.trim().split(' ').first;
      expect(
        [
              '',
              'int',
              'bool',
              'ItemSource',
              'AnalyticsResult',
              'ReminderKind',
            ].contains(type) ||
            ['ItemsBucket', 'BlockReason', 'PremiumPlan'].contains(type),
        isTrue,
        reason: line,
      );
    }
  });
}
