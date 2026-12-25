import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../service_history/domain/maintenance_record.dart';
import '../domain/notification_plan.dart';
import '../domain/notification_ports.dart';
import '../domain/reminder.dart';
import '../domain/reminder_actions.dart';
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
                'MAINTENANCE',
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
  Future<void> complete(CompletionOutcome outcome) => _db.transaction(() async {
    final closed = outcome.closed;
    final next = outcome.next;
    await save(closed);
    if (next != null) await save(next);
    final itemId = closed.itemId;
    if (closed.type != ReminderType.maintenance || itemId == null) return;
    // No encrypted field: a notification action has no key. The history
    // reads the title from the closed reminder.
    final now = closed.updatedAt.millisecondsSinceEpoch;
    await _db
        .into(_db.serviceEvents)
        .insertOnConflictUpdate(
          ServiceEventsCompanion.insert(
            id: maintenanceEventIdOf(closed),
            itemId: itemId,
            type: maintenanceEventType,
            eventDate: outcome.doneOn,
            createdAt: now,
            updatedAt: now,
          ),
        );
  });

  @override
  Future<void> reopen(Reminder previous, {String? nextId}) =>
      _db.transaction(() async {
        await save(previous);
        if (nextId != null) await delete(nextId);
        if (previous.type == ReminderType.maintenance) {
          await (_db.delete(_db.serviceEvents)..where(
                (t) =>
                    t.id.equals(maintenanceEventIdOf(previous)) &
                    t.type.equals(maintenanceEventType),
              ))
              .go();
        }
      });

  @override
  Future<void> delete(String reminderId) =>
      (_db.delete(_db.reminders)..where((t) => t.id.equals(reminderId))).go();
}
