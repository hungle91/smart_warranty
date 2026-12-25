import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/backup_key.dart';
import 'package:smart_warranty/core/crypto/key_manager.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/data/secure_backup_key_vault.dart';

class _BrokenStorage implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<String?>.error(Exception('keystore unavailable'));
}

void main() {
  final key = BackupKey(
    bytes: Uint8List.fromList(List.generate(32, (i) => i)),
    salt: Uint8List.fromList(List.generate(16, (i) => 100 + i)),
    iterations: 600000,
  );

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('nothing is kept at first', () async {
    expect(
      (await SecureBackupKeyVault().read() as Ok<BackupKey?>).value,
      isNull,
    );
  });

  test('a kept key comes back as it was', () async {
    final vault = SecureBackupKeyVault();

    expect(await vault.write(key), isA<Ok<void>>());

    final back = (await SecureBackupKeyVault().read() as Ok<BackupKey?>).value!;
    expect(back.bytes, key.bytes);
    expect(back.salt, key.salt);
    expect(back.iterations, 600000);
  });

  test('a deleted key is gone', () async {
    final vault = SecureBackupKeyVault();
    await vault.write(key);

    expect(await vault.delete(), isA<Ok<void>>());

    expect((await vault.read() as Ok<BackupKey?>).value, isNull);
  });

  test('the DEK next to it is left alone', () async {
    final dek = (await KeyManager().loadOrCreate(dbExists: false) as Ok).value;
    final vault = SecureBackupKeyVault();

    await vault.write(key);
    await vault.delete();

    expect((await KeyManager().loadOrCreate(dbExists: true) as Ok).value, dek);
  });

  test('what cannot be a key counts as a lost key', () async {
    FlutterSecureStorage.setMockInitialValues({
      'auto_backup_key_v1': '{"key":"AAAA"}',
    });

    final read = await SecureBackupKeyVault().read() as Err<BackupKey?>;

    expect(read.failure, isA<KeyMissingFailure>());
  });

  test('a keystore that throws is not a lost key', () async {
    final vault = SecureBackupKeyVault(storage: _BrokenStorage());

    final read = (await vault.read() as Err<BackupKey?>).failure;
    expect(read, isA<CryptoFailure>());
    expect(read, isNot(isA<KeyMissingFailure>()));
    expect((await vault.write(key) as Err<void>).failure, isA<CryptoFailure>());
    expect((await vault.delete() as Err<void>).failure, isA<CryptoFailure>());
  });
}
