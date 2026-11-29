import 'dart:convert';
import 'dart:io';

import '../domain/support_ports.dart';

/// Public, signed data that is checked on every read, so it is kept as plain
/// files and stays out of the database and backups.
class FileSupportCache implements SupportCache {
  FileSupportCache(this._dir);

  final Future<Directory> Function() _dir;

  @override
  Future<SupportCacheEntry?> read(String country) async {
    final base = await _base(country);
    final meta = File('$base.meta');
    if (!meta.existsSync()) return null;
    final m = jsonDecode(await meta.readAsString()) as Map<String, Object?>;
    return SupportCacheEntry(
      bytes: await File('$base.json').readAsBytes(),
      signature: await File('$base.json.sig').readAsBytes(),
      etag: m['etag'] as String?,
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(
        m['fetched_at']! as int,
        isUtc: true,
      ),
    );
  }

  /// The meta file goes last: without it the other two are never read.
  @override
  Future<void> write(String country, SupportCacheEntry entry) async {
    final base = await _base(country);
    try {
      await File('$base.meta').delete();
    } on PathNotFoundException {
      // First download for this country.
    }
    await _replace('$base.json', entry.bytes);
    await _replace('$base.json.sig', entry.signature);
    await _replace(
      '$base.meta',
      utf8.encode(
        jsonEncode({
          'etag': entry.etag,
          'fetched_at': entry.fetchedAt.millisecondsSinceEpoch,
        }),
      ),
    );
  }

  Future<String> _base(String country) async {
    final dir = await _dir();
    await dir.create(recursive: true);
    return '${dir.path}/$country';
  }

  Future<void> _replace(String path, List<int> bytes) async {
    final tmp = File('$path.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename(path);
  }
}
