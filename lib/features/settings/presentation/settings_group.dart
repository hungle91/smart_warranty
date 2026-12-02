import 'package:material_ui/material_ui.dart';

import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';

const _rowHeight = 56.0;

/// A titled card of settings rows separated by dividers (design 12).
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            Space.xs,
            Space.xl,
            Space.xs,
            Space.sm,
          ),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        Material(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(Radii.lg),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in children.indexed) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: scheme.outlineVariant,
                  ),
                child,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// A row that opens something. [value] sits at the end and moves under the
/// title when both do not fit on one line.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.color,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;

  /// Replaces the caret; pass `SizedBox.shrink()` for none.
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;

  /// Icon and title color, for destructive rows.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final text = theme.textTheme;
    return Opacity(
      opacity: enabled ? 1 : 0.38,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          enabled: enabled,
          child: InkWell(
            onTap: enabled ? onTap : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _rowHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.lg,
                  vertical: Space.md,
                ),
                child: Row(
                  children: [
                    Icon(icon, color: color ?? scheme.primary),
                    const SizedBox(width: Space.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: Space.md,
                            children: [
                              Text(
                                title,
                                style: text.bodyLarge?.copyWith(
                                  color: color,
                                  fontWeight: color == null
                                      ? null
                                      : FontWeight.w600,
                                ),
                              ),
                              if (value != null)
                                Text(
                                  value!,
                                  style: text.bodyMedium?.copyWith(
                                    color: muted,
                                  ),
                                ),
                            ],
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              style: text.bodyMedium?.copyWith(color: muted),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: Space.sm),
                    trailing ??
                        Icon(AppIcons.caretRight, size: 20, color: muted),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? badge;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SwitchListTile(
      secondary: Icon(icon, color: theme.colorScheme.primary),
      title: badge == null
          ? Text(title, style: theme.textTheme.bodyLarge)
          : Wrap(
              spacing: Space.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(title, style: theme.textTheme.bodyLarge),
                badge!,
              ],
            ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
      value: value,
      onChanged: onChanged,
      contentPadding: const EdgeInsetsDirectional.only(
        start: Space.lg,
        end: Space.md,
      ),
      minTileHeight: _rowHeight,
    );
  }
}
