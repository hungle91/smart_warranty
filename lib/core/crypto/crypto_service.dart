import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../utils/result.dart';

class CryptoService {
  CryptoService(Uint8List dek) : _dek = SecretKey(dek);

  static const _version = 0x01;
  static const _nonceLen = 12;
  static const _tagLen = 16;

  final SecretKey _dek;
  final _aes = AesGcm.with256bits();
  SecretKey? _hmacKey;

  Future<Uint8List> encryptField(
    String plain,
    String table,
    String column,
    String rowId,
  ) async {
    final box = await _aes.encrypt(
      utf8.encode(plain),
      secretKey: _dek,
      aad: utf8.encode('$table:$column:$rowId'),
    );
    return Uint8List.fromList([
      _version,
      ...box.nonce,
      ...box.cipherText,
      ...box.mac.bytes,
    ]);
  }

  Future<Result<String>> decryptField(
    Uint8List blob,
    String table,
    String column,
    String rowId,
  ) async {
    if (blob.length < 1 + _nonceLen + _tagLen || blob[0] != _version) {
      return const Err(CryptoFailure('invalid ciphertext'));
    }
    final ctEnd = blob.length - _tagLen;
    try {
      final plain = await _aes.decrypt(
        SecretBox(
          blob.sublist(1 + _nonceLen, ctEnd),
          nonce: blob.sublist(1, 1 + _nonceLen),
          mac: Mac(blob.sublist(ctEnd)),
        ),
        secretKey: _dek,
        aad: utf8.encode('$table:$column:$rowId'),
      );
      return Ok(utf8.decode(plain));
    } on SecretBoxAuthenticationError {
      return const Err(CryptoFailure('authentication failed'));
    } on FormatException {
      return const Err(CryptoFailure('invalid plaintext encoding'));
    }
  }

  SecretKey? _fileKey;

  Future<SecretKey> fileKey() async =>
      _fileKey ??= await Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
        secretKey: _dek,
        nonce: const [],
        info: utf8.encode('smart_warranty:file'),
      );

  Future<String> serialHash(String serial) async {
    final key = _hmacKey ??= await Hkdf(hmac: Hmac.sha256(), outputLength: 32)
        .deriveKey(
          secretKey: _dek,
          nonce: const [],
          info: utf8.encode('smart_warranty:serial_hash'),
        );
    final mac = await Hmac.sha256().calculateMac(
      utf8.encode(serial.trim().toUpperCase()),
      secretKey: key,
    );
    return base64Url.encode(mac.bytes);
  }
}
