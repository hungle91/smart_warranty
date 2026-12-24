import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../attachments/domain/attachment.dart';
import '../../reminders/domain/reminder_sync.dart';
import '../../taxonomy/domain/classifier_choice.dart';
import '../../../core/crypto/crypto_service.dart';
import '../../../core/db/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/text_fold.dart';
import '../domain/dates.dart';
import '../domain/deleted_retention.dart';
import '../domain/item.dart';
import '../domain/item_health.dart';
import '../domain/item_query.dart';
import '../domain/item_repository.dart';
import '../domain/coverage.dart';
import '../domain/warranty_period.dart';
import 'item_rows.dart';

class DriftItemRepository implements ItemRepository {
  DriftItemRepository(this._db, this._crypto, this._clock, [this._reminders]);

  final AppDatabase _db;
  final Result<CryptoService> _crypto;
  final Clock _clock;
  final ReminderSync? _reminders;

  static const _table = 'items';

  CryptoService? get _cryptoOrNull {
    final crypto = _crypto;
    return crypto is Ok<CryptoService> ? crypto.value : null;
  }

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
    final companion = await _toCompanion(
      stored,
      (crypto as Ok<CryptoService>).value,
    );
    await _db.transaction(() async {
      await _db.into(_db.items).insert(companion);
      await _writeCoverages(stored);
      await _reminders?.syncItem(item.id);
    });
    await _reminders?.notifyChanged();
    return get(item.id);
  });

  @override
  Future<Result<void>> createMany(List<Item> items) => _guard<void>(() async {
    final crypto = _crypto;
    if (crypto is Err<CryptoService>) return Err(crypto.failure);
    if (items.any((i) => i.isNew)) {
      return const Err(ValidationFailure('item id required'));
    }
    final now = _clock();
    final companions = [
      for (final i in items)
        await _toCompanion(
          i.copyWith(createdAt: now, updatedAt: now, rev: 0),
          (crypto as Ok<CryptoService>).value,
        ),
    ];
    await _db.transaction(() async {
      for (final (i, c) in companions.indexed) {
        await _db.into(_db.items).insert(c);
        await _writeCoverages(items[i].copyWith(updatedAt: now));
        await _reminders?.syncItem(items[i].id);
      }
    });
    return const Ok(null);
  });

  @override
  Future<Set<String>> allIds() async {
    final id = _db.items.id;
    final rows = await (_db.selectOnly(_db.items)..addColumns([id])).get();
    return {for (final r in rows) r.read(id)!};
  }

  @override
  Future<Result<Item>> update(Item item) => _guard(() async {
    final crypto = _crypto;
    if (crypto is Err<CryptoService>) return Err(crypto.failure);
    if (!item.encryptedFieldsLoaded) {
      return const Err(CryptoFailure('item without its encrypted fields'));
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
    final companion = await _toCompanion(
      stored,
      (crypto as Ok<CryptoService>).value,
    );
    await _db.transaction(() async {
      await (_db.update(
        _db.items,
      )..where((t) => t.id.equals(item.id))).write(companion);
      await _writeCoverages(stored);
      await _reminders?.syncItem(item.id);
    });
    await _reminders?.notifyChanged();
    return get(item.id);
  });

  @override
  Future<Result<Item>> get(String id) async {
    final row = await _row(id);
    if (row == null) return const Err(NotFoundFailure('item not found'));
    final crypto = _crypto;
    if (crypto is Err<CryptoService>) return Err(crypto.failure);
    final item = await _toItem(row, (crypto as Ok<CryptoService>).value);
    if (item is! Ok<Item>) return item;
    return Ok(_withCoverages(item.value, await _coverages(id)));
  }

  @override
  Future<Result<Item?>> findByBarcode(
    String code, {
    String? excludingId,
  }) async {
    final wanted = code.trim();
    if (wanted.isEmpty) return const Ok(null);
    final crypto = _crypto;
    if (crypto is Err<CryptoService>) return Err(crypto.failure);
    final row =
        await (_db.select(_db.items)
              ..where((t) => t.barcode.equals(wanted) & t.deletedAt.isNull())
              ..where((t) => t.id.equals(excludingId ?? '').not())
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return const Ok(null);
    return _toItem(row, (crypto as Ok<CryptoService>).value).then(
      (r) => switch (r) {
        Ok(:final value) => Ok<Item?>(value),
        Err(:final failure) => Err<Item?>(failure),
      },
    );
  }

  @override
  Future<WarrantyHistory?> lastWarrantyMonths({
    String? brand,
    String? categoryId,
  }) async {
    final rows =
        await (_db.select(_db.items)
              ..where(
                (t) => t.deletedAt.isNull() & t.warrantyMonths.isNotNull(),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .get();
    final wanted = foldForSearch(brand ?? '');
    if (wanted.isNotEmpty) {
      for (final r in rows) {
        if (foldForSearch(r.brand ?? '') == wanted) {
          return (months: r.warrantyMonths!, byBrand: true);
        }
      }
    }
    if (categoryId != null) {
      for (final r in rows) {
        if (r.categoryId == categoryId) {
          return (months: r.warrantyMonths!, byBrand: false);
        }
      }
    }
    return null;
  }

  @override
  Stream<Item?> watchOne(String id) {
    final service = _cryptoOrNull;
    final query = _db.select(_db.items)
      ..where((t) => t.id.equals(id) & t.deletedAt.isNull());
    return query.watchSingleOrNull().asyncMap(
      (row) async => row == null
          ? null
          : _withCoverages(
              await _toItemLenient(row, service),
              await _coverages(id),
            ),
    );
  }

  @override
  Stream<List<Item>> watchAll() => _live().watch().asyncMap(_listed);

  @override
  Future<List<Item>> loadFull([ItemQuery? query]) async {
    final service = _cryptoOrNull;
    final rows = await (query == null ? _live() : await _matching(query)).get();
    final coverages = await _coverages();
    return [
      for (final row in rows)
        _withCoverages(await _toItemLenient(row, service), coverages),
    ];
  }

  SimpleSelectStatement<$ItemsTable, ItemRow> _live() => _db.select(_db.items)
    ..where((t) => t.deletedAt.isNull())
    ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);

  @override
  Future<int> countLive() async {
    final count = _db.items.id.count();
    final query = _db.selectOnly(_db.items)
      ..addColumns([count])
      ..where(_db.items.deletedAt.isNull());
    return (await query.getSingle()).read(count) ?? 0;
  }

  @override
  Stream<List<Item>> watchDeleted() {
    final cutoff = _clock().subtract(deletedItemRetention);
    final query = _db.select(_db.items)
      ..where(
        (t) => t.deletedAt.isBiggerThanValue(cutoff.millisecondsSinceEpoch),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]);
    return query.watch().asyncMap(_listed);
  }

  @override
  Stream<List<Item>> watchList(ItemQuery q) async* {
    yield* (await _matching(q)).watch().asyncMap(_listed);
  }

  Future<SimpleSelectStatement<$ItemsTable, ItemRow>> _matching(
    ItemQuery q,
  ) async {
    final crypto = _crypto;
    final text = q.text.trim();
    final serialHash = text.isEmpty || crypto is! Ok<CryptoService>
        ? null
        : await crypto.value.serialHash(text);
    final tokens = searchTokens(text);
    final today = toEpochDay(q.today);

    return _db.select(_db.items)
      ..where((t) {
        Expression<bool> match = const Constant(true);
        if (tokens.isNotEmpty) {
          Expression<bool> words = const Constant(true);
          for (final token in tokens) {
            words =
                words &
                t.searchKey.like('%${_escapeLike(token)}%', escapeChar: r'\');
          }
          match = serialHash == null
              ? words
              : words | t.serialHash.equals(serialHash);
        }
        return t.deletedAt.isNull() &
            match &
            _statusClause(t, q.status, today, q.expiringSoonDays) &
            _classifierClause(t.categoryId, q.category) &
            _classifierClause(t.roomId, q.room) &
            _classifierClause(t.responsibleMemberId, q.responsible) &
            _missingClause(t, q.missing);
      })
      ..orderBy(
        _ordering(q.sort, q.primaryCurrency, today, q.expiringSoonDays),
      );
  }

  @override
  Stream<ItemSummary> watchSummary({
    required DateTime today,
    required int expiringSoonDays,
    required String primaryCurrency,
  }) {
    final i = _db.items;
    final day = toEpochDay(today);
    final total = i.id.count();
    final active = i.id.count(
      filter: i.coverageEnd.isBiggerThanValue(day + expiringSoonDays),
    );
    final soon = i.id.count(
      filter: i.coverageEnd.isBetweenValues(day, day + expiringSoonDays),
    );
    final expired = i.id.count(filter: i.coverageEnd.isSmallerThanValue(day));
    final query = _db.selectOnly(i)
      ..addColumns([total, active, soon, expired])
      ..where(i.deletedAt.isNull());
    final priced = i.id.count();
    final sum = i.priceMinor.sum();
    final byCurrency = _db.selectOnly(i)
      ..addColumns([i.currency, priced, sum])
      ..where(i.deletedAt.isNull() & i.priceMinor.isNotNull())
      ..groupBy([i.currency]);
    // The count query fires on every items change, so the totals are re-read with it.
    return query.watchSingle().asyncMap((row) async {
      final totals = [
        for (final r in await byCurrency.get())
          CurrencyTotal(r.read(i.currency)!, r.read(priced)!, r.read(sum)!),
      ];
      return ItemSummary(
        total: row.read(total) ?? 0,
        active: row.read(active) ?? 0,
        expiringSoon: row.read(soon) ?? 0,
        expired: row.read(expired) ?? 0,
        values: orderCurrencyTotals(totals, primaryCurrency),
      );
    });
  }

  @override
  Stream<ItemHealth> watchHealth() {
    final i = _db.items;
    final total = i.id.count();
    final missing = {
      for (final m in MissingInfo.values)
        m: i.id.count(filter: _missingClause(i, m)),
    };
    final incomplete = i.id.count(
      filter:
          _missingClause(i, MissingInfo.warranty) |
          _missingClause(i, MissingInfo.receipt) |
          _missingClause(i, MissingInfo.photo),
    );
    final query = _db.selectOnly(i)
      ..addColumns([total, ...missing.values, incomplete])
      ..where(i.deletedAt.isNull());
    return query.watchSingle().map((row) {
      int read(Expression<int> column) => row.read(column) ?? 0;
      return ItemHealth(
        total: read(total),
        missingWarranty: read(missing[MissingInfo.warranty]!),
        missingReceipt: read(missing[MissingInfo.receipt]!),
        missingPhoto: read(missing[MissingInfo.photo]!),
        missingSerial: read(missing[MissingInfo.serial]!),
        incomplete: read(incomplete),
      );
    });
  }

  Expression<bool> _missingClause($ItemsTable t, MissingInfo? missing) =>
      switch (missing) {
        null => const Constant(true),
        MissingInfo.warranty => t.coverageEnd.isNull(),
        MissingInfo.serial => t.serialHash.isNull(),
        MissingInfo.receipt => _hasNoFile(t, (a) => _isKind(a, .receipt)),
        // The same photos as `watchProductPhotos`: a PDF is no picture.
        MissingInfo.photo => _hasNoFile(
          t,
          (a) =>
              _isKind(a, .photo) & a.mimeType.equals('application/pdf').not(),
        ),
      };

  static Expression<bool> _isKind($AttachmentsTable a, AttachmentKind kind) =>
      a.kind.equals(kind.code);

  Expression<bool> _hasNoFile(
    $ItemsTable t,
    Expression<bool> Function($AttachmentsTable a) test,
  ) {
    final a = _db.attachments;
    return t.id.isNotInQuery(
      _db.selectOnly(a)
        ..addColumns([a.itemId])
        ..where(a.deletedAt.isNull() & test(a)),
    );
  }

  static String _escapeLike(String s) =>
      s.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}');

  Expression<bool> _statusClause(
    $ItemsTable t,
    StatusFilter status,
    int today,
    int soonDays,
  ) => switch (status) {
    StatusFilter.all => const Constant(true),
    StatusFilter.active => t.coverageEnd.isBiggerThanValue(today + soonDays),
    StatusFilter.expired => t.coverageEnd.isSmallerThanValue(today),
    StatusFilter.expiringSoon => t.coverageEnd.isBetweenValues(
      today,
      today + soonDays,
    ),
  };

  Expression<bool> _classifierClause(
    GeneratedColumn<String> column,
    ClassifierChoice filter,
  ) {
    if (!filter.narrows) return const Constant(true);
    final id = filter.id;
    return id == null ? column.isNull() : column.equals(id);
  }

  /// Prices in different currencies cannot be compared, so the price order
  /// lists the user's own currency first and keeps each currency together.
  List<OrderingTerm Function($ItemsTable)> _ordering(
    SortMode sort,
    String primaryCurrency,
    int today,
    int soonDays,
  ) {
    OrderingTerm nullsLast(Expression<Object> column) =>
        OrderingTerm.asc(column.isNull());
    final lead = <OrderingTerm Function($ItemsTable)>[
      ...switch (sort) {
        // The groups of ExpiryGroup, in order: needs attention (expiring soon,
        // then expired within the grace period), in warranty, no date, long
        // expired. Within a group: soonest end first, latest expired first.
        SortMode.expiry => [
          (t) => OrderingTerm.asc(
            CustomExpression<int>(
              'CASE WHEN coverage_end IS NULL THEN ${ExpiryGroup.noDate.index} '
              'WHEN coverage_end > ${today + soonDays} '
              'THEN ${ExpiryGroup.active.index} '
              'WHEN coverage_end >= ${today - attentionGraceDays} '
              'THEN ${ExpiryGroup.attention.index} '
              'ELSE ${ExpiryGroup.expired.index} END',
            ),
          ),
          (t) => OrderingTerm.asc(t.coverageEnd.isSmallerThanValue(today)),
          (t) => OrderingTerm.asc(
            CustomExpression<int>(
              'CASE WHEN coverage_end >= $today THEN coverage_end '
              'ELSE -coverage_end END',
            ),
          ),
        ],
        SortMode.name => [(t) => OrderingTerm.asc(t.nameKey)],
        SortMode.purchaseDate => [
          (t) => nullsLast(t.purchaseDate),
          (t) => OrderingTerm.desc(t.purchaseDate),
        ],
        SortMode.price => [
          (t) => nullsLast(t.priceMinor),
          (t) => OrderingTerm.asc(t.currency.equals(primaryCurrency).not()),
          (t) => OrderingTerm.asc(t.currency),
          (t) => OrderingTerm.desc(t.priceMinor),
        ],
      },
    ];
    return [
      ...lead,
      (t) => OrderingTerm.asc(t.searchKey),
      (t) => OrderingTerm.asc(t.id),
    ];
  }

  Future<List<Item>> _listed(List<ItemRow> rows) async {
    final coverages = await _coverages();
    return [
      for (final row in rows)
        _withCoverages(
          itemFromRow(row).copyWith(encryptedFieldsLoaded: false),
          coverages,
        ),
    ];
  }

  static final _knownKinds = [for (final k in CoverageKind.values) k.code];

  SimpleSelectStatement<$CoveragesTable, CoverageRow> _liveCoverages([
    String? itemId,
  ]) => _db.select(_db.coverages)
    ..where(
      (t) =>
          t.deletedAt.isNull() &
          t.kind.isIn(_knownKinds) &
          (itemId == null ? const Constant(true) : t.itemId.equals(itemId)),
    )
    ..orderBy([
      (t) => OrderingTerm.asc(t.startDate),
      (t) => OrderingTerm.asc(t.id),
    ]);

  /// Live coverages by item id. A kind this version does not know is left in
  /// the table and out of the item.
  Future<Map<String, List<Coverage>>> _coverages([String? itemId]) async {
    final byItem = <String, List<Coverage>>{};
    for (final r in await _liveCoverages(itemId).get()) {
      byItem.putIfAbsent(r.itemId, () => []).add(coverageFromRow(r)!);
    }
    return byItem;
  }

  Item _withCoverages(Item item, Map<String, List<Coverage>> coverages) =>
      item.copyWith(coverages: coverages[item.id] ?? const []);

  /// Brings the stored coverages in line with [item]'s and sets its coverage
  /// end. Runs in the caller's transaction.
  Future<void> _writeCoverages(Item item) async {
    final now = item.updatedAt!.millisecondsSinceEpoch;
    final existing = {
      for (final r in await _liveCoverages(item.id).get()) r.id: r,
    };
    for (final c in item.coverages) {
      final row = existing.remove(c.id);
      if (row != null && coverageFromRow(row) == c) continue;
      final values = CoveragesCompanion(
        kind: Value(c.kind.code),
        label: Value(c.label),
        startDate: Value(toEpochDay(c.start)),
        endDate: Value(toEpochDay(c.end)),
        provider: Value(c.provider),
        costMinor: Value(c.cost?.minor),
        currency: Value(c.cost?.currency),
        updatedAt: Value(now),
        deletedAt: const Value(null),
      );
      // A draft can name a coverage that was dropped since: it comes back.
      final stored =
          row ??
          await (_db.select(_db.coverages)
                ..where((t) => t.id.equals(c.id) & t.itemId.equals(item.id)))
              .getSingleOrNull();
      if (stored == null) {
        await _db
            .into(_db.coverages)
            .insert(
              values.copyWith(
                id: Value(c.id),
                itemId: Value(item.id),
                createdAt: Value(now),
              ),
            );
      } else {
        await (_db.update(_db.coverages)..where((t) => t.id.equals(c.id)))
            .write(values.copyWith(rev: Value(stored.rev + 1)));
      }
    }
    for (final gone in existing.values) {
      await (_db.update(
        _db.coverages,
      )..where((t) => t.id.equals(gone.id))).write(
        CoveragesCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          rev: Value(gone.rev + 1),
        ),
      );
    }
    await _db.refreshCoverageEnd(item.id);
  }

  @override
  Future<Result<void>> softDelete(String id) => _setDeleted(id, deleted: true);

  @override
  Future<Result<void>> restore(String id) => _setDeleted(id, deleted: false);

  @override
  Future<Result<void>> setRemindersEnabled(String id, bool enabled) =>
      _guard(() async {
        final existing = await _row(id);
        if (existing == null || existing.deletedAt != null) {
          return const Err(NotFoundFailure('item not found'));
        }
        if (existing.remindersEnabled == enabled) return const Ok(null);
        await _db.transaction(() async {
          await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
            ItemsCompanion(
              remindersEnabled: Value(enabled),
              updatedAt: Value(_clock().millisecondsSinceEpoch),
              rev: Value(existing.rev + 1),
            ),
          );
          await _reminders?.syncItem(id);
        });
        await _reminders?.notifyChanged();
        return const Ok(null);
      });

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
        await _db.transaction(() async {
          await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
            ItemsCompanion(
              deletedAt: Value(deleted ? now.millisecondsSinceEpoch : null),
              updatedAt: Value(now.millisecondsSinceEpoch),
              rev: Value(existing.rev + 1),
            ),
          );
          await _reminders?.syncItem(id);
        });
        await _reminders?.notifyChanged();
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

  /// A form draft can outlive the category, room or member it names, and the
  /// foreign key would then refuse the whole item.
  Future<String?> _knownId(
    TableInfo<Table, Object?> table,
    GeneratedColumn<String> column,
    String? id,
  ) async {
    if (id == null) return null;
    final found =
        await (_db.selectOnly(table)
              ..addColumns([column])
              ..where(column.equals(id)))
            .getSingleOrNull();
    return found?.read(column);
  }

  Future<ItemsCompanion> _toCompanion(Item i, CryptoService crypto) async {
    final serial = i.serial == null || i.serial!.isEmpty ? null : i.serial;
    final end = i.warrantyEnd;
    return ItemsCompanion(
      id: Value(i.id),
      name: Value(i.name),
      categoryId: Value(
        await _knownId(_db.categories, _db.categories.id, i.categoryId),
      ),
      roomId: Value(await _knownId(_db.rooms, _db.rooms.id, i.roomId)),
      responsibleMemberId: Value(
        await _knownId(
          _db.householdMembers,
          _db.householdMembers.id,
          i.responsibleMemberId,
        ),
      ),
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
      searchKey: Value(buildSearchKey(i.name, i.brand, i.model, i.retailer)),
      nameKey: Value(foldForSearch(i.name)),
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
      itemFromRow(
        row,
        serial: (serial as Ok<String?>).value,
        invoiceNo: (invoice as Ok<String?>).value,
        notes: (notes as Ok<String?>).value,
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
    return itemFromRow(
      row,
      serial: serial,
      invoiceNo: invoice,
      notes: notes,
    ).copyWith(encryptedFieldsLoaded: readable);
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
}
