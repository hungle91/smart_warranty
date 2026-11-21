import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/key_manager.dart';
import 'package:smart_warranty/core/utils/result.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('first run creates a 32-byte DEK and reuses it', () async {
    final km = KeyManager(const FlutterSecureStorage());
    final a = await km.loadOrCreate(dbExists: false);
    final b = await km.loadOrCreate(dbExists: true);
    expect((a as Ok).value, hasLength(32));
    expect((b as Ok).value, (a as Ok).value);
  });

  test('missing DEK with existing DB returns cryptoFailure', () async {
    final r = await KeyManager(const FlutterSecureStorage())
        .loadOrCreate(dbExists: true);
    expect((r as Err).failure, isA<CryptoFailure>());
  });
}
