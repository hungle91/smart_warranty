import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/reminders/application/notification_scheduler.dart';
import 'package:smart_warranty/features/reminders/domain/monthly_digest.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/notification_ports.dart';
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
      'B $itemName';
  @override
  String groupTitle(int count) => 'G$count';
  @override
  String groupLine(String itemName, int daysLeft) => 'L $itemName';
  @override
  String returnTitle(int daysLeft) => 'return';
  @override
  String returnBody(String itemName, DateTime end) => itemName;
  @override
  String hiddenReturnBody() => 'hidden return';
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

class _Gateway implements NotificationGateway {
  final pending = <int, PlannedNotification>{};
  final scheduled = <int>[];
  final cancelled = <int>[];
  String zone = 'Asia/Ho_Chi_Minh';
  final prepared = <NotificationTexts>[];

  @override
  Future<String> prepare(NotificationTexts texts) async {
    prepared.add(texts);
    return zone;
  }

  @override
  Future<Set<int>> pendingIds() async => pending.keys.toSet();
  @override
  Future<void> schedule(PlannedNotification notification) async {
    scheduled.add(notification.id);
    pending[notification.id] = notification;
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    pending.remove(id);
  }
}

class _FailOnce implements NotificationGateway {
  _FailOnce(this._inner);
  final _Gateway _inner;
  var _failed = false;

  @override
  Future<String> prepare(NotificationTexts texts) => _inner.prepare(texts);
  @override
  Future<Set<int>> pendingIds() => _inner.pendingIds();
  @override
  Future<void> cancel(int id) => _inner.cancel(id);
  @override
  Future<void> schedule(PlannedNotification notification) async {
    if (!_failed) {
      _failed = true;
      throw StateError('plugin not ready');
    }
    await _inner.schedule(notification);
  }
}

class _Source implements ReminderSource {
  List<ScheduledReminder> reminders = [];
  @override
  Future<List<ScheduledReminder>> openReminders() async => reminders;
}

class _Ledger implements ScheduleLedger {
  Map<int, String> data = {};
  @override
  Future<Map<int, String>> read() async => data;
  @override
  Future<void> write(Map<int, String> scheduled) async => data = scheduled;
}

void main() {
  final created = DateTime.utc(2026, 1, 1);
  final now = DateTime(2026, 6, 15, 10);
  final today = toEpochDay(now);
  late _Gateway gateway;
  late _Source source;
  late _Ledger ledger;
  late NotificationScheduler scheduler;
  var hide = false;
  var clockNow = now;

  ScheduledReminder reminder(String itemId, int dayOffset, {String? name}) =>
      ScheduledReminder(
        reminder: Reminder(
          id: 'warranty:$itemId:0',
          itemId: itemId,
          type: ReminderType.warrantyAuto,
          dueDate: today + dayOffset,
          notificationId: stableNotificationId('warranty:$itemId:0'),
          createdAt: created,
          updatedAt: created,
        ),
        itemName: name ?? 'Item $itemId',
        warrantyEnd: today + dayOffset,
      );

  setUp(() {
    gateway = _Gateway();
    source = _Source();
    ledger = _Ledger();
    hide = false;
    clockNow = now;
    scheduler = NotificationScheduler(
      gateway: gateway,
      source: source,
      ledger: ledger,
      texts: () async => _Texts(),
      clock: () => clockNow,
      hideItemName: () async => hide,
    );
  });

  test('records the type of a failed run and still throws', () async {
    final recorded = <Object>[];
    final failing = NotificationScheduler(
      gateway: gateway,
      source: source,
      ledger: ledger,
      texts: () async => throw StateError('boom'),
      clock: () => now,
      recordError: (e) async => recorded.add(e),
    );
    await expectLater(failing.run(), throwsStateError);
    expect(recorded.single, isA<StateError>());
  });

  test('schedules only the nearest 50', () async {
    source.reminders = [for (var i = 0; i < 60; i++) reminder('i$i', 1 + i)];
    await scheduler.run();
    expect(gateway.scheduled.length, 50);
    expect(gateway.pending.length, 50);
  });

  test('a second run schedules nothing again', () async {
    source.reminders = [reminder('a', 3), reminder('b', 5)];
    await scheduler.run();
    gateway.scheduled.clear();
    await scheduler.run();
    expect(gateway.scheduled, isEmpty);
    expect(gateway.cancelled, isEmpty);
  });

  test('cancels what is no longer wanted', () async {
    source.reminders = [reminder('a', 3), reminder('b', 5)];
    await scheduler.run();
    final gone = source.reminders.first.reminder.notificationId;
    source.reminders = [source.reminders.last];
    await scheduler.run();
    expect(gateway.cancelled, [gone]);
    expect(gateway.pending.keys, isNot(contains(gone)));
  });

  test('reschedules a notification the system lost', () async {
    source.reminders = [reminder('a', 3)];
    await scheduler.run();
    gateway.pending.clear();
    gateway.scheduled.clear();
    await scheduler.run();
    expect(gateway.scheduled.length, 1);
  });

  test('reschedules when the time zone changes', () async {
    source.reminders = [reminder('a', 3)];
    await scheduler.run();
    gateway.scheduled.clear();
    gateway.zone = 'Europe/Berlin';
    await scheduler.run();
    expect(gateway.scheduled.length, 1);
  });

  test('every run hands the gateway the texts it loaded', () async {
    final loaded = <NotificationTexts>[];
    scheduler = NotificationScheduler(
      gateway: gateway,
      source: source,
      ledger: ledger,
      texts: () async {
        final texts = _Texts();
        loaded.add(texts);
        return texts;
      },
      clock: () => now,
    );
    await scheduler.run();
    await scheduler.run();
    expect(gateway.prepared, loaded);
    expect(loaded, hasLength(2));
  });

  test('three reminders on one day make one notification', () async {
    source.reminders = [reminder('a', 3), reminder('b', 3), reminder('c', 3)];
    await scheduler.run();
    expect(gateway.pending.length, 1);
    expect(gateway.pending.values.single.title, 'G3');
  });

  test('hidden item names never reach the gateway', () async {
    hide = true;
    source.reminders = [reminder('a', 3, name: 'Secret TV')];
    await scheduler.run();
    final n = gateway.pending.values.single;
    expect('${n.title} ${n.body} ${n.lines}', isNot(contains('Secret')));
  });

  test('a failing schedule is retried on the next run', () async {
    source.reminders = [reminder('a', 3)];
    scheduler = NotificationScheduler(
      gateway: _FailOnce(gateway),
      source: source,
      ledger: ledger,
      texts: () async => _Texts(),
      clock: () => now,
    );
    await scheduler.run();
    expect(gateway.pending, isEmpty);
    await scheduler.run();
    expect(gateway.pending.length, 1);
  });

  test('a custom reminder is scheduled on the custom channel', () async {
    source.reminders = [
      ScheduledReminder(
        reminder: Reminder(
          id: 'custom:c1',
          itemId: 'i1',
          type: ReminderType.custom,
          title: 'Clean the filter',
          dueDate: today + 3,
          notificationId: 77,
          createdAt: created,
          updatedAt: created,
        ),
        itemName: 'Washer',
        warrantyEnd: null,
      ),
    ];
    await scheduler.run();
    final n = gateway.pending.values.single;
    expect(n.id, 77);
    expect(n.channel, NotificationChannelKind.custom);
    expect(n.title, 'Clean the filter');
  });

  group('a notification that fired', () {
    final before = DateTime(2026, 6, 15, 8);
    final after = DateTime(2026, 6, 15, 9, 30);

    Future<int> fire(ScheduledReminder r) async {
      clockNow = before;
      source.reminders = [r];
      await scheduler.run();
      gateway.pending.remove(r.reminder.notificationId);
      gateway.scheduled.clear();
      clockNow = after;
      return r.reminder.notificationId;
    }

    test('stays on screen while its reminder is open', () async {
      await fire(reminder('a', 0));
      await scheduler.run();
      clockNow = DateTime(2026, 6, 20, 8);
      await scheduler.run();
      expect(gateway.cancelled, isEmpty);
      expect(gateway.scheduled, isEmpty);
    });

    test('is removed once its reminder is done', () async {
      final id = await fire(reminder('a', 0));
      await scheduler.run();
      source.reminders = [];
      await scheduler.run();
      expect(gateway.cancelled, [id]);
    });

    test('is removed when App Lock starts hiding item names', () async {
      final id = await fire(reminder('a', 0));
      hide = true;
      await scheduler.run();
      expect(gateway.cancelled, [id]);
    });

    test('is removed and rescheduled when snoozed in the app', () async {
      final r = reminder('a', 0);
      final id = await fire(r);
      source.reminders = [
        ScheduledReminder(
          reminder: r.reminder.copyWith(snoozedUntil: today + 7),
          itemName: r.itemName,
          warrantyEnd: r.warrantyEnd,
        ),
      ];
      await scheduler.run();
      expect(gateway.cancelled, [id]);
      expect(gateway.scheduled, [id]);
    });

    test('of a group is removed when one of its items is done', () async {
      clockNow = before;
      source.reminders = [reminder('a', 0), reminder('b', 0), reminder('c', 0)];
      await scheduler.run();
      final id = gateway.pending.keys.single;
      gateway.pending.clear();
      clockNow = after;
      source.reminders = source.reminders.take(2).toList();
      await scheduler.run();
      expect(gateway.cancelled, [id]);
    });

    test('stays when a reminder for the same day is added later', () async {
      final a = reminder('a', 0);
      await fire(a);
      source.reminders = [a, reminder('b', 0)];
      await scheduler.run();
      expect(gateway.cancelled, isEmpty);
    });
  });

  group('a reminder of today whose time passed before it was planned', () {
    test('is caught up once and then stays on screen', () async {
      final a = reminder('a', 0);
      source.reminders = [a];
      await scheduler.run();
      expect(gateway.scheduled, [a.reminder.notificationId]);
      gateway.pending.clear();
      gateway.scheduled.clear();
      await scheduler.run();
      expect(gateway.scheduled, isEmpty);
      expect(gateway.cancelled, isEmpty);
    });

    test('is not caught up again once removed from screen', () async {
      source.reminders = [reminder('a', 0)];
      await scheduler.run();
      gateway.pending.clear();
      hide = true;
      await scheduler.run();
      gateway.scheduled.clear();
      gateway.cancelled.clear();
      hide = false;
      await scheduler.run();
      expect(gateway.scheduled, isEmpty);
      expect(gateway.cancelled, isEmpty);
    });

    test('is caught up when its time moves before now', () async {
      final a = reminder('a', 0);
      clockNow = DateTime(2026, 6, 15, 8);
      source.reminders = [a];
      await scheduler.run();
      gateway.scheduled.clear();
      clockNow = DateTime(2026, 6, 15, 8, 30);
      source.reminders = [
        ScheduledReminder(
          reminder: a.reminder.copyWith(timeOfDay: 480),
          itemName: a.itemName,
          warrantyEnd: a.warrantyEnd,
        ),
      ];
      await scheduler.run();
      expect(gateway.scheduled, [a.reminder.notificationId]);
      expect(gateway.pending.values.single.fireAt, DateTime(2026, 6, 15, 8));
    });

    test('added after its day group fired shows alone', () async {
      clockNow = DateTime(2026, 6, 15, 8);
      source.reminders = [reminder('a', 0), reminder('b', 0)];
      await scheduler.run();
      final group = gateway.pending.keys.single;
      gateway.pending.clear();
      gateway.scheduled.clear();
      clockNow = now;
      final c = reminder('c', 0);
      source.reminders = [
        ...source.reminders,
        ScheduledReminder(
          reminder: c.reminder.copyWith(createdAt: now),
          itemName: c.itemName,
          warrantyEnd: c.warrantyEnd,
        ),
      ];
      await scheduler.run();
      expect(gateway.cancelled, isEmpty);
      expect(gateway.scheduled, [c.reminder.notificationId]);
      expect(ledger.data.keys, containsAll([group, c.reminder.notificationId]));
    });
  });

  test('an alarm that Doze delayed past its time is kept', () async {
    clockNow = DateTime(2026, 6, 15, 8);
    source.reminders = [reminder('a', 0)];
    await scheduler.run();
    gateway.scheduled.clear();
    clockNow = DateTime(2026, 6, 15, 9, 30);
    await scheduler.run();
    expect(gateway.cancelled, isEmpty);
    expect(gateway.scheduled, isEmpty);
    expect(gateway.pending.keys, [
      source.reminders.single.reminder.notificationId,
    ]);
  });

  test(
    'a fired backup reminder stays when the next one is scheduled',
    () async {
      final backupId = stableNotificationId('backup');
      scheduler = NotificationScheduler(
        gateway: gateway,
        source: source,
        ledger: ledger,
        texts: () async => _Texts(),
        clock: () => clockNow,
        backupReminder: (now, texts) async => PlannedNotification(
          id: backupId,
          fireAt: now.isBefore(DateTime(2026, 6, 15, 9))
              ? DateTime(2026, 6, 15, 9)
              : DateTime(2026, 7, 15, 9),
          title: 'BT',
          body: 'BB',
          payload: backupPayload,
          channel: NotificationChannelKind.backup,
        ),
      );
      clockNow = DateTime(2026, 6, 15, 8);
      await scheduler.run();
      gateway.pending.clear();
      clockNow = DateTime(2026, 6, 15, 9, 30);
      await scheduler.run();
      expect(gateway.cancelled, isEmpty);
      expect(gateway.pending.keys, [backupId]);
    },
  );

  group('the notice of failing automatic backups', () {
    final alertId = stableNotificationId('auto_backup');
    PlannedNotification? alert;

    PlannedNotification planned({String body = 'AW'}) => PlannedNotification(
      id: alertId,
      fireAt: DateTime(2026, 6, 14, 8),
      title: 'AT',
      body: body,
      payload: autoBackupPayload,
      channel: NotificationChannelKind.backup,
    );

    setUp(() {
      alert = planned();
      scheduler = NotificationScheduler(
        gateway: gateway,
        source: source,
        ledger: ledger,
        texts: () async => _Texts(),
        clock: () => clockNow,
        autoBackupAlert: (texts) async => alert,
      );
    });

    test('is shown once though its time has long passed', () async {
      await scheduler.run();
      expect(gateway.scheduled, [alertId]);

      // It fired: the system no longer holds it.
      gateway.pending.clear();
      gateway.scheduled.clear();
      clockNow = clockNow.add(const Duration(days: 2));
      await scheduler.run();
      await scheduler.run();

      expect(gateway.scheduled, isEmpty);
      expect(gateway.cancelled, isEmpty);
      expect(ledger.data.keys, [alertId]);
    });

    test('is taken away when the failures are over', () async {
      await scheduler.run();
      gateway.pending.clear();

      alert = null;
      await scheduler.run();

      expect(gateway.cancelled, [alertId]);
      expect(ledger.data, isEmpty);
    });

    test('is shown again when it has something else to say', () async {
      await scheduler.run();
      gateway.pending.clear();
      gateway.scheduled.clear();

      alert = planned(body: 'AA');
      await scheduler.run();

      expect(gateway.scheduled, [alertId]);
    });

    test('that is not due yet waits like any other', () async {
      alert = PlannedNotification(
        id: alertId,
        fireAt: DateTime(2026, 6, 18, 8),
        title: 'AT',
        body: 'AW',
        payload: autoBackupPayload,
        channel: NotificationChannelKind.backup,
      );

      await scheduler.run();
      gateway.scheduled.clear();
      await scheduler.run();

      expect(gateway.pending.keys, [alertId]);
      expect(gateway.scheduled, isEmpty);
    });
  });

  group('monthly digest', () {
    final june = digestIdOf(DateTime(2026, 6));
    final july = digestIdOf(DateTime(2026, 7));
    late int timeOfDay;

    setUp(() {
      timeOfDay = 9 * 60;
      scheduler = NotificationScheduler(
        gateway: gateway,
        source: source,
        ledger: ledger,
        texts: () async => _Texts(),
        clock: () => clockNow,
        digest: (now, texts, {required pending, required fired}) async =>
            planDigest(
              fireAt: nextDigestAt(
                now: now,
                timeOfDay: timeOfDay,
                pending: pending,
                fired: fired,
              ),
              expiring: 1,
              incomplete: 0,
              backupDue: false,
              texts: texts,
            ),
      );
    });

    test('a late alarm keeps its place after its time has passed', () async {
      clockNow = DateTime(2026, 6, 1, 8);
      await scheduler.run();
      clockNow = DateTime(2026, 6, 1, 9, 5);
      await scheduler.run();
      expect(gateway.cancelled, isEmpty);
      expect(gateway.scheduled, [june]);
      expect(gateway.pending.keys, [june]);
    });

    test('once shown it stays on screen and the next one is planned', () async {
      clockNow = DateTime(2026, 6, 1, 8);
      await scheduler.run();
      gateway.pending.clear();
      clockNow = DateTime(2026, 6, 1, 9, 30);
      await scheduler.run();
      await scheduler.run();
      expect(gateway.cancelled, isEmpty);
      expect(gateway.scheduled, [june, july]);
    });

    test('a later reminder time on the 1st does not show it twice', () async {
      clockNow = DateTime(2026, 6, 1, 8);
      await scheduler.run();
      gateway.pending.clear();
      clockNow = DateTime(2026, 6, 1, 12);
      timeOfDay = 20 * 60;
      await scheduler.run();
      expect(gateway.pending.keys, [july]);
    });
  });
}
