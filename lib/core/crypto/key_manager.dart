import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../utils/result.dart';

class KeyManager {
  KeyManager({this._storage = dekStorage, this._wipeStorage = dekWipeStorage});

  /// The plugin's default `resetOnError: true` deletes the DEK when the
  /// keystore fails to unwrap it, even transiently: a restart would have fixed
  /// what becomes a lost key.
  static const dekStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
  );

  /// Writing a new key or deleting it already gives up the old one, so here
  /// the plugin may clear a keystore entry that no longer works.
  static const dekWipeStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: true),
  );

  static const _dekKey = 'dek_v1';
  final FlutterSecureStorage _storage;
  final FlutterSecureStorage _wipeStorage;

  /// A missing DEK is only regenerated when no DB exists yet: with an existing
  /// DB a fresh key would silently orphan every encrypted field. Without a DB
  /// an unreadable DEK guards nothing, so it is replaced too.
  Future<Result<Uint8List>> loadOrCreate({required bool dbExists}) async {
    String? stored;
    try {
      stored = await _storage.read(key: _dekKey);
    } catch (e) {
      if (dbExists) return Err(CryptoFailure('keystore error: $e'));
    }
    try {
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
    await _wipeStorage.write(key: _dekKey, value: base64Encode(dek));
    return dek;
  }

  Future<void> delete() => _wipeStorage.delete(key: _dekKey);
}
