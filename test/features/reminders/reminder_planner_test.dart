import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/reminders/domain/reminder_planner.dart';

void main() {
  const itemId = 'item-1';
  const end = 1000;
  final now = DateTime.utc(2026, 6, 15);

  PlanResult plan({
    required int today,
    List<Reminder> existing = const [],
    int? warrantyEnd = end,
    List<int> offsets = const [30, 7, 0],
    bool enabled = true,
  }) => planWarrantyReminders(
    itemId: itemId,
    warrantyEnd: warrantyEnd,
    offsets: offsets,
    enabled: enabled,
    timeOfDay: 540,
    today: today,
    now: now,
    existing: existing,
  );

  List<Reminder> apply(PlanResult r, List<Reminder> existing) {
    final byId = {for (final e in existing) e.id: e};
    for (final id in r.deleteIds) {
      byId.remove(id);
    }
    for (final u in r.upserts) {
      byId[u.id] = u;
    }
    return byId.values.toList()..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }

  Map<int, ReminderStatus> statuses(List<Reminder> rs) => {
    for (final r in rs) r.dueDate: r.status,
  };

  test('creates every offset still ahead of today', () {
    final result = plan(today: end - 60);
    expect(result.upserts.map((r) => r.id).toSet(), {
      'warranty:item-1:30',
      'warranty:item-1:7',
      'warranty:item-1:0',
    });
    expect(result.upserts.map((r) => r.dueDate).toSet(), {970, 993, 1000});
    expect(result.upserts.every((r) => r.isOpen), isTrue);
    expect(result.deleteIds, isEmpty);
  });

  test('skips offsets already passed when the item is added late', () {
    final result = plan(today: end - 5);
    expect(result.upserts.map((r) => r.id), ['warranty:item-1:0']);
  });

  test('adds nothing once the warranty is over', () {
    expect(plan(today: end + 1).upserts, isEmpty);
  });

  test('a later offset coming due auto-closes the earlier open one', () {
    var state = apply(plan(today: end - 60), []);
    state = apply(plan(today: end - 7, existing: state), state);
    expect(statuses(state), {
      970: ReminderStatus.dismissed,
      993: ReminderStatus.open,
      1000: ReminderStatus.open,
    });
  });

  test('past the warranty end the last reminder is dismissed, not done', () {
    var state = apply(plan(today: end - 60), []);
    state = apply(plan(today: end, existing: state), state);
    expect(statuses(state)[1000], ReminderStatus.open);
    state = apply(plan(today: end + 1, existing: state), state);
    expect(statuses(state), {
      970: ReminderStatus.dismissed,
      993: ReminderStatus.dismissed,
      1000: ReminderStatus.dismissed,
    });
  });

  test('syncing twice changes nothing', () {
    final state = apply(plan(today: end - 7), []);
    final again = plan(today: end - 7, existing: state);
    expect(again.upserts, isEmpty);
    expect(again.deleteIds, isEmpty);
  });

  test('closed reminders of a passed offset are kept', () {
    var state = apply(plan(today: end - 60), []);
    state = apply(plan(today: end - 7, existing: state), state);
    final again = plan(today: end - 6, existing: state);
    expect(again.upserts, isEmpty);
    expect(again.deleteIds, isEmpty);
  });

  test('editing the warranty end reopens a done reminder', () {
    var state = apply(plan(today: end - 60), []);
    state = [
      for (final r in state)
        r.id.endsWith(':0')
            ? r.copyWith(status: ReminderStatus.done, snoozedUntil: 990)
            : r,
    ];
    final moved = plan(
      today: end - 60,
      warrantyEnd: end + 100,
      existing: state,
    );
    final reopened = moved.upserts.firstWhere((r) => r.id.endsWith(':0'));
    expect(reopened.dueDate, end + 100);
    expect(reopened.status, ReminderStatus.open);
    expect(reopened.snoozedUntil, isNull);
  });

  test('item offsets override decides the set', () {
    final state = apply(plan(today: end - 60), []);
    final result = plan(today: end - 60, offsets: [14, 0], existing: state);
    expect(result.deleteIds.toSet(), {
      'warranty:item-1:30',
      'warranty:item-1:7',
    });
    expect(result.upserts.map((r) => r.id), ['warranty:item-1:14']);
  });

  test('disabled reminders or no warranty end remove every auto reminder', () {
    final state = apply(plan(today: end - 60), []);
    final off = plan(today: end - 60, enabled: false, existing: state);
    expect(off.deleteIds.length, 3);
    expect(off.upserts, isEmpty);
    expect(plan(today: end - 60, enabled: false).upserts, isEmpty);
    final none = plan(today: end - 60, warrantyEnd: null, existing: state);
    expect(none.deleteIds.length, 3);
  });

  test('a snoozed reminder is closed too when a later offset comes due', () {
    var state = apply(plan(today: end - 60), []);
    state = [
      for (final r in state)
        r.dueDate == 970 ? r.copyWith(snoozedUntil: 980) : r,
    ];
    state = apply(plan(today: end - 7, existing: state), state);
    final first = state.firstWhere((r) => r.dueDate == 970);
    expect(first.status, ReminderStatus.dismissed);
    expect(first.snoozedUntil, isNull);
  });

  test(
    'an open earlier reminder is closed when a later one is already done',
    () {
      var state = apply(plan(today: end - 60), []);
      state = [
        for (final r in state)
          r.dueDate == 993 ? r.copyWith(status: ReminderStatus.done) : r,
      ];
      state = apply(plan(today: end - 7, existing: state), state);
      expect(statuses(state), {
        970: ReminderStatus.dismissed,
        993: ReminderStatus.done,
        1000: ReminderStatus.open,
      });
    },
  );

  test('notification id is stable and a positive int32', () {
    final id = stableNotificationId('warranty:item-1:7');
    expect(id, stableNotificationId('warranty:item-1:7'));
    expect(id, inInclusiveRange(0, 0x7fffffff));
  });
}
