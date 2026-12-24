import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/maintenance/domain/maintenance_task.dart';
import 'package:smart_warranty/features/reminders/domain/custom_reminder.dart';
import 'package:smart_warranty/features/taxonomy/domain/default_classifiers.dart';

void main() {
  test('every task belongs to exactly one default category', () {
    final all = [
      for (final c in defaultCategories) ...maintenanceTasksOf(c.id),
    ];
    expect(all, unorderedEquals(MaintenanceTask.values));
  });

  test('other categories have no suggestion', () {
    expect(maintenanceTasksOf('sys_cat_jewelry'), isEmpty);
    expect(maintenanceTasksOf('my-own-category'), isEmpty);
    expect(maintenanceTasksOf(null), isEmpty);
  });

  test('every interval fits what the form accepts', () {
    for (final t in MaintenanceTask.values) {
      expect(t.days, inInclusiveRange(1, customRepeatMax), reason: t.name);
    }
  });
}
