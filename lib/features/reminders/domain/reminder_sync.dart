/// Keeps stored reminders in line with the items (design section 5.2).
abstract interface class ReminderSync {
  /// Runs inside the caller's transaction when there is one. Callers that
  /// write items call [notifyChanged] once that transaction has committed.
  Future<void> syncItem(String itemId);

  Future<void> syncAll();

  Future<void> notifyChanged();
}
