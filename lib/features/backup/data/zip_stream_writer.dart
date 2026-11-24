import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart' show getCrc32;

class ZipLimitException implements Exception {
  const ZipLimitException(this.message);

  final String message;

  @override
  String toString() => 'ZipLimitException: $message';
}

class _Entry {
  _Entry(this.name, this.offset);

  final List<int> name;
  final int offset;
  var crc = 0;
  var size = 0;
}

/// Writes a ZIP archive as a series of byte pieces, one entry at a time.
///
/// Entries are stored, not deflated (attachments are already compressed), and
/// carry their size and CRC in a data descriptor after the bytes, so nothing
/// has to be known before it is written. No ZIP64: at most 65535 entries and
/// 4 GiB in all, which the 2 GiB soft limit keeps well away from.
class ZipStreamWriter {
  ZipStreamWriter({DateTime? modified, this.maxEntries = maxZipEntries})
    : _modified = modified ?? DateTime.now();

  static const maxZipEntries = 0xffff;

  final int maxEntries;

  static const _flags = 0x0808; // data descriptor + UTF-8 names
  static const _max32 = 0xffffffff;

  final DateTime _modified;
  final _done = <_Entry>[];
  _Entry? _open;
  var _offset = 0;

  int get _dosTime =>
      (_modified.hour << 11) |
      (_modified.minute << 5) |
      (_modified.second ~/ 2);
  int get _dosDate =>
      ((_modified.year - 1980).clamp(0, 127) << 9) |
      (_modified.month << 5) |
      _modified.day;

  Uint8List begin(String name) {
    assert(_open == null, 'an entry is still open');
    final nameBytes = utf8.encode(name);
    if (_done.length >= maxEntries) {
      throw const ZipLimitException('too many entries');
    }
    final out = Uint8List(30 + nameBytes.length);
    final v = ByteData.sublistView(out)
      ..setUint32(0, 0x04034b50, Endian.little)
      ..setUint16(4, 20, Endian.little)
      ..setUint16(6, _flags, Endian.little)
      ..setUint16(8, 0, Endian.little)
      ..setUint16(10, _dosTime, Endian.little)
      ..setUint16(12, _dosDate, Endian.little)
      ..setUint16(26, nameBytes.length, Endian.little);
    out.setRange(30, out.length, nameBytes);
    _open = _Entry(nameBytes, _offset);
    _offset += out.length;
    assert(v.lengthInBytes == out.length);
    return out;
  }

  /// Returns [chunk] unchanged, after counting it into the open entry.
  List<int> add(List<int> chunk) {
    final e = _open!;
    e.crc = getCrc32(chunk, e.crc);
    e.size += chunk.length;
    _offset += chunk.length;
    if (e.size > _max32 || _offset > _max32) {
      throw const ZipLimitException('archive over 4 GiB');
    }
    return chunk;
  }

  Uint8List end() {
    final e = _open!;
    _open = null;
    final out = Uint8List(16);
    ByteData.sublistView(out)
      ..setUint32(0, 0x08074b50, Endian.little)
      ..setUint32(4, e.crc, Endian.little)
      ..setUint32(8, e.size, Endian.little)
      ..setUint32(12, e.size, Endian.little);
    _offset += out.length;
    _done.add(e);
    return out;
  }

  Uint8List finish() {
    assert(_open == null, 'an entry is still open');
    final dirStart = _offset;
    final out = BytesBuilder(copy: false);
    for (final e in _done) {
      final h = Uint8List(46 + e.name.length);
      ByteData.sublistView(h)
        ..setUint32(0, 0x02014b50, Endian.little)
        ..setUint16(4, 20, Endian.little)
        ..setUint16(6, 20, Endian.little)
        ..setUint16(8, _flags, Endian.little)
        ..setUint16(10, 0, Endian.little)
        ..setUint16(12, _dosTime, Endian.little)
        ..setUint16(14, _dosDate, Endian.little)
        ..setUint32(16, e.crc, Endian.little)
        ..setUint32(20, e.size, Endian.little)
        ..setUint32(24, e.size, Endian.little)
        ..setUint16(28, e.name.length, Endian.little)
        ..setUint32(42, e.offset, Endian.little);
      h.setRange(46, h.length, e.name);
      out.add(h);
    }
    final dirSize = out.length;
    final end = Uint8List(22);
    ByteData.sublistView(end)
      ..setUint32(0, 0x06054b50, Endian.little)
      ..setUint16(8, _done.length, Endian.little)
      ..setUint16(10, _done.length, Endian.little)
      ..setUint32(12, dirSize, Endian.little)
      ..setUint32(16, dirStart, Endian.little);
    out.add(end);
    _offset += out.length;
    return out.takeBytes();
  }
}
