import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:smart_warranty/features/lock/application/lock_ports.dart';
import 'package:smart_warranty/features/lock/data/local_auth_gateway.dart';

class _FakeLocalAuth extends LocalAuthentication {
  _FakeLocalAuth(this.answer);

  final Future<bool> Function() answer;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<Object> authMessages = const [],
    bool biometricOnly = false,
    bool sensitiveTransaction = true,
    bool persistAcrossBackgrounding = false,
  }) => answer();
}

Future<AuthResult> _authenticate(Future<bool> Function() answer) =>
    LocalAuthGateway(_FakeLocalAuth(answer)).authenticate('unlock');

void main() {
  test('a passed prompt is ok', () async {
    expect(await _authenticate(() async => true), AuthResult.ok);
  });

  test('a refused prompt fails', () async {
    expect(await _authenticate(() async => false), AuthResult.failed);
  });

  test('a phone without a screen lock has no credentials', () async {
    expect(
      await _authenticate(
        () => throw const LocalAuthException(
          code: LocalAuthExceptionCode.noCredentialsSet,
        ),
      ),
      AuthResult.noCredentials,
    );
  });

  test('any other error fails, so the lock stays on', () async {
    expect(
      await _authenticate(
        () => throw const LocalAuthException(
          code: LocalAuthExceptionCode.temporaryLockout,
        ),
      ),
      AuthResult.failed,
    );
    expect(
      await _authenticate(() => throw StateError('channel')),
      AuthResult.failed,
    );
  });
}
