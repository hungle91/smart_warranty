import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/crypto/file_cipher.dart';
import 'package:smart_warranty/core/files/attachment_store.dart';
import 'package:smart_warranty/core/files/device_storage.dart';
import 'package:smart_warranty/core/files/temp_dirs.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_share_controller.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/providers.dart';

class _Storage implements DeviceStorage {
  @override
  Future<int?> freeBytes(String path) async => null;
  @override
  Future<void> syncDirectory(String path) async {}
}

typedef Shared = ({File file, String name, String mime, bool existed});

Future<void> removeDir(Directory dir) async {
  try {
    await dir.delete(recursive: true);
  } on FileSystemException {
    // A background delete of the same files may win the race.
  }
}

const _a1 = '00000000-0000-4000-8000-0000000000a1';

void main() {
  late Directory tmp;
  late Directory cache;
  late AttachmentStore store;
  late Attachment attachment;
  late Uint8List plain;
  late List<Shared> shared;
  Object? sharerError;
  late ProviderContainer container;

  ProviderContainer open({Result<AttachmentStore>? storeResult}) {
    final c = ProviderContainer(
      overrides: [
        attachmentStoreProvider.overrideWithValue(storeResult ?? Ok(store)),
        fileSharerProvider.overrideWithValue((
          file, {
          required name,
          required mimeType,
        }) async {
          shared.add((
            file: file,
            name: name,
            mime: mimeType,
            existed: file.existsSync() && file.readAsBytesSync().isNotEmpty,
          ));
          if (sharerError != null) throw sharerError!;
        }),
      ],
    );
    c.listen(attachmentShareProvider, (_, _) {});
    return c;
  }

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('share_test');
    addTearDown(() => removeDir(tmp));
    cache = Directory(p.join(tmp.path, 'cache'));
    store = AttachmentStore(
      root: Directory(p.join(tmp.path, 'docs'))..createSync(),
      cache: cache,
      cipher: FileCipher(
        CryptoService(Uint8List.fromList(List.filled(32, 7))).fileKey,
      ),
      storage: _Storage(),
    );
    plain = Uint8List.fromList(List.generate(5000, (i) => i & 0xff));
    final files = (await store.put(_a1, plain, null) as Ok<StoredFiles>).value;
    attachment = Attachment(
      id: _a1,
      itemId: 'i1',
      kind: AttachmentKind.receipt,
      mimeType: 'image/jpeg',
      fileName: 'bill.jpg',
      blobPath: files.blobPath,
      sizeBytes: plain.length,
      sha256: 'x',
      source: AttachmentSource.gallery,
      createdAt: DateTime.utc(2026, 1, 1),
    );
    shared = [];
    sharerError = null;
    container = open();
    addTearDown(() => container.dispose());
  });

  AttachmentShare ctrl() => container.read(attachmentShareProvider);

  List<File> cacheFiles() => cache.existsSync()
      ? cache.listSync().whereType<File>().toList()
      : <File>[];

  test('hands a decrypted copy under the original name to the sheet', () async {
    expect(await ctrl().share(attachment), isNull);
    final s = shared.single;
    expect(s.name, 'bill.jpg');
    expect(s.mime, 'image/jpeg');
    expect(s.existed, isTrue);
    expect(s.file.readAsBytesSync(), plain);
  });

  test('the copy stays while the viewer is open', () async {
    await ctrl().share(attachment);
    expect(cacheFiles(), hasLength(1));
  });

  test('every copy is deleted when the viewer is left', () async {
    await ctrl().share(attachment);
    await ctrl().share(attachment);
    expect(cacheFiles(), hasLength(2));
    container.dispose();
    expect(cacheFiles(), isEmpty);
  });

  test('a copy made after the viewer closed is deleted at once', () async {
    final pending = ctrl().share(attachment);
    container.dispose();
    expect(await pending, isNull);
    expect(shared, isEmpty);
    expect(cacheFiles(), isEmpty);
  });

  test('a failing share sheet is reported and still cleaned up', () async {
    sharerError = Exception('no share target');
    expect(await ctrl().share(attachment), isA<UnknownFailure>());
    container.dispose();
    expect(cacheFiles(), isEmpty);
  });

  test('an unreadable file is reported and leaves nothing behind', () async {
    File(p.join(tmp.path, 'docs', attachment.blobPath)).writeAsBytesSync([1]);
    expect(await ctrl().share(attachment), isNotNull);
    expect(shared, isEmpty);
    expect(cacheFiles(), isEmpty);
  });

  test('without a store the failure is returned', () async {
    container.dispose();
    container = open(storeResult: const Err(CryptoFailure('no key')));
    expect(await ctrl().share(attachment), isA<CryptoFailure>());
  });

  test('cleaning the cache removes copies left by a crash', () async {
    await ctrl().share(attachment);
    await cleanDir(store.cache);
    expect(cacheFiles(), isEmpty);
  });
}
