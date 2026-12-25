import 'package:flutter/services.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/shadows.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/destructive.dart';
import '../../../core/widgets/toggle_icon.dart';
import '../../items/domain/dates.dart';
import '../../warranty/domain/remaining_time.dart';
import '../../warranty/domain/warranty_status.dart';
import '../../warranty/presentation/remaining_text.dart';
import '../domain/reminder.dart';
import '../domain/reminder_actions.dart';
import '../domain/reminder_board.dart';

String snoozeLabelText(AppLocalizations l, SnoozeLabel label) =>
    switch (label) {
      SnoozeLabel.sevenDays => l.notifActionSnoozeSevenDays,
      SnoozeLabel.untilLastDay => l.notifActionSnoozeToLastDay,
    };

class ReminderCard extends StatefulWidget {
  const ReminderCard({
    super.key,
    required this.entry,
    required this.overdue,
    this.highlighted = false,
    this.onTap,
    this.onDone,
    this.onSnooze,
    this.onEdit,
    this.onDelete,
    this.onAddToCalendar,
  });

  final ReminderEntry entry;
  final bool overdue;

  /// Due today in Upcoming: tints the card. Done is filled on a highlighted
  /// or overdue card.
  final bool highlighted;
  final VoidCallback? onTap;

  /// Null on a card that is only shown, such as one in the Done list.
  final Future<bool> Function()? onDone;
  final Future<bool> Function()? onSnooze;

  /// Only a reminder the user made that is still open can be edited or deleted.
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onAddToCalendar;

  @override
  State<ReminderCard> createState() => _ReminderCardState();
}

class _ReminderCardState extends State<ReminderCard>
    with SingleTickerProviderStateMixin {
  late final _exit = AnimationController(vsync: this);
  late final _exitCurve = CurvedAnimation(
    parent: _exit,
    curve: Motion.exitCurve,
  );

  bool _leaving = false;
  bool _marking = false;
  bool _settled = false;

  @override
  void didUpdateWidget(ReminderCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_settled && widget.entry.reminder != oldWidget.entry.reminder) {
      _exit.value = 0;
      _leaving = _settled = false;
    }
  }

  @override
  void dispose() {
    _exitCurve.dispose();
    _exit.dispose();
    super.dispose();
  }

  /// Ticks, lets the card leave, then marks it done; a failure brings the
  /// card back. The list drops it once the reminder is done.
  Future<bool> _pressDone() async {
    if (_leaving || _marking) return false;
    setState(() => _leaving = true);
    await Future<void>.delayed(motionDuration(context, Motion.fast));
    if (!mounted) return false;
    _exit.duration = motionDuration(context, Motion.exit);
    await _exit.forward();
    if (!mounted) return false;
    final ok = await _markDone();
    if (!mounted) return ok;
    if (ok) {
      _settled = true;
    } else {
      _exit.value = 0;
      setState(() => _leaving = false);
    }
    return ok;
  }

  /// The button and a swipe share this, so one reminder is marked once.
  Future<bool> _markDone() async {
    if (_marking) return false;
    _marking = true;
    try {
      return await widget.onDone!();
    } finally {
      _marking = false;
    }
  }

  Widget _leaves(BuildContext context, Widget child) {
    if (reduceMotion(context)) {
      return FadeTransition(opacity: ReverseAnimation(_exit), child: child);
    }
    final end = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    return SizeTransition(
      sizeFactor: ReverseAnimation(_exitCurve),
      alignment: Alignment.topCenter,
      child: SlideTransition(
        position: Tween(
          begin: Offset.zero,
          end: Offset(end, 0),
        ).animate(_exitCurve),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ReminderCard(
      :entry,
      :overdue,
      :highlighted,
      :onTap,
      :onDone,
      :onSnooze,
      :onEdit,
      :onDelete,
      :onAddToCalendar,
    ) = widget;
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = theme.extension<StatusColors>()!;
    final locale = Localizations.localeOf(context).toString();
    final name = entry.source.itemName;
    final title = entry.isUserMade ? entry.reminder.title : name;
    final warranty = entry.warranty;
    String formatDate(DateTime d) => DateFormat.yMd(locale).format(d);
    String formatDay(int epochDay) => formatDate(fromEpochDay(epochDay));
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(
        hour: entry.reminder.timeOfDay ~/ 60,
        minute: entry.reminder.timeOfDay % 60,
      ),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final warrantyText = warranty?.end == null
        ? null
        : entry.isReturn
        ? '${l.coverageKindReturn} · '
              '${l.coverageUntil(formatDate(warranty!.end!))}'
        : entry.isRepair
        ? l.repairWarrantyUntil(formatDate(warranty!.end!))
        : '${remainingText(l, remainingTimeOf(warranty!))} · '
              '${l.remExpiresOn(formatDate(warranty.end!))}';
    final fireText = entry.reminder.status == ReminderStatus.done
        ? null
        : overdue
        ? l.remLastAt(formatDay(entry.fireDay), time)
        : l.remNextAt(formatDay(entry.fireDay), time);
    final snoozeLabel = entry.snoozeLabel;
    final done = onDone;
    final snooze = onSnooze;

    // Overdue shows through the icon and "Reminded" line; color is the warranty.
    final tone = !entry.isUserMade && warranty?.status == WarrantyStatus.expired
        ? status.expired
        : !entry.isUserMade && warranty?.status == WarrantyStatus.expiringSoon
        ? status.expiringSoon
        : StatusTone(
            theme.colorScheme.onPrimaryContainer,
            theme.colorScheme.primaryContainer,
          );
    final laterText = entry.laterDays.isEmpty || isComfort(context)
        ? null
        : l.remNextDates(entry.laterDays.map(formatDay).join(' · '));
    final doneLabel = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ToggleIcon(_leaving ? AppIcons.checkCircle : AppIcons.circle),
        const SizedBox(width: Space.sm),
        Flexible(child: Text(l.remActionDone)),
      ],
    );
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final card = Container(
      margin: const EdgeInsets.symmetric(vertical: Space.xs),
      decoration: BoxDecoration(
        color: highlighted
            ? Color.alphaBlend(
                theme.colorScheme.primary.withValues(alpha: 0.08),
                theme.colorScheme.surfaceContainerLowest,
              )
            : theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(Radii.lg),
        boxShadow: Shadows.e1Of(context),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.lg,
              vertical: Space.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: tone.bg,
                          borderRadius: BorderRadius.circular(Radii.md),
                        ),
                        child: Icon(
                          overdue ? AppIcons.warningCircle : AppIcons.clock,
                          size: 20,
                          color: tone.fg,
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: theme.textTheme.titleMedium),
                          const SizedBox(height: Space.xs),
                          for (final (i, line) in [
                            if (entry.isUserMade) ...[
                              name,
                              fireText ?? '${formatDay(entry.fireDay)} · $time',
                              if (entry.reminder.repeatDays > 0)
                                l.remRepeatsEvery(entry.reminder.repeatDays),
                            ] else ...[
                              ?warrantyText,
                              ?fireText,
                              ?laterText,
                            ],
                          ].indexed)
                            Padding(
                              padding: EdgeInsets.only(
                                top: i == 0 ? 0 : Space.xs,
                              ),
                              child: Text(line, style: secondary),
                            ),
                        ],
                      ),
                    ),
                    if (onEdit != null && onDelete != null)
                      AppMenuButton<VoidCallback>(
                        label: l.menuActionsFor(title),
                        onSelected: (action) => action(),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: onEdit,
                            child: Text(l.actionEdit),
                          ),
                          if (onAddToCalendar != null)
                            PopupMenuItem(
                              value: onAddToCalendar,
                              child: Text(l.calendarAdd),
                            ),
                          PopupMenuItem(
                            value: onDelete,
                            child: DestructiveMenuLabel(l.actionDelete),
                          ),
                        ],
                      ),
                  ],
                ),
                if (done != null && snooze != null) ...[
                  const SizedBox(height: Space.md),
                  Row(
                    children: [
                      Expanded(
                        child: highlighted || overdue
                            ? FilledButton(
                                onPressed: _pressDone,
                                child: doneLabel,
                              )
                            : FilledButton.tonal(
                                onPressed: _pressDone,
                                child: doneLabel,
                              ),
                      ),
                      if (snoozeLabel != null) ...[
                        const SizedBox(width: Space.sm),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: snooze,
                            child: Text(
                              snoozeLabelText(l, snoozeLabel),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (done == null || snooze == null) return card;
    return _leaves(
      context,
      Dismissible(
        key: ValueKey(entry.reminder.id),
        direction: entry.canSnooze
            ? DismissDirection.horizontal
            : DismissDirection.startToEnd,
        // Above the 0.4 default so a diagonal scroll does not fire an action.
        dismissThresholds: const {
          DismissDirection.startToEnd: 0.6,
          DismissDirection.endToStart: 0.6,
        },
        onUpdate: (d) {
          if (d.reached && !d.previousReached) HapticFeedback.selectionClick();
        },
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            if (!_leaving) await _markDone();
          } else {
            await snooze();
          }
          return false;
        },
        background: _SwipeBackground(
          icon: AppIcons.checkCircle,
          label: l.remActionDone,
          alignment: AlignmentDirectional.centerStart,
          color: theme.colorScheme.primaryContainer,
          onColor: theme.colorScheme.onPrimaryContainer,
        ),
        secondaryBackground: snoozeLabel == null
            ? null
            : _SwipeBackground(
                icon: AppIcons.calendarBlank,
                label: snoozeLabelText(l, snoozeLabel),
                alignment: AlignmentDirectional.centerEnd,
                color: theme.colorScheme.surfaceContainerHighest,
                onColor: theme.colorScheme.onSurface,
              ),
        child: card,
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.icon,
    required this.label,
    required this.alignment,
    required this.color,
    required this.onColor,
  });

  final IconData icon;
  final String label;
  final AlignmentGeometry alignment;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: Space.xs),
      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      alignment: alignment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: onColor),
          const SizedBox(width: Space.sm),
          Text(label, style: TextStyle(color: onColor)),
        ],
      ),
    ),
  );
}
