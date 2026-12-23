import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../items/domain/coverage.dart';
import '../../items/domain/item.dart';
import '../providers.dart';

/// Explains why reminders need notifications, once, right after the first
/// item with a warranty or a return window is saved, then shows the system prompt if the user
/// agrees. Never asked when the app opens.
Future<void> maybeShowNotificationPrimer(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  final settings = ref.read(reminderSettingsProvider);
  final dated =
      item.coverageEnd != null ||
      item.coverages.any((c) => c.kind == CoverageKind.returnWindow);
  if (!dated ||
      !item.remindersEnabled ||
      !settings.enabled ||
      ref.read(notificationPrimerProvider)) {
    return;
  }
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
      content: Text(l.primerBody),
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
