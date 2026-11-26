import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/key_manager.dart';
import 'package:smart_warranty/core/utils/result.dart';

class _BrokenStorage implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<String?>.error(Exception('keystore unavailable'));
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('first run creates a 32-byte DEK and reuses it', () async {
    final km = KeyManager(const FlutterSecureStorage());
    final a = await km.loadOrCreate(dbExists: false);
    final b = await km.loadOrCreate(dbExists: true);
    expect((a as Ok).value, hasLength(32));
    expect((b as Ok).value, (a as Ok).value);
  });

  test('missing DEK with existing DB is a KeyMissingFailure', () async {
    final r = await KeyManager(const FlutterSecureStorage())
        .loadOrCreate(dbExists: true);
    expect((r as Err).failure, isA<KeyMissingFailure>());
  });

  test(
    'a keystore that throws is a CryptoFailure, not a missing key',
    () async {
      final r = await KeyManager(_BrokenStorage()).loadOrCreate(dbExists: true);
      final failure = (r as Err).failure;
      expect(failure, isA<CryptoFailure>());
      expect(failure, isNot(isA<KeyMissingFailure>()));
    },
  );

  test('replace stores a new DEK that the next load returns', () async {
    final km = KeyManager(const FlutterSecureStorage());
    final old = (await km.loadOrCreate(dbExists: false) as Ok).value;
    final fresh = await km.replace();
    expect(fresh, hasLength(32));
    expect(fresh, isNot(old));
    expect((await km.loadOrCreate(dbExists: true) as Ok).value, fresh);
  });
}
