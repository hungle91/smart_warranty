import 'package:local_auth/local_auth.dart';

import '../application/lock_ports.dart';

class LocalAuthGateway implements AuthGateway {
  LocalAuthGateway([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isDeviceSecure() async {
    try {
      return await _auth.isDeviceSupported();
    } on Object {
      return false;
    }
  }

  @override
  Future<AuthResult> authenticate(String reason) async {
    try {
      final passed = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
      );
      return passed ? AuthResult.ok : AuthResult.failed;
    } on LocalAuthException catch (e) {
      return e.code == LocalAuthExceptionCode.noCredentialsSet
          ? AuthResult.noCredentials
          : AuthResult.failed;
    } on Object {
      return AuthResult.failed;
    }
  }
}
