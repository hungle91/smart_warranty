import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/widgets/notice_card.dart';
import '../application/backup_banner_controller.dart';

class BackupReminderBanner extends ConsumerWidget {
  const BackupReminderBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final show = ref.watch(backupBannerProvider);
    if (!show.hasValue || !show.requireValue) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Space.sm),
      child: NoticeCard(
        icon: AppIcons.cloudArrowUp,
        title: l.backupBannerTitle,
        body: l.backupBannerBody,
        dismissLabel: l.backupBannerDismiss,
        onDismiss: ref.read(backupBannerProvider.notifier).dismiss,
        action: FilledButton.tonal(
          onPressed: () => context.push('/backup'),
          child: Text(l.backupBannerAction),
        ),
      ),
    );
  }
}
