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

  group('return window', () {
    PlanResult plan({
      required int today,
      int? returnEnd = end,
      String coverageId = 'c1',
      List<Reminder> existing = const [],
      bool enabled = true,
    }) => planReturnReminders(
      itemId: itemId,
      coverageId: coverageId,
      returnEnd: returnEnd,
      enabled: enabled,
      timeOfDay: 540,
      today: today,
      now: now,
      existing: existing,
    );

    test('reminds 3 days and 1 day before, and on the last day', () {
      final result = plan(today: end - 7);
      expect(
        {for (final r in result.upserts) r.id: (r.dueDate, r.type)},
        {
          'return:c1:3': (end - 3, ReminderType.returnAuto),
          'return:c1:1': (end - 1, ReminderType.returnAuto),
          'return:c1:0': (end, ReminderType.returnAuto),
        },
      );
      expect(result.upserts.every((r) => r.itemId == itemId), isTrue);
      expect(returnEndOf(result.upserts.first), end);
    });

    test('a window added two days before its end starts at 1 day', () {
      final result = plan(today: end - 2);
      expect(result.upserts.map((r) => r.id).toSet(), {
        'return:c1:1',
        'return:c1:0',
      });
    });

    test('leaves the warranty reminders of the item alone', () {
      final warranty = planWarrantyReminders(
        itemId: itemId,
        warrantyEnd: end + 300,
        offsets: const [30, 0],
        enabled: true,
        timeOfDay: 540,
        today: end - 7,
        now: now,
        existing: const [],
      ).upserts;
      final result = plan(today: end - 7, existing: warranty);
      expect(result.deleteIds, isEmpty);
      final back = planWarrantyReminders(
        itemId: itemId,
        warrantyEnd: end + 300,
        offsets: const [30, 0],
        enabled: true,
        timeOfDay: 540,
        today: end - 7,
        now: now,
        existing: [...warranty, ...result.upserts],
      );
      expect(back.upserts, isEmpty);
      expect(back.deleteIds, isEmpty);
    });

    test('removing the window or switching reminders off deletes them', () {
      final existing = plan(today: end - 7).upserts;
      expect(
        plan(today: end - 7, returnEnd: null, existing: existing).deleteIds,
        hasLength(3),
      );
      expect(
        plan(today: end - 7, enabled: false, existing: existing).deleteIds,
        hasLength(3),
      );
    });

    test('a window replaced by another drops the old one\'s reminders', () {
      final existing = plan(today: end - 7).upserts;
      final result = plan(today: end - 7, coverageId: 'c2', existing: existing);
      expect(result.deleteIds.toSet(), {
        'return:c1:3',
        'return:c1:1',
        'return:c1:0',
      });
      expect(result.upserts.map((r) => r.id).toSet(), {
        'return:c2:3',
        'return:c2:1',
        'return:c2:0',
      });
    });

    test('moving the end moves the reminders and reopens them', () {
      final existing = [
        for (final r in plan(today: end - 7).upserts)
          r.copyWith(status: ReminderStatus.done),
      ];
      final result = plan(
        today: end - 7,
        returnEnd: end + 5,
        existing: existing,
      );
      expect(
        {for (final r in result.upserts) r.id: (r.dueDate, r.status)},
        {
          'return:c1:3': (end + 2, ReminderStatus.open),
          'return:c1:1': (end + 4, ReminderStatus.open),
          'return:c1:0': (end + 5, ReminderStatus.open),
        },
      );
    });
  });

  group('repair warranty', () {
    PlanResult plan({
      required int today,
      Map<String, int> warrantyEnds = const {'r1': end},
      List<Reminder> existing = const [],
      bool enabled = true,
    }) => planRepairReminders(
      itemId: itemId,
      warrantyEnds: warrantyEnds,
      enabled: enabled,
      timeOfDay: 540,
      today: today,
      now: now,
      existing: existing,
    );

    test('reminds 7 days before and on the last day', () {
      final result = plan(today: end - 30);
      expect(
        {for (final r in result.upserts) r.id: (r.dueDate, r.type)},
        {
          'repair:r1:7': (end - 7, ReminderType.repairWarranty),
          'repair:r1:0': (end, ReminderType.repairWarranty),
        },
      );
      expect(result.upserts.every((r) => r.itemId == itemId), isTrue);
      expect(repairWarrantyEndOf(result.upserts.first), end);
      expect(repairIdOf(result.upserts.first), 'r1');
    });

    test('a warranty of under a week only reminds on the last day', () {
      final result = plan(today: end - 3);
      expect(result.upserts.map((r) => r.id), ['repair:r1:0']);
    });

    test('each repair of the item has its own reminders', () {
      final result = plan(
        today: end - 30,
        warrantyEnds: const {'r1': end, 'r2': end + 10},
      );
      expect(result.upserts.map((r) => r.id).toSet(), {
        'repair:r1:7',
        'repair:r1:0',
        'repair:r2:7',
        'repair:r2:0',
      });
    });

    test('a moved end moves the reminders and opens them again', () {
      final first = plan(today: end - 30).upserts;
      final done = [
        for (final r in first) r.copyWith(status: ReminderStatus.done),
      ];
      final result = plan(
        today: end - 30,
        warrantyEnds: const {'r1': end + 5},
        existing: done,
      );
      expect(
        {for (final r in result.upserts) r.id: (r.dueDate, r.status)},
        {
          'repair:r1:7': (end - 2, ReminderStatus.open),
          'repair:r1:0': (end + 5, ReminderStatus.open),
        },
      );
    });

    test('a repair that is gone or lost its warranty loses its reminders', () {
      final existing = plan(
        today: end - 30,
        warrantyEnds: const {'r1': end, 'r2': end},
      ).upserts;
      final result = plan(
        today: end - 30,
        warrantyEnds: const {'r2': end},
        existing: existing,
      );
      expect(result.deleteIds.toSet(), {'repair:r1:7', 'repair:r1:0'});
      expect(result.upserts, isEmpty);
    });

    test('without Premium or with reminders off nothing stays', () {
      final existing = plan(today: end - 30).upserts;
      final result = plan(today: end - 30, existing: existing, enabled: false);
      expect(result.deleteIds.toSet(), {'repair:r1:7', 'repair:r1:0'});
      expect(result.upserts, isEmpty);
      expect(plan(today: end - 30, enabled: false).upserts, isEmpty);
    });

    test('leaves the warranty reminders of the item alone', () {
      final warranty = planWarrantyReminders(
        itemId: itemId,
        warrantyEnd: end + 300,
        offsets: const [30, 0],
        enabled: true,
        timeOfDay: 540,
        today: end - 30,
        now: now,
        existing: const [],
      ).upserts;
      final result = plan(
        today: end - 30,
        warrantyEnds: const {},
        existing: warranty,
      );
      expect(result.deleteIds, isEmpty);
    });
  });
}
