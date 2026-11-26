import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/error_stamp.dart';
import 'package:smart_warranty/core/settings_store.dart';

import '../support/fakes.dart';

class _FailingStore extends FakeSettingsStore {
  @override
  Future<void> write(String key, String value) async =>
      throw StateError('db closed');
}

void main() {
  final at = DateTime.fromMillisecondsSinceEpoch(1700000000000);

  test('keeps only the time and the error type', () async {
    final store = FakeSettingsStore();
    await recordErrorStamp(
      store,
      lastAppErrorKey,
      const _FileSystemLike('/data/user/0/secret/Tủ lạnh.jpg'),
      clock: () => at,
    );
    expect(store.written[lastAppErrorKey], '1700000000000|_FileSystemLike');
    final parsed = parseErrorStamp(store.written[lastAppErrorKey]);
    expect(parsed?.at, at);
    expect(parsed?.type, '_FileSystemLike');
  });

  test('a failing write is swallowed', () async {
    await expectLater(
      recordErrorStamp(_FailingStore(), lastAppErrorKey, StateError('x')),
      completes,
    );
  });

  test('junk is ignored', () {
    expect(parseErrorStamp(null), isNull);
    expect(parseErrorStamp('garbage'), isNull);
    expect(parseErrorStamp('abc|StateError'), isNull);
  });
}

class _FileSystemLike implements Exception {
  const _FileSystemLike(this.path);
  final String path;

  @override
  String toString() => '_FileSystemLike: $path';
}
