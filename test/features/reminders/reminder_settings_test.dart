import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/reminders/domain/reminder_settings.dart';

void main() {
  test('empty map gives the defaults', () {
    final s = ReminderSettings.fromMap({});
    expect(s.offsets, [30, 7, 0]);
    expect(s.timeOfDay, 540);
    expect(s.enabled, isTrue);
  });

  test('stored values are read', () {
    final s = ReminderSettings.fromMap({
      'reminder_offsets': '[14, 3]',
      'reminder_time': '600',
      'reminders_enabled': '0',
    });
    expect(s.offsets, [14, 3]);
    expect(s.timeOfDay, 600);
    expect(s.enabled, isFalse);
  });

  test('broken values fall back to the defaults', () {
    final s = ReminderSettings.fromMap({
      'reminder_offsets': '[a]',
      'reminder_time': '5000',
    });
    expect(s.offsets, [30, 7, 0]);
    expect(s.timeOfDay, 540);
  });

  test('the domain layer imports no Flutter', () {
    final files = Directory('lib/features/reminders/domain')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final f in files) {
      expect(f.readAsStringSync(), isNot(contains('package:flutter/')));
      expect(f.readAsStringSync(), isNot(contains('material_ui')));
    }
  });
}
