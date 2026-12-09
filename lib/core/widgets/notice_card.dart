import 'package:material_ui/material_ui.dart';

import '../../app/theme/phosphor_icons.dart';
import '../../app/theme/spacing.dart';
import '../../app/theme/status_colors.dart';
import 'app_icon_button.dart';

enum NoticeTone { primary, error, caution }

/// A system notice on a tinted container: icon, optional title, body, an
/// optional action under them and an optional dismiss button.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.icon,
    required this.body,
    this.title,
    this.tone = NoticeTone.primary,
    this.strong = false,
    this.action,
    this.onDismiss,
    this.dismissLabel,
  }) : assert(
         onDismiss == null || dismissLabel != null,
         'A dismiss button needs a label',
       );

  final IconData icon;
  final String body;
  final String? title;
  final NoticeTone tone;
  final bool strong;

  /// Shown under the text, start-aligned.
  final Widget? action;
  final VoidCallback? onDismiss;
  final String? dismissLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (fg, bg) = switch (tone) {
      NoticeTone.primary => (
        scheme.onPrimaryContainer,
        scheme.primaryContainer,
      ),
      NoticeTone.error => (scheme.onErrorContainer, scheme.errorContainer),
      NoticeTone.caution => (
        theme.extension<StatusColors>()!.expiringSoon.fg,
        theme.extension<StatusColors>()!.expiringSoon.bg,
      ),
    };
    final bodyStyle = theme.textTheme.bodyMedium!.copyWith(
      color: fg,
      fontWeight: strong ? FontWeight.w600 : null,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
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
                Icon(icon, color: fg),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null)
                        Text(
                          title!,
                          style: theme.textTheme.titleMedium!.copyWith(
                            color: fg,
                          ),
                        ),
                      Text(body, style: bodyStyle),
                    ],
                  ),
                ),
                if (onDismiss != null)
                  IconTheme.merge(
                    data: IconThemeData(color: fg),
                    child: AppIconButton(
                      label: dismissLabel!,
                      icon: AppIcons.x,
                      onPressed: onDismiss,
                    ),
                  ),
              ],
            ),
            if (action != null) ...[const SizedBox(height: Space.md), action!],
          ],
        ),
      ),
    );
  }
}
