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

  test('the Reminders tab gets the repair warranty reminders', () async {
    await store.save(
      Reminder(
        id: repairReminderId('r1', 7),
        itemId: 'i1',
        type: ReminderType.repairWarranty,
        dueDate: 21000,
        notificationId: 1,
        createdAt: now,
        updatedAt: now,
      ),
    );
    final shown = await store.watchReminders().first;
    expect(shown.map((s) => s.reminder.type), [ReminderType.repairWarranty]);
  });
}
