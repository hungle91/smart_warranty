abstract interface class NotificationPermission {
  /// Null when the system could not say.
  Future<bool?> isEnabled();

  /// Shows the system prompt on Android 13 and newer. Returns whether
  /// notifications are allowed afterwards.
  Future<bool> request();

  Future<void> openSettings();
}
