import '../../items/domain/dates.dart';
import '../../warranty/domain/warranty_status.dart';
import 'notification_plan.dart';
import 'reminder.dart';
import 'reminder_actions.dart';

enum ReminderGroup { today, thisWeek, thisMonth, later }

const doneListLimit = 100;

class ReminderEntry {
  const ReminderEntry({
    required this.source,
    required this.fireDay,
    required this.warranty,
    required this.snoozeLabel,
    required this.laterDays,
    required this.dueToday,
  });

  final ScheduledReminder source;

  /// Epoch day the reminder is due, or the day it was snoozed to.
  final int fireDay;

  /// Warranty status counted from today, as on Home; of a return reminder,
  /// the same count to the end of the return window. Null without an end.
  /// Notifications count from [fireDay] instead, the day they show.
  final WarrantyInfo? warranty;

  /// Null when the reminder cannot be snoozed any further.
  final SnoozeLabel? snoozeLabel;

  /// Epoch days of the item's other open warranty reminders after this one,
  /// folded into this entry so an item shows as one card.
  final List<int> laterDays;

  /// Due today, as the Reminders badge counts it.
  final bool dueToday;

  Reminder get reminder => source.reminder;
  bool get isCustom => reminder.type == ReminderType.custom;
  bool get isReturn => reminder.type == ReminderType.returnAuto;
  bool get isRepair => reminder.type == ReminderType.repairWarranty;

  /// Counts to its own last day, not to the item's coverage end.
  bool get hasOwnEnd => isReturn || isRepair;
  bool get canSnooze => snoozeLabel != null;
}

class ReminderBoard {
  const ReminderBoard({
    required this.upcoming,
    required this.overdue,
    required this.done,
    required this.badge,
  });

  /// Only groups that have reminders, in display order.
  final List<({ReminderGroup group, List<ReminderEntry> entries})> upcoming;
  final List<ReminderEntry> overdue;
  final List<ReminderEntry> done;

  /// Overdue plus due today.
  final int badge;

  int get upcomingCount => upcoming.fold(0, (sum, g) => sum + g.entries.length);
}

/// [firstDayOfWeek] counts from Sunday = 0, like `MaterialLocalizations`.
ReminderBoard buildReminderBoard(
  List<ScheduledReminder> reminders, {
  required int today,
  required int firstDayOfWeek,
  int expiringSoonDays = defaultExpiringSoonDays,
}) {
  final weekday = (today + 4) % 7;
  final weekStart = today - (weekday - firstDayOfWeek + 7) % 7;
  final weekEnd = weekStart + 6;
  final date = fromEpochDay(today);
  final monthEnd = toEpochDay(DateTime.utc(date.year, date.month + 1, 0));

  ReminderEntry entry(ScheduledReminder s) {
    final r = s.reminder;
    final fireDay = r.snoozedUntil ?? r.dueDate;
    // A return window and a repair warranty end on their own day and are
    // not snoozed.
    final returns =
        r.type == ReminderType.returnAuto ||
        r.type == ReminderType.repairWarranty;
    final end = r.type == ReminderType.returnAuto
        ? returnEndOf(r)
        : r.type == ReminderType.repairWarranty
        ? repairWarrantyEndOf(r)
        : s.warrantyEnd;
    final from = fireDay > today ? fireDay : today;
    final custom = r.type == ReminderType.custom;
    final canSnooze =
        custom || (!returns && end != null && r.dueDate < end && from < end);
    return ReminderEntry(
      source: s,
      fireDay: fireDay,
      warranty: end == null
          ? null
          : warrantyInfoOf(
              fromEpochDay(end),
              date,
              expiringSoonDays: expiringSoonDays,
            ),
      laterDays: <int>[],
      dueToday: fireDay == today,
      snoozeLabel: !canSnooze
          ? null
          : custom || end! - from > snoozeDays
          ? SnoozeLabel.sevenDays
          : SnoozeLabel.untilLastDay,
    );
  }

  int byName(ReminderEntry a, ReminderEntry b) =>
      a.source.itemName.compareTo(b.source.itemName);

  final upcoming = <ReminderEntry>[];
  final overdue = <ReminderEntry>[];
  final done = <ReminderEntry>[];
  for (final s in reminders) {
    final type = s.reminder.type;
    if (type == ReminderType.maintenance) continue;
    final e = entry(s);
    switch (s.reminder.status) {
      case ReminderStatus.open:
        (e.fireDay < today ? overdue : upcoming).add(e);
      case ReminderStatus.done:
        done.add(e);
      case ReminderStatus.dismissed:
        break;
    }
  }
  upcoming.sort((a, b) {
    final byDay = a.fireDay.compareTo(b.fireDay);
    return byDay != 0 ? byDay : byName(a, b);
  });
  overdue.sort((a, b) {
    final byDay = a.fireDay.compareTo(b.fireDay);
    return byDay != 0 ? byDay : byName(a, b);
  });
  done.sort((a, b) => b.reminder.updatedAt.compareTo(a.reminder.updatedAt));

  ReminderGroup groupOf(int day) => day == today
      ? ReminderGroup.today
      : day <= weekEnd
      ? ReminderGroup.thisWeek
      : day <= monthEnd
      ? ReminderGroup.thisMonth
      : ReminderGroup.later;

  final merged = <ReminderEntry>[];
  final headOf = <(String, ReminderType), int>{};
  for (final e in upcoming) {
    final id = e.reminder.itemId;
    // Each repair has its own warranty, so each keeps its own card.
    final key = (
      e.isRepair ? repairIdOf(e.reminder) : id ?? '',
      e.reminder.type,
    );
    final head = e.isCustom || id == null ? null : headOf[key];
    if (head == null) {
      if (!e.isCustom && id != null) headOf[key] = merged.length;
      merged.add(e);
    } else {
      merged[head].laterDays.add(e.fireDay);
    }
  }

  final grouped = <({ReminderGroup group, List<ReminderEntry> entries})>[];
  for (final group in ReminderGroup.values) {
    final entries = [
      for (final e in merged)
        if (groupOf(e.fireDay) == group) e,
    ];
    if (entries.isNotEmpty) grouped.add((group: group, entries: entries));
  }

  return ReminderBoard(
    upcoming: grouped,
    overdue: overdue,
    done: done.take(doneListLimit).toList(),
    badge: overdue.length + upcoming.where((e) => e.fireDay == today).length,
  );
}
