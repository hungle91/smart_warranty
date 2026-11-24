import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../application/backup_banner_controller.dart';

class BackupReminderBanner extends ConsumerWidget {
  const BackupReminderBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final show = ref.watch(backupBannerProvider);
    if (!show.hasValue || !show.requireValue) return const SizedBox.shrink();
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
                    l.backupBannerTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: l.backupBannerDismiss,
                  icon: const Icon(AppIcons.x),
                  onPressed: ref.read(backupBannerProvider.notifier).dismiss,
                ),
              ],
            ),
            Text(l.backupBannerBody),
            const SizedBox(height: Space.md),
            FilledButton.tonal(
              onPressed: () => context.push('/backup'),
              child: Text(l.backupBannerAction),
            ),
          ],
        ),
      ),
    );
  }
}
