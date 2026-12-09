import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../items/application/home_query.dart';
import '../../../core/utils/result.dart';
import '../../items/domain/dates.dart';
import '../../items/providers.dart';
import '../../warranty/providers.dart';
import '../domain/reminder_actions.dart';
import '../domain/reminder_board.dart';
import '../providers.dart';
import 'reminder_card.dart';

enum _Segment { upcoming, overdue, done }

class RemindersPage extends ConsumerStatefulWidget {
  const RemindersPage({super.key, this.itemId});

  /// Shows the reminders of this item only, as a page pushed over its detail.
  final String? itemId;

  @override
  ConsumerState<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends ConsumerState<RemindersPage> {
  _Segment _segment = _Segment.upcoming;
  final _scroll = ScrollController();
  final _offsets = <_Segment, double>{};

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // One scroll view keeps the segment bar mounted, and with it the focus of
  // a screen reader or keyboard; each segment still gets its own offset back.
  void _select(_Segment next) {
    if (next == _segment) return;
    _offsets[_segment] = _scroll.hasClients ? _scroll.offset : 0;
    setState(() => _segment = next);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(
        (_offsets[next] ?? 0).clamp(0, _scroll.position.maxScrollExtent),
      );
    });
  }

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
    final undo = await controller.markDone(entry.source);
    if (!mounted) return undo != null;
    if (undo == null) {
      _tellUser(l.errGeneric);
      return false;
    }
    final end = entry.source.warrantyEnd;
    final offset = end == null ? null : end - entry.reminder.dueDate;
    _tellUser(
      entry.isCustom || offset == null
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
    }, undo: () => controller.undo(result.undo));
    return true;
  }

  Widget _card(ReminderEntry entry, {required bool actionable}) {
    final entryItemId = entry.reminder.itemId;
    return ReminderCard(
      entry: entry,
      overdue: _segment == _Segment.overdue,
      highlighted: _segment == _Segment.upcoming && entry.dueToday,
      // On an item's own list the detail is the page below, one Back away.
      onTap: entryItemId == null || widget.itemId != null
          ? null
          : () => context.push('/item/$entryItemId'),
      onDone: actionable ? () => _done(entry) : null,
      onSnooze: actionable ? () => _snooze(entry) : null,
      onEdit: actionable && entry.isCustom
          ? () => context.push(
              '/reminder/${Uri.encodeComponent(entry.reminder.id)}/edit',
            )
          : null,
      onDelete: actionable && entry.isCustom ? () => _delete(entry) : null,
    );
  }

  Future<void> _delete(ReminderEntry entry) async {
    final l = AppLocalizations.of(context);
    final controller = ref.read(reminderControllerProvider);
    final reminder = entry.reminder;
    await controller.delete(reminder);
    if (!mounted) return;
    _tellUser(l.remDeletedSnack, undo: () => controller.restore(reminder));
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
    final all = async.value;
    final itemId = widget.itemId;
    final shown = all == null || itemId == null
        ? all
        : [
            for (final r in all)
              if (r.reminder.itemId == itemId) r,
          ];
    final notificationsOn = ref.watch(notificationsEnabledProvider);
    final board = shown == null
        ? null
        : buildReminderBoard(
            shown,
            today: toEpochDay(ref.watch(todayProvider)),
            firstDayOfWeek: MaterialLocalizations.of(context)
                .firstDayOfWeekIndex,
            expiringSoonDays: ref.watch(expiringSoonDaysProvider),
          );

    final largeText = textScaleAtLeast(context, 1.3);
    final List<Widget> bodySlivers;
    if (board == null) {
      bodySlivers = [
        SliverFillRemaining(
          hasScrollBody: false,
          child: async.hasError
              ? ErrorState(
                  onRetry: () => ref.invalidate(scheduledRemindersProvider),
                )
              : const Center(child: CircularProgressIndicator()),
        ),
      ];
    } else {
      final empty = switch (_segment) {
        _Segment.upcoming when board.upcoming.isEmpty => EmptyState(
          icon: AppIcons.bell,
          title: l.remEmptyUpcoming,
          description: l.remEmptyUpcomingBody,
        ),
        _Segment.overdue when board.overdue.isEmpty => EmptyState(
          icon: AppIcons.checkCircle,
          title: l.remEmptyOverdue,
          description: l.remEmptyOverdueBody,
        ),
        _Segment.done when board.done.isEmpty => EmptyState(
          icon: AppIcons.bell,
          title: l.remEmptyDone,
          description: l.remEmptyDoneBody,
        ),
        _ => null,
      };
      final cards = switch (_segment) {
        _Segment.upcoming => [
          for (final group in board.upcoming) ...[
            Padding(
              padding: const EdgeInsets.only(top: Space.md, bottom: Space.xs),
              child: Semantics(
                header: true,
                child: Text(
                  _groupTitle(l, group.group),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            for (final e in group.entries) _card(e, actionable: true),
          ],
        ],
        _Segment.overdue => [
          for (final e in board.overdue) _card(e, actionable: true),
        ],
        _Segment.done => [
          for (final e in board.done) _card(e, actionable: false),
        ],
      };
      bodySlivers = [
        if (empty != null)
          SliverFillRemaining(hasScrollBody: false, child: empty)
        else
          SliverPadding(
            padding: const EdgeInsets.all(Space.lg),
            sliver: SliverList(delegate: SliverChildListDelegate(cards)),
          ),
      ];
    }

    final add = IconButton.filledTonal(
      tooltip: l.remAdd,
      iconSize: 24,
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      style: IconButton.styleFrom(
        backgroundColor: theme.colorScheme.surfaceContainer,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      icon: const Icon(AppIcons.plus),
      onPressed: () => context.push(
        itemId == null
            ? '/reminder/new'
            : '/reminder/new?item=${Uri.encodeQueryComponent(itemId)}',
      ),
    );

    final segmentBar = ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: SizedBox(
          width: double.infinity,
          child: SegmentedButton<_Segment>(
            showSelectedIcon: false,
            direction: largeText ? Axis.vertical : Axis.horizontal,
            style: SegmentedButton.styleFrom(
              // The default pill clips the corners of stacked segments.
              shape: largeText
                  ? RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Radii.lg),
                    )
                  : null,
              side: BorderSide(color: theme.colorScheme.outline),
              selectedBackgroundColor: theme.colorScheme.primaryContainer,
              selectedForegroundColor: theme.colorScheme.onPrimaryContainer,
              foregroundColor: theme.colorScheme.onSurface,
              textStyle: theme.textTheme.labelLarge,
            ),
            segments: [
              ButtonSegment(
                value: _Segment.upcoming,
                label: Text(l.remSegUpcoming(board?.upcomingCount ?? 0)),
              ),
              ButtonSegment(
                value: _Segment.overdue,
                label: Text(l.remSegOverdue(board?.overdue.length ?? 0)),
              ),
              ButtonSegment(value: _Segment.done, label: Text(l.remSegDone)),
            ],
            selected: {_segment},
            onSelectionChanged: (s) => _select(s.first),
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: itemId == null
          ? null
          : AppBar(
              title: Text(
                all
                        ?.where((r) => r.reminder.itemId == itemId)
                        .firstOrNull
                        ?.itemName ??
                    switch (ref.watch(itemProvider(itemId)).value) {
                      Ok(:final value) => value.name,
                      _ => l.navReminders,
                    },
              ),
              actions: [
                add,
                const SizedBox(width: Space.xs),
              ],
            ),
      body: SafeArea(
        // In the tab the NavigationBar already keeps the list clear of the
        // system bar.
        bottom: itemId != null,
        // At large text a fixed title, segments and banner leave less room
        // than one card. The title and banner scroll away; the segments stay
        // pinned below 130% and, from there on, return on any scroll up.
        child: CustomScrollView(
          controller: _scroll,
          slivers: [
            if (itemId == null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    Space.lg,
                    Space.pageTop,
                    Space.lg,
                    0,
                  ),
                  child: Row(
                    // Keeps the title level with the other tabs' titles.
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          namesRoute: true,
                          child: Text(
                            l.navReminders,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                      ),
                      add,
                    ],
                  ),
                ),
              ),
            if (largeText)
              SliverFloatingHeader(
                animationStyle: AnimationStyle(
                  duration: motionDuration(context, Motion.base),
                  reverseDuration: motionDuration(context, Motion.base),
                  curve: Motion.curve,
                  reverseCurve: Motion.curve,
                ),
                child: segmentBar,
              )
            else
              PinnedHeaderSliver(child: segmentBar),
            if (!notificationsOn && (all?.isNotEmpty ?? false))
              SliverToBoxAdapter(
                child: _NotificationsOffBanner(
                  onEnable: ref
                      .read(notificationPermissionProvider)
                      .openSettings,
                ),
              ),
            ...bodySlivers,
          ],
        ),
      ),
    );
  }
}

class _NotificationsOffBanner extends StatelessWidget {
  const _NotificationsOffBanner({required this.onEnable});

  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = theme.extension<StatusColors>()!;
    final message = [
      ExcludeSemantics(
        child: Icon(AppIcons.warningCircle, color: status.expiringSoon.fg),
      ),
      const SizedBox(width: Space.sm),
      Expanded(
        child: Text(
          l.remBannerOff,
          style: TextStyle(color: status.expiringSoon.fg),
        ),
      ),
    ];
    final enable = TextButton(
      style: TextButton.styleFrom(
        foregroundColor: status.expiringSoon.fg,
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.underline,
        ),
      ),
      onPressed: onEnable,
      child: Text(l.remBannerEnable),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.lg,
        0,
        Space.lg,
        Space.sm,
      ),
      child: Material(
        color: status.expiringSoon.bg,
        borderRadius: BorderRadius.circular(Radii.lg),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.sm,
          ),
          child: textScaleAtLeast(context, 1.3)
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: message),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: enable,
                    ),
                  ],
                )
              : Row(children: [...message, enable]),
        ),
      ),
    );
  }
}
