import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/providers.dart';

String homeGreeting(AppLocalizations l, DateTime now) => switch (now.hour) {
  >= 5 && < 11 => l.homeGreetingMorning,
  >= 11 && < 13 => l.homeGreetingNoon,
  >= 13 && < 18 => l.homeGreetingAfternoon,
  _ => l.homeGreetingEvening,
};

class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    final now = ref.watch(clockProvider)();
    final date = l.homeDate(
      DateFormat.EEEE(tag).format(now),
      DateFormat.Md(tag).format(now),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.lg,
        Space.xl - Space.xs,
        Space.lg,
        Space.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    homeGreeting(l, now),
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          IconButton(
            tooltip: l.settingsTitle,
            style: IconButton.styleFrom(
              backgroundColor: theme.colorScheme.surfaceContainer,
              foregroundColor: theme.colorScheme.onSurface,
            ),
            icon: const Icon(AppIcons.slidersHorizontal),
            onPressed: () => context.go('/settings'),
          ),
        ],
      ),
    );
  }
}
