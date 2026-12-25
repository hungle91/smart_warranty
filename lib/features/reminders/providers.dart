import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../items/application/home_query.dart';
import '../items/domain/dates.dart';
import 'application/reminder_controller.dart';
import 'data/drift_reminder_store.dart';
import 'data/drift_reminder_sync.dart';
import 'data/plugin_notification_permission.dart';
import 'domain/notification_permission.dart';
import 'domain/notification_plan.dart';
import 'domain/notification_ports.dart';
import 'domain/reminder.dart';
import 'domain/reminder_board.dart';
import 'domain/reminder_settings.dart';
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

final reminderSettingsProvider =
    NotifierProvider<ReminderSettingsController, ReminderSettings>(
      ReminderSettingsController.new,
    );

class ReminderSettingsController extends Notifier<ReminderSettings> {
  @override
  ReminderSettings build() =>
      ReminderSettings.fromMap(ref.read(initialSettingsProvider));

  Future<void> setEnabled(bool enabled) => _apply(
    state.copyWith(enabled: enabled),
    {ReminderSettings.enabledKey: enabled ? '1' : '0'},
  );

  Future<void> setDigest(bool on) => _apply(state.copyWith(digest: on), {
    ReminderSettings.digestKey: on ? '1' : '0',
  });

  Future<void> setOffsets(List<int> offsets) async {
    if (offsets.isEmpty) return;
    final sorted = ({...offsets}.toList()..sort((a, b) => b.compareTo(a)));
    return _apply(state.copyWith(offsets: sorted), {
      ReminderSettings.offsetsKey: '[${sorted.join(', ')}]',
    });
  }

  Future<void> setTimeOfDay(int minutes) => _apply(
    state.copyWith(timeOfDay: minutes),
    {ReminderSettings.timeOfDayKey: '$minutes'},
  );

  Future<void> _apply(
    ReminderSettings next,
    Map<String, String> entries,
  ) async {
    state = next;
    try {
      final store = ref.read(settingsStoreProvider);
      for (final e in entries.entries) {
        await store.write(e.key, e.value);
      }
      await ref.read(reminderSyncProvider).syncAll();
    } on Object {
      // The choice still applies for this session; the next launch syncs.
    }
  }
}

final notificationPermissionProvider = Provider<NotificationPermission>(
  (ref) => PluginNotificationPermission(),
);

/// Whether the system lets the app show notifications. Checked again every
/// time the app returns to the foreground, since the user may have changed it
/// in system settings.
final notificationsEnabledProvider =
    NotifierProvider<NotificationsEnabledController, bool>(
      NotificationsEnabledController.new,
    );

class NotificationsEnabledController extends Notifier<bool>
    with WidgetsBindingObserver {
  @override
  bool build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));
    Future.microtask(refresh);
    return true;
  }

  Future<void> refresh() async {
    final enabled = await ref.read(notificationPermissionProvider).isEnabled();
    // Unknown reads as enabled, so a broken platform call never nags.
    if (ref.mounted) state = enabled ?? true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }
}

/// True once the one-time explanation before the permission prompt was shown.
final notificationPrimerProvider =
    NotifierProvider<NotificationPrimerFlag, bool>(NotificationPrimerFlag.new);

class NotificationPrimerFlag extends Notifier<bool> {
  static const settingKey = 'notif_primer_done';

  @override
  bool build() => ref.read(initialSettingsProvider)[settingKey] == '1';

  Future<void> markDone() async {
    state = true;
    try {
      await ref.read(settingsStoreProvider).write(settingKey, '1');
    } on Object {
      // The prompt may show once more after a restart; that is acceptable.
    }
  }
}

/// Upcoming reminders of one item, for the row on its detail page.
final upcomingRemindersProvider = Provider.family<int, String>((ref, itemId) {
  final reminders = ref.watch(scheduledRemindersProvider).value;
  if (reminders == null) return 0;
  return buildReminderBoard(
        [
          for (final r in reminders)
            if (r.reminder.itemId == itemId) r,
        ],
        today: toEpochDay(ref.watch(todayProvider)),
        firstDayOfWeek: 1,
      ).upcoming
      .expand((g) => g.entries)
      .fold(0, (n, e) => n + 1 + e.laterDays.length);
});

/// Open maintenance plans of one item, for the row on its detail page.
final maintenancePlansProvider = Provider.family<int, String>((ref, itemId) {
  final reminders = ref.watch(scheduledRemindersProvider).value ?? const [];
  return reminders
      .where(
        (r) =>
            r.reminder.itemId == itemId &&
            r.reminder.type == ReminderType.maintenance &&
            r.reminder.isOpen,
      )
      .length;
});
