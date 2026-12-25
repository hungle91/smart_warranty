import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/backup_cipher.dart';
import 'package:smart_warranty/features/backup/data/backup_key_isolate.dart';

void main() {
  // The real number of rounds, in pure Dart: seconds, which is why these
  // run off the UI isolate.
  test(
    'a key made in another isolate is opened by its password only',
    () async {
      final key = await deriveBackupKey('mật khẩu sao lưu');

      expect(key.isWellFormed, isTrue);
      expect(key.iterations, BackupCipher.defaultIterations);
      expect(await backupKeyOpens(key, 'mật khẩu sao lưu'), isTrue);
      expect(await backupKeyOpens(key, 'mat khau sao luu'), isFalse);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
