const backupBannerMinItems = 5;
const backupBannerInterval = Duration(days: 30);
const backupBannerDismissedKey = 'backup_banner_dismissed_at';

/// [oldestItemAt] stands in for the last backup when there never was one, so
/// someone who just started is not nagged on day one.
bool shouldShowBackupBanner({
  required int items,
  required DateTime now,
  DateTime? lastBackupAt,
  DateTime? oldestItemAt,
  DateTime? dismissedAt,
}) {
  if (items < backupBannerMinItems) return false;
  final since = lastBackupAt ?? oldestItemAt;
  if (since == null || now.difference(since) <= backupBannerInterval) {
    return false;
  }
  return dismissedAt == null ||
      now.difference(dismissedAt) > backupBannerInterval;
}

class LiveItemStats {
  const LiveItemStats({required this.items, this.oldest});

  final int items;
  final DateTime? oldest;
}

abstract interface class BackupReminderSource {
  Future<LiveItemStats> liveItems();
}
