import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/backup_cipher.dart';

const _password = 'correct horse battery';

Uint8List _data(int n) =>
    Uint8List.fromList(List.generate(n, (i) => (i * 31 + 7) & 0xff));

void main() {
  final cipher = BackupCipher(iterations: 1000, random: Random(1));

  Future<Uint8List> encrypt(Uint8List plain, {int pieces = 1}) async {
    final step = (plain.length / pieces).ceil().clamp(1, 1 << 30);
    final stream = Stream.fromIterable([
      for (var i = 0; i < plain.length; i += step)
        plain.sublist(i, (i + step).clamp(0, plain.length)),
    ]);
    final out = BytesBuilder();
    await for (final c in cipher.encrypt(stream, _password)) {
      out.add(c);
    }
    return out.takeBytes();
  }

  Future<Uint8List> decrypt(
    Uint8List bytes, {
    String password = _password,
    int pieceSize = 1 << 20,
  }) async {
    final out = BytesBuilder();
    final pieces = Stream.fromIterable([
      for (var i = 0; i < bytes.length; i += pieceSize)
        bytes.sublist(i, (i + pieceSize).clamp(0, bytes.length)),
    ]);
    await for (final c in cipher.decrypt(pieces, password)) {
      out.add(c);
    }
    return out.takeBytes();
  }

  test('round trip, whatever the input is cut into', () async {
    final plain = _data(100000);
    final sealed = await encrypt(plain, pieces: 7);
    expect(await decrypt(sealed), plain);
    expect(await decrypt(sealed, pieceSize: 5), plain);
  });

  test('an empty backup round trips', () async {
    final sealed = await encrypt(Uint8List(0));
    expect(await decrypt(sealed), isEmpty);
  });

  test('more than one frame, none over 1 MiB', () async {
    final plain = _data(3 * BackupCipher.frameSize + 123);
    final sealed = await encrypt(plain);
    expect(sealed.length, greaterThan(plain.length));
    var offset = 34;
    var frames = 0;
    while (offset < sealed.length) {
      final len = ByteData.sublistView(sealed).getUint32(offset);
      expect(len, lessThanOrEqualTo(BackupCipher.maxFrameLength));
      offset += 4 + len + 16;
      frames++;
    }
    expect(frames, 5);
    expect(await decrypt(sealed), plain);
  });

  test('a changed byte fails', () async {
    final sealed = await encrypt(_data(200000));
    for (final at in [40, 20000, sealed.length - 30]) {
      final bad = Uint8List.fromList(sealed)..[at] ^= 1;
      await expectLater(decrypt(bad), throwsA(isA<BackupCipherException>()));
    }
  });

  test('a missing end frame fails', () async {
    final sealed = await encrypt(_data(1000));
    final cut = sealed.sublist(0, sealed.length - (4 + 16));
    await expectLater(decrypt(cut), throwsA(isA<CorruptBackupException>()));
  });

  test('swapped frames fail', () async {
    final plain = _data(3 * BackupCipher.frameSize);
    final sealed = await encrypt(plain);
    const frame = 4 + BackupCipher.frameSize + 16;
    final a = sealed.sublist(34, 34 + frame);
    final b = sealed.sublist(34 + frame, 34 + 2 * frame);
    final swapped = Uint8List.fromList([
      ...sealed.sublist(0, 34),
      ...b,
      ...a,
      ...sealed.sublist(34 + 2 * frame),
    ]);
    await expectLater(decrypt(swapped), throwsA(isA<BackupCipherException>()));
    final lateSwap = Uint8List.fromList([
      ...sealed.sublist(0, 34 + frame),
      ...sealed.sublist(34 + 2 * frame, 34 + 3 * frame),
      ...sealed.sublist(34 + frame, 34 + 2 * frame),
      ...sealed.sublist(34 + 3 * frame),
    ]);
    await expectLater(
      decrypt(lateSwap),
      throwsA(isA<CorruptBackupException>()),
    );
  });

  test('the wrong password has its own error', () async {
    final sealed = await encrypt(_data(5000));
    await expectLater(
      decrypt(sealed, password: 'another password'),
      throwsA(isA<WrongPasswordException>()),
    );
  });

  test('bytes after the end frame fail', () async {
    final sealed = await encrypt(_data(10));
    await expectLater(
      decrypt(Uint8List.fromList([...sealed, 0])),
      throwsA(isA<CorruptBackupException>()),
    );
  });

  test('something that is not a backup says so', () async {
    await expectLater(
      decrypt(Uint8List.fromList(List.filled(100, 3))),
      throwsA(isA<NotABackupException>()),
    );
    await expectLater(
      decrypt(Uint8List(0)),
      throwsA(isA<NotABackupException>()),
    );
  });

  test('a header version above this one is a newer backup', () async {
    final sealed = await encrypt(_data(10));
    final newer = Uint8List.fromList(sealed)..[4] = 2;
    await expectLater(decrypt(newer), throwsA(isA<NewerBackupException>()));
    final older = Uint8List.fromList(sealed)..[4] = 0;
    await expectLater(decrypt(older), throwsA(isA<NotABackupException>()));
  });

  test('the iteration count is read from the header', () async {
    final sealed = await encrypt(_data(10));
    final other = BackupCipher(iterations: 5);
    final out = BytesBuilder();
    await for (final c in other.decrypt(Stream.value(sealed), _password)) {
      out.add(c);
    }
    expect(out.takeBytes(), _data(10));
  });

  group('native key derivation', () {
    Future<Uint8List> seal(BackupCipher c) async {
      final out = BytesBuilder();
      await for (final b in c.encrypt(Stream.value(_data(5000)), _password)) {
        out.add(b);
      }
      return out.takeBytes();
    }

    Future<Uint8List> open(
      BackupCipher c,
      Uint8List sealed, {
      String password = _password,
    }) async {
      final out = BytesBuilder();
      await for (final b in c.decrypt(Stream.value(sealed), password)) {
        out.add(b);
      }
      return out.takeBytes();
    }

    // Stands in for a platform PBKDF2 that disagrees with Dart's.
    Future<List<int>?> odd(String p, List<int> salt, int rounds) async =>
        List.filled(32, p.length);

    test('a backup keyed natively opens only with that key', () async {
      final sealed = await seal(
        BackupCipher(iterations: 1000, random: Random(2), nativeKdf: odd),
      );
      expect(
        await open(BackupCipher(iterations: 1000, nativeKdf: odd), sealed),
        _data(5000),
      );
      await expectLater(
        open(BackupCipher(iterations: 1000), sealed),
        throwsA(isA<WrongPasswordException>()),
      );
    });

    test(
      'a backup keyed by Dart still opens when the native key differs',
      () async {
        final sealed = await seal(
          BackupCipher(iterations: 1000, random: Random(3)),
        );
        expect(
          await open(BackupCipher(iterations: 1000, nativeKdf: odd), sealed),
          _data(5000),
        );
      },
    );

    test('a wrong password is still wrong after the Dart retry', () async {
      final sealed = await seal(
        BackupCipher(iterations: 1000, random: Random(4)),
      );
      await expectLater(
        open(
          BackupCipher(iterations: 1000, nativeKdf: odd),
          sealed,
          password: 'not the password',
        ),
        throwsA(isA<WrongPasswordException>()),
      );
    });

    test('no native result falls back to Dart', () async {
      Future<List<int>?> none(String p, List<int> s, int r) async => null;
      final sealed = await seal(
        BackupCipher(iterations: 1000, random: Random(5), nativeKdf: none),
      );
      expect(await open(BackupCipher(iterations: 1000), sealed), _data(5000));
    });
  });
}
