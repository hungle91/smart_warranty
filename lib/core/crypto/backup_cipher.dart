import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'backup_key.dart';
import 'native_kdf.dart';

sealed class BackupCipherException implements Exception {
  const BackupCipherException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The bytes do not start with the backup header, or name a version this app
/// does not know.
class NotABackupException extends BackupCipherException {
  const NotABackupException(super.message);
}

/// The header is a backup's, but of a format version newer than this app.
class NewerBackupException extends BackupCipherException {
  const NewerBackupException()
    : super('backup made by a newer version of the app');
}

/// The first frame failed authentication: the password is wrong, or that
/// frame is damaged (the header carries no password check to tell them apart).
class WrongPasswordException extends BackupCipherException {
  const WrongPasswordException() : super('wrong password');
}

/// A later frame failed authentication, the file was cut short, or something
/// follows the end frame.
class CorruptBackupException extends BackupCipherException {
  const CorruptBackupException(super.message);
}

/// `.swbackup` framing: header, then AES-256-GCM frames keyed from a password
/// with PBKDF2-HMAC-SHA256. Streams in and out, so a backup never has to fit
/// in memory.
///
/// ```text
/// "SWBK" 0x01 | kdf 0x01 | iterations u32 | salt 16 | nonce prefix 8
/// frame: [len u32][ciphertext (len bytes) + tag 16]   len <= 1 MiB
/// nonce = prefix || counter u32, AAD = header || counter u32 || len u32
/// end frame: len = 0
/// ```
class BackupCipher {
  BackupCipher({
    this.iterations = defaultIterations,
    Random? random,
    this.nativeKdf,
  }) : _random = random ?? Random.secure();

  /// OWASP 2023 for PBKDF2-HMAC-SHA256. Older backups keep the count in
  /// their header, so they still open.
  static const defaultIterations = 600000;
  static const maxIterations = 10000000;
  static const frameSize = 64 * 1024;
  static const maxFrameLength = 1024 * 1024;

  static const _magic = [0x53, 0x57, 0x42, 0x4b, 0x01];
  static const _kdfPbkdf2 = 0x01;
  static const _saltLength = BackupKey.saltLength;
  static const _prefixLength = 8;
  static const _tagLength = 16;
  static const _headerLength = 5 + 1 + 4 + _saltLength + _prefixLength;

  final int iterations;

  /// Faster PBKDF2 tried before the Dart one.
  final NativeKdf? nativeKdf;
  final Random _random;
  final _aes = AesGcm.with256bits();

  Uint8List _randomBytes(int n) =>
      Uint8List.fromList([for (var i = 0; i < n; i++) _random.nextInt(256)]);

  Future<SecretKey> _dartKey(String password, List<int> salt, int rounds) =>
      Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: rounds,
        bits: 256,
      ).deriveKeyFromPassword(password: password, nonce: salt);

  /// The key, and whether it came from [nativeKdf].
  Future<(SecretKey, bool)> _key(
    String password,
    List<int> salt,
    int rounds,
  ) async {
    final native = await nativeKdf?.call(password, salt, rounds);
    if (native != null && native.length == 32) {
      return (SecretKeyData(native), true);
    }
    return (await _dartKey(password, salt, rounds), false);
  }

  static Uint8List _nonce(List<int> prefix, int counter) {
    final out = Uint8List(12)..setRange(0, _prefixLength, prefix);
    ByteData.sublistView(out).setUint32(_prefixLength, counter);
    return out;
  }

  static Uint8List _aad(Uint8List header, int counter, int length) {
    final out = Uint8List(_headerLength + 8)
      ..setRange(0, _headerLength, header);
    final view = ByteData.sublistView(out);
    view.setUint32(_headerLength, counter);
    view.setUint32(_headerLength + 4, length);
    return out;
  }

  /// The key that [password] opens, under a new salt. A password with
  /// characters outside ASCII is always keyed by Dart: the platform may read
  /// such a password differently, and this key has to open on any platform
  /// for as long as it is kept.
  Future<BackupKey> deriveKey(String password) async {
    final salt = _randomBytes(_saltLength);
    final key = password.codeUnits.every((unit) => unit < 0x80)
        ? (await _key(password, salt, iterations)).$1
        : await _dartKey(password, salt, iterations);
    return BackupKey(
      bytes: Uint8List.fromList(await key.extractBytes()),
      salt: salt,
      iterations: iterations,
    );
  }

  /// Whether [password] is the one [key] was made from.
  Future<bool> opens(BackupKey key, String password) async {
    final (made, native) = await _key(password, key.salt, key.iterations);
    if (_same(await made.extractBytes(), key.bytes)) return true;
    if (!native) return false;
    final dart = await _dartKey(password, key.salt, key.iterations);
    return _same(await dart.extractBytes(), key.bytes);
  }

  static bool _same(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }
    return difference == 0;
  }

  Stream<Uint8List> encrypt(Stream<List<int>> plain, String password) async* {
    final salt = _randomBytes(_saltLength);
    final (key, _) = await _key(password, salt, iterations);
    yield* _seal(plain, key, salt, iterations);
  }

  /// As [encrypt], under a key made earlier by [deriveKey], so no password is
  /// needed. The header repeats that key's salt, and a new nonce prefix keeps
  /// the files of one key apart.
  Stream<Uint8List> encryptWithKey(Stream<List<int>> plain, BackupKey key) {
    if (!key.isWellFormed || key.iterations > maxIterations) {
      throw ArgumentError('not a backup key');
    }
    return _seal(plain, SecretKeyData(key.bytes), key.salt, key.iterations);
  }

  Stream<Uint8List> _seal(
    Stream<List<int>> plain,
    SecretKey key,
    List<int> salt,
    int rounds,
  ) async* {
    final prefix = _randomBytes(_prefixLength);
    final header = Uint8List(_headerLength)
      ..setRange(0, 5, _magic)
      ..[5] = _kdfPbkdf2;
    ByteData.sublistView(header).setUint32(6, rounds);
    header
      ..setRange(10, 10 + _saltLength, salt)
      ..setRange(10 + _saltLength, _headerLength, prefix);
    yield header;

    var counter = 0;
    Future<Uint8List> frame(List<int> chunk) async {
      final box = await _aes.encrypt(
        chunk,
        secretKey: key,
        nonce: _nonce(prefix, counter),
        aad: _aad(header, counter, chunk.length),
      );
      counter++;
      final out = Uint8List(4 + chunk.length + _tagLength);
      ByteData.sublistView(out).setUint32(0, chunk.length);
      out
        ..setRange(4, 4 + chunk.length, box.cipherText)
        ..setRange(4 + chunk.length, out.length, box.mac.bytes);
      return out;
    }

    final pending = BytesBuilder(copy: false);
    await for (final piece in plain) {
      var from = 0;
      while (from < piece.length) {
        final take = min(frameSize - pending.length, piece.length - from);
        pending.add(
          piece is Uint8List
              ? Uint8List.sublistView(piece, from, from + take)
              : piece.sublist(from, from + take),
        );
        from += take;
        if (pending.length == frameSize) yield await frame(pending.takeBytes());
      }
    }
    if (pending.isNotEmpty) yield await frame(pending.takeBytes());
    yield await frame(const []);
  }

  Stream<Uint8List> decrypt(Stream<List<int>> cipher, String password) async* {
    final reader = _Reader(cipher);
    try {
      final header = await reader.take(_headerLength);
      if (header == null || !_hasMagic(header)) {
        if (header != null && header[4] > _magic[4] && _hasName(header)) {
          throw const NewerBackupException();
        }
        throw const NotABackupException('not a Smart Warranty backup');
      }
      if (header[5] != _kdfPbkdf2) {
        throw const NotABackupException('unknown key derivation');
      }
      final rounds = ByteData.sublistView(header).getUint32(6);
      if (rounds == 0 || rounds > maxIterations) {
        throw const NotABackupException('invalid iteration count');
      }
      final salt = Uint8List.sublistView(header, 10, 10 + _saltLength);
      final prefix = Uint8List.sublistView(header, 10 + _saltLength);
      var (key, native) = await _key(password, salt, rounds);

      var counter = 0;
      while (true) {
        final head = await reader.take(4);
        if (head == null) throw const CorruptBackupException('cut short');
        final length = ByteData.sublistView(head).getUint32(0);
        if (length > maxFrameLength) {
          throw const CorruptBackupException('frame too long');
        }
        final body = await reader.take(length + _tagLength);
        if (body == null) throw const CorruptBackupException('cut short');
        Future<List<int>> open() => _aes.decrypt(
          SecretBox(
            Uint8List.sublistView(body, 0, length),
            nonce: _nonce(prefix, counter),
            mac: Mac(Uint8List.sublistView(body, length)),
          ),
          secretKey: key,
          aad: _aad(header, counter, length),
        );
        List<int>? plain;
        try {
          plain = await open();
        } on SecretBoxAuthenticationError {
          if (counter > 0) {
            throw const CorruptBackupException('frame failed authentication');
          }
        }
        if (plain == null && native) {
          // The platform may encode a non-ASCII password differently from
          // Dart; a backup made with the Dart key must still open.
          key = await _dartKey(password, salt, rounds);
          native = false;
          try {
            plain = await open();
          } on SecretBoxAuthenticationError {
            // Handled below.
          }
        }
        if (plain == null) throw const WrongPasswordException();
        counter++;
        if (length == 0) break;
        yield Uint8List.fromList(plain);
      }
      if (await reader.take(1) != null) {
        throw const CorruptBackupException('data after the end frame');
      }
    } finally {
      await reader.close();
    }
  }

  static bool _hasName(Uint8List header) {
    for (var i = 0; i < 4; i++) {
      if (header[i] != _magic[i]) return false;
    }
    return true;
  }

  static bool _hasMagic(Uint8List header) {
    for (var i = 0; i < _magic.length; i++) {
      if (header[i] != _magic[i]) return false;
    }
    return true;
  }
}

/// Pulls exact byte counts from a stream without buffering more than the
/// piece that is being split.
class _Reader {
  _Reader(Stream<List<int>> source) : _it = StreamIterator(source);

  final StreamIterator<List<int>> _it;
  List<int> _rest = const [];

  /// Exactly [n] bytes, or null when the stream ends first.
  Future<Uint8List?> take(int n) async {
    final out = Uint8List(n);
    var filled = 0;
    while (filled < n) {
      if (_rest.isEmpty) {
        if (!await _it.moveNext()) return null;
        _rest = _it.current;
        continue;
      }
      final k = min(n - filled, _rest.length);
      out.setRange(filled, filled + k, _rest);
      _rest = k == _rest.length ? const [] : _rest.sublist(k);
      filled += k;
    }
    return out;
  }

  Future<void> close() => _it.cancel();
}
