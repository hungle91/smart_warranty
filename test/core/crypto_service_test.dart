import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/utils/result.dart';

CryptoService svc([int fill = 1]) =>
    CryptoService(Uint8List.fromList(List.filled(32, fill)));

void main() {
  test('round-trip returns original plaintext', () async {
    final s = svc();
    final blob = await s.encryptField('SN-123', 'items', 'serial_enc', 'row1');
    expect(blob[0], 0x01);
    final r = await s.decryptField(blob, 'items', 'serial_enc', 'row1');
    expect((r as Ok<String>).value, 'SN-123');
  });

  test('flipping one byte fails with cryptoFailure', () async {
    final s = svc();
    final blob = await s.encryptField('SN-123', 'items', 'serial_enc', 'row1');
    blob[blob.length ~/ 2] ^= 0x01;
    final r = await s.decryptField(blob, 'items', 'serial_enc', 'row1');
    expect((r as Err<String>).failure, isA<CryptoFailure>());
  });

  test('different rowId (AAD) fails with cryptoFailure', () async {
    final s = svc();
    final blob = await s.encryptField('SN-123', 'items', 'serial_enc', 'row1');
    final r = await s.decryptField(blob, 'items', 'serial_enc', 'row2');
    expect((r as Err<String>).failure, isA<CryptoFailure>());
  });

  test(
    'truncated blob and wrong version byte fail with cryptoFailure',
    () async {
      final s = svc();
      final blob = await s.encryptField(
        'SN-123',
        'items',
        'serial_enc',
        'row1',
      );
      final short = await s.decryptField(
        Uint8List.fromList(blob.sublist(0, 10)),
        'items',
        'serial_enc',
        'row1',
      );
      expect((short as Err<String>).failure, isA<CryptoFailure>());
      blob[0] = 0x02;
      final wrong = await s.decryptField(blob, 'items', 'serial_enc', 'row1');
      expect((wrong as Err<String>).failure, isA<CryptoFailure>());
    },
  );

  test(
    'serial_hash stable per serial, differs across serials and keys',
    () async {
      final s = svc();
      final a = await s.serialHash('ABC');
      expect(await s.serialHash('ABC'), a);
      expect(await s.serialHash(' abc '), a);
      expect(await s.serialHash('ABD'), isNot(a));
      expect(await svc(2).serialHash('ABC'), isNot(a));
    },
  );
}
