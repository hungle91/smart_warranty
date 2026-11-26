import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart';

import '../../../core/crypto/crypto_service.dart';
import '../../../core/db/app_database.dart';
import '../../../core/utils/result.dart';
import '../application/item_draft_store.dart';
import '../application/item_form_state.dart';

/// Drafts hold serial, invoice number and notes, so the whole JSON is
/// encrypted before it is written to the plain `settings` table.
class SettingsDraftStore implements ItemDraftStore {
  SettingsDraftStore(this._db, this._crypto);

  final AppDatabase _db;
  final Result<CryptoService> _crypto;

  /// A save awaits encryption before it writes, so without this a clear
  /// called later could land first and leave a stale draft behind.
  Future<void> _queue = Future.value();

  Future<void> _enqueue(Future<void> Function() write) {
    final done = _queue.then((_) => write());
    _queue = done.catchError((_) {});
    return done;
  }

  String _settingKey(String key) => 'draft_item_$key';

  @override
  Future<ItemFormValues?> load(String key, String locale) async {
    final crypto = _crypto;
    if (crypto is! Ok<CryptoService>) return null;
    final row = await (_db.select(
      _db.settings,
    )..where((t) => t.key.equals(_settingKey(key)))).getSingleOrNull();
    if (row == null) return null;
    try {
      final r = await crypto.value.decryptField(
        base64Decode(row.value),
        'settings',
        'value',
        _settingKey(key),
      );
      if (r is Ok<String>) {
        return ItemFormValues.fromJson(
          jsonDecode(r.value) as Map<String, Object?>,
          locale,
        );
      }
    } on Object {
      // fall through to cleanup
    }
    await clear(key);
    return null;
  }

  @override
  Future<void> save(String key, ItemFormValues values, String locale) =>
      _enqueue(() => _save(key, values, locale));

  Future<void> _save(String key, ItemFormValues values, String locale) async {
    final crypto = _crypto;
    if (crypto is! Ok<CryptoService>) return;
    final Uint8List blob = await crypto.value.encryptField(
      jsonEncode(values.toJson(locale)),
      'settings',
      'value',
      _settingKey(key),
    );
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: _settingKey(key),
            value: base64Encode(blob),
          ),
        );
  }

  @override
  Future<void> clear(String key) => _enqueue(
    () => (_db.delete(
      _db.settings,
    )..where((t) => t.key.equals(_settingKey(key)))).go(),
  );
}
