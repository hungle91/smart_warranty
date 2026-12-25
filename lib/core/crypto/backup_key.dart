import 'dart:convert';
import 'dart:typed_data';

/// The key of `.swbackup` files that are written with nobody present to type
/// the password (automatic backups, design section 6.6). It is made from the
/// password once and goes with the [salt] and [iterations] it was made with,
/// which every file's header repeats, so the password alone opens the files.
class BackupKey {
  BackupKey({
    required this.bytes,
    required this.salt,
    required this.iterations,
  });

  static const keyLength = 32;
  static const saltLength = 16;

  final Uint8List bytes;
  final Uint8List salt;
  final int iterations;

  /// Changes with the password, and is no secret: the salt is in each file.
  String get mark => base64Encode(salt);

  /// A key of another shape would write backups that nothing can open.
  bool get isWellFormed =>
      bytes.length == keyLength && salt.length == saltLength && iterations > 0;

  String encode() => jsonEncode({
    'key': base64Encode(bytes),
    'salt': base64Encode(salt),
    'iterations': iterations,
  });

  /// Null when [text] is not a key that [encode] wrote.
  static BackupKey? decode(String text) {
    try {
      final map = jsonDecode(text) as Map<String, Object?>;
      final key = BackupKey(
        bytes: base64Decode(map['key']! as String),
        salt: base64Decode(map['salt']! as String),
        iterations: map['iterations']! as int,
      );
      return key.isWellFormed ? key : null;
    } on Object {
      return null;
    }
  }
}
