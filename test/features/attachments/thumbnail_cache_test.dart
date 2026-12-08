import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/attachments/application/thumbnail_cache.dart';

void main() {
  Uint8List bytes(int n) => Uint8List.fromList([n]);

  test('a miss is null; a stored null is a hit', () {
    final cache = ThumbnailCache();
    expect(cache.lookup('a'), isNull);
    cache.put('a', null);
    expect(cache.lookup('a'), isNotNull);
    expect(cache.lookup('a')!.bytes, isNull);
  });

  test('hands back the same bytes it was given', () {
    final cache = ThumbnailCache();
    final b = bytes(1);
    cache.put('a', b);
    expect(identical(cache.lookup('a')!.bytes, b), isTrue);
  });

  test('drops the least recently used entry once full', () {
    final cache = ThumbnailCache(capacity: 2)
      ..put('a', bytes(1))
      ..put('b', bytes(2));
    cache.lookup('a');
    cache.put('c', bytes(3));
    expect(cache.lookup('b'), isNull);
    expect(cache.lookup('a'), isNotNull);
    expect(cache.lookup('c'), isNotNull);
  });

  test('storing an id again does not grow the cache', () {
    final cache = ThumbnailCache(capacity: 2)
      ..put('a', bytes(1))
      ..put('a', bytes(2))
      ..put('b', bytes(3));
    expect(cache.length, 2);
    expect(cache.lookup('a')!.bytes, bytes(2));
  });
}
