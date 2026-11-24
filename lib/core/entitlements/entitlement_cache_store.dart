import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../utils/clock.dart';
import 'purchases_gateway.dart';

/// The table holds one row; the schema rejects any other id.
const _singletonId = 1;

class EntitlementCacheStore {
  EntitlementCacheStore(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  Future<PremiumSnapshot?> read() async {
    final row = await (_db.select(
      _db.entitlementCache,
    )..where((t) => t.id.equals(_singletonId))).getSingleOrNull();
    if (row == null) return null;
    return PremiumSnapshot(
      isPremium: row.isPremium,
      productId: row.productId,
      expiresAt: row.expiresAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.expiresAt!, isUtc: true),
      willRenew: row.willRenew,
    );
  }

  Future<void> write(PremiumSnapshot snapshot) => _db
      .into(_db.entitlementCache)
      .insertOnConflictUpdate(
        EntitlementCacheCompanion.insert(
          id: const Value(_singletonId),
          isPremium: snapshot.isPremium,
          productId: Value(snapshot.productId),
          expiresAt: Value(snapshot.expiresAt?.millisecondsSinceEpoch),
          willRenew: Value(snapshot.willRenew),
          updatedAt: _clock().millisecondsSinceEpoch,
        ),
      );
}
