import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../application/key_reset_notice.dart';

class KeyResetBanner extends ConsumerWidget {
  const KeyResetBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(keyResetNoticeProvider).value != true) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(top: Space.sm),
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.keyResetBannerTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: l.backupBannerDismiss,
                  icon: const Icon(AppIcons.x),
                  onPressed: ref.read(keyResetNoticeProvider.notifier).dismiss,
                ),
              ],
            ),
            Text(l.keyResetBannerBody),
            const SizedBox(height: Space.md),
            FilledButton.tonal(
              onPressed: () => context.push('/restore'),
              child: Text(l.restoreAction),
            ),
          ],
        ),
      ),
    );
  }
}
