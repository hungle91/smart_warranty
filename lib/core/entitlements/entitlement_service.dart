import 'dart:async';

import 'package:logging/logging.dart';

import '../utils/clock.dart';
import '../utils/result.dart';
import 'entitlement_cache_store.dart';
import 'feature_gate.dart';
import 'purchases_gateway.dart';

const premiumGrace = Duration(days: 3);

final _log = Logger('EntitlementService');

/// Premium state that survives being offline. The cache is trusted until
/// [premiumGrace] after it expires, and not while the clock reads earlier
/// than the last cache write; live data from the store wins over it.
/// Client-only by design (ADR-11).
/// With an empty [apiKey] the SDK is never touched and the user is Free.
class EntitlementService {
  EntitlementService({
    required this._gateway,
    required this._cache,
    required this._clock,
    required this._apiKey,
  });

  final PurchasesGateway _gateway;
  final EntitlementCacheStore _cache;
  final Clock _clock;
  final String _apiKey;
  final _changes = StreamController<Entitlement>.broadcast();
  StreamSubscription<PremiumSnapshot>? _live;
  var _current = Entitlement.free;
  var _connected = false;
  var _hasLive = false;

  bool get _enabled => _apiKey.isNotEmpty;

  Entitlement get current => _current;
  Stream<Entitlement> get stream => _changes.stream;

  Future<Entitlement> loadCached() async {
    if (!_enabled) return _current;
    try {
      final cached = await _cache.read();
      _set(cached == null ? Entitlement.free : _fromCache(cached));
    } on Object catch (e) {
      _log.warning('entitlement cache unreadable', e);
    }
    return _current;
  }

  /// When Premium last ran out, or null if it never did (or lasts forever).
  Future<DateTime?> premiumEndedAt() async {
    if (!_enabled) return null;
    try {
      return (await _cache.read())?.expiresAt;
    } on Object catch (e) {
      _log.warning('entitlement cache unreadable', e);
      return null;
    }
  }

  Future<void> init() async {
    if (!_enabled) return;
    await loadCached();
    await _connect();
  }

  /// Re-evaluates the cache when the app returns to the foreground, and
  /// retries a connection that failed earlier. Live data, once received,
  /// stays authoritative.
  Future<void> refresh() async {
    if (!_enabled) return;
    if (!_hasLive) await loadCached();
    if (!_connected) await _connect();
  }

  Future<void> _connect() async {
    try {
      await _gateway.configure(_apiKey);
      _live ??= _gateway.customerInfo.listen(
        _apply,
        onError: (Object e) => _log.warning('customer info failed', e),
      );
      _connected = true;
    } on Object catch (e) {
      _log.warning('purchase SDK unavailable', e);
    }
  }

  Future<Result<Entitlement>> restore() async {
    if (!_enabled) return const Ok(Entitlement.free);
    try {
      await _apply(await _gateway.restore());
      return Ok(_current);
    } on Object catch (e) {
      _log.warning('restore failed', e);
      return Err(UnknownFailure('restore failed: $e'));
    }
  }

  /// Never throws; the paywall maps the outcome to a message.
  Future<PurchaseOutcome> purchase(PremiumPlan plan) async {
    if (!_enabled) return const PurchaseFailed();
    try {
      final outcome = await _gateway.purchase(plan);
      if (outcome is Purchased) await _apply(outcome.snapshot);
      if (outcome is PurchaseAlreadyOwned) return await _claimOwned();
      return outcome;
    } on Object catch (e) {
      _log.warning('purchase failed', e);
      return const PurchaseFailed();
    }
  }

  /// The store already has this purchase on the account, so it is restored
  /// instead of reported as a failure.
  Future<PurchaseOutcome> _claimOwned() async {
    final snapshot = await _gateway.restore();
    await _apply(snapshot);
    return snapshot.isPremium ? Purchased(snapshot) : const PurchaseFailed();
  }

  Future<PremiumSnapshot?> cachedStatus() async {
    try {
      return await _cache.read();
    } on Object {
      return null;
    }
  }

  Future<Result<List<PremiumPackage>>> offerings() async {
    if (!_enabled) return const Ok([]);
    try {
      return Ok(await _gateway.currentOffering());
    } on Object catch (e) {
      _log.warning('offering failed', e);
      return Err(UnknownFailure('offering failed: $e'));
    }
  }

  Future<void> dispose() async {
    await _live?.cancel();
    await _changes.close();
  }

  Future<void> _apply(PremiumSnapshot live) async {
    _hasLive = true;
    _set(live.isPremium ? Entitlement.premium : Entitlement.free);
    try {
      await _cache.write(live);
    } on Object catch (e) {
      _log.warning('entitlement cache not written', e);
    }
  }

  Entitlement _fromCache(PremiumSnapshot s) {
    if (!s.isPremium) return Entitlement.free;
    final now = _clock();
    final cachedAt = s.cachedAt;
    if (cachedAt != null && now.isBefore(cachedAt)) {
      // Turning the clock back would otherwise stretch the cache forever.
      _log.warning('clock is before the last cache write, cache ignored');
      return Entitlement.free;
    }
    final end = s.expiresAt;
    final valid = end == null || !now.isAfter(end.add(premiumGrace));
    return valid ? Entitlement.premium : Entitlement.free;
  }

  void _set(Entitlement next) {
    if (next == _current) return;
    _current = next;
    if (!_changes.isClosed) _changes.add(next);
  }
}
