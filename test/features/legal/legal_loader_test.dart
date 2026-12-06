import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/legal/application/legal_loader.dart';
import 'package:smart_warranty/features/legal/domain/legal_doc.dart';

class _Cache implements LegalCache {
  final map = <String, LegalText>{};
  bool failWrite = false;

  @override
  Future<LegalText?> read(String name) async => map[name];

  @override
  Future<void> write(String name, LegalText value) async {
    if (failWrite) throw Exception('disk full');
    map[name] = value;
  }
}

class _Fetcher implements LegalFetcher {
  LegalText? result;
  Object? error;
  String? lastEtag;

  @override
  Future<LegalText?> fetch(String name, {String? etag}) async {
    lastEtag = etag;
    if (error != null) throw error!;
    return result;
  }
}

void main() {
  late _Cache cache;
  late _Fetcher fetcher;
  late LegalLoader loader;

  setUp(() {
    cache = _Cache();
    fetcher = _Fetcher();
    loader = LegalLoader(
      bundled: (name) async {
        if (name.endsWith('.xx')) throw Exception('no asset');
        return 'bundled $name';
      },
      cache: cache,
      fetcher: fetcher,
    );
  });

  Future<List<String>> run([String locale = 'vi']) =>
      loader.watch(LegalDoc.privacy, locale).toList();

  test('bundled text shows first and stays when the web has nothing', () async {
    expect(await run(), ['bundled privacy-policy.vi']);
  });

  test('a newer web text replaces it and is cached with its etag', () async {
    fetcher.result = (text: '# New', etag: 'v2');
    expect(await run(), ['bundled privacy-policy.vi', '# New']);
    expect(cache.map['privacy-policy.vi'], (text: '# New', etag: 'v2'));
  });

  test('the cached text shows first and its etag goes to the web', () async {
    cache.map['privacy-policy.vi'] = (text: '# Old', etag: 'v1');
    expect(await run(), ['# Old']);
    expect(fetcher.lastEtag, 'v1');
  });

  test('the same text as shown is not shown twice', () async {
    fetcher.result = (text: 'bundled privacy-policy.vi', etag: 'v1');
    expect(await run(), ['bundled privacy-policy.vi']);
    expect(cache.map, isNotEmpty);
  });

  test('empty, HTML or failed downloads keep what is shown', () async {
    for (final bad in ['  ', '<html>portal</html>']) {
      fetcher.result = (text: bad, etag: null);
      expect(await run(), ['bundled privacy-policy.vi']);
    }
    fetcher.error = Exception('offline');
    expect(await run(), ['bundled privacy-policy.vi']);
    expect(cache.map, isEmpty);
  });

  test('a cache that cannot be written still shows the new text', () async {
    cache.failWrite = true;
    fetcher.result = (text: '# New', etag: null);
    expect(await run(), ['bundled privacy-policy.vi', '# New']);
  });

  test('a locale without a bundled file falls back to English', () async {
    expect(await run('xx'), ['bundled privacy-policy.en']);
  });
}
