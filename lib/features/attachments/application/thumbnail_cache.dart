import 'dart:typed_data';

/// Decrypted thumbnails kept in memory (design section 10), so a list scrolled
/// back draws them without decrypting again. Thumbnail bytes never change for
/// an id, so nothing is invalidated. Handing back the same [Uint8List] also
/// lets `MemoryImage` hit Flutter's `ImageCache`.
class ThumbnailCache {
  ThumbnailCache({this.capacity = 200});

  final int capacity;

  // A LinkedHashMap: iteration order is the order of last use.
  final _entries = <String, Uint8List?>{};

  int get length => _entries.length;

  /// Null on a miss; a hit whose `bytes` is null is an attachment without a
  /// thumbnail.
  ({Uint8List? bytes})? lookup(String id) {
    if (!_entries.containsKey(id)) return null;
    final bytes = _entries.remove(id);
    _entries[id] = bytes;
    return (bytes: bytes);
  }

  void put(String id, Uint8List? bytes) {
    _entries.remove(id);
    _entries[id] = bytes;
    if (_entries.length > capacity) _entries.remove(_entries.keys.first);
  }
}
