import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/reminders/application/notification_scheduler.dart';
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
  String backupBody() => 'BB';
}

class _Gateway implements NotificationGateway {
  final pending = <int, PlannedNotification>{};
  final scheduled = <int>[];
  final cancelled = <int>[];
  String zone = 'Asia/Ho_Chi_Minh';

  @override
  Future<String> timeZoneName() async => zone;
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
  Future<String> timeZoneName() => _inner.timeZoneName();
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
    scheduler = NotificationScheduler(
      gateway: gateway,
      source: source,
      ledger: ledger,
      texts: () async => _Texts(),
      clock: () => now,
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
}
