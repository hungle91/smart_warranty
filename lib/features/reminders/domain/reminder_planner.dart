import 'reminder.dart';

class PlanResult {
  const PlanResult(this.upserts, this.deleteIds);

  final List<Reminder> upserts;
  final List<String> deleteIds;
}

/// Desired `WARRANTY_AUTO` reminders of one item (design section 5.2),
/// expressed as the changes needed to get from [existing] to them.
///
/// A reminder is only deleted when its offset leaves the list or reminders no
/// longer apply to the item; closed ones of a passed offset stay so that the
/// next run does not recreate or reopen them.
PlanResult planWarrantyReminders({
  required String itemId,
  required int? warrantyEnd,
  required List<int> offsets,
  required bool enabled,
  required int timeOfDay,
  required int today,
  required DateTime now,
  required List<Reminder> existing,
}) {
  final mine = existing.where(
    (r) => r.type == ReminderType.warrantyAuto && r.itemId == itemId,
  );
  if (!enabled || warrantyEnd == null) {
    return PlanResult(const [], [for (final r in mine) r.id]);
  }

  final wanted = offsets.where((o) => o >= 0).toSet();
  final deleteIds = <String>[];
  final original = <String, Reminder>{};
  final next = <String, Reminder>{};
  for (final r in mine) {
    final offset = int.tryParse(r.id.substring(r.id.lastIndexOf(':') + 1));
    if (offset == null || !wanted.contains(offset)) {
      deleteIds.add(r.id);
    } else {
      original[r.id] = r;
      next[r.id] = r;
    }
  }

  for (final offset in wanted) {
    final id = warrantyReminderId(itemId, offset);
    final due = warrantyEnd - offset;
    final current = next[id];
    if (current == null) {
      if (due >= today) {
        next[id] = Reminder(
          id: id,
          itemId: itemId,
          type: ReminderType.warrantyAuto,
          dueDate: due,
          timeOfDay: timeOfDay,
          notificationId: stableNotificationId(id),
          createdAt: now,
          updatedAt: now,
        );
      }
      continue;
    }
    var updated = current;
    if (current.dueDate != due) {
      updated = updated.copyWith(
        dueDate: due,
        status: ReminderStatus.open,
        snoozedUntil: null,
      );
    }
    if (current.timeOfDay != timeOfDay) {
      updated = updated.copyWith(timeOfDay: timeOfDay);
    }
    next[id] = updated;
  }

  final reached = next.values.where((r) => r.dueDate <= today).toList()
    ..sort((a, b) => b.dueDate.compareTo(a.dueDate));
  final keep = today > warrantyEnd || reached.isEmpty ? null : reached.first.id;
  for (final r in reached) {
    if (r.id == keep || !r.isOpen) continue;
    next[r.id] = r.copyWith(
      status: ReminderStatus.dismissed,
      snoozedUntil: null,
    );
  }

  final upserts = <Reminder>[];
  for (final r in next.values) {
    final before = original[r.id];
    if (before == null) {
      upserts.add(r);
    } else if (before != r) {
      upserts.add(r.copyWith(updatedAt: now));
    }
  }
  return PlanResult(upserts, deleteIds);
}
