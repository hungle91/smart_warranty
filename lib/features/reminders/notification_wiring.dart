import '../../core/db/app_database.dart';
import '../../core/utils/clock.dart';
import 'application/arb_notification_texts.dart';
import 'application/notification_scheduler.dart';
import 'data/drift_reminder_source.dart';
import 'data/local_notification_gateway.dart';
import 'data/settings_schedule_ledger.dart';
import 'domain/notification_plan.dart';

/// Shared by the app and the background job so both schedule the same way.
NotificationScheduler buildNotificationScheduler(
  AppDatabase db, {
  Clock clock = DateTime.now,
}) {
  Future<NotificationTexts> texts() => loadNotificationTexts(db.readSettings);
  return NotificationScheduler(
    gateway: LocalNotificationGateway(texts),
    source: DriftReminderSource(db),
    ledger: SettingsScheduleLedger(db),
    texts: texts,
    clock: clock,
  );
}
