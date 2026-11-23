import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/items/domain/deleted_retention.dart';

void main() {
  final deletedAt = DateTime.utc(2026, 6, 1, 10);

  int? left(Duration since) => restoreDaysLeft(deletedAt, deletedAt.add(since));

  test('the retention window is 30 days', () {
    expect(deletedItemRetention, const Duration(days: 30));
  });

  test('on the day of deletion all 30 days are left', () {
    expect(left(Duration.zero), 30);
    expect(left(const Duration(hours: 23)), 30);
  });

  test('counts down one per whole day', () {
    expect(left(const Duration(days: 1)), 29);
    expect(left(const Duration(days: 10, hours: 5)), 20);
  });

  test('the last restorable day shows 1', () {
    expect(left(const Duration(days: 29, hours: 23)), 1);
  });

  test('30 days or more after deletion nothing is left', () {
    expect(left(const Duration(days: 30)), isNull);
    expect(left(const Duration(days: 45)), isNull);
  });
}
