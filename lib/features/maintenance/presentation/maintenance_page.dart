import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../calendar/providers.dart';
import '../../entitlements/providers.dart';
import '../../items/application/home_query.dart';
import '../../items/domain/dates.dart';
import '../../items/domain/item.dart';
import '../../items/presentation/item_detail_widgets.dart';
import '../../items/providers.dart';
import '../../reminders/domain/notification_plan.dart';
import '../../reminders/domain/reminder.dart';
import '../../reminders/domain/reminder_board.dart';
import '../../reminders/presentation/notification_primer.dart';
import '../../reminders/presentation/reminder_actions_mixin.dart';
import '../../reminders/presentation/reminder_card.dart';
import '../../reminders/providers.dart';
import '../domain/maintenance_task.dart';
import 'maintenance_text.dart';

/// An item's maintenance plans, with suggestions for its category (design
/// section 6.18).
class MaintenancePage extends ConsumerStatefulWidget {
  const MaintenancePage({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<MaintenancePage> createState() => _MaintenancePageState();
}

class _MaintenancePageState extends ConsumerState<MaintenancePage>
    with ReminderActions {
  bool _adding = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final watched = ref.watch(watchedItemProvider(widget.itemId));
    final reminders = ref.watch(scheduledRemindersProvider);
    final item = watched.value;
    final all = reminders.value;
    final Widget body;
    if (watched.hasError || reminders.hasError) {
      body = ErrorState(
        onRetry: () {
          ref.invalidate(watchedItemProvider(widget.itemId));
          ref.invalidate(scheduledRemindersProvider);
        },
      );
    } else if (!watched.hasValue || all == null) {
      body = const DelayedProgress();
    } else if (item == null) {
      body = DeadEndState(message: l.loadErrNotFound);
    } else {
      body = _list(l, item, all);
    }
    return Scaffold(
      appBar: AppBar(),
      body: body,
      bottomNavigationBar: item == null || all == null
          ? null
          : PrimaryBar(
              docked: true,
              label: l.maintAddOwn,
              saving: false,
              onPressed: _adding ? null : _addOwn,
            ),
    );
  }

  Widget _list(AppLocalizations l, Item item, List<ScheduledReminder> all) {
    final theme = Theme.of(context);
    final board = buildReminderBoard(
      [
        for (final r in all)
          if (r.reminder.itemId == item.id &&
              r.reminder.type == ReminderType.maintenance)
            r,
      ],
      today: toEpochDay(ref.watch(todayProvider)),
      firstDayOfWeek: MaterialLocalizations.of(context).firstDayOfWeekIndex,
    );
    final open = [
      ...board.overdue,
      for (final g in board.upcoming) ...g.entries,
    ];
    // shortcut: a renamed plan, or one made in another language, does not
    // hide its suggestion; store the task's key if users report doubles.
    final titles = {for (final e in open) e.reminder.title};
    final suggestions = [
      for (final t in maintenanceTasksOf(item.categoryId))
        if (!titles.contains(maintenanceTaskText(l, t))) t,
    ];
    if (open.isEmpty && suggestions.isEmpty) {
      return EmptyState(
        icon: AppIcons.calendarBlank,
        title: l.maintEmptyTitle,
        description: l.maintEmptyBody,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        Semantics(
          header: true,
          child: Text(l.maintTitle, style: theme.textTheme.titleLarge),
        ),
        const SizedBox(height: Space.xs),
        Text(item.name, style: theme.textTheme.bodyLarge),
        const SizedBox(height: Space.lg),
        for (final e in open)
          ReminderCard(
            key: ValueKey(e.reminder.id),
            entry: e,
            overdue: board.overdue.contains(e),
            highlighted: e.dueToday,
            onTap: () => editReminder(e),
            onDone: () => markReminderDone(e),
            onSnooze: () => snoozeReminder(e),
            onEdit: () => editReminder(e),
            onDelete: () => deleteReminder(e),
            onAddToCalendar: () => _addToCalendar(item, e),
          ),
        if (suggestions.isNotEmpty) ...[
          if (open.isNotEmpty) const SizedBox(height: Space.lg),
          Text(
            l.maintSuggestHint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Space.sm),
          DetailInfoCard(
            padding: EdgeInsets.zero,
            rows: [
              for (final t in suggestions)
                ListTile(
                  title: Text(maintenanceTaskText(l, t)),
                  subtitle: Text(l.remRepeatsEvery(t.days)),
                  trailing: TextButton(
                    onPressed: _adding ? null : () => _addTask(t),
                    child: Text(
                      l.maintAdd,
                      semanticsLabel:
                          '${l.maintAdd}: ${maintenanceTaskText(l, t)}',
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _addToCalendar(Item item, ReminderEntry plan) async {
    final l = AppLocalizations.of(context);
    try {
      await ref
          .read(addToCalendarProvider)
          .event(
            uid: plan.reminder.id,
            title: l.calendarTaskTitle(item.name, plan.reminder.title),
            day: fromEpochDay(plan.reminder.dueDate),
          );
    } on Object {
      if (mounted) tellUser(l.errGeneric);
    }
  }

  /// False when the Free limit applies and the user did not go Premium.
  Future<bool> _allowed() async {
    final gate = await ref.read(featureGateProvider)(
      const AddMaintenance(),
      itemId: widget.itemId,
    );
    if (gate is! Blocked) return true;
    return mounted && await openPaywall(context, gate.reason);
  }

  Future<void> _guarded(Future<void> Function() add) async {
    if (_adding) return;
    final l = AppLocalizations.of(context);
    setState(() => _adding = true);
    try {
      if (await _allowed() && mounted) await add();
    } on Object {
      if (mounted) tellUser(l.errGeneric);
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _addTask(MaintenanceTask task) => _guarded(() async {
    final l = AppLocalizations.of(context);
    final controller = ref.read(reminderControllerProvider);
    final saved = await controller.saveCustom(
      type: ReminderType.maintenance,
      itemId: widget.itemId,
      title: maintenanceTaskText(l, task),
      dueDay: toEpochDay(ref.read(todayProvider)) + task.days,
      timeOfDay: ref.read(reminderSettingsProvider).timeOfDay,
      repeatDays: task.days,
    );
    if (saved == null || !mounted) return;
    // Before the snack bar, so its Undo is not used up behind the dialog.
    await maybeShowReminderPrimer(context, ref);
    if (!mounted) return;
    tellUser(l.maintAdded(saved.title), undo: () => controller.delete(saved));
  });

  Future<void> _addOwn() => _guarded(
    () async => context.push(
      '/reminder/new?type=maintenance'
      '&item=${Uri.encodeQueryComponent(widget.itemId)}',
    ),
  );
}
