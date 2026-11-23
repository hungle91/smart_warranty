const deletedItemRetention = Duration(days: 30);

/// Whole days left to restore an item deleted at [deletedAt], or null once
/// the window is over. The last restorable day reads 1.
int? restoreDaysLeft(DateTime deletedAt, DateTime now) {
  final left = deletedItemRetention.inDays - now.difference(deletedAt).inDays;
  return left < 1 ? null : left;
}
