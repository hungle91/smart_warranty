import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/items/data/drift_item_repository.dart';
import 'package:smart_warranty/features/items/domain/coverage.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/reminders/application/arb_notification_texts.dart';
import 'package:smart_warranty/features/reminders/application/notification_action_handler.dart';
import 'package:smart_warranty/features/reminders/application/notification_scheduler.dart';
import 'package:smart_warranty/features/reminders/data/drift_reminder_source.dart';
import 'package:smart_warranty/features/reminders/data/drift_reminder_store.dart';
import 'package:smart_warranty/features/reminders/data/drift_reminder_sync.dart';
import 'package:smart_warranty/features/reminders/data/settings_schedule_ledger.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/notification_ports.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';

class _Gateway implements NotificationGateway {
  final pending = <int, PlannedNotification>{};
  final cancelled = <int>[];

  @override
  Future<String> prepare(NotificationTexts texts) async => 'Asia/Ho_Chi_Minh';
  @override
  Future<Set<int>> pendingIds() async => pending.keys.toSet();
  @override
  Future<void> schedule(PlannedNotification notification) async =>
      pending[notification.id] = notification;
  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    pending.remove(id);
  }
}

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  late AppDatabase db;
  late DateTime now;
  late DriftReminderSync sync;
  late DriftItemRepository repo;
  late _Gateway gateway;
  late NotificationScheduler scheduler;
  late NotificationActionHandler handler;
  late Item item;
  final end = DateTime.utc(2026, 9, 15);

  DateTime clock() => now;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 7, 17, 8);
    gateway = _Gateway();
    sync = DriftReminderSync(db, clock);
    repo = DriftItemRepository(
      db,
      Ok(CryptoService(Uint8List.fromList(List.filled(32, 7)))),
      clock,
      sync,
    );
    scheduler = NotificationScheduler(
      gateway: gateway,
      source: DriftReminderSource(db),
      ledger: SettingsScheduleLedger(db),
      texts: () async => ArbNotificationTexts(
        lookupAppLocalizations(const Locale('en')),
        'en',
      ),
      clock: clock,
    );
    sync.onSynced = scheduler.run;
    handler = NotificationActionHandler(
      store: DriftReminderStore(db),
      items: repo,
      reschedule: scheduler.run,
      clock: clock,
    );
    item = (await SaveItem(repo, clock)(
      Item(id: '', name: 'Máy giặt', warranty: WarrantyUntil(end)),
    ) as Ok<Item>).value;
  });
  tearDown(() => db.close());

  String payload(int offset) =>
      'sw://item/${item.id}?r=${Uri.encodeQueryComponent('warranty:${item.id}:$offset')}';

  Future<Map<int, String>> statuses() async => {
    for (final r in await db.select(db.reminders).get())
      int.parse(r.id.split(':').last): r.status,
  };

  test('done closes exactly the reminder in the payload', () async {
    await handler.handle(actionId: 'done', payload: payload(30));
    expect(await statuses(), {30: 'DONE', 7: 'OPEN', 0: 'OPEN'});
  });

  test('snooze with 3 days left stops at the warranty end', () async {
    now = DateTime(2026, 9, 12, 8);
    await sync.syncAll();
    await handler.handle(actionId: 'snoozeToLastDay', payload: payload(7));
    final row = await (db.select(
      db.reminders,
    )..where((t) => t.id.equals('warranty:${item.id}:7'))).getSingle();
    expect(row.snoozedUntil, toEpochDay(end));
    expect(row.status, 'OPEN');
  });

  test(
    'stop reminding switches the item off and cancels its notifications',
    () async {
      await scheduler.run();
      expect(gateway.pending, isNotEmpty);
      await handler.handle(actionId: 'mute', payload: payload(30));
      final row = await (db.select(db.items)).getSingle();
      expect(row.remindersEnabled, isFalse);
      expect(await db.select(db.reminders).get(), isEmpty);
      expect(gateway.pending, isEmpty);
      expect(gateway.cancelled, isNotEmpty);
    },
  );

  test('view, unknown actions and bad payloads change nothing', () async {
    await handler.handle(actionId: 'view', payload: payload(30));
    await handler.handle(actionId: 'bogus', payload: payload(30));
    await handler.handle(actionId: 'done', payload: 'sw://item/nope');
    await handler.handle(actionId: 'done', payload: null);
    expect(await statuses(), {30: 'OPEN', 7: 'OPEN', 0: 'OPEN'});
  });

  test('a payload whose reminder belongs to another item is ignored', () async {
    const other = '11111111-2222-3333-4444-555555555555';
    await handler.handle(
      actionId: 'done',
      payload:
          'sw://item/$other?r=${Uri.encodeQueryComponent('warranty:${item.id}:30')}',
    );
    expect(await statuses(), {30: 'OPEN', 7: 'OPEN', 0: 'OPEN'});
  });

  test('done on a return notification closes that reminder only', () async {
    await SaveItem(repo, clock)(
      Item(
        id: '',
        name: 'Tai nghe',
        coverages: [
          Coverage(
            id: '7c9e6679-7425-40de-944b-e07fc1f90ae7',
            kind: CoverageKind.returnWindow,
            start: DateTime.utc(2026, 7, 13),
            end: DateTime.utc(2026, 7, 27),
          ),
        ],
      ),
    );
    final shown = gateway.pending.values
        .where((n) => n.payload.contains('return'))
        .reduce((a, b) => a.fireAt.isBefore(b.fireAt) ? a : b);
    expect(shown.actions, contains(NotificationAction.done));

    await handler.handle(actionId: 'done', payload: shown.payload);
    final rows = await (db.select(
      db.reminders,
    )..where((t) => t.type.equals('RETURN_AUTO'))).get();
    expect(
      {for (final r in rows) int.parse(r.id.split(':').last): r.status},
      {3: 'DONE', 1: 'OPEN', 0: 'OPEN'},
    );
    expect(gateway.pending, isNot(contains(shown.id)));
  });

  test('done on a maintenance notification records it without a key', () async {
    const plan = '7c9e6679-7425-40de-944b-e07fc1f90ae7';
    final store = DriftReminderStore(db);
    await store.save(
      Reminder(
        id: maintenanceReminderId(plan),
        itemId: item.id,
        type: ReminderType.maintenance,
        title: 'Clean the drum',
        dueDate: toEpochDay(now) - 2,
        repeatDays: 30,
        notificationId: 42,
        createdAt: now,
        updatedAt: now,
      ),
    );
    final payload =
        'sw://item/${item.id}?r=${Uri.encodeQueryComponent('maintenance:$plan')}';
    await handler.handle(actionId: 'done', payload: payload);
    await handler.handle(actionId: 'done', payload: payload);
    final event = await db.select(db.serviceEvents).getSingle();
    expect(
      (event.id, event.type, event.eventDate, event.itemId),
      (plan, 'MAINTENANCE', toEpochDay(now), item.id),
    );
    final open = [
      for (final r in await db.select(db.reminders).get())
        if (r.type == 'MAINTENANCE' && r.status == 'OPEN') r,
    ];
    expect(open.single.dueDate, toEpochDay(now) + 30);
  });

  group('custom reminders', () {
    String customPayload() =>
        'sw://item/${item.id}?r=${Uri.encodeQueryComponent('custom:${item.id}')}';

    Future<void> addCustom({int repeat = 0}) => DriftReminderStore(db).save(
      Reminder(
        id: 'custom:${item.id}',
        itemId: item.id,
        type: ReminderType.custom,
        title: 'Clean the filter',
        dueDate: toEpochDay(now) + 1,
        timeOfDay: 600,
        repeatDays: repeat,
        notificationId: 42,
        createdAt: now,
        updatedAt: now,
      ),
    );

    test(
      'done on a repeating reminder closes it and adds the next one',
      () async {
        await addCustom(repeat: 90);
        await handler.handle(actionId: 'done', payload: customPayload());
        final rows = await (db.select(
          db.reminders,
        )..where((t) => t.type.equals('CUSTOM'))).get();
        expect(rows.length, 2);
        final closed = rows.firstWhere((r) => r.status == 'DONE');
        final next = rows.firstWhere((r) => r.status == 'OPEN');
        expect(closed.id, 'custom:${item.id}');
        expect(next.dueDate, toEpochDay(now) + 91);
        expect(next.title, 'Clean the filter');
        expect(next.repeatDays, 90);
      },
    );

    test('done without a repeat only closes it', () async {
      await addCustom();
      await handler.handle(actionId: 'done', payload: customPayload());
      final rows = await (db.select(
        db.reminders,
      )..where((t) => t.type.equals('CUSTOM'))).get();
      expect(rows.map((r) => r.status), ['DONE']);
    });

    test('snooze moves it a week on', () async {
      await addCustom();
      await handler.handle(
        actionId: 'snoozeSevenDays',
        payload: customPayload(),
      );
      final row = await (db.select(
        db.reminders,
      )..where((t) => t.id.equals('custom:${item.id}'))).getSingle();
      expect(row.snoozedUntil, toEpochDay(now) + 8);
      expect(row.status, 'OPEN');
    });
  });
}
