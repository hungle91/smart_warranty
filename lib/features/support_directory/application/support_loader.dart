import '../../../core/utils/clock.dart';
import '../domain/support_directory.dart';
import '../domain/support_ports.dart';

sealed class SupportLookup {
  const SupportLookup();
}

class SupportReady extends SupportLookup {
  const SupportReady(
    this.directory,
    this.fetchedAt, {
    this.refreshFailed = false,
  });

  final SupportDirectory directory;
  final DateTime fetchedAt;

  /// The cache was due for a refresh that did not succeed.
  final bool refreshFailed;
}

class SupportNotPublished extends SupportLookup {
  const SupportNotPublished();
}

class SupportOffline extends SupportLookup {
  const SupportOffline();
}

/// Design section 6.10: downloads only when asked, keeps a signed copy for
/// 30 days and verifies it again on every read.
class SupportLoader {
  SupportLoader({
    required this.cache,
    required this.fetcher,
    required this.verify,
    required this.clock,
  });

  final SupportCache cache;
  final SupportFetcher fetcher;
  final SignatureCheck verify;
  final Clock clock;

  Future<SupportLookup> load(String country) async {
    final cached = await _readCache(country);
    final now = clock();
    final age = cached == null ? null : now.difference(cached.entry.fetchedAt);
    // A negative age means the clock moved back: refresh rather than trust it.
    if (cached != null && !age!.isNegative && age < supportCacheMaxAge) {
      return SupportReady(cached.directory, cached.entry.fetchedAt);
    }
    final fetch = await fetcher.fetch(country, etag: cached?.entry.etag);
    switch (fetch) {
      case NotModified() when cached != null:
        final e = cached.entry;
        await _store(
          country,
          SupportCacheEntry(
            bytes: e.bytes,
            signature: e.signature,
            etag: e.etag,
            fetchedAt: now,
          ),
        );
        return SupportReady(cached.directory, now);
      case Fetched(:final bytes, :final signature, :final etag):
        final directory = await _verified(bytes, signature, country);
        if (directory != null &&
            (cached == null || directory.version >= cached.directory.version)) {
          await _store(
            country,
            SupportCacheEntry(
              bytes: bytes,
              signature: signature,
              etag: etag,
              fetchedAt: now,
            ),
          );
          return SupportReady(directory, now);
        }
      case NotPublished() when cached == null:
        return const SupportNotPublished();
      case _:
    }
    return cached == null
        ? const SupportOffline()
        : SupportReady(
            cached.directory,
            cached.entry.fetchedAt,
            refreshFailed: true,
          );
  }

  /// A file that was downloaded and verified is shown even if it cannot be
  /// kept; the next lookup downloads it again.
  Future<void> _store(String country, SupportCacheEntry entry) async {
    try {
      await cache.write(country, entry);
    } on Object {
      return;
    }
  }

  /// No download: Item details only shows what is already on the phone.
  Future<SupportContact?> cachedContact(String country, String brand) async =>
      (await _readCache(country))?.directory.match(brand);

  Future<({SupportCacheEntry entry, SupportDirectory directory})?> _readCache(
    String country,
  ) async {
    final SupportCacheEntry? entry;
    try {
      entry = await cache.read(country);
    } on Object {
      return null;
    }
    if (entry == null) return null;
    final directory = await _verified(entry.bytes, entry.signature, country);
    return directory == null ? null : (entry: entry, directory: directory);
  }

  Future<SupportDirectory?> _verified(
    List<int> bytes,
    List<int> signature,
    String country,
  ) async {
    try {
      if (!await verify(bytes, signature)) return null;
    } on Object {
      return null;
    }
    return parseSupportDirectory(bytes, country: country);
  }
}
