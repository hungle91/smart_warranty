import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../utils/result.dart';

class KeyManager {
  KeyManager(this._storage);

  static const _dekKey = 'dek_v1';
  final FlutterSecureStorage _storage;

  /// A missing DEK is only regenerated when no DB exists yet: with an existing
  /// DB a fresh key would silently orphan every encrypted field.
  Future<Result<Uint8List>> loadOrCreate({required bool dbExists}) async {
    try {
      final stored = await _storage.read(key: _dekKey);
      if (stored != null) return Ok(base64Decode(stored));
      if (dbExists) return const Err(KeyMissingFailure('DEK missing'));
      return Ok(await replace());
    } catch (e) {
      return Err(CryptoFailure('keystore error: $e'));
    }
  }

  /// Stores a fresh DEK in place of whatever is there. Anything encrypted
  /// with the old key can no longer be read.
  Future<Uint8List> replace() async {
    final rng = Random.secure();
    final dek = Uint8List.fromList(List.generate(32, (_) => rng.nextInt(256)));
    await _storage.write(key: _dekKey, value: base64Encode(dek));
    return dek;
  }

  Future<void> delete() => _storage.delete(key: _dekKey);
}
