import 'dart:io';
import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/db/app_database.dart';
import '../../core/db/db_change_signal.dart';
import '../../core/db/open_database.dart';
import '../../core/utils/result.dart';
import '../items/data/drift_item_repository.dart';
import 'application/notification_action_handler.dart';
import 'data/drift_reminder_store.dart';
import 'data/drift_reminder_sync.dart';
import 'data/local_notification_gateway.dart';
import 'notification_wiring.dart';

LocalNotificationGateway createNotificationGateway(
  AppDatabase db, {
  void Function(String? payload)? onOpen,
}) => LocalNotificationGateway(
  notificationTextsLoader(db),
  onOpen: onOpen,
  onBackground: notificationBackgroundHandler,
);

/// Runs in the plugin's own isolate when the user taps Done, Snooze or Stop
/// reminding, so the app does not open.
@pragma('vm:entry-point')
Future<void> notificationBackgroundHandler(
  NotificationResponse response,
) async {
  DartPluginRegistrant.ensureInitialized();
  if (response.actionId == null) return;
  await initializeDateFormatting();
  final dir = await getApplicationDocumentsDirectory();
  final file = File(p.join(dir.path, 'db.sqlite'));
  if (!await file.exists()) return;
  final db = await openDatabaseFile(file);
  try {
    final sync = DriftReminderSync(db, DateTime.now);
    final scheduler = buildNotificationScheduler(
      db,
      gateway: createNotificationGateway(db),
    );
    sync.onSynced = scheduler.run;
    await NotificationActionHandler(
      store: DriftReminderStore(db),
      // Only reminder switches are used here, which need no decryption key.
      items: DriftItemRepository(
        db,
        const Err(CryptoFailure('not loaded')),
        DateTime.now,
        sync,
      ),
      reschedule: scheduler.run,
      clock: DateTime.now,
    ).handle(actionId: response.actionId, payload: response.payload);
  } finally {
    await db.close();
    notifyDbChanged();
  }
}
