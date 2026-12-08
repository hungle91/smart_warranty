import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/support_directory/data/ed25519_check.dart';
import 'package:smart_warranty/features/support_directory/data/file_support_cache.dart';
import 'package:smart_warranty/features/support_directory/data/http_support_fetcher.dart';
import 'package:smart_warranty/features/support_directory/domain/support_ports.dart';

void main() {
  test('verifyEd25519 accepts only the signed bytes and a valid key', () async {
    final pair = await Ed25519().newKeyPair();
    final pub = base64.encode((await pair.extractPublicKey()).bytes);
    final data = utf8.encode('{"format":1}');
    final sig = (await Ed25519().sign(data, keyPair: pair)).bytes;

    expect(await verifyEd25519(pub, data, sig), isTrue);
    expect(await verifyEd25519(pub, utf8.encode('{"format":2}'), sig), isFalse);
    expect(await verifyEd25519('', data, sig), isFalse);
    expect(await verifyEd25519('not base64!', data, sig), isFalse);
    expect(await verifyEd25519(pub, data, sig.sublist(1)), isFalse);
  });

  test('FileSupportCache round-trips and overwrites', () async {
    final tmp = await Directory.systemTemp.createTemp('support_cache');
    addTearDown(() => tmp.delete(recursive: true));
    final cache = FileSupportCache(() async => Directory('${tmp.path}/s'));
    expect(await cache.read('VN'), isNull);

    final at = DateTime.utc(2026, 11, 1, 8);
    await cache.write(
      'VN',
      SupportCacheEntry(
        bytes: [1, 2],
        signature: [3],
        etag: '"x"',
        fetchedAt: at,
      ),
    );
    await cache.write(
      'VN',
      SupportCacheEntry(bytes: [4], signature: [5], etag: null, fetchedAt: at),
    );
    final e = (await cache.read('VN'))!;
    expect(e.bytes, [4]);
    expect(e.signature, [5]);
    expect(e.etag, isNull);
    expect(e.fetchedAt, at);
  });

  test('FileSupportCache keeps the old entry when a write fails', () async {
    final tmp = await Directory.systemTemp.createTemp('support_cache');
    addTearDown(() => tmp.delete(recursive: true));
    final dir = Directory('${tmp.path}/s');
    final cache = FileSupportCache(() async => dir);
    final at = DateTime.utc(2026, 11, 1, 8);
    await cache.write(
      'VN',
      SupportCacheEntry(bytes: [1], signature: [2], etag: null, fetchedAt: at),
    );
    Directory('${dir.path}/VN.json.sig.tmp').createSync();
    await expectLater(
      cache.write(
        'VN',
        SupportCacheEntry(
          bytes: [9],
          signature: [9],
          etag: null,
          fetchedAt: at,
        ),
      ),
      throwsA(isA<FileSystemException>()),
    );
    final e = (await cache.read('VN'))!;
    expect(e.bytes, [1]);
    expect(e.signature, [2]);
  });

  group('HttpSupportFetcher', () {
    late HttpServer server;
    late HttpSupportFetcher fetcher;
    final requests = <String>[];
    var status = 200;

    setUp(() async {
      requests.clear();
      status = 200;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((r) {
        requests.add('${r.uri.path} ${r.headers.value('if-none-match')}');
        final res = r.response;
        if (r.uri.path.endsWith('.sig')) {
          res.write(base64.encode([7, 8]));
        } else {
          res.statusCode = status;
          res.headers.set('etag', '"e1"');
          if (status == 200) res.write('{}');
        }
        res.close();
      });
      fetcher = HttpSupportFetcher('http://127.0.0.1:${server.port}/');
    });

    tearDown(() => server.close(force: true));

    test('downloads the file, its signature and the ETag', () async {
      final r = await fetcher.fetch('VN') as Fetched;
      expect(utf8.decode(r.bytes), '{}');
      expect(r.signature, [7, 8]);
      expect(r.etag, '"e1"');
      expect(requests, [
        '/support/v1/VN.json null',
        '/support/v1/VN.json.sig null',
      ]);
    });

    test('sends If-None-Match and maps 304, 404 and errors', () async {
      status = 304;
      expect(await fetcher.fetch('VN', etag: '"e1"'), isA<NotModified>());
      expect(requests.single, '/support/v1/VN.json "e1"');
      status = 404;
      expect(await fetcher.fetch('VN'), isA<NotPublished>());
      status = 500;
      expect(await fetcher.fetch('VN'), isA<FetchFailed>());
    });

    test('an unreachable server fails cleanly', () async {
      await server.close(force: true);
      expect(await fetcher.fetch('VN'), isA<FetchFailed>());
    });
  });
}
