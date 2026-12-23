import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/motion.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/providers.dart';
import '../../reminders/presentation/next_reminder_text.dart';
import '../../reminders/presentation/notification_primer.dart';
import '../../reminders/providers.dart';
import '../domain/item.dart';

/// Attaches the files of a saved item, closes its form, then reports it. A new
/// item's form gives way to its detail page (design section 13.1), opened with
/// `?created=1` so that page celebrates it.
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
  BlockReason? limit;
  if (failedFiles > 0 && context.mounted) limit = await _fileLimit(ref, item);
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
  final path = '/item/${item.id}';
  var onItemPage = false;
  if (context.mounted) {
    if (isNew && router != null) {
      router.pushReplacement('$path?created=1', extra: item);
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
    // No View button when the item's own page is already showing.
    action: limit != null && router != null
        ? SnackBarAction(
            label: l.paywallCardAction,
            onPressed: () => router.push('/paywall?reason=${limit!.code}'),
          )
        : router == null || onItemPage
        ? null
        : SnackBarAction(
            label: l.notifActionView,
            onPressed: () => router.push(path),
          ),
  );
}

/// Why the item takes no more files, when the Free limit is the reason.
Future<BlockReason?> _fileLimit(WidgetRef ref, Item item) async {
  try {
    final failure = await ref.read(attachmentLimitCheckProvider)(
      item.id,
      AttachmentKind.receipt,
    );
    return failure is BlockedFailure ? failure.reason : null;
  } on Object {
    return null;
  }
}
