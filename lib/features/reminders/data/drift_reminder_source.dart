import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../domain/notification_plan.dart';
import '../domain/notification_ports.dart';
import 'reminder_rows.dart';

class DriftReminderSource implements ReminderSource {
  DriftReminderSource(this._db);

  final AppDatabase _db;

  @override
  Future<List<ScheduledReminder>> openReminders() async {
    final query = _db.select(_db.reminders).join([
      leftOuterJoin(_db.items, _db.items.id.equalsExp(_db.reminders.itemId)),
    ])..where(_db.reminders.status.equals('OPEN'));
    final result = <ScheduledReminder>[];
    for (final row in await query.get()) {
      final item = row.readTableOrNull(_db.items);
      if (item != null && item.deletedAt != null) continue;
      final reminder = reminderFromRow(row.readTable(_db.reminders));
      if (reminder == null) continue;
      result.add(
        ScheduledReminder(
          reminder: reminder,
          itemName: item?.name ?? '',
          warrantyEnd: item?.warrantyEnd,
        ),
      );
    }
    return result;
  }
}
