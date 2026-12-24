import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../core/error_stamp.dart';
import '../../core/settings_store.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/result.dart';
import '../backup/data/drift_backup_reminder_source.dart';
import '../backup/domain/backup.dart';
import '../backup/domain/backup_reminder.dart';
import '../items/data/drift_item_repository.dart';
import '../items/domain/dates.dart';
import 'application/arb_notification_texts.dart';
import 'application/notification_scheduler.dart';
import 'data/drift_reminder_source.dart';
import 'data/settings_schedule_ledger.dart';
import 'domain/monthly_digest.dart';
import 'domain/notification_plan.dart';
import 'domain/notification_ports.dart';
import 'domain/reminder.dart';
import 'domain/reminder_settings.dart';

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
  backupReminder: (now, texts) => plannedBackupReminder(db, now, texts),
  digest: (now, texts, {required pending, required fired}) =>
      plannedDigest(db, now, texts, pending: pending, fired: fired),
  hideItemName: () async =>
      (await db.readSettings())[appLockEnabledKey] == 'true',
  recordError: (e) => recordErrorStamp(
    SettingsStore(db),
    lastSchedulerErrorKey,
    e,
    clock: clock,
  ),
);

/// Follows the global reminder switch and time of day.
Future<PlannedNotification?> plannedBackupReminder(
  AppDatabase db,
  DateTime now,
  NotificationTexts texts,
) async {
  final stored = await db.readSettings();
  final settings = ReminderSettings.fromMap(stored);
  if (!settings.enabled) return null;
  final stats = await DriftBackupReminderSource(db).liveItems();
  final at = nextBackupReminderAt(
    items: stats.items,
    now: now,
    timeOfDay: settings.timeOfDay,
    lastBackupAt: DateTime.tryParse(stored[backupLastAtKey] ?? ''),
    oldestItemAt: stats.oldest,
  );
  if (at == null) return null;
  return PlannedNotification(
    id: stableNotificationId('backup'),
    fireAt: at,
    title: texts.backupTitle(),
    body: texts.backupBody(),
    payload: backupPayload,
    channel: NotificationChannelKind.backup,
  );
}

/// Follows the global reminder switch too, and counts as of the day it shows.
Future<PlannedNotification?> plannedDigest(
  AppDatabase db,
  DateTime now,
  NotificationTexts texts, {
  required bool pending,
  required bool fired,
}) async {
  final stored = await db.readSettings();
  final settings = ReminderSettings.fromMap(stored);
  if (!settings.enabled || !settings.digest) return null;
  final fireAt = nextDigestAt(
    now: now,
    timeOfDay: settings.timeOfDay,
    pending: pending,
    fired: fired,
  );
  // Counting needs no decryption key.
  final items = DriftItemRepository(
    db,
    const Err(CryptoFailure('not loaded')),
    () => now,
  );
  final summary = await items
      .watchSummary(
        today: fireAt,
        expiringSoonDays: digestExpiringDays,
        primaryCurrency: '',
      )
      .first;
  final health = await items.watchHealth().first;
  final stats = await DriftBackupReminderSource(db).liveItems();
  return planDigest(
    fireAt: fireAt,
    expiring: summary.expiringSoon,
    incomplete: health.incomplete,
    backupDue: shouldShowBackupBanner(
      items: stats.items,
      now: fireAt,
      lastBackupAt: DateTime.tryParse(stored[backupLastAtKey] ?? ''),
      oldestItemAt: stats.oldest,
    ),
    texts: texts,
  );
}

Future<bool> itemIsLive(AppDatabase db, String id) async {
  final query = db.selectOnly(db.items)
    ..addColumns([db.items.id])
    ..where(db.items.id.equals(id) & db.items.deletedAt.isNull());
  return (await query.get()).isNotEmpty;
}

/// The last day of cover still counts.
Future<bool> itemIsCovered(AppDatabase db, String id, DateTime now) async {
  final query = db.selectOnly(db.items)
    ..addColumns([db.items.id])
    ..where(
      db.items.id.equals(id) &
          db.items.coverageEnd.isBiggerOrEqualValue(toEpochDay(now)),
    );
  return (await query.get()).isNotEmpty;
}
