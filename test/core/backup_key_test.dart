import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/backup_key.dart';

Uint8List _bytes(int n, int seed) =>
    Uint8List.fromList(List.generate(n, (i) => (i * 5 + seed) & 0xff));

void main() {
  final key = BackupKey(
    bytes: _bytes(32, 1),
    salt: _bytes(16, 2),
    iterations: 600000,
  );

  test('what is written reads back the same', () {
    final back = BackupKey.decode(key.encode())!;

    expect(back.bytes, key.bytes);
    expect(back.salt, key.salt);
    expect(back.iterations, 600000);
    expect(back.mark, key.mark);
  });

  test('the mark tells keys apart without giving the key away', () {
    final other = BackupKey(
      bytes: key.bytes,
      salt: _bytes(16, 3),
      iterations: 600000,
    );

    expect(other.mark, isNot(key.mark));
    expect(key.mark, isNot(contains(base64Encode(key.bytes))));
  });

  test('anything else is not a key', () {
    String written({Object? k, Object? s, Object? i}) => jsonEncode({
      'key': k ?? base64Encode(key.bytes),
      'salt': s ?? base64Encode(key.salt),
      'iterations': i ?? 600000,
    });

    for (final text in [
      '',
      'not json',
      '[]',
      '{}',
      written(k: base64Encode(_bytes(31, 1))),
      written(s: base64Encode(_bytes(8, 2))),
      written(i: 0),
      written(i: '600000'),
      written(k: 'not base64 !'),
    ]) {
      expect(BackupKey.decode(text), isNull, reason: text);
    }
  });
}
