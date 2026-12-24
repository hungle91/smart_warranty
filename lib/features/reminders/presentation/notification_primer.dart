import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../items/domain/coverage.dart';
import '../../items/domain/item.dart';
import '../providers.dart';

/// Asks for notifications right after the first item with a warranty or a
/// return window is saved. Never asked when the app opens.
Future<void> maybeShowNotificationPrimer(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  final settings = ref.read(reminderSettingsProvider);
  final dated =
      item.coverageEnd != null ||
      item.coverages.any((c) => c.kind == CoverageKind.returnWindow);
  if (!dated || !item.remindersEnabled || !settings.enabled) return;
  await _askOnce(context, ref, AppLocalizations.of(context).primerBody);
}

/// The same after the user adds a reminder or a maintenance plan. The warranty
/// reminder switches do not count here: they never stop these.
Future<void> maybeShowReminderPrimer(BuildContext context, WidgetRef ref) =>
    _askOnce(context, ref, AppLocalizations.of(context).primerBodyReminder);

/// Explains why reminders need notifications, once for the whole app, then
/// shows the system prompt if the user agrees.
Future<void> _askOnce(BuildContext context, WidgetRef ref, String body) async {
  if (ref.read(notificationPrimerProvider)) return;
  final flag = ref.read(notificationPrimerProvider.notifier);
  final permission = ref.read(notificationPermissionProvider);
  if (await permission.isEnabled() ?? true) {
    await flag.markDone();
    return;
  }
  if (!context.mounted) return;
  final l = AppLocalizations.of(context);
  final allow = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.primerTitle),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.primerLater),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.primerAllow),
        ),
      ],
    ),
  );
  await flag.markDone();
  if (allow == true) {
    await permission.request();
    await ref.read(notificationsEnabledProvider.notifier).refresh();
  }
}
