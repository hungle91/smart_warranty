import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/analytics/providers.dart';

class PrivacySection extends ConsumerWidget {
  const PrivacySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.lg,
            Space.lg,
            Space.lg,
            Space.xs,
          ),
          child: Semantics(
            header: true,
            child: Text(
              l.settingsPrivacySection,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
        SwitchListTile(
          secondary: const Icon(AppIcons.shieldCheck),
          title: Text(l.privacyShareTitle),
          value: ref.watch(analyticsOptInProvider),
          onChanged: ref.read(analyticsOptInProvider.notifier).set,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.sm),
          child: Text(
            '${l.privacySent}\n\n${l.privacyNotSent}',
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
