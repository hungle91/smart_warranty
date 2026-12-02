import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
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
      child: Column(
        // Stretch keeps the text at the start; a shrunk column gets centred.
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
    );
  }
}
