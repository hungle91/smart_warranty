import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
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

class ReminderCard extends StatelessWidget {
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
  });

  final ReminderEntry entry;
  final bool overdue;

  /// Due today, so its notification is one the badge counts.
  final bool highlighted;
  final VoidCallback? onTap;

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
    final status = theme.extension<StatusColors>()!;
    final locale = Localizations.localeOf(context).toString();
    final name = entry.source.itemName;
    final title = entry.isCustom ? entry.reminder.title : name;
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
    final tone = !entry.isCustom && warranty?.status == WarrantyStatus.expired
        ? status.expired
        : !entry.isCustom && warranty?.status == WarrantyStatus.expiringSoon
        ? status.expiringSoon
        : StatusTone(
            theme.colorScheme.onPrimaryContainer,
            theme.colorScheme.primaryContainer,
          );
    final laterText = entry.laterDays.isEmpty || isComfort(context)
        ? null
        : l.remNextDates(entry.laterDays.map(formatDay).join(' · '));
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
        border: highlighted
            ? Border.all(color: theme.colorScheme.primary, width: 1.5)
            : null,
        boxShadow: theme.brightness == Brightness.dark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0F0F172A),
                  offset: Offset(0, 1),
                  blurRadius: 2,
                ),
                BoxShadow(
                  color: Color(0x0F0F172A),
                  offset: Offset(0, 2),
                  blurRadius: 8,
                ),
              ],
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
                          borderRadius: BorderRadius.circular(10),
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
                          if (entry.isCustom)
                            Text(
                              [
                                name,
                                formatDay(entry.fireDay),
                                time,
                                if (entry.reminder.repeatDays > 0)
                                  l.remRepeatsEvery(entry.reminder.repeatDays),
                              ].join(' · '),
                              style: secondary,
                            )
                          else
                            for (final (i, line) in [
                              ?warrantyText,
                              ?fireText,
                              ?laterText,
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
                      PopupMenuButton<bool>(
                        tooltip: l.menuActionsFor(title),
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
                  Row(
                    children: [
                      Expanded(
                        child: highlighted
                            ? FilledButton(
                                onPressed: done,
                                child: Text(l.remActionDone),
                              )
                            : FilledButton.tonal(
                                onPressed: done,
                                child: Text(l.remActionDone),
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
    return Dismissible(
      key: ValueKey(entry.reminder.id),
      direction: entry.canSnooze
          ? DismissDirection.horizontal
          : DismissDirection.startToEnd,
      // Above the 0.4 default so a diagonal scroll does not fire an action.
      dismissThresholds: const {
        DismissDirection.startToEnd: 0.6,
        DismissDirection.endToStart: 0.6,
      },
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
