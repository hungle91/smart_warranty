import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../reminders/domain/reminder_planner.dart';
import '../../reminders/presentation/next_reminder_text.dart';
import '../../reminders/presentation/notification_primer.dart';
import '../../reminders/providers.dart';
import '../domain/dates.dart';
import '../domain/item.dart';

/// Closes a form whose item and attachments are written, then reports it.
Future<void> finishItemSave(
  BuildContext context,
  WidgetRef ref,
  Item item, {
  required int failedFiles,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final router = GoRouter.maybeOf(context);
  String? next;
  if (context.mounted) {
    HapticFeedback.mediumImpact();
    await maybeShowNotificationPrimer(context, ref, item);
  }
  if (context.mounted) {
    final settings = ref.read(reminderSettingsProvider);
    final now = ref.read(clockProvider)();
    final end = item.warrantyEnd;
    final plan = planWarrantyReminders(
      itemId: item.id,
      warrantyEnd: end == null ? null : toEpochDay(end),
      offsets: item.reminderOffsetsOverride ?? settings.offsets,
      enabled: item.remindersEnabled,
      timeOfDay: settings.timeOfDay,
      today: toEpochDay(now),
      now: now,
      existing: const [],
    );
    next = await nextReminderText(context, ref, plan.upserts, now);
  }
  if (context.mounted) navigator.pop();

  final path = '/item/${item.id}';
  showSavedSnackBar(
    messenger,
    [
      l.savedNamed(item.name),
      next,
      if (failedFiles > 0) l.attachPartialFail(failedFiles),
    ],
    // No button when the item's own page is what the form closed back to.
    action: router == null || router.state.uri.path == path
        ? null
        : SnackBarAction(
            label: l.notifActionView,
            onPressed: () => router.push(path),
          ),
  );
}
