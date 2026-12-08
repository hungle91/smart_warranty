/// Times restoring many small photos. Run with
/// `flutter test --tags perf --run-skipped`; a time ratio near 2 between the
/// two sizes means linear, near 4 quadratic. The target store writes nothing:
/// disk and antivirus noise there swamped what is measured.
@Tags(['perf'])
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/crypto/file_cipher.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/files/attachment_processor.dart';
import 'package:smart_warranty/core/files/attachment_store.dart';
import 'package:smart_warranty/core/files/device_storage.dart';
import 'package:smart_warranty/core/files/pdf_rasterizer.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/application/backup_reader.dart';
import 'package:smart_warranty/features/backup/application/backup_writer.dart';
import 'package:smart_warranty/features/backup/application/restore_service.dart';
import 'package:smart_warranty/features/backup/data/backup_migrator.dart';
import 'package:smart_warranty/features/backup/data/drift_backup_source.dart';
import 'package:smart_warranty/features/backup/domain/backup.dart';
import 'package:smart_warranty/features/backup/domain/restore.dart';
import 'package:smart_warranty/features/reminders/domain/reminder_sync.dart';

const _password = 'a long enough password';
const _itemId = '11111111-1111-4111-8111-111111111111';

class _Storage implements DeviceStorage {
  @override
  Future<int?> freeBytes(String path) async => null;

  @override
  Future<void> syncDirectory(String path) async {}
}

class _NoPdf implements PdfRasterizer {
  @override
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72}) async => null;

  @override
  Stream<PdfPageImage> pages(Uint8List pdf, {required int limit}) =>
      const Stream.empty();

  @override
  Future<PdfPageImage?> page(Uint8List pdf, {required int index}) async => null;
}

class _Sync implements ReminderSync {
  @override
  Future<void> syncAll() async {}

  @override
  Future<void> syncItem(String itemId) async {}

  @override
  Future<void> notifyChanged() async {}
}

class _NoWriteStore extends AttachmentStore {
  _NoWriteStore({
    required super.root,
    required super.cache,
    required super.cipher,
    required super.storage,
  });

  @override
  Future<Result<StoredFiles>> put(
    String id,
    Uint8List blob,
    Uint8List? thumb, {
    bool staged = false,
  }) async => Ok(StoredFiles(blobPath: 'files/$id', sha256: 'x'));
}

AttachmentStore _store(Directory dir, CryptoService crypto) => AttachmentStore(
  root: Directory('${dir.path}/files'),
  cache: Directory('${dir.path}/cache'),
  cipher: FileCipher(crypto.fileKey),
  storage: _Storage(),
);

String _id(int i) =>
    '00000000-0000-4000-8000-${i.toRadixString(16).padLeft(12, '0')}';

Future<Duration> _timeRestore(int count) async {
  final tmp = await Directory.systemTemp.createTemp('restore_bench');
  final now = DateTime.utc(2026, 6, 15);
  final source = AppDatabase(NativeDatabase.memory());
  final target = AppDatabase(NativeDatabase.memory());
  try {
    final srcCrypto = CryptoService(Uint8List.fromList(List.filled(32, 7)));
    final srcStore = _store(Directory('${tmp.path}/src'), srcCrypto);
    await source
        .into(source.items)
        .insert(
          ItemsCompanion.insert(
            id: _itemId,
            name: 'TV',
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    final photo = Uint8List.fromList(
      img.encodeJpg(img.Image(width: 64, height: 64)),
    );
    for (var i = 0; i < count; i++) {
      final id = _id(i);
      final stored =
          ((await srcStore.put(id, photo, null)) as Ok<StoredFiles>).value;
      await source
          .into(source.attachments)
          .insert(
            AttachmentsCompanion.insert(
              id: id,
              itemId: _itemId,
              kind: 'PHOTO',
              mimeType: 'image/jpeg',
              fileName: '$id.jpg',
              blobPath: stored.blobPath,
              thumbPath: Value(stored.thumbPath),
              sizeBytes: photo.length,
              sha256: stored.sha256!,
              source: 'GALLERY',
              createdAt: 1,
            ),
          );
    }
    final events = await BackupWriter(
      source: DriftBackupSource(source, Ok(srcCrypto), Ok(srcStore)),
      dir: Directory('${tmp.path}/backups'),
      storage: _Storage(),
      clock: () => now,
      iterations: 1000,
    ).start(_password, const BackupOptions()).events.toList();
    final file = File((events.last as BackupReady).path);

    final session = ((await BackupReader(
      db: target,
      dir: Directory('${tmp.path}/restore'),
      migrator: const BackupMigrator(),
    ).open(file, _password)) as Ok<RestoreSession>).value;
    final dstCrypto = CryptoService(Uint8List.fromList(List.filled(32, 9)));
    final service = RestoreService(
      db: target,
      crypto: Ok(dstCrypto),
      store: Ok(
        _NoWriteStore(
          root: Directory('${tmp.path}/dst/files'),
          cache: Directory('${tmp.path}/dst/cache'),
          cipher: FileCipher(dstCrypto.fileKey),
          storage: _Storage(),
        ),
      ),
      processor: AttachmentProcessor(_NoPdf()),
      reminders: _Sync(),
    );
    final watch = Stopwatch()..start();
    final result = await service.apply(session);
    watch.stop();
    expect(result, isA<Ok<RestoreSummary>>());
    expect(await target.select(target.attachments).get(), hasLength(count));
    return watch.elapsed;
  } finally {
    await source.close();
    await target.close();
    await tmp.delete(recursive: true);
  }
}

void main() {
  test('restore time grows linearly with the number of files', () async {
    await _timeRestore(50);
    final small = await _timeRestore(500);
    final large = await _timeRestore(1000);
    final ratio = large.inMicroseconds / small.inMicroseconds;
    // ignore: avoid_print
    print(
      'restore 500: ${small.inMilliseconds} ms, '
      '1000: ${large.inMilliseconds} ms, ratio ${ratio.toStringAsFixed(2)}',
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
