import 'dart:isolate';

import '../../../core/crypto/backup_cipher.dart';
import '../../../core/crypto/backup_key.dart';
import '../../../core/crypto/native_kdf.dart';

// Both run off the UI isolate: without the platform's PBKDF2, which only
// takes passwords in ASCII, a key takes seconds.

/// The key that [password] opens, under a new salt.
Future<BackupKey> deriveBackupKey(String password) {
  final token = nativeKdfToken();
  return Isolate.run(
    () => BackupCipher(nativeKdf: enableNativeKdf(token)).deriveKey(password),
  );
}

/// Whether [password] is the one [key] was made from.
Future<bool> backupKeyOpens(BackupKey key, String password) {
  final token = nativeKdfToken();
  return Isolate.run(
    () => BackupCipher(nativeKdf: enableNativeKdf(token)).opens(key, password),
  );
}
