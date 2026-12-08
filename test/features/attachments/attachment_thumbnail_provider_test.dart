import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_use_cases.dart';
import 'package:smart_warranty/features/attachments/providers.dart';

class _Open implements OpenThumbnail {
  final calls = <String>[];
  Completer<void>? gate;

  @override
  Future<Result<Uint8List?>> call(String id) async {
    calls.add(id);
    await gate?.future;
    return switch (id) {
      'broken' => const Err(CryptoFailure('bad tag')),
      'none' => const Ok(null),
      _ => Ok(Uint8List.fromList([id.length])),
    };
  }
}

void main() {
  late _Open open;
  late ProviderContainer container;

  setUp(() {
    open = _Open();
    container = ProviderContainer(
      overrides: [openThumbnailProvider.overrideWithValue(open)],
    );
  });
  tearDown(() => container.dispose());

  Future<AsyncValue<Uint8List?>> load(String id) async {
    final sub = container.listen(attachmentThumbnailProvider(id), (_, _) {});
    while (sub.read().isLoading) {
      await Future<void>.delayed(Duration.zero);
    }
    final value = sub.read();
    sub.close();
    await container.pump();
    return value;
  }

  test(
    'a thumbnail seen before is there at once, without decrypting',
    () async {
      final first = await load('p1');
      expect(first.value, [2]);

      final again = container.read(attachmentThumbnailProvider('p1'));
      expect(again, isA<AsyncData<Uint8List?>>());
      expect(identical(again.value, first.value), isTrue);
      expect(open.calls, ['p1']);
    },
  );

  test('an attachment without a thumbnail is remembered too', () async {
    expect((await load('none')).value, isNull);
    expect(
      container.read(attachmentThumbnailProvider('none')).hasValue,
      isTrue,
    );
    expect(open.calls, ['none']);
  });

  test('a card scrolled away mid-decrypt still caches the bytes', () async {
    open.gate = Completer();
    container.listen(attachmentThumbnailProvider('p1'), (_, _) {}).close();
    await container.pump();
    open.gate!.complete();
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }

    final again = container.read(attachmentThumbnailProvider('p1'));
    expect(again, isA<AsyncData<Uint8List?>>());
    expect(open.calls, ['p1']);
  });

  test('a failure shows no thumbnail and is tried again next time', () async {
    expect((await load('broken')).value, isNull);
    await load('broken');
    expect(open.calls, ['broken', 'broken']);
  });
}
