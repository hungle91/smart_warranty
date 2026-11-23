import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../items/domain/dates.dart';
import '../domain/reminder_actions.dart';
import '../domain/reminder_board.dart';

String snoozeLabelText(AppLocalizations l, SnoozeLabel label) =>
    switch (label) {
      SnoozeLabel.sevenDays => l.notifActionSnoozeSevenDays,
      SnoozeLabel.untilLastDay => l.notifActionSnoozeToLastDay,
    };

class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.entry,
    required this.overdue,
    required this.onTap,
    this.onDone,
    this.onSnooze,
    this.onEdit,
    this.onDelete,
  });

  final ReminderEntry entry;
  final bool overdue;
  final VoidCallback onTap;

  /// Null on a card that is only shown, such as one in the Done list.
  final Future<bool> Function()? onDone;
  final Future<bool> Function()? onSnooze;

  /// Only a custom reminder that is still open can be edited or deleted.
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final name = entry.source.itemName;
    final title = entry.isCustom
        ? entry.reminder.title
        : entry.daysLeft < 0
        ? l.remTitleEnded(name)
        : entry.daysLeft == 0
        ? l.remTitleToday(name)
        : l.remTitleDays(name, entry.daysLeft);
    final end = entry.source.warrantyEnd;
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(
        hour: entry.reminder.timeOfDay ~/ 60,
        minute: entry.reminder.timeOfDay % 60,
      ),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final endText = end == null
        ? null
        : l.remEndsOn(
            '${DateFormat.EEEE(locale).format(fromEpochDay(end))}, '
            '${DateFormat.Md(locale).format(fromEpochDay(end))}',
          );
    final snoozeLabel = entry.snoozeLabel;
    final done = onDone;
    final snooze = onSnooze;

    final card = Card(
      margin: const EdgeInsets.symmetric(vertical: Space.xs),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      overdue ? AppIcons.warningCircle : AppIcons.bell,
                      color: overdue
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: Space.xs),
                        Text(
                          entry.isCustom
                              ? [
                                  name,
                                  '${DateFormat.EEEE(locale).format(fromEpochDay(entry.fireDay))}, '
                                      '${DateFormat.Md(locale).format(fromEpochDay(entry.fireDay))}',
                                  time,
                                  if (entry.reminder.repeatDays > 0)
                                    l.remRepeatsEvery(
                                      entry.reminder.repeatDays,
                                    ),
                                ].join(' · ')
                              : [?endText, time].join(' · '),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onEdit != null && onDelete != null)
                    PopupMenuButton<bool>(
                      icon: const Icon(AppIcons.dotsThreeVertical),
                      onSelected: (edit) => edit ? onEdit!() : onDelete!(),
                      itemBuilder: (context) => [
                        PopupMenuItem(value: true, child: Text(l.actionEdit)),
                        PopupMenuItem(
                          value: false,
                          child: Text(
                            l.actionDelete,
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              if (done != null && snooze != null) ...[
                const SizedBox(height: Space.md),
                Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.sm,
                  children: [
                    FilledButton.tonal(
                      onPressed: done,
                      child: Text(l.remActionDone),
                    ),
                    if (snoozeLabel != null)
                      OutlinedButton(
                        onPressed: snooze,
                        child: Text(snoozeLabelText(l, snoozeLabel)),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (done == null || snooze == null) return card;
    return Dismissible(
      key: ValueKey(entry.reminder.id),
      direction: entry.canSnooze
          ? DismissDirection.horizontal
          : DismissDirection.startToEnd,
      confirmDismiss: (direction) async {
        await (direction == DismissDirection.startToEnd ? done() : snooze());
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
              color: theme.colorScheme.secondaryContainer,
              onColor: theme.colorScheme.onSecondaryContainer,
            ),
      child: card,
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
        borderRadius: BorderRadius.circular(Radii.md),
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
