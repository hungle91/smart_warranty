import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/motion.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../domain/reminder_actions.dart';
import '../domain/reminder_board.dart';
import '../providers.dart';

/// What the buttons of a `ReminderCard` do, each with its Undo. On the page,
/// because a card is gone by the time its snack bar shows.
mixin ReminderActions<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  void tellUser(String message, {VoidCallback? undo}) {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final view = View.of(context);
    final direction = Directionality.of(context);
    showAppSnackBar(
      messenger,
      message,
      action: undo == null
          ? null
          : SnackBarAction(label: l.actionUndo, onPressed: undo),
    );
    SemanticsService.sendAnnouncement(
      view,
      undo == null ? message : '$message. ${l.actionUndo}',
      direction,
    );
  }

  Future<bool> markReminderDone(ReminderEntry entry) async {
    final l = AppLocalizations.of(context);
    final controller = ref.read(reminderControllerProvider);
    final undo = await controller.markDone(entry.source);
    if (undo != null) AppHaptics.select();
    if (!mounted) return undo != null;
    if (undo == null) {
      tellUser(l.errGeneric);
      return false;
    }
    final end = entry.source.warrantyEnd;
    final offset = end == null ? null : end - entry.reminder.dueDate;
    tellUser(
      entry.isUserMade || entry.hasOwnEnd || offset == null
          ? l.remDoneSnack
          : l.remDoneMilestoneSnack(
              offset <= 0
                  ? l.remOffsetOnDay
                  : l.remOffsetsValue(offset.toString()),
            ),
      undo: () => controller.undo(undo),
    );
    return true;
  }

  Future<bool> snoozeReminder(ReminderEntry entry) async {
    final l = AppLocalizations.of(context);
    final controller = ref.read(reminderControllerProvider);
    final result = await controller.snooze(entry.source);
    if (!mounted) return result != null;
    if (result == null) {
      tellUser(l.errGeneric);
      return false;
    }
    tellUser(switch (result.label) {
      SnoozeLabel.sevenDays => l.remSnoozedSevenDays,
      SnoozeLabel.untilLastDay => l.remSnoozedToLastDay,
    }, undo: () => controller.undo(result.undo));
    return true;
  }

  Future<void> deleteReminder(ReminderEntry entry) async {
    final l = AppLocalizations.of(context);
    final controller = ref.read(reminderControllerProvider);
    final reminder = entry.reminder;
    await controller.delete(reminder);
    if (!mounted) return;
    tellUser(l.remDeletedSnack, undo: () => controller.restore(reminder));
  }

  void editReminder(ReminderEntry entry) =>
      context.push('/reminder/${Uri.encodeComponent(entry.reminder.id)}/edit');
}
