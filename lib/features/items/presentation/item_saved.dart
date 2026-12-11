import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/motion.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../reminders/presentation/next_reminder_text.dart';
import '../../reminders/presentation/notification_primer.dart';
import '../../reminders/providers.dart';
import '../domain/item.dart';
import '../providers.dart';

/// Told to the detail page [finishItemSave] opens, as `?created=<name>`: a new
/// item's status pops, and the only live item also gets confetti.
enum ItemCreated {
  item,
  first;

  static ItemCreated? fromQuery(String? value) => values.asNameMap()[value];
}

/// Attaches the files of a saved item, closes its form, then reports it. A new
/// item's form gives way to its detail page (design section 13.1).
/// Everything the report needs is taken before the first await, so it still
/// shows if the form is gone by then.
Future<void> finishItemSave(
  BuildContext context,
  WidgetRef ref,
  Item item, {
  required bool isNew,
  required Future<int> Function() attach,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final router = GoRouter.maybeOf(context);
  final failedFiles = await attach();
  String? next;
  if (context.mounted) {
    if (failedFiles == 0) AppHaptics.success();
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
  ItemCreated? created;
  if (isNew && context.mounted) {
    // The item is saved: a failed count only skips the confetti.
    final live = await ref
        .read(itemRepositoryProvider)
        .countLive()
        .catchError((Object _) => 0);
    created = live == 1 ? ItemCreated.first : ItemCreated.item;
  }
  final path = '/item/${item.id}';
  var onItemPage = false;
  if (context.mounted) {
    if (created != null && router != null) {
      router.pushReplacement('$path?created=${created.name}', extra: item);
      onItemPage = true;
    } else {
      navigator.pop();
      onItemPage = router?.state.uri.path == path;
    }
  }
  showSavedSnackBar(
    messenger,
    [
      l.savedNamed(item.name),
      next,
      if (failedFiles > 0) l.attachPartialFail(failedFiles),
    ],
    // No button when the item's own page is already showing.
    action: router == null || onItemPage
        ? null
        : SnackBarAction(
            label: l.notifActionView,
            onPressed: () => router.push(path),
          ),
  );
}
