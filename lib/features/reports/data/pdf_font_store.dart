import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' show Sha256;

import '../../../core/utils/result.dart';
import '../domain/cjk_fonts.dart';
import 'report_isolate.dart' show isOutOfSpace;

const _timeout = Duration(seconds: 20);

/// Fonts fetched from the support CDN, kept under [dir] so they are fetched
/// once. Only a file whose size and SHA-256 match [FontPack] is kept.
class PdfFontStore implements ReportFontStore {
  PdfFontStore({required this.base, required this.dir});

  final String base;
  final Future<Directory> Function() dir;

  @override
  bool get canDownload => base.isNotEmpty;

  Future<File> _file(FontPack pack) async =>
      File('${(await dir()).path}/${pack.file}');

  @override
  Future<bool> has(FontPack pack) async {
    final file = await _file(pack);
    return await file.exists() && await file.length() == pack.bytes;
  }

  @override
  Future<Uint8List?> read(FontPack pack) async =>
      await has(pack) ? (await _file(pack)).readAsBytes() : null;

  @override
  Future<Result<void>> download(
    FontPack pack, {
    void Function(int received)? onProgress,
    Future<void>? cancel,
  }) async {
    if (!canDownload) return const Err(NotFoundFailure('no CDN configured'));
    final client = HttpClient()..connectionTimeout = _timeout;
    var cancelled = false;
    unawaited(
      cancel?.then((_) {
        cancelled = true;
        client.close(force: true);
      }),
    );
    File? part;
    IOSink? out;
    try {
      final file = await _file(pack);
      part = File('${file.path}.part');
      final url = '${base.replaceFirst(RegExp(r'/+$'), '')}/${pack.path}';
      final request = await client.getUrl(Uri.parse(url)).timeout(_timeout);
      final response = await request.close().timeout(_timeout);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        return Err(UnknownFailure('HTTP ${response.statusCode}'));
      }
      await part.parent.create(recursive: true);
      out = part.openWrite();
      final hash = Sha256().newHashSink();
      var received = 0;
      await for (final chunk in response.timeout(_timeout)) {
        if (cancelled) break;
        received += chunk.length;
        if (received > pack.bytes) break;
        hash.add(chunk);
        out.add(chunk);
        onProgress?.call(received);
      }
      await out.close();
      out = null;
      if (cancelled) return const Err(CancelledFailure());
      hash.close();
      final digest = (await hash.hash()).bytes
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join();
      if (received != pack.bytes || digest != pack.sha256) {
        return const Err(CryptoFailure('font does not match'));
      }
      await part.rename(file.path);
      return const Ok(null);
    } on Object catch (e) {
      return Err(
        cancelled
            ? const CancelledFailure()
            : isOutOfSpace(e)
            ? const StorageFullFailure('cannot keep the font')
            : UnknownFailure(e.toString()),
      );
    } finally {
      client.close(force: true);
      try {
        await out?.close();
        if (await part?.exists() ?? false) await part!.delete();
      } on Object {
        // A stray .part is overwritten by the next download.
      }
    }
  }
}
