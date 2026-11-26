import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
import '../../../core/utils/result.dart';

class StepProgress extends StatelessWidget {
  const StepProgress({
    super.key,
    required this.current,
    required this.total,
    required this.label,
  });

  final int current;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = '${l.onboardingPageOf(current, total)} · $label';
    return Semantics(
      label: text,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 1; i <= total; i++) ...[
                  if (i > 1) const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: i <= current
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 6),
          ExcludeSemantics(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum WarningTone { error, caution }

/// An error, or a caution in the amber of design-tokens.md 1.3.
class WarningCard extends StatelessWidget {
  const WarningCard({
    super.key,
    required this.text,
    this.tone = WarningTone.error,
    this.strong = false,
    this.action,
  });

  final String text;
  final WarningTone tone;
  final bool strong;

  /// Shown under the text, start-aligned.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (fg, bg, icon) = switch (tone) {
      WarningTone.error => (
        theme.colorScheme.onErrorContainer,
        theme.colorScheme.errorContainer,
        AppIcons.warningCircle,
      ),
      WarningTone.caution => (
        theme.extension<StatusColors>()!.expiringSoon.fg,
        theme.extension<StatusColors>()!.expiringSoon.bg,
        AppIcons.warning,
      ),
    };
    return _Banner(
      icon: icon,
      text: text,
      fg: fg,
      bg: bg,
      strong: strong,
      action: action,
    );
  }
}

/// A calm tip on the primary container.
class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Banner(
      icon: icon,
      text: text,
      fg: scheme.onPrimaryContainer,
      bg: scheme.primaryContainer,
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.text,
    required this.fg,
    required this.bg,
    this.strong = false,
    this.action,
  });

  final IconData icon;
  final String text;
  final Color fg;
  final Color bg;
  final bool strong;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: fg, fontWeight: strong ? FontWeight.w600 : null);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: fg),
                const SizedBox(width: Space.md),
                Expanded(child: Text(text, style: style)),
              ],
            ),
            if (action != null) ...[const SizedBox(height: Space.md), action!],
          ],
        ),
      ),
    );
  }
}

/// Units stay Latin (KB/MB/GB are universal); the number follows [locale].
String formatSize(int bytes, [String? locale]) {
  const mb = 1024 * 1024;
  if (bytes >= 1024 * mb) {
    final gb = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 1,
    ).format(bytes / (1024 * mb));
    return '$gb GB';
  }
  if (bytes >= mb) return '${(bytes / mb).round()} MB';
  return '${(bytes / 1024).ceil()} KB';
}

bool isStorageFull(AppFailure? f) => f is StorageFullFailure;

/// "Today", "N days ago" or "Never", counted in calendar days.
String backupAgeText(AppLocalizations l, DateTime? last, DateTime now) {
  if (last == null) return l.backupLastNever;
  DateTime day(DateTime t) {
    final local = t.toLocal();
    return DateTime.utc(local.year, local.month, local.day);
  }

  final days = day(now).difference(day(last)).inDays;
  return days <= 0 ? l.backupLastToday : l.backupLastDaysAgo(days);
}
