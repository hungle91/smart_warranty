import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../domain/reminder.dart';

const _typeNames = {
  ReminderType.warrantyAuto: 'WARRANTY_AUTO',
  ReminderType.repairWarranty: 'REPAIR_WARRANTY',
  ReminderType.maintenance: 'MAINTENANCE',
  ReminderType.custom: 'CUSTOM',
  ReminderType.returnAuto: 'RETURN_AUTO',
};

const _statusNames = {
  ReminderStatus.open: 'OPEN',
  ReminderStatus.done: 'DONE',
  ReminderStatus.dismissed: 'DISMISSED',
};

Reminder? reminderFromRow(ReminderRow row) {
  final type = _typeNames.entries.where((e) => e.value == row.type);
  final status = _statusNames.entries.where((e) => e.value == row.status);
  if (type.isEmpty || status.isEmpty) return null;
  DateTime ms(int v) => DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
  return Reminder(
    id: row.id,
    itemId: row.itemId,
    type: type.first.key,
    title: row.title,
    dueDate: row.dueDate,
    timeOfDay: row.timeOfDay,
    repeatDays: row.repeatDays,
    status: status.first.key,
    snoozedUntil: row.snoozedUntil,
    lastNotifiedOn: row.lastNotifiedOn,
    notificationId: row.notificationId,
    createdAt: ms(row.createdAt),
    updatedAt: ms(row.updatedAt),
  );
}

RemindersCompanion reminderToCompanion(Reminder r) => RemindersCompanion(
  id: Value(r.id),
  itemId: Value(r.itemId),
  type: Value(_typeNames[r.type]!),
  title: Value(r.title),
  dueDate: Value(r.dueDate),
  timeOfDay: Value(r.timeOfDay),
  repeatDays: Value(r.repeatDays),
  status: Value(_statusNames[r.status]!),
  snoozedUntil: Value(r.snoozedUntil),
  lastNotifiedOn: Value(r.lastNotifiedOn),
  notificationId: Value(r.notificationId),
  createdAt: Value(r.createdAt.millisecondsSinceEpoch),
  updatedAt: Value(r.updatedAt.millisecondsSinceEpoch),
);
