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

/// When to notify next: the first day the banner would be due, then every
/// [backupBannerInterval]. Derived from the last backup, so rescheduling on
/// every run keeps the same date. Null while there is too little to lose.
DateTime? nextBackupReminderAt({
  required int items,
  required DateTime now,
  required int timeOfDay,
  DateTime? lastBackupAt,
  DateTime? oldestItemAt,
}) {
  final since = (lastBackupAt ?? oldestItemAt)?.toLocal();
  if (items < backupBannerMinItems || since == null) return null;
  var days = backupBannerInterval.inDays + 1;
  DateTime at() => DateTime(
    since.year,
    since.month,
    since.day + days,
    timeOfDay ~/ 60,
    timeOfDay % 60,
  );
  while (!at().isAfter(now)) {
    days += backupBannerInterval.inDays;
  }
  return at();
}

class LiveItemStats {
  const LiveItemStats({required this.items, this.oldest});

  final int items;
  final DateTime? oldest;
}

abstract interface class BackupReminderSource {
  Future<LiveItemStats> liveItems();
}
