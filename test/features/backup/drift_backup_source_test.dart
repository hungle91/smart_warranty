import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/crypto/file_cipher.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/files/attachment_store.dart';
import 'package:smart_warranty/core/files/device_storage.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/data/drift_backup_source.dart';
import 'package:smart_warranty/features/backup/domain/backup.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/items/data/drift_item_repository.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/service_history/data/drift_claim_repository.dart';
import 'package:smart_warranty/features/service_history/data/drift_repair_repository.dart';
import 'package:smart_warranty/features/service_history/domain/claim.dart';
import 'package:smart_warranty/features/service_history/domain/repair.dart';

class _Storage implements DeviceStorage {
  @override
  Future<int?> freeBytes(String path) async => null;

  @override
  Future<void> syncDirectory(String path) async {}
}

const _a1 = '00000000-0000-4000-8000-0000000000a1';
const _a2 = '00000000-0000-4000-8000-0000000000a2';
const _a3 = '00000000-0000-4000-8000-0000000000a3';
const _photo = '00000000-0000-4000-8000-000000000001';
const _receipt = '00000000-0000-4000-8000-000000000002';
const _pdf = '00000000-0000-4000-8000-000000000003';
const _bare = '00000000-0000-4000-8000-000000000004';

void main() {
  late AppDatabase db;
  late Directory tmp;
  late AttachmentStore store;
  late DriftBackupSource source;
  late DriftItemRepository items;
  late SaveItem save;
  late CryptoService crypto;
  final now = DateTime.utc(2026, 6, 15, 10);
  final key = SecretKey(List.filled(32, 3));

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    tmp = await Directory.systemTemp.createTemp('backup_source');
    crypto = CryptoService(Uint8List.fromList(List.filled(32, 7)));
    store = AttachmentStore(
      root: Directory('${tmp.path}/files'),
      cache: Directory('${tmp.path}/cache'),
      cipher: FileCipher(() async => key),
      storage: _Storage(),
    );
    items = DriftItemRepository(db, Ok(crypto), () => now);
    save = SaveItem(items, () => now);
    source = DriftBackupSource(db, Ok(crypto), Ok(store));
  });
  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<Item> add(String name, {String? serial, String? notes}) async =>
      ((await save(
        Item(
          id: '',
          name: name,
          serial: serial,
          notes: notes,
          invoiceNo: 'INV-1',
          price: const Money(1000, 'VND'),
        ),
      )) as Ok<Item>).value;

  Future<void> attach(
    String id,
    String itemId, {
    required Uint8List bytes,
    Uint8List? thumb,
    bool deleted = false,
    String kind = 'PHOTO',
    String mimeType = 'image/jpeg',
  }) async {
    final stored =
        ((await store.put(id, bytes, thumb)) as Ok<StoredFiles>).value;
    await db
        .into(db.attachments)
        .insert(
          AttachmentsCompanion.insert(
            id: id,
            itemId: itemId,
            kind: kind,
            mimeType: mimeType,
            fileName: '$id.jpg',
            blobPath: stored.blobPath,
            thumbPath: Value(stored.thumbPath),
            sizeBytes: bytes.length,
            sha256: 'x',
            source: 'GALLERY',
            createdAt: now.millisecondsSinceEpoch,
            deletedAt: Value(deleted ? 1 : null),
          ),
        );
  }

  Future<BackupData> read([BackupOptions o = const BackupOptions()]) async =>
      (await source.read(o) as Ok<BackupData>).value;

  List<Map<String, dynamic>> rows(BackupData d, String table) => [
    for (final l in d.tables[table]!) jsonDecode(l) as Map<String, dynamic>,
  ];

  test('items carry the decrypted serial, invoice number and notes', () async {
    await add('Washer', serial: 'SN-SECRET-9', notes: 'bought at the mall');
    final item = rows(await read(), 'items').single;
    expect(item['name'], 'Washer');
    expect(item['serial'], 'SN-SECRET-9');
    expect(item['invoiceNo'], 'INV-1');
    expect(item['notes'], 'bought at the mall');
    expect(item['priceMinor'], 1000);
    expect(item.keys, isNot(contains('serialEnc')));
    expect(item.keys, isNot(contains('serialHash')));
  });

  test('claims carry their decrypted text; deleted ones stay out', () async {
    final tv = await add('TV');
    final gone = await add('Old');
    await items.softDelete(gone.id);
    final claims = DriftClaimRepository(db, Ok(crypto), () => now);
    Claim claim(String id, String itemId, ClaimStatus status) => Claim(
      id: id,
      itemId: itemId,
      date: DateTime.utc(2026, 6, 1),
      status: status,
      description: 'Màn hình sọc',
      reference: 'RMA-7',
      followUpReminderId: 'custom:r1',
      createdAt: now,
      updatedAt: now,
    );
    await claims.save(claim(_a1, tv.id, ClaimStatus.submitted));
    await claims.save(claim(_a2, tv.id, ClaimStatus.resolved));
    await claims.softDelete(_a2);
    await claims.save(claim(_a3, gone.id, ClaimStatus.draft));

    final row = rows(await read(), 'service_events').single;
    expect(
      (
        row['id'],
        row['type'],
        row['status'],
        row['description'],
        row['reference'],
        row['followUpReminderId'],
      ),
      (_a1, 'CLAIM', 'SUBMITTED', 'Màn hình sọc', 'RMA-7', 'custom:r1'),
    );
    expect(row.containsKey('descriptionEnc'), isFalse);
    expect(row.containsKey('referenceEnc'), isFalse);
  });

  test('a repair carries its decrypted text, cost and warranty end', () async {
    final tv = await add('TV');
    await DriftRepairRepository(db, Ok(crypto), () => now).save(
      Repair(
        id: _a1,
        itemId: tv.id,
        date: DateTime.utc(2026, 6, 1),
        description: 'Thay bo nguồn',
        provider: 'Tiệm Ba',
        cost: const Money(350000, 'VND'),
        warrantyEnd: DateTime.utc(2026, 9, 1),
        createdAt: now,
        updatedAt: now,
      ),
    );

    final row = rows(await read(), 'service_events').single;
    expect(
      (
        row['type'],
        row['status'],
        row['description'],
        row['provider'],
        row['costMinor'],
        row['currency'],
        row['repairWarrantyEnd'],
      ),
      (
        'REPAIR',
        null,
        'Thay bo nguồn',
        'Tiệm Ba',
        350000,
        'VND',
        toEpochDay(DateTime.utc(2026, 9, 1)),
      ),
    );
    expect(row.containsKey('providerEnc'), isFalse);
  });

  test('deleted items, their files and unrelated settings stay out', () async {
    final live = await add('Live', serial: 'A');
    final gone = await add('Gone', serial: 'B');
    await items.softDelete(gone.id);
    await attach(_a1, live.id, bytes: Uint8List.fromList([1, 2, 3]));
    await attach(_a2, gone.id, bytes: Uint8List.fromList([4]));
    await attach(_a3, live.id, bytes: Uint8List.fromList([5]), deleted: true);
    for (final e in {
      'sort_mode': 'name',
      'app_lock_enabled': 'true',
      'ocr_free_uses': '4',
    }.entries) {
      await db
          .into(db.settings)
          .insert(SettingsCompanion.insert(key: e.key, value: e.value));
    }

    final data = await read();
    expect([for (final i in rows(data, 'items')) i['name']], ['Live']);
    expect([for (final a in rows(data, 'attachments')) a['id']], [_a1]);
    expect([for (final f in data.files) f.id], [_a1]);
    expect([for (final s in rows(data, 'settings')) s['key']], ['sort_mode']);
    expect(rows(data, 'attachments').single.keys, isNot(contains('blobPath')));
    expect(data.schemaVersion, AppDatabase.latestSchemaVersion);
    expect(data.counts['items'], 1);
  });

  test('files stream back as the original bytes', () async {
    final live = await add('Live');
    final bytes = Uint8List.fromList(List.generate(200000, (i) => i & 0xff));
    await attach(_a1, live.id, bytes: bytes);
    final data = await read();
    final out = BytesBuilder();
    final reader = await source.fileReader();
    await for (final c in reader.open(data.files.single)) {
      out.add(c);
    }
    expect(out.takeBytes(), bytes);
    expect(data.files.single.thumbnail, isFalse);
  });

  test('thumbnails only shrinks photos and keeps receipts, PDFs and files '
      'without a thumbnail', () async {
    final live = await add('Live');
    final thumb = Uint8List.fromList([9, 9, 9]);
    Uint8List original(int seed) => Uint8List.fromList(List.filled(1000, seed));
    await attach(_photo, live.id, bytes: original(1), thumb: thumb);
    await attach(
      _receipt,
      live.id,
      bytes: original(2),
      thumb: thumb,
      kind: 'RECEIPT',
    );
    await attach(
      _pdf,
      live.id,
      bytes: original(3),
      thumb: thumb,
      mimeType: 'application/pdf',
    );
    await attach(_bare, live.id, bytes: original(4));
    const options = BackupOptions(thumbnailsOnly: true);

    final data = await read(options);

    final byId = {for (final f in data.files) f.id: f};
    expect(byId.keys, unorderedEquals([_photo, _receipt, _pdf, _bare]));
    expect(
      {for (final f in data.files) f.id: f.thumbnail},
      {_photo: true, _receipt: false, _pdf: false, _bare: false},
    );
    final reader = await source.fileReader();
    Future<List<int>> bytesOf(String id) async {
      final out = BytesBuilder();
      await for (final c in reader.open(byId[id]!)) {
        out.add(c);
      }
      return out.takeBytes();
    }

    expect(await bytesOf(_photo), thumb);
    expect(await bytesOf(_receipt), original(2));
    expect(await bytesOf(_pdf), original(3));
    expect(await bytesOf(_bare), original(4));
    expect(estimateOf(data, options).bytes, 64 * 1024 + 3 * 1000);
  });

  test('without files nothing is listed and the estimate is zero', () async {
    final live = await add('Live');
    await attach(_a1, live.id, bytes: Uint8List(1000));
    const options = BackupOptions(includeFiles: false);
    final data = await read(options);
    expect(data.files, isEmpty);
    final e = estimateOf(data, options);
    expect([e.items, e.files, e.bytes], [1, 0, 0]);
  });

  test('the estimate counts items, files and bytes', () async {
    final live = await add('Live');
    await attach(_a1, live.id, bytes: Uint8List(1000));
    await attach(_a2, live.id, bytes: Uint8List(500));
    final e = estimateOf(await read(), const BackupOptions());
    expect([e.items, e.files, e.bytes], [1, 2, 1500]);
    expect(e.exceedsSoftLimit, isFalse);
    expect(
      const BackupEstimate(
        items: 1,
        files: 1,
        bytes: backupSoftLimitBytes + 1,
      ).exceedsSoftLimit,
      isTrue,
    );
  });

  test('a field that cannot be decrypted is left empty and counted', () async {
    final washer = await add('Washer', serial: 'SN-1', notes: 'kept');
    await (db.update(db.items)..where((t) => t.id.equals(washer.id))).write(
      ItemsCompanion(serialEnc: Value(Uint8List.fromList(List.filled(40, 3)))),
    );
    final data = await read();
    final item = rows(data, 'items').single;
    expect(item['serial'], isNull);
    expect(item['notes'], 'kept');
    expect(data.skippedFields, 1);
  });

  test('a key that cannot be used fails the read', () async {
    final broken = DriftBackupSource(
      db,
      const Err(CryptoFailure('no key')),
      Ok(store),
    );
    expect(await broken.read(const BackupOptions()), isA<Err<BackupData>>());
  });
}
