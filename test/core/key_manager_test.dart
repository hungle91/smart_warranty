import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/key_manager.dart';
import 'package:smart_warranty/core/utils/result.dart';

class _BrokenStorage implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<String?>.error(Exception('keystore unavailable'));
}

class _RecordingStorage implements FlutterSecureStorage {
  final calls = <Symbol>[];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation.memberName);
    return Future<void>.value();
  }
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('first run creates a 32-byte DEK and reuses it', () async {
    final km = KeyManager();
    final a = await km.loadOrCreate(dbExists: false);
    final b = await km.loadOrCreate(dbExists: true);
    expect((a as Ok).value, hasLength(32));
    expect((b as Ok).value, (a as Ok).value);
  });

  test('missing DEK with existing DB is a KeyMissingFailure', () async {
    final r = await KeyManager().loadOrCreate(dbExists: true);
    expect((r as Err).failure, isA<KeyMissingFailure>());
  });

  test(
    'a keystore that throws is a CryptoFailure, not a missing key',
    () async {
      final r = await KeyManager(storage: _BrokenStorage())
          .loadOrCreate(dbExists: true);
      final failure = (r as Err).failure;
      expect(failure, isA<CryptoFailure>());
      expect(failure, isNot(isA<KeyMissingFailure>()));
    },
  );

  test('without a DB an unreadable DEK is replaced', () async {
    final r = await KeyManager(storage: _BrokenStorage())
        .loadOrCreate(dbExists: false);
    expect((r as Ok).value, hasLength(32));
  });

  test('replace stores a new DEK that the next load returns', () async {
    final km = KeyManager();
    final old = (await km.loadOrCreate(dbExists: false) as Ok).value;
    final fresh = await km.replace();
    expect(fresh, hasLength(32));
    expect(fresh, isNot(old));
    expect((await km.loadOrCreate(dbExists: true) as Ok).value, fresh);
  });

  test('the DEK is read without letting the plugin wipe it on error', () {
    expect(KeyManager.dekStorage.aOptions.toMap()['resetOnError'], 'false');
  });

  test('replacing or deleting the DEK may reset a broken keystore', () {
    expect(KeyManager.dekWipeStorage.aOptions.toMap()['resetOnError'], 'true');
  });

  test('replace and delete go through the wipe storage', () async {
    final read = _RecordingStorage();
    final wipe = _RecordingStorage();
    final km = KeyManager(storage: read, wipeStorage: wipe);
    await km.replace();
    await km.delete();
    expect(read.calls, isEmpty);
    expect(wipe.calls, [#write, #delete]);
  });
}
