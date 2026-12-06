import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/legal_doc.dart';

const _timeout = Duration(seconds: 10);
const _maxBytes = 512 * 1024;

/// Public text, kept as plain files outside the database and backups.
class FileLegalCache implements LegalCache {
  FileLegalCache(this._dir);

  final Future<Directory> Function() _dir;

  @override
  Future<LegalText?> read(String name) async {
    final file = File('${(await _dir()).path}/$name.json');
    if (!file.existsSync()) return null;
    final m = jsonDecode(await file.readAsString()) as Map<String, Object?>;
    return (text: m['text']! as String, etag: m['etag'] as String?);
  }

  @override
  Future<void> write(String name, LegalText value) async {
    final dir = await _dir();
    await dir.create(recursive: true);
    final path = '${dir.path}/$name.json';
    final tmp = File('$path.tmp');
    await tmp.writeAsString(
      jsonEncode({'text': value.text, 'etag': value.etag}),
      flush: true,
    );
    await tmp.rename(path);
  }
}

class HttpLegalFetcher implements LegalFetcher {
  HttpLegalFetcher(this._base);

  final String _base;

  @override
  Future<LegalText?> fetch(String name, {String? etag}) async {
    if (_base.isEmpty) return null;
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final url = '${_base.replaceFirst(RegExp(r'/+$'), '')}/legal/$name.md';
      final request = await client.getUrl(Uri.parse(url)).timeout(_timeout);
      if (etag != null) {
        request.headers.set(HttpHeaders.ifNoneMatchHeader, etag);
      }
      final response = await request.close().timeout(_timeout);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        return null;
      }
      final body = <int>[];
      await for (final chunk in response.timeout(_timeout)) {
        body.addAll(chunk);
        if (body.length > _maxBytes) return null;
      }
      return (
        text: utf8.decode(body),
        etag: response.headers.value(HttpHeaders.etagHeader),
      );
    } on Object {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
