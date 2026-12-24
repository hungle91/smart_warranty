import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/backup/domain/backup_reminder.dart';
import 'package:smart_warranty/features/reminders/domain/notification_link.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';

void main() {
  final last = DateTime(2026, 1, 1, 15);
  DateTime? next(DateTime now, {int items = 5}) => nextBackupReminderAt(
    items: items,
    now: now,
    timeOfDay: 540,
    lastBackupAt: last,
  );

  test('first on day 31, then every 30 days', () {
    expect(next(DateTime(2026, 1, 2)), DateTime(2026, 2, 1, 9));
    expect(next(DateTime(2026, 2, 1, 9)), DateTime(2026, 3, 3, 9));
  });

  test('nothing below the item threshold', () {
    expect(next(DateTime(2026, 1, 2), items: 4), isNull);
  });

  test('tapping it opens backup over Home', () async {
    expect(
      await notificationRoutes(
        backupPayload,
        (_) async => false,
        isCovered: (_) async => false,
      ),
      ['/', '/backup'],
    );
  });
}
