import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/reminders/data/local_location.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  DateTime utcOf(tz.Location l) => tz.TZDateTime(l, 2026, 6, 1, 9).toUtc();

  test('a known id is used as is', () {
    final l = resolveLocalLocation('Asia/Ho_Chi_Minh', Duration.zero);
    expect(l.name, 'Asia/Ho_Chi_Minh');
    expect(utcOf(l), DateTime.utc(2026, 6, 1, 2));
  });

  test('a manual GMT offset id falls back to the phone offset', () {
    final l = resolveLocalLocation('GMT+07:00', const Duration(hours: 7));
    expect(l.name, 'UTC+07:00');
    expect(utcOf(l), DateTime.utc(2026, 6, 1, 2));
  });

  test('an unknown id keeps a half-hour offset', () {
    final l = resolveLocalLocation(
      'Nowhere/Strange',
      const Duration(hours: 5, minutes: 30),
    );
    expect(l.name, 'UTC+05:30');
    expect(utcOf(l), DateTime.utc(2026, 6, 1, 3, 30));
  });

  test('no id at all uses the offset, west of UTC too', () {
    final l = resolveLocalLocation(null, const Duration(hours: -3));
    expect(l.name, 'UTC-03:00');
    expect(utcOf(l), DateTime.utc(2026, 6, 1, 12));
  });
}
