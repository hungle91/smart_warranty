import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';

class _Texts implements NotificationTexts {
  @override
  String channelName(NotificationChannelKind channel) => channel.name;
  @override
  String actionLabel(NotificationAction action) => action.name;
  @override
  String warrantyTitle(int daysLeft) => 'T$daysLeft';
  @override
  String warrantyBody(int daysLeft, String itemName, DateTime end) =>
      'B $itemName $daysLeft';
  @override
  String groupTitle(int count) => 'G$count';
  @override
  String groupLine(String itemName, int daysLeft) => 'L $itemName $daysLeft';
  @override
  String returnTitle(int daysLeft) => 'RT$daysLeft';
  @override
  String returnBody(String itemName, DateTime end) =>
      'RB $itemName ${toEpochDay(end)}';
  @override
  String hiddenReturnBody() => 'HRB';
  @override
  String repairTitle(int daysLeft) => 'PT$daysLeft';
  @override
  String repairBody(String itemName, DateTime end) =>
      'PB $itemName ${toEpochDay(end)}';
  @override
  String hiddenTitle() => 'HT';
  @override
  String hiddenBody() => 'HB';
  @override
  String hiddenCustomBody() => 'HCB';
  @override
  String groupHiddenBody() => 'GHB';
  @override
  String backupTitle() => 'BT';
  @override
  String backupBody({bool onThisPhone = false}) => 'BB';
  @override
  String autoBackupTitle() => 'AT';
  @override
  String autoBackupBody({required bool needsAction}) =>
      needsAction ? 'AA' : 'AW';
  @override
  String digestTitle() => 'DT';
  @override
  String digestExpiring(int count, int days) => 'DE$count/$days';
  @override
  String digestIncomplete(int count) => 'DI$count';
  @override
  String digestBackup() => 'DB';
}

void main() {
  final texts = _Texts();
  final created = DateTime.utc(2026, 1, 1);
  final today = toEpochDay(DateTime(2026, 6, 15));
  final now = DateTime(2026, 6, 15, 10);

  ScheduledReminder reminder(
    String itemId,
    int offset, {
    int end = 0,
    int? snoozedUntil,
    ReminderStatus status = ReminderStatus.open,
    int timeOfDay = 540,
    String? name,
  }) {
    final warrantyEnd = end == 0 ? today + 30 : end;
    return ScheduledReminder(
      reminder: Reminder(
        id: 'warranty:$itemId:$offset',
        itemId: itemId,
        type: ReminderType.warrantyAuto,
        dueDate: warrantyEnd - offset,
        timeOfDay: timeOfDay,
        status: status,
        snoozedUntil: snoozedUntil,
        notificationId: stableNotificationId('warranty:$itemId:$offset'),
        createdAt: created,
        updatedAt: created,
      ),
      itemName: name ?? 'Item $itemId',
      warrantyEnd: warrantyEnd,
    );
  }

  List<PlannedNotification> plan(
    List<ScheduledReminder> rs, {
    bool hide = false,
    int limit = notificationWindow,
    Set<int> scheduled = const {},
    Set<int> pending = const {},
  }) => planNotifications(
    reminders: rs,
    now: now,
    hideItemName: hide,
    texts: texts,
    scheduledIds: scheduled,
    pendingIds: pending,
    limit: limit,
  );

  test('a single reminder fires at due date and time of day', () {
    final result = plan([reminder('a', 7)]);
    expect(result.single.fireAt, DateTime(2026, 7, 8, 9));
    expect(result.single.payload, 'sw://item/a?r=warranty%3Aa%3A7');
    expect(result.single.id, reminder('a', 7).reminder.notificationId);
    expect(result.single.title, 'T7');
  });

  test('only the nearest 50 are planned', () {
    final all = [
      for (var i = 0; i < 60; i++) reminder('i$i', 0, end: today + 1 + i),
    ];
    final result = plan(all);
    expect(result.length, 50);
    expect(result.last.fireAt, DateTime(2026, 6, 16 + 49, 9));
  });

  test('closed reminders and times that passed and fired are left out', () {
    final c = reminder('c', 0, end: today, timeOfDay: 480);
    final result = plan(
      [
        reminder('a', 0, end: today + 5, status: ReminderStatus.done),
        reminder('b', 0, end: today + 5, status: ReminderStatus.dismissed),
        c,
        reminder('d', 0, end: today, timeOfDay: 720),
      ],
      scheduled: {c.reminder.notificationId},
    );
    expect(result.map((n) => n.payload), ['sw://item/d?r=warranty%3Ad%3A0']);
  });

  test('a snoozed reminder fires on its snoozed day', () {
    final result = plan([reminder('a', 7, snoozedUntil: today + 3)]);
    expect(result.single.fireAt, DateTime(2026, 6, 18, 9));
    expect(result.single.title, 'T27');
  });

  test('three reminders on one day become one grouped notification', () {
    final end = today + 10;
    final result = plan([
      reminder('a', 0, end: end),
      reminder('b', 0, end: end),
      reminder('c', 0, end: end),
    ]);
    expect(result.length, 1);
    expect(result.single.title, 'G3');
    expect(result.single.payload, 'sw://reminders');
    expect(result.single.lines.length, 3);
  });

  test('item names are hidden when asked', () {
    final single = plan([reminder('a', 7, name: 'Secret TV')], hide: true);
    expect(
      '${single.single.title} ${single.single.body}',
      isNot(contains('Secret')),
    );
    expect(single.single.title, 'HT');
    final end = today + 10;
    final group = plan([
      reminder('a', 0, end: end, name: 'Secret TV'),
      reminder('b', 0, end: end, name: 'Secret Fridge'),
    ], hide: true);
    expect(group.single.lines, isEmpty);
    expect(group.single.body, 'GHB');
    expect(group.single.title, 'G2');
  });

  test('reminders without an item open the reminders tab', () {
    final result = plan([
      ScheduledReminder(
        reminder: Reminder(
          id: 'c1',
          type: ReminderType.custom,
          dueDate: today + 2,
          notificationId: 9,
          createdAt: created,
          updatedAt: created,
        ),
        itemName: '',
        warrantyEnd: null,
      ),
    ]);
    expect(result.single.payload, 'sw://reminders');
    expect(result.single.channel, NotificationChannelKind.custom);
  });

  test('a day cut by the window keeps all its reminders in one group', () {
    final end = today + 10;
    final all = [for (var i = 0; i < 60; i++) reminder('i$i', 0, end: end)];
    final result = plan(all);
    expect(result.single.title, 'G60');
  });

  ScheduledReminder custom(
    String id, {
    required int due,
    String title = 'Clean',
  }) => ScheduledReminder(
    reminder: Reminder(
      id: 'custom:$id',
      itemId: 'item-$id',
      type: ReminderType.custom,
      title: title,
      dueDate: due,
      notificationId: 7,
      createdAt: created,
      updatedAt: created,
    ),
    itemName: 'Item $id',
    warrantyEnd: null,
  );

  test(
    'two warranty reminders of one item on one day make one notification',
    () {
      final end = today + 10;
      final out = plan([
        reminder('a', 7, end: end, snoozedUntil: end),
        reminder('a', 0, end: end),
      ]);
      expect(out, hasLength(1));
      expect(out.single.lines, isEmpty);
      expect(out.single.id, stableNotificationId('warranty:a:0'));
    },
  );

  test('different items on one day still group', () {
    final end = today + 10;
    final out = plan([
      reminder('a', 7, end: end, snoozedUntil: end),
      reminder('a', 0, end: end),
      reminder('b', 0, end: end),
    ]);
    expect(out.single.lines, hasLength(2));
  });

  test('a custom reminder is its own notification on the custom channel', () {
    final result = plan([
      custom('a', due: today + 2, title: 'Clean the filter'),
    ]);
    final n = result.single;
    expect(n.channel, NotificationChannelKind.custom);
    expect(n.title, 'Clean the filter');
    expect(n.body, 'Item a');
    expect(n.payload, 'sw://item/item-a?r=custom%3Aa');
    expect(n.actions, [
      NotificationAction.view,
      NotificationAction.done,
      NotificationAction.snoozeSevenDays,
    ]);
  });

  test('maintenance plans of one day notify apart, on their own channel', () {
    ScheduledReminder due(String id) => ScheduledReminder(
      reminder: custom(id, due: today + 2, title: 'Clean $id').reminder
          .copyWith(
            id: 'maintenance:$id',
            itemId: 'item-1',
            type: ReminderType.maintenance,
            notificationId: stableNotificationId('maintenance:$id'),
          ),
      itemName: 'AC',
      warrantyEnd: today + 30,
    );
    final result = plan([due('a'), due('b')]);
    expect(result.map((n) => n.title), ['Clean a', 'Clean b']);
    for (final n in result) {
      expect((n.channel, n.body), (NotificationChannelKind.maintenance, 'AC'));
      expect(n.payload, startsWith('sw://item/item-1?r=maintenance%3A'));
      expect(n.actions, [
        NotificationAction.view,
        NotificationAction.done,
        NotificationAction.snoozeSevenDays,
      ]);
    }
    final hidden = plan([due('a')], hide: true).single;
    expect((hidden.title, hidden.body), ('HT', 'HCB'));
  });

  test('a warranty reminder offers the check-up on every milestone', () {
    for (final offset in [30, 7, 0]) {
      final n = plan([reminder('a', offset, end: today + 40)]).single;
      expect(n.actions.first, NotificationAction.check, reason: '$offset');
      expect(n.actions, isNot(contains(NotificationAction.view)));
    }
  });

  test('custom reminders are never merged with others on the same day', () {
    final end = today + 10;
    final result = plan([
      custom('a', due: end),
      custom('b', due: end),
      reminder('x', 0, end: end),
      reminder('y', 0, end: end),
    ]);
    expect(result.length, 3);
    expect(
      result.where((n) => n.channel == NotificationChannelKind.custom).length,
      2,
    );
    expect(result.where((n) => n.title == 'G2').length, 1);
  });

  test('a custom reminder hides its title and item with the rest', () {
    final result = plan([
      custom('a', due: today + 2, title: 'Secret'),
    ], hide: true);
    expect(
      '${result.single.title} ${result.single.body}',
      isNot(contains('Secret')),
    );
    expect(result.single.title, 'HT');
    expect(result.single.body, 'HCB');
  });

  group('a reminder of today whose time passed', () {
    test('is planned at its time when it never fired', () {
      final result = plan([reminder('a', 0, end: today)]);
      expect(result.single.fireAt, DateTime(2026, 6, 15, 9));
      expect(result.single.id, reminder('a', 0).reminder.notificationId);
    });

    test('is planned when its alarm is still pending', () {
      final a = reminder('a', 0, end: today, timeOfDay: 480);
      final id = a.reminder.notificationId;
      final result = plan([a], scheduled: {id}, pending: {id});
      expect(result.single.fireAt, DateTime(2026, 6, 15, 8));
    });

    test('is left out when its day group fired', () {
      final group = stableNotificationId('group:$today');
      expect(plan([reminder('a', 0, end: today)], scheduled: {group}), isEmpty);
    });

    test('created after its day group fired shows alone', () {
      final group = stableNotificationId('group:$today');
      final late = reminder('a', 0, end: today);
      final added = ScheduledReminder(
        reminder: late.reminder.copyWith(
          createdAt: DateTime(2026, 6, 15, 9, 30),
        ),
        itemName: late.itemName,
        warrantyEnd: late.warrantyEnd,
      );
      final result = plan(
        [
          added,
          reminder('b', 0, end: today + 1),
          reminder('c', 0, end: today + 1),
        ],
        scheduled: {group},
      );
      expect(result.first.id, late.reminder.notificationId);
      expect(result.first.lines, isEmpty);
    });

    test('of an earlier day is not caught up', () {
      expect(plan([reminder('a', 0, end: today - 1)]), isEmpty);
    });

    test('a custom one is caught up too', () {
      expect(plan([custom('a', due: today)]).single.title, 'Clean');
    });
  });

  group('return window', () {
    ScheduledReminder returns(int offset, {int? end}) {
      final last = end ?? today + 3;
      final id = returnReminderId('c1', offset);
      return ScheduledReminder(
        reminder: Reminder(
          id: id,
          itemId: 'a',
          type: ReminderType.returnAuto,
          dueDate: last - offset,
          notificationId: stableNotificationId(id),
          createdAt: created,
          updatedAt: created,
        ),
        itemName: 'Item a',
        // The item's own warranty runs on long after the window closes.
        warrantyEnd: today + 400,
      );
    }

    test('says how long is left to return, with View and Done', () {
      final n = plan([returns(1)]).single;
      expect((n.title, n.body), ('RT1', 'RB Item a ${today + 3}'));
      expect(n.payload, 'sw://item/a?r=return%3Ac1%3A1');
      expect(n.channel, NotificationChannelKind.warranty);
      expect(n.actions, [NotificationAction.view, NotificationAction.done]);
    });

    test('stays out of the warranty group of the same day', () {
      final planned = plan([
        returns(0, end: today + 5),
        reminder('b', 30, end: today + 35),
        reminder('c', 30, end: today + 35),
      ]);
      expect(planned.map((n) => n.title).toSet(), {'RT0', 'G2'});
    });

    test('hides the item name when asked to', () {
      final n = plan([returns(3, end: today + 4)], hide: true).single;
      expect((n.title, n.body), ('HT', 'HRB'));
    });
  });

  group('repair warranty', () {
    ScheduledReminder repair(int offset, {int? end}) {
      final last = end ?? today + 7;
      final id = repairReminderId('r1', offset);
      return ScheduledReminder(
        reminder: Reminder(
          id: id,
          itemId: 'a',
          type: ReminderType.repairWarranty,
          dueDate: last - offset,
          notificationId: stableNotificationId(id),
          createdAt: created,
          updatedAt: created,
        ),
        itemName: 'Item a',
        warrantyEnd: today + 400,
      );
    }

    test('names the repair warranty and its last day, with View and Done', () {
      final n = plan([repair(7)]).single;
      expect((n.title, n.body), ('PT7', 'PB Item a ${today + 7}'));
      expect(n.payload, 'sw://item/a?r=repair%3Ar1%3A7');
      expect(n.channel, NotificationChannelKind.warranty);
      expect(n.actions, [NotificationAction.view, NotificationAction.done]);
    });

    test('stays out of the warranty group of the same day', () {
      final planned = plan([
        repair(0, end: today + 5),
        reminder('b', 30, end: today + 35),
        reminder('c', 30, end: today + 35),
      ]);
      expect(planned.where((n) => n.title == 'PT0'), hasLength(1));
    });
  });
}
