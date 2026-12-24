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
  return _plan(
    mine: mine,
    itemId: itemId,
    type: ReminderType.warrantyAuto,
    idOf: (offset) => warrantyReminderId(itemId, offset),
    end: warrantyEnd,
    offsets: offsets,
    timeOfDay: timeOfDay,
    today: today,
    now: now,
  );
}

/// Desired `RETURN_AUTO` reminders of one item: fixed days before
/// [returnEnd], the last day of its return window [coverageId]. Reminders of
/// a window the item no longer has are deleted.
PlanResult planReturnReminders({
  required String itemId,
  required String? coverageId,
  required int? returnEnd,
  required bool enabled,
  required int timeOfDay,
  required int today,
  required DateTime now,
  required List<Reminder> existing,
}) {
  final mine = existing.where(
    (r) => r.type == ReminderType.returnAuto && r.itemId == itemId,
  );
  if (!enabled || coverageId == null || returnEnd == null) {
    return PlanResult(const [], [for (final r in mine) r.id]);
  }
  return _plan(
    mine: mine,
    itemId: itemId,
    type: ReminderType.returnAuto,
    idOf: (offset) => returnReminderId(coverageId, offset),
    end: returnEnd,
    offsets: returnReminderOffsets,
    timeOfDay: timeOfDay,
    today: today,
    now: now,
  );
}

/// Desired `REPAIR_WARRANTY` reminders of one item: fixed days before the end
/// of each repair's own warranty. [warrantyEnds] maps a repair to that epoch
/// day. Reminders of a repair that is gone, or that lost its warranty, are
/// deleted. [enabled] is false without Premium.
PlanResult planRepairReminders({
  required String itemId,
  required Map<String, int> warrantyEnds,
  required bool enabled,
  required int timeOfDay,
  required int today,
  required DateTime now,
  required List<Reminder> existing,
}) {
  final byRepair = <String, List<Reminder>>{};
  for (final r in existing) {
    if (r.type == ReminderType.repairWarranty && r.itemId == itemId) {
      byRepair.putIfAbsent(repairIdOf(r), () => []).add(r);
    }
  }
  final upserts = <Reminder>[];
  final deleteIds = <String>[
    for (final entry in byRepair.entries)
      if (!enabled || !warrantyEnds.containsKey(entry.key))
        for (final r in entry.value) r.id,
  ];
  if (enabled) {
    for (final MapEntry(key: repairId, value: end) in warrantyEnds.entries) {
      final plan = _plan(
        mine: byRepair[repairId] ?? const [],
        itemId: itemId,
        type: ReminderType.repairWarranty,
        idOf: (offset) => repairReminderId(repairId, offset),
        end: end,
        offsets: repairReminderOffsets,
        timeOfDay: timeOfDay,
        today: today,
        now: now,
      );
      upserts.addAll(plan.upserts);
      deleteIds.addAll(plan.deleteIds);
    }
  }
  return PlanResult(upserts, deleteIds);
}

PlanResult _plan({
  required Iterable<Reminder> mine,
  required String itemId,
  required ReminderType type,
  required String Function(int offset) idOf,
  required int end,
  required List<int> offsets,
  required int timeOfDay,
  required int today,
  required DateTime now,
}) {
  final wanted = offsets.where((o) => o >= 0).toSet();
  final deleteIds = <String>[];
  final original = <String, Reminder>{};
  final next = <String, Reminder>{};
  for (final r in mine) {
    final offset = int.tryParse(r.id.substring(r.id.lastIndexOf(':') + 1));
    if (offset == null || !wanted.contains(offset) || r.id != idOf(offset)) {
      deleteIds.add(r.id);
    } else {
      original[r.id] = r;
      next[r.id] = r;
    }
  }

  for (final offset in wanted) {
    final id = idOf(offset);
    final due = end - offset;
    final current = next[id];
    if (current == null) {
      if (due >= today) {
        next[id] = Reminder(
          id: id,
          itemId: itemId,
          type: type,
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
  final keep = today > end || reached.isEmpty ? null : reached.first.id;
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
