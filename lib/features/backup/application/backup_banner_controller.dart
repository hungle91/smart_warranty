import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/backup.dart';
import '../domain/backup_reminder.dart';
import '../providers.dart';

final backupBannerProvider =
    AsyncNotifierProvider.autoDispose<BackupBannerController, bool>(
      BackupBannerController.new,
    );

class BackupBannerController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final settings = ref.watch(settingsStoreProvider);
    final stats = await ref.watch(backupReminderSourceProvider).liveItems();
    if (stats.items < backupBannerMinItems) return false;
    return shouldShowBackupBanner(
      items: stats.items,
      now: ref.read(clockProvider)(),
      lastBackupAt: _time(await settings.read(backupLastAtKey)),
      oldestItemAt: stats.oldest,
      dismissedAt: _time(await settings.read(backupBannerDismissedKey)),
    );
  }

  Future<void> dismiss() async {
    state = const AsyncData(false);
    await ref
        .read(settingsStoreProvider)
        .write(
          backupBannerDismissedKey,
          ref.read(clockProvider)().toUtc().toIso8601String(),
        );
  }

  static DateTime? _time(String? raw) =>
      raw == null ? null : DateTime.tryParse(raw);
}
