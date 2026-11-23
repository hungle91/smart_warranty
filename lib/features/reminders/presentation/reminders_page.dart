import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../items/application/home_query.dart';
import '../../items/domain/dates.dart';
import '../domain/reminder_actions.dart';
import '../domain/reminder_board.dart';
import '../providers.dart';
import 'reminder_card.dart';

enum _Segment { upcoming, overdue, done }

class RemindersPage extends ConsumerStatefulWidget {
  const RemindersPage({super.key});

  @override
  ConsumerState<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends ConsumerState<RemindersPage> {
  _Segment _segment = _Segment.upcoming;

  void _tellUser(String message, {VoidCallback? undo}) {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final view = View.of(context);
    final direction = Directionality.of(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 5),
          persist: false,
          action: undo == null
              ? null
              : SnackBarAction(label: l.actionUndo, onPressed: undo),
        ),
      );
    SemanticsService.sendAnnouncement(
      view,
      undo == null ? message : '$message. ${l.actionUndo}',
      direction,
    );
  }

  Future<bool> _done(ReminderEntry entry) async {
    final l = AppLocalizations.of(context);
    final controller = ref.read(reminderControllerProvider);
    final previous = await controller.markDone(entry.source);
    if (!mounted) return previous != null;
    if (previous == null) {
      _tellUser(l.errGeneric);
      return false;
    }
    _tellUser(l.remDoneSnack, undo: () => controller.undo(previous));
    return true;
  }

  Future<bool> _snooze(ReminderEntry entry) async {
    final l = AppLocalizations.of(context);
    final controller = ref.read(reminderControllerProvider);
    final result = await controller.snooze(entry.source);
    if (!mounted) return result != null;
    if (result == null) {
      _tellUser(l.errGeneric);
      return false;
    }
    _tellUser(switch (result.label) {
      SnoozeLabel.sevenDays => l.remSnoozedSevenDays,
      SnoozeLabel.untilLastDay => l.remSnoozedToLastDay,
    }, undo: () => controller.undo(result.previous));
    return true;
  }

  Widget _card(ReminderEntry entry, {required bool actionable}) {
    final itemId = entry.reminder.itemId;
    return ReminderCard(
      entry: entry,
      overdue: _segment == _Segment.overdue,
      onTap: () {
        if (itemId != null) context.push('/item/$itemId');
      },
      onDone: actionable ? () => _done(entry) : null,
      onSnooze: actionable ? () => _snooze(entry) : null,
    );
  }

  String _groupTitle(AppLocalizations l, ReminderGroup group) =>
      switch (group) {
        ReminderGroup.today => l.remGroupToday,
        ReminderGroup.thisWeek => l.remGroupThisWeek,
        ReminderGroup.thisMonth => l.remGroupThisMonth,
        ReminderGroup.later => l.remGroupLater,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final async = ref.watch(scheduledRemindersProvider);
    final board = async.value == null
        ? null
        : buildReminderBoard(
            async.value!,
            today: toEpochDay(ref.watch(todayProvider)),
            firstDayOfWeek: MaterialLocalizations.of(context)
                .firstDayOfWeekIndex,
          );

    Widget body;
    if (board == null) {
      body = async.hasError
          ? Center(child: Text(l.errGeneric))
          : const Center(child: CircularProgressIndicator());
    } else {
      body = switch (_segment) {
        _Segment.upcoming =>
          board.upcoming.isEmpty
              ? EmptyState(icon: AppIcons.bell, title: l.remEmptyUpcoming)
              : ListView(
                  padding: const EdgeInsets.all(Space.lg),
                  children: [
                    for (final group in board.upcoming) ...[
                      Padding(
                        padding: const EdgeInsets.only(
                          top: Space.md,
                          bottom: Space.xs,
                        ),
                        child: Semantics(
                          header: true,
                          child: Text(
                            _groupTitle(l, group.group),
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                      ),
                      for (final e in group.entries) _card(e, actionable: true),
                    ],
                  ],
                ),
        _Segment.overdue =>
          board.overdue.isEmpty
              ? EmptyState(icon: AppIcons.checkCircle, title: l.remEmptyOverdue)
              : ListView(
                  padding: const EdgeInsets.all(Space.lg),
                  children: [
                    for (final e in board.overdue) _card(e, actionable: true),
                  ],
                ),
        _Segment.done =>
          board.done.isEmpty
              ? EmptyState(icon: AppIcons.bell, title: l.remEmptyDone)
              : ListView(
                  padding: const EdgeInsets.all(Space.lg),
                  children: [
                    for (final e in board.done) _card(e, actionable: false),
                  ],
                ),
      };
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.navReminders)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.lg,
              Space.sm,
              Space.lg,
              Space.sm,
            ),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<_Segment>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _Segment.upcoming,
                    label: Text(l.remSegUpcoming(board?.upcomingCount ?? 0)),
                  ),
                  ButtonSegment(
                    value: _Segment.overdue,
                    label: Text(l.remSegOverdue(board?.overdue.length ?? 0)),
                  ),
                  ButtonSegment(
                    value: _Segment.done,
                    label: Text(l.remSegDone),
                  ),
                ],
                selected: {_segment},
                onSelectionChanged: (s) => setState(() => _segment = s.first),
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
