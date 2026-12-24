import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/features/reminders/data/drift_reminder_store.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';

void main() {
  late AppDatabase db;
  late DriftReminderStore store;
  final now = DateTime.utc(2026, 12, 24, 9);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    store = DriftReminderStore(db);
    await db.customStatement(
      "INSERT INTO items (id, name, created_at, updated_at) "
      "VALUES ('i1', 'Tivi', 1, 1)",
    );
  });
  tearDown(() => db.close());

  test('the Reminders tab gets every type of reminder', () async {
    for (final type in ReminderType.values) {
      await store.save(
        Reminder(
          id: type.name,
          itemId: 'i1',
          type: type,
          dueDate: 21000,
          notificationId: type.index,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    final shown = await store.watchReminders().first;
    expect(
      shown.map((s) => s.reminder.type),
      unorderedEquals(ReminderType.values),
    );
  });
}
