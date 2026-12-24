import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/reminders/domain/monthly_digest.dart';

void main() {
  DateTime next(DateTime now, {bool pending = false, bool fired = false}) =>
      nextDigestAt(now: now, timeOfDay: 540, pending: pending, fired: fired);

  test('is the 1st of the next month, over the end of the year too', () {
    expect(next(DateTime(2026, 6, 15)), DateTime(2026, 7, 1, 9));
    expect(next(DateTime(2026, 12, 2)), DateTime(2027, 1, 1, 9));
  });

  test('is today on the 1st before the reminder time', () {
    expect(next(DateTime(2026, 6, 1, 8)), DateTime(2026, 6, 1, 9));
    expect(next(DateTime(2026, 6, 1, 9)), DateTime(2026, 7, 1, 9));
  });

  test('waits for one that is late, and never repeats one that showed', () {
    expect(
      next(DateTime(2026, 6, 1, 10), pending: true),
      DateTime(2026, 6, 1, 9),
    );
    expect(next(DateTime(2026, 6, 1, 8), fired: true), DateTime(2026, 7, 1, 9));
  });

  test('each month has its own id', () {
    expect(digestIdOf(DateTime(2026, 6)), isNot(digestIdOf(DateTime(2027, 6))));
    expect(digestIdOf(DateTime(2026, 6)), digestIdOf(DateTime(2026, 6, 30)));
  });
}
