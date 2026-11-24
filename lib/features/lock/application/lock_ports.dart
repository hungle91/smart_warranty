abstract interface class AuthGateway {
  Future<bool> isDeviceSecure();

  /// True only when the user proved they own the device.
  Future<bool> authenticate(String reason);
}

abstract interface class SecureWindow {
  Future<void> setSecure(bool on);

  Future<void> openSecuritySettings();
}
