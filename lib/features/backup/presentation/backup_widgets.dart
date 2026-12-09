import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/notice_card.dart';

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
    final (noticeTone, icon) = switch (tone) {
      WarningTone.error => (NoticeTone.error, AppIcons.warningCircle),
      WarningTone.caution => (NoticeTone.caution, AppIcons.warning),
    };
    return NoticeCard(
      icon: icon,
      tone: noticeTone,
      body: text,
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
  Widget build(BuildContext context) => NoticeCard(icon: icon, body: text);
}

/// The success screen of a wizard. A live region, so a screen reader reads it
/// when the wizard arrives here.
class ResultHero extends StatelessWidget {
  const ResultHero({
    super.key,
    required this.title,
    this.body,
    this.children = const [],
  });

  final String title;
  final String? body;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ok = theme.extension<StatusColors>()!.active;
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: Space.md),
          Center(
            child: ExcludeSemantics(
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(color: ok.bg, shape: BoxShape.circle),
                child: Icon(AppIcons.check, size: 44, color: ok.fg),
              ),
            ),
          ),
          const SizedBox(height: Space.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          if (body != null) ...[
            const SizedBox(height: Space.sm),
            Text(
              body!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          ...children,
        ],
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
