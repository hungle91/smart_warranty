import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../domain/notification_plan.dart';
import '../domain/notification_ports.dart';
import '../domain/reminder.dart';
import 'reminder_rows.dart';

class DriftReminderStore implements ReminderStore {
  DriftReminderStore(this._db);

  final AppDatabase _db;

  @override
  Future<ScheduledReminder?> find(String reminderId) async {
    final query = _db.select(_db.reminders).join([
      leftOuterJoin(_db.items, _db.items.id.equalsExp(_db.reminders.itemId)),
    ])..where(_db.reminders.id.equals(reminderId));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    final reminder = reminderFromRow(row.readTable(_db.reminders));
    if (reminder == null) return null;
    final item = row.readTableOrNull(_db.items);
    return ScheduledReminder(
      reminder: reminder,
      itemName: item?.name ?? '',
      warrantyEnd: item?.coverageEnd,
    );
  }

  @override
  Stream<List<ScheduledReminder>> watchReminders() {
    final query =
        _db.select(_db.reminders).join([
          innerJoin(_db.items, _db.items.id.equalsExp(_db.reminders.itemId)),
        ])..where(
          _db.items.deletedAt.isNull() &
              _db.reminders.type.isIn([
                'WARRANTY_AUTO',
                'RETURN_AUTO',
                'REPAIR_WARRANTY',
                'CUSTOM',
              ]) &
              _db.reminders.status.isIn(['OPEN', 'DONE']),
        );
    return query.watch().map((rows) {
      final result = <ScheduledReminder>[];
      for (final row in rows) {
        final reminder = reminderFromRow(row.readTable(_db.reminders));
        if (reminder == null) continue;
        final item = row.readTable(_db.items);
        result.add(
          ScheduledReminder(
            reminder: reminder,
            itemName: item.name,
            warrantyEnd: item.coverageEnd,
          ),
        );
      }
      return result;
    });
  }

  @override
  Future<void> save(Reminder reminder) => _db
      .into(_db.reminders)
      .insertOnConflictUpdate(reminderToCompanion(reminder));

  @override
  Future<void> saveAll(List<Reminder> reminders) => _db.transaction(() async {
    for (final r in reminders) {
      await save(r);
    }
  });

  @override
  Future<void> delete(String reminderId) =>
      (_db.delete(_db.reminders)..where((t) => t.id.equals(reminderId))).go();
}
