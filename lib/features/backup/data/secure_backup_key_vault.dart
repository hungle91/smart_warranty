import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/crypto/backup_key.dart';
import '../../../core/crypto/key_manager.dart';
import '../../../core/utils/result.dart';
import '../domain/auto_backup.dart';

class SecureBackupKeyVault implements BackupKeyVault {
  /// Reads and writes go through the storage that never resets on an error.
  /// The plugin's reset clears everything it holds, and losing the DEK to a
  /// failed write of this key would cost the user their data.
  SecureBackupKeyVault({this._storage = KeyManager.dekStorage});

  static const _name = 'auto_backup_key_v1';

  final FlutterSecureStorage _storage;

  @override
  Future<Result<BackupKey?>> read() async {
    final String? stored;
    try {
      stored = await _storage.read(key: _name);
    } on Object catch (e) {
      return Err(CryptoFailure('keystore error: $e'));
    }
    if (stored == null) return const Ok(null);
    final key = BackupKey.decode(stored);
    return key == null
        ? const Err(KeyMissingFailure('backup key unreadable'))
        : Ok(key);
  }

  @override
  Future<Result<void>> write(BackupKey key) async {
    try {
      await _storage.write(key: _name, value: key.encode());
      return const Ok(null);
    } on Object catch (e) {
      return Err(CryptoFailure('keystore error: $e'));
    }
  }

  @override
  Future<Result<void>> delete() async {
    try {
      await _storage.delete(key: _name);
      return const Ok(null);
    } on Object catch (e) {
      return Err(CryptoFailure('keystore error: $e'));
    }
  }
}
