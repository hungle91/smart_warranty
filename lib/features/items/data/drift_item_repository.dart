import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../../core/crypto/crypto_service.dart';
import '../../../core/db/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../domain/dates.dart';
import '../domain/item.dart';
import '../domain/item_repository.dart';
import '../domain/money.dart';
import '../domain/warranty_period.dart';

class DriftItemRepository implements ItemRepository {
  DriftItemRepository(this._db, this._crypto, this._clock);

  final AppDatabase _db;
  final Result<CryptoService> _crypto;
  final Clock _clock;

  static const _table = 'items';

  Future<Result<T>> _guard<T>(Future<Result<T>> Function() body) async {
    try {
      return await body();
    } on SqliteException catch (e) {
      return Err(
        e.resultCode == 13
            ? StorageFullFailure(e.message)
            : UnknownFailure(e.message),
      );
    }
  }

  @override
  Future<Result<Item>> create(Item item) => _guard(() async {
    final crypto = _crypto;
    if (crypto is Err<CryptoService>) return Err(crypto.failure);
    if (item.isNew) return const Err(ValidationFailure('item id required'));
    final now = _clock();
    final stored = item.copyWith(createdAt: now, updatedAt: now, rev: 0);
    await _db
        .into(_db.items)
        .insert(
          await _toCompanion(stored, (crypto as Ok<CryptoService>).value),
        );
    return get(item.id);
  });

  @override
  Future<Result<Item>> update(Item item) => _guard(() async {
    final crypto = _crypto;
    if (crypto is Err<CryptoService>) return Err(crypto.failure);
    if (!item.fieldsReadable) {
      return const Err(CryptoFailure('item has unreadable encrypted fields'));
    }
    final existing = await _row(item.id);
    if (existing == null || existing.deletedAt != null) {
      return const Err(NotFoundFailure('item not found'));
    }
    if (item.rev != existing.rev) {
      return const Err(ValidationFailure(staleRevisionMessage));
    }
    final stored = item.copyWith(
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        existing.createdAt,
        isUtc: true,
      ),
      updatedAt: _clock(),
      rev: existing.rev + 1,
    );
    await (_db.update(_db.items)..where((t) => t.id.equals(item.id))).write(
      await _toCompanion(stored, (crypto as Ok<CryptoService>).value),
    );
    return get(item.id);
  });

  @override
  Future<Result<Item>> get(String id) async {
    final row = await _row(id);
    if (row == null) return const Err(NotFoundFailure('item not found'));
    final crypto = _crypto;
    if (crypto is Err<CryptoService>) return Err(crypto.failure);
    return _toItem(row, (crypto as Ok<CryptoService>).value);
  }

  @override
  Stream<List<Item>> watchAll() {
    final query = _db.select(_db.items)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().asyncMap((rows) async {
      final crypto = _crypto;
      final service = crypto is Ok<CryptoService> ? crypto.value : null;
      return [for (final row in rows) await _toItemLenient(row, service)];
    });
  }

  @override
  Future<Result<void>> softDelete(String id) => _setDeleted(id, deleted: true);

  @override
  Future<Result<void>> restore(String id) => _setDeleted(id, deleted: false);

  @override
  Future<PurgedItems> purgeDeletedBefore(DateTime cutoff) {
    final ms = cutoff.millisecondsSinceEpoch;
    return _db.transaction(() async {
      final expired = _db.selectOnly(_db.items)
        ..addColumns([_db.items.id])
        ..where(
          _db.items.deletedAt.isNotNull() &
              _db.items.deletedAt.isSmallerThanValue(ms),
        );
      final rows = await (_db.select(
        _db.attachments,
      )..where((t) => t.itemId.isInQuery(expired))).get();
      final paths = [
        for (final r in rows) ...[r.blobPath, ?r.thumbPath],
      ];
      final count =
          await (_db.delete(_db.items)..where(
                (t) =>
                    t.deletedAt.isNotNull() &
                    t.deletedAt.isSmallerThanValue(ms),
              ))
              .go();
      return PurgedItems(count, paths);
    });
  }

  Future<Result<void>> _setDeleted(String id, {required bool deleted}) =>
      _guard(() async {
        final existing = await _row(id);
        if (existing == null) {
          return const Err(NotFoundFailure('item not found'));
        }
        if ((existing.deletedAt != null) == deleted) return const Ok(null);
        final now = _clock();
        await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
          ItemsCompanion(
            deletedAt: Value(deleted ? now.millisecondsSinceEpoch : null),
            updatedAt: Value(now.millisecondsSinceEpoch),
            rev: Value(existing.rev + 1),
          ),
        );
        return const Ok(null);
      });

  Future<ItemRow?> _row(String id) =>
      (_db.select(_db.items)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<Uint8List?> _enc(
    CryptoService crypto,
    String? plain,
    String column,
    String id,
  ) async => plain == null || plain.isEmpty
      ? null
      : crypto.encryptField(plain, _table, column, id);

  Future<ItemsCompanion> _toCompanion(Item i, CryptoService crypto) async {
    final serial = i.serial == null || i.serial!.isEmpty ? null : i.serial;
    final end = i.warrantyEnd;
    return ItemsCompanion(
      id: Value(i.id),
      name: Value(i.name),
      categoryId: Value(i.categoryId),
      roomId: Value(i.roomId),
      brand: Value(i.brand),
      model: Value(i.model),
      serialEnc: Value(await _enc(crypto, serial, 'serial_enc', i.id)),
      serialHash: Value(
        serial == null ? null : await crypto.serialHash(serial),
      ),
      barcode: Value(i.barcode),
      purchaseDate: Value(
        i.purchaseDate == null ? null : toEpochDay(i.purchaseDate!),
      ),
      priceMinor: Value(i.price?.minor),
      currency: Value(i.price?.currency),
      retailer: Value(i.retailer),
      invoiceNoEnc: Value(
        await _enc(crypto, i.invoiceNo, 'invoice_no_enc', i.id),
      ),
      warrantyMonths: Value(switch (i.warranty) {
        WarrantyMonths(:final months) => months,
        _ => null,
      }),
      warrantyEnd: Value(end == null ? null : toEpochDay(end)),
      notesEnc: Value(await _enc(crypto, i.notes, 'notes_enc', i.id)),
      remindersEnabled: Value(i.remindersEnabled),
      reminderOffsetsOverride: Value(
        i.reminderOffsetsOverride == null
            ? null
            : jsonEncode(i.reminderOffsetsOverride),
      ),
      createdAt: Value(i.createdAt!.millisecondsSinceEpoch),
      updatedAt: Value(i.updatedAt!.millisecondsSinceEpoch),
      deletedAt: Value(i.deletedAt?.millisecondsSinceEpoch),
      rev: Value(i.rev),
    );
  }

  Future<Result<Item>> _toItem(ItemRow row, CryptoService crypto) async {
    final serial = await _dec(crypto, row.serialEnc, 'serial_enc', row.id);
    final invoice = await _dec(
      crypto,
      row.invoiceNoEnc,
      'invoice_no_enc',
      row.id,
    );
    final notes = await _dec(crypto, row.notesEnc, 'notes_enc', row.id);
    for (final r in [serial, invoice, notes]) {
      if (r is Err<String?>) return Err(r.failure);
    }
    return Ok(
      _build(
        row,
        (serial as Ok<String?>).value,
        (invoice as Ok<String?>).value,
        (notes as Ok<String?>).value,
      ),
    );
  }

  Future<Item> _toItemLenient(ItemRow row, CryptoService? crypto) async {
    var readable = true;
    Future<String?> lenient(Uint8List? blob, String column) async {
      if (blob == null) return null;
      final r = crypto == null
          ? null
          : await _dec(crypto, blob, column, row.id);
      if (r is Ok<String?>) return r.value;
      readable = false;
      return null;
    }

    final serial = await lenient(row.serialEnc, 'serial_enc');
    final invoice = await lenient(row.invoiceNoEnc, 'invoice_no_enc');
    final notes = await lenient(row.notesEnc, 'notes_enc');
    return _build(
      row,
      serial,
      invoice,
      notes,
    ).copyWith(fieldsReadable: readable);
  }

  Future<Result<String?>> _dec(
    CryptoService crypto,
    Uint8List? blob,
    String column,
    String id,
  ) async {
    if (blob == null) return const Ok(null);
    return switch (await crypto.decryptField(blob, _table, column, id)) {
      Ok(:final value) => Ok(value),
      Err(:final failure) => Err(failure),
    };
  }

  Item _build(ItemRow row, String? serial, String? invoice, String? notes) {
    DateTime ms(int v) => DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
    final WarrantyPeriod? warranty = row.warrantyMonths != null
        ? WarrantyMonths(row.warrantyMonths!)
        : row.warrantyEnd != null
        ? WarrantyUntil(fromEpochDay(row.warrantyEnd!))
        : null;
    return Item(
      id: row.id,
      name: row.name,
      categoryId: row.categoryId,
      roomId: row.roomId,
      brand: row.brand,
      model: row.model,
      serial: serial,
      barcode: row.barcode,
      purchaseDate: row.purchaseDate == null
          ? null
          : fromEpochDay(row.purchaseDate!),
      price: row.priceMinor == null || row.currency == null
          ? null
          : Money(row.priceMinor!, row.currency!),
      retailer: row.retailer,
      invoiceNo: invoice,
      warranty: warranty,
      notes: notes,
      remindersEnabled: row.remindersEnabled,
      reminderOffsetsOverride: row.reminderOffsetsOverride == null
          ? null
          : (jsonDecode(row.reminderOffsetsOverride!) as List).cast<int>(),
      createdAt: ms(row.createdAt),
      updatedAt: ms(row.updatedAt),
      deletedAt: row.deletedAt == null ? null : ms(row.deletedAt!),
      rev: row.rev,
    );
  }
}
