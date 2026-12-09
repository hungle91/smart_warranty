import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/widgets/notice_card.dart';
import '../application/key_reset_notice.dart';

class KeyResetBanner extends ConsumerWidget {
  const KeyResetBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(keyResetNoticeProvider).value != true) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Space.sm),
      child: NoticeCard(
        icon: AppIcons.lock,
        tone: NoticeTone.error,
        title: l.keyResetBannerTitle,
        body: l.keyResetBannerBody,
        dismissLabel: l.backupBannerDismiss,
        onDismiss: ref.read(keyResetNoticeProvider.notifier).dismiss,
        action: FilledButton.tonal(
          onPressed: () => context.push('/restore'),
          child: Text(l.restoreAction),
        ),
      ),
    );
  }
}
