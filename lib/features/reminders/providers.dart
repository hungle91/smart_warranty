import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../items/application/home_query.dart';
import '../items/domain/dates.dart';
import 'application/reminder_controller.dart';
import 'data/drift_reminder_store.dart';
import 'data/drift_reminder_sync.dart';
import 'domain/notification_plan.dart';
import 'domain/notification_ports.dart';
import 'domain/reminder_board.dart';
import 'domain/reminder_sync.dart';

final reminderSyncProvider = Provider<ReminderSync>(
  (ref) => DriftReminderSync(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

final reminderStoreProvider = Provider<ReminderStore>(
  (ref) => DriftReminderStore(ref.watch(appDatabaseProvider)),
);

/// Runs the notification scheduler. Bootstrap supplies the real one.
final rescheduleNotificationsProvider = Provider<Future<void> Function()>(
  (ref) => throw UnimplementedError('override in bootstrap'),
);

final reminderControllerProvider = Provider<ReminderController>(
  (ref) => ReminderController(
    ref.watch(reminderStoreProvider),
    ref.watch(rescheduleNotificationsProvider),
    ref.watch(clockProvider),
  ),
);

final scheduledRemindersProvider = StreamProvider<List<ScheduledReminder>>(
  (ref) => ref.watch(reminderStoreProvider).watchReminders(),
);

/// Overdue plus due today, for the badge on the Reminders tab.
final reminderBadgeProvider = Provider<int>((ref) {
  final reminders = ref.watch(scheduledRemindersProvider).value;
  if (reminders == null) return 0;
  return buildReminderBoard(
    reminders,
    today: toEpochDay(ref.watch(todayProvider)),
    firstDayOfWeek: 1,
  ).badge;
});
