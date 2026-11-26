enum AuthResult {
  /// The user proved they own the device.
  ok,
  failed,

  /// The phone has no screen lock left to ask for.
  noCredentials,
}

abstract interface class AuthGateway {
  Future<bool> isDeviceSecure();

  Future<AuthResult> authenticate(String reason);
}

abstract interface class SecureWindow {
  Future<void> setSecure(bool on);

  Future<void> openSecuritySettings();
}
