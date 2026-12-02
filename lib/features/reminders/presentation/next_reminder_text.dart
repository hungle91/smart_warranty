import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../domain/notification_plan.dart';
import '../domain/reminder.dart';
import '../providers.dart';

/// "Next reminder: …" for the earliest of [reminders] still to fire, or null
/// when none will: reminders are off, or notifications are blocked or unknown.
Future<String?> nextReminderText(
  BuildContext context,
  WidgetRef ref,
  Future<Iterable<Reminder>> Function() load,
) async {
  if (!ref.read(reminderSettingsProvider).enabled) return null;
  final now = ref.read(clockProvider)();
  final permission = ref.read(notificationPermissionProvider);
  final Iterable<Reminder> reminders;
  try {
    reminders = await load();
  } on Object {
    // The save already succeeded; only this line is left out.
    return null;
  }
  final times = [
    for (final r in reminders)
      if (r.isOpen && fireTimeOf(r).isAfter(now)) fireTimeOf(r),
  ]..sort();
  if (times.isEmpty || !context.mounted) return null;
  final l = AppLocalizations.of(context);
  final date = DateFormat.yMd(Localizations.localeOf(context).toString())
      .format(times.first);
  final time = MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay.fromDateTime(times.first),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  final allowed = await permission.isEnabled();
  return allowed == true ? l.remNextAt(date, time) : null;
}
