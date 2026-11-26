import 'dart:async';

import 'package:smart_warranty/features/lock/application/lock_ports.dart';

class FakeAuthGateway implements AuthGateway {
  bool secure = true;
  bool result = true;
  Completer<void>? gate;
  final reasons = <String>[];

  @override
  Future<bool> isDeviceSecure() async => secure;

  @override
  Future<AuthResult> authenticate(String reason) async {
    reasons.add(reason);
    await gate?.future;
    if (!secure) return AuthResult.noCredentials;
    return result ? AuthResult.ok : AuthResult.failed;
  }
}

class FakeSecureWindow implements SecureWindow {
  bool on = false;
  var settingsOpened = 0;

  @override
  Future<void> setSecure(bool value) async => on = value;

  @override
  Future<void> openSecuritySettings() async => settingsOpened++;
}
