import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/support_ports.dart';

const _timeout = Duration(seconds: 10);
const _maxFile = 1024 * 1024;
const _maxSignature = 1024;

class HttpSupportFetcher implements SupportFetcher {
  HttpSupportFetcher(this._base);

  final String _base;

  @override
  Future<SupportFetch> fetch(String country, {String? etag}) async {
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final url =
          '${_base.replaceFirst(RegExp(r'/+$'), '')}/support/v1/'
          '$country.json';
      final file = await _get(client, url, etag: etag).timeout(_timeout);
      switch (file.status) {
        case HttpStatus.notModified when etag != null:
          return const NotModified();
        case HttpStatus.notFound:
          return const NotPublished();
        case HttpStatus.ok:
          break;
        default:
          return const FetchFailed();
      }
      final sig = await _get(
        client,
        '$url.sig',
        max: _maxSignature,
      ).timeout(_timeout);
      if (sig.status != HttpStatus.ok) return const FetchFailed();
      return Fetched(
        bytes: file.body,
        signature: base64.decode(utf8.decode(sig.body).trim()),
        etag: file.etag,
      );
    } on Object {
      return const FetchFailed();
    } finally {
      client.close(force: true);
    }
  }

  Future<({int status, List<int> body, String? etag})> _get(
    HttpClient client,
    String url, {
    String? etag,
    int max = _maxFile,
  }) async {
    final request = await client.getUrl(Uri.parse(url)).timeout(_timeout);
    if (etag != null) request.headers.set(HttpHeaders.ifNoneMatchHeader, etag);
    final response = await request.close().timeout(_timeout);
    final body = <int>[];
    if (response.statusCode == HttpStatus.ok) {
      await for (final chunk in response.timeout(_timeout)) {
        body.addAll(chunk);
        if (body.length > max) throw const FormatException('too large');
      }
    } else {
      await response.drain<void>();
    }
    return (
      status: response.statusCode,
      body: body,
      etag: response.headers.value(HttpHeaders.etagHeader),
    );
  }
}
