import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/crypto/file_cipher.dart';

const chunk = 65536;
const frame = chunk + 28;
const header = 9;

Uint8List bytes(int n) =>
    Uint8List.fromList(List.generate(n, (i) => (i * 31 + 7) & 0xff));

void main() {
  late FileCipher cipher;

  setUp(() async {
    final service = CryptoService(Uint8List.fromList(List.filled(32, 7)));
    cipher = FileCipher(service.fileKey);
  });

  Future<Uint8List> seal(String id, Uint8List plain) async {
    final b = BytesBuilder();
    await for (final c in cipher.encrypt(id, plain)) {
      b.add(c);
    }
    return b.toBytes();
  }

  Future<Uint8List> open(String id, Uint8List sealed) async {
    final b = BytesBuilder();
    await for (final c in cipher.decrypt(id, Stream.value(sealed))) {
      b.add(c);
    }
    return b.toBytes();
  }

  for (final n in [0, 1, chunk - 1, chunk, chunk + 1, chunk * 3, 200000]) {
    test('round-trips $n bytes', () async {
      final plain = bytes(n);
      expect(await open('a', await seal('a', plain)), plain);
    });
  }

  test('round-trips when input arrives in odd-sized pieces', () async {
    final plain = bytes(150000);
    final sealed = await seal('a', plain);
    final pieces = [
      for (var i = 0; i < sealed.length; i += 997)
        sealed.sublist(i, i + 997 > sealed.length ? sealed.length : i + 997),
    ];
    final b = BytesBuilder();
    await for (final c in cipher.decrypt('a', Stream.fromIterable(pieces))) {
      b.add(c);
    }
    expect(b.toBytes(), plain);
  });

  test('same plaintext encrypts differently each time', () async {
    final plain = bytes(100);
    expect(await seal('a', plain), isNot(await seal('a', plain)));
  });

  group('tampering fails', () {
    final plain = bytes(chunk * 3 + 100);

    test('dropping the last chunk', () async {
      final sealed = await seal('a', plain);
      final cut = sealed.sublist(0, header + frame * 3);
      await expectLater(open('a', cut), throwsA(isA<FileCipherException>()));
    });

    test('dropping the last chunk of an exact multiple', () async {
      final exact = bytes(chunk * 2);
      final sealed = await seal('a', exact);
      final cut = sealed.sublist(0, header + frame);
      await expectLater(open('a', cut), throwsA(isA<FileCipherException>()));
    });

    test('truncating inside a chunk', () async {
      final sealed = await seal('a', plain);
      final cut = sealed.sublist(0, sealed.length - 5);
      await expectLater(open('a', cut), throwsA(isA<FileCipherException>()));
    });

    test('header only', () async {
      final sealed = await seal('a', plain);
      await expectLater(
        open('a', sealed.sublist(0, header)),
        throwsA(isA<FileCipherException>()),
      );
    });

    test('swapping two chunks', () async {
      final sealed = await seal('a', plain);
      final swapped = Uint8List.fromList(sealed);
      swapped.setRange(header, header + frame, sealed, header + frame);
      swapped.setRange(header + frame, header + frame * 2, sealed, header);
      await expectLater(
        open('a', swapped),
        throwsA(isA<FileCipherException>()),
      );
    });

    test('flipping one byte', () async {
      final sealed = await seal('a', plain);
      for (final at in [header + 20, header + frame + 100, sealed.length - 1]) {
        final bad = Uint8List.fromList(sealed)..[at] ^= 1;
        await expectLater(open('a', bad), throwsA(isA<FileCipherException>()));
      }
    });

    test('opening under another id', () async {
      final sealed = await seal('a', plain);
      await expectLater(open('b', sealed), throwsA(isA<FileCipherException>()));
    });

    test('bad magic or version', () async {
      final sealed = await seal('a', plain);
      await expectLater(
        open('a', Uint8List.fromList(sealed)..[0] = 0),
        throwsA(isA<FileCipherException>()),
      );
      await expectLater(
        open('a', Uint8List.fromList(sealed)..[4] = 9),
        throwsA(isA<FileCipherException>()),
      );
    });

    test('a different key', () async {
      final other = FileCipher(
        CryptoService(Uint8List.fromList(List.filled(32, 9))).fileKey,
      );
      final sealed = await seal('a', plain);
      await expectLater(
        other.decrypt('a', Stream.value(sealed)).drain<void>(),
        throwsA(isA<FileCipherException>()),
      );
    });
  });

  test('a detached copy reads and writes with the same key', () async {
    final plain = bytes(chunk * 2 + 5);
    final copy = await cipher.detached();
    final sealed = await seal('d', plain);
    final out = BytesBuilder();
    await for (final c in copy.decrypt('d', Stream.value(sealed))) {
      out.add(c);
    }
    expect(out.toBytes(), plain);
  });
}
