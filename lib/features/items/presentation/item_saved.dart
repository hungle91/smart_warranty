import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../reminders/presentation/next_reminder_text.dart';
import '../../reminders/presentation/notification_primer.dart';
import '../../reminders/providers.dart';
import '../domain/item.dart';

/// Attaches the files of a saved item, closes its form, then reports it.
/// Everything the report needs is taken before the first await, so it still
/// shows if the form is gone by then.
Future<void> finishItemSave(
  BuildContext context,
  WidgetRef ref,
  Item item, {
  required Future<int> Function() attach,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final router = GoRouter.maybeOf(context);
  final failedFiles = await attach();
  String? next;
  if (context.mounted) {
    HapticFeedback.mediumImpact();
    await maybeShowNotificationPrimer(context, ref, item);
  }
  if (context.mounted) {
    next = await nextReminderText(context, ref, () async {
      final stored = await ref
          .read(reminderStoreProvider)
          .watchReminders()
          .first;
      return [
        for (final r in stored)
          if (r.reminder.itemId == item.id) r.reminder,
      ];
    });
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
