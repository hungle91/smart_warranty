import 'dart:io';

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/support_directory/application/support_loader.dart';
import 'package:smart_warranty/features/support_directory/domain/support_ports.dart';

List<int> file(int version, {String brand = 'samsung'}) => utf8.encode(
  jsonEncode({
    'format': 1,
    'country': 'VN',
    'version': version,
    'entries': [
      {
        'brand_key': brand,
        'support_url': 'https://example.com/support',
        'phone': ['1800 1234'],
        'verified_on': '2026-11-01',
      },
    ],
  }),
);

const good = [1];
const bad = [0];

class MemoryCache implements SupportCache {
  final store = <String, SupportCacheEntry>{};

  @override
  Future<SupportCacheEntry?> read(String country) async => store[country];

  @override
  Future<void> write(String country, SupportCacheEntry entry) async =>
      store[country] = entry;
}

class FailingWriteCache extends MemoryCache {
  @override
  Future<void> write(String country, SupportCacheEntry entry) =>
      throw FileSystemException('disk full');
}

class StubFetcher implements SupportFetcher {
  StubFetcher(this.result);

  SupportFetch result;
  final etags = <String?>[];

  @override
  Future<SupportFetch> fetch(String country, {String? etag}) async {
    etags.add(etag);
    return result;
  }
}

void main() {
  final now = DateTime.utc(2026, 11, 28);
  late MemoryCache cache;
  late StubFetcher fetcher;
  late SupportLoader loader;

  SupportCacheEntry cached(int version, {int ageDays = 1, List<int>? sig}) =>
      SupportCacheEntry(
        bytes: file(version),
        signature: sig ?? good,
        etag: '"v$version"',
        fetchedAt: now.subtract(Duration(days: ageDays)),
      );

  setUp(() {
    cache = MemoryCache();
    fetcher = StubFetcher(const FetchFailed());
    loader = SupportLoader(
      cache: cache,
      fetcher: fetcher,
      verify: (data, sig) async => sig.first == 1,
      clock: () => now,
    );
  });

  test('a fresh cache is used without a download', () async {
    cache.store['VN'] = cached(2);
    final r = await loader.load('VN') as SupportReady;
    expect(r.directory.version, 2);
    expect(r.refreshFailed, isFalse);
    expect(fetcher.etags, isEmpty);
  });

  test('no cache: downloads, verifies and stores', () async {
    fetcher.result = Fetched(bytes: file(1), signature: good, etag: '"a"');
    final r = await loader.load('VN') as SupportReady;
    expect(r.directory.version, 1);
    expect(r.fetchedAt, now);
    expect(cache.store['VN']!.etag, '"a"');
    expect(fetcher.etags, [null]);
  });

  test(
    'a stale cache sends its ETag; 304 keeps it and resets the age',
    () async {
      cache.store['VN'] = cached(2, ageDays: 31);
      fetcher.result = const NotModified();
      final r = await loader.load('VN') as SupportReady;
      expect(fetcher.etags, ['"v2"']);
      expect(r.directory.version, 2);
      expect(r.refreshFailed, isFalse);
      expect(cache.store['VN']!.fetchedAt, now);
    },
  );

  test('a failed cache write still returns the downloaded file', () async {
    final failing = FailingWriteCache();
    loader = SupportLoader(
      cache: failing,
      fetcher: fetcher,
      verify: (data, sig) async => sig.first == 1,
      clock: () => now,
    );
    fetcher.result = Fetched(bytes: file(1), signature: good);
    expect(((await loader.load('VN')) as SupportReady).directory.version, 1);

    failing.store['VN'] = cached(2, ageDays: 31);
    fetcher.result = const NotModified();
    final r = await loader.load('VN') as SupportReady;
    expect((r.directory.version, r.refreshFailed), (2, false));
  });

  test('a stale cache is replaced by a newer file', () async {
    cache.store['VN'] = cached(2, ageDays: 31);
    fetcher.result = Fetched(bytes: file(3), signature: good);
    final r = await loader.load('VN') as SupportReady;
    expect(r.directory.version, 3);
    expect(cache.store['VN']!.bytes, file(3));
  });

  test('an older signed file is refused (rollback)', () async {
    cache.store['VN'] = cached(2, ageDays: 31);
    fetcher.result = Fetched(bytes: file(1), signature: good);
    final r = await loader.load('VN') as SupportReady;
    expect(r.directory.version, 2);
    expect(r.refreshFailed, isTrue);
    expect(cache.store['VN']!.bytes, file(2));
  });

  test('a bad signature is refused and the cache kept', () async {
    cache.store['VN'] = cached(2, ageDays: 31);
    fetcher.result = Fetched(bytes: file(5), signature: bad);
    final r = await loader.load('VN') as SupportReady;
    expect(r.directory.version, 2);
    expect(r.refreshFailed, isTrue);
  });

  test('offline with a stale cache shows the old data', () async {
    cache.store['VN'] = cached(2, ageDays: 40);
    final r = await loader.load('VN') as SupportReady;
    expect(r.refreshFailed, isTrue);
    expect(r.fetchedAt, now.subtract(const Duration(days: 40)));
  });

  test('a cache dated in the future is refreshed', () async {
    cache.store['VN'] = cached(2, ageDays: -3);
    fetcher.result = const NotModified();
    await loader.load('VN');
    expect(fetcher.etags, ['"v2"']);
    expect(cache.store['VN']!.fetchedAt, now);
  });

  test('offline without a cache', () async {
    expect(await loader.load('VN'), isA<SupportOffline>());
  });

  test('a bad signature without a cache is not shown', () async {
    fetcher.result = Fetched(bytes: file(1), signature: bad);
    expect(await loader.load('VN'), isA<SupportOffline>());
    expect(cache.store, isEmpty);
  });

  test('no file for the country', () async {
    fetcher.result = const NotPublished();
    expect(await loader.load('VN'), isA<SupportNotPublished>());
  });

  test('a tampered cache is ignored and downloaded again', () async {
    cache.store['VN'] = cached(2, sig: bad);
    fetcher.result = Fetched(bytes: file(1), signature: good);
    final r = await loader.load('VN') as SupportReady;
    expect(r.directory.version, 1);
    expect(fetcher.etags, [null]);
  });

  test('cachedContact reads only the cache', () async {
    expect(await loader.cachedContact('VN', 'Samsung'), isNull);
    cache.store['VN'] = cached(2, ageDays: 90);
    expect((await loader.cachedContact('VN', 'Samsung'))?.brandKey, 'samsung');
    expect(await loader.cachedContact('VN', 'Sony'), isNull);
    expect(fetcher.etags, isEmpty);
  });
}
