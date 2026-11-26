import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../core/error_stamp.dart';
import '../../core/settings_store.dart';
import '../../core/utils/clock.dart';
import 'application/arb_notification_texts.dart';
import 'application/notification_scheduler.dart';
import 'data/drift_reminder_source.dart';
import 'data/settings_schedule_ledger.dart';
import 'domain/notification_plan.dart';
import 'domain/notification_ports.dart';

Future<NotificationTexts> Function() notificationTextsLoader(AppDatabase db) =>
    () => loadNotificationTexts(db.readSettings);

/// Shared by the app and the background isolates so all schedule the same way.
NotificationScheduler buildNotificationScheduler(
  AppDatabase db, {
  required NotificationGateway gateway,
  Clock clock = DateTime.now,
}) => NotificationScheduler(
  gateway: gateway,
  source: DriftReminderSource(db),
  ledger: SettingsScheduleLedger(db),
  texts: notificationTextsLoader(db),
  clock: clock,
  hideItemName: () async =>
      (await db.readSettings())[appLockEnabledKey] == 'true',
  recordError: (e) => recordErrorStamp(
    SettingsStore(db),
    lastSchedulerErrorKey,
    e,
    clock: clock,
  ),
);

Future<bool> itemIsLive(AppDatabase db, String id) async {
  final query = db.selectOnly(db.items)
    ..addColumns([db.items.id])
    ..where(db.items.id.equals(id) & db.items.deletedAt.isNull());
  return (await query.get()).isNotEmpty;
}
