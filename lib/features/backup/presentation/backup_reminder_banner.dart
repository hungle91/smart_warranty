import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/notice_card.dart';
import '../application/auto_backup_controller.dart';
import '../application/backup_banner_controller.dart';
import '../domain/auto_backup.dart';
import '../domain/backup_folder.dart';
import 'auto_backup_page.dart';

/// What Home says about backups: that automatic ones stand still, or else
/// that it is time to make one.
class BackupReminderBanner extends ConsumerWidget {
  const BackupReminderBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final auto = ref.watch(autoBackupProvider).value;
    final halt = auto?.haltAt(ref.watch(clockProvider)());
    // An ended Premium is told on the page only: here the reminder to back
    // up by hand comes back by itself.
    if (halt != null && halt != AutoBackupHalt.noPremium) {
      final paused = halt == AutoBackupHalt.paused;
      return Padding(
        padding: const EdgeInsets.only(top: Space.sm),
        child: NoticeCard(
          icon: paused ? AppIcons.warning : AppIcons.warningCircle,
          tone: paused ? NoticeTone.caution : NoticeTone.error,
          title: paused ? l.autoBackupPausedTitle : l.notifAutoBackupTitle,
          body: l.autoBackupNoticeBody,
          action: FilledButton.tonal(
            // The page is on another tab.
            onPressed: () => context.go(autoBackupPath),
            child: Text(l.notifActionView),
          ),
        ),
      );
    }
    final show = ref.watch(backupBannerProvider);
    if (!show.hasValue || !show.requireValue) return const SizedBox.shrink();
    final onThisPhone =
        auto != null &&
        auto.config.enabled &&
        auto.config.folder?.place == BackupPlace.device;
    return Padding(
      padding: const EdgeInsets.only(top: Space.sm),
      child: NoticeCard(
        icon: AppIcons.cloudArrowUp,
        title: l.backupBannerTitle,
        body: onThisPhone ? l.backupBannerBodyOnDevice : l.backupBannerBody,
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
