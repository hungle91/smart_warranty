import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

class FileCipherException implements Exception {
  const FileCipherException(this.message);
  final String message;

  @override
  String toString() => 'FileCipherException: $message';
}

/// Layout: 'SWAT' | version | chunkSize u32 | per chunk: nonce(12) ct tag(16).
/// AAD binds id, chunk index and the last-chunk flag, so truncation and
/// reordering fail authentication.
class FileCipher {
  FileCipher(this._keyOf);

  static const chunkSize = 64 * 1024;
  static const _version = 1;
  static const _magic = [0x53, 0x57, 0x41, 0x54];
  static const _headerLen = 9;
  static const _nonceLen = 12;
  static const _tagLen = 16;
  static const _overhead = _nonceLen + _tagLen;
  static const _maxChunkSize = 1024 * 1024;

  final Future<SecretKey> Function() _keyOf;
  final _aes = AesGcm.with256bits();

  /// A copy that holds the key bytes, safe to send to a worker isolate: the
  /// closure that fetches the key may capture objects that cannot be sent.
  Future<FileCipher> detached() async {
    final key = SecretKeyData(await (await _keyOf()).extractBytes());
    return FileCipher(() async => key);
  }

  Stream<Uint8List> encrypt(String id, Uint8List plain) async* {
    final key = await _keyOf();
    yield Uint8List.fromList([
      ..._magic,
      _version,
      ...(ByteData(4)..setUint32(0, chunkSize)).buffer.asUint8List(),
    ]);
    final chunks = plain.isEmpty
        ? 1
        : (plain.length + chunkSize - 1) ~/ chunkSize;
    for (var i = 0; i < chunks; i++) {
      final end = (i + 1) * chunkSize;
      final part = plain.sublist(
        i * chunkSize,
        end > plain.length ? plain.length : end,
      );
      final box = await _aes.encrypt(
        part,
        secretKey: key,
        aad: _aad(id, i, i == chunks - 1),
      );
      yield Uint8List.fromList([
        ...box.nonce,
        ...box.cipherText,
        ...box.mac.bytes,
      ]);
    }
  }

  Stream<Uint8List> decrypt(String id, Stream<List<int>> input) async* {
    final key = await _keyOf();
    final buffer = BytesBuilder(copy: false);
    var header = true;
    var frameLen = 0;
    var index = 0;

    Future<Uint8List> open(Uint8List frame, bool last) async {
      try {
        return Uint8List.fromList(
          await _aes.decrypt(
            SecretBox(
              frame.sublist(_nonceLen, frame.length - _tagLen),
              nonce: frame.sublist(0, _nonceLen),
              mac: Mac(frame.sublist(frame.length - _tagLen)),
            ),
            secretKey: key,
            aad: _aad(id, index++, last),
          ),
        );
      } on SecretBoxAuthenticationError {
        throw const FileCipherException('authentication failed');
      }
    }

    await for (final piece in input) {
      buffer.add(piece);
      if (header) {
        if (buffer.length < _headerLen) continue;
        final all = buffer.takeBytes();
        _checkHeader(all);
        frameLen = _overhead + ByteData.sublistView(all, 5, 9).getUint32(0);
        header = false;
        buffer.add(all.sublist(_headerLen));
      }
      while (buffer.length > frameLen) {
        final all = buffer.takeBytes();
        yield await open(all.sublist(0, frameLen), false);
        buffer.add(all.sublist(frameLen));
      }
    }
    if (header) throw const FileCipherException('truncated header');
    final rest = buffer.takeBytes();
    if (rest.length < _overhead) throw const FileCipherException('truncated');
    yield await open(rest, true);
  }

  void _checkHeader(Uint8List h) {
    for (var i = 0; i < _magic.length; i++) {
      if (h[i] != _magic[i]) throw const FileCipherException('bad magic');
    }
    if (h[4] != _version) throw const FileCipherException('bad version');
    final size = ByteData.sublistView(h, 5, 9).getUint32(0);
    if (size == 0 || size > _maxChunkSize) {
      throw const FileCipherException('bad chunk size');
    }
  }

  List<int> _aad(String id, int index, bool last) => [
    ...utf8.encode(id),
    ...(ByteData(4)..setUint32(0, index)).buffer.asUint8List(),
    last ? 1 : 0,
  ];
}
