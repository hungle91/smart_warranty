import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart' hide Sha256;
import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:smart_warranty/core/crypto/backup_cipher.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/crypto/file_cipher.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/files/attachment_processor.dart';
import 'package:smart_warranty/core/files/attachment_store.dart';
import 'package:smart_warranty/core/files/device_storage.dart';
import 'package:smart_warranty/core/files/pdf_rasterizer.dart';
import 'package:smart_warranty/core/settings_store.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/application/backup_reader.dart';
import 'package:smart_warranty/features/backup/application/backup_writer.dart';
import 'package:smart_warranty/features/backup/application/restore_service.dart';
import 'package:smart_warranty/features/backup/data/backup_migrator.dart';
import 'package:smart_warranty/features/backup/data/drift_backup_source.dart';
import 'package:smart_warranty/features/backup/domain/backup.dart';
import 'package:smart_warranty/features/backup/domain/restore.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/items/data/drift_item_repository.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/reminders/application/reminder_controller.dart';
import 'package:smart_warranty/features/reminders/data/drift_reminder_store.dart';
import 'package:smart_warranty/features/reminders/data/reminder_rows.dart';
import 'package:smart_warranty/features/reminders/domain/custom_reminder.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/reminders/domain/reminder_sync.dart';
import 'package:smart_warranty/features/service_history/data/drift_claim_repository.dart';
import 'package:smart_warranty/features/service_history/data/drift_maintenance_repository.dart';
import 'package:smart_warranty/features/service_history/data/drift_repair_repository.dart';
import 'package:smart_warranty/features/service_history/domain/claim.dart';
import 'package:smart_warranty/features/service_history/domain/repair.dart';
import 'package:smart_warranty/features/settings/application/key_reset.dart';

import '../../support/attachment_fakes.dart';

const _password = 'a long enough password';
const _i1 = '11111111-1111-4111-8111-111111111111';
const _i2 = '22222222-2222-4222-8222-222222222222';
const _i3 = '33333333-3333-4333-8333-333333333333';
const _i4 = '55555555-5555-4555-8555-555555555555';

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
  var syncAllCalls = 0;
  var failing = false;

  @override
  Future<void> syncAll() async {
    syncAllCalls++;
    if (failing) throw StateError('scheduler down');
  }

  @override
  Future<void> syncItem(String itemId) async {}

  @override
  Future<void> notifyChanged() async {}
}

class _FlakyStore extends AttachmentStore {
  _FlakyStore({
    required super.root,
    required super.cache,
    required super.cipher,
    required super.storage,
    required this.failAt,
  });

  final int failAt;
  var puts = 0;

  @override
  Future<Result<StoredFiles>> put(
    String id,
    Uint8List blob,
    Uint8List? thumb, {
    bool staged = false,
  }) {
    if (++puts == failAt) {
      return Future.value(const Err(StorageFullFailure('disk full')));
    }
    return super.put(id, blob, thumb, staged: staged);
  }
}

Future<String> _sha(List<int> bytes) async =>
    (await Sha256().hash(bytes)).bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();

class _Env {
  _Env._(this.tmp, this.db, this.crypto, this.store, this.items, this.save);

  final Directory tmp;
  final AppDatabase db;
  final CryptoService crypto;
  final AttachmentStore store;
  final DriftItemRepository items;
  final SaveItem save;

  static Future<_Env> create(
    String name,
    int seed,
    DateTime Function() clock, {
    int? failPutAt,
  }) async {
    final tmp = await Directory.systemTemp.createTemp(name);
    final db = AppDatabase(NativeDatabase.memory());
    final crypto = CryptoService(Uint8List.fromList(List.filled(32, seed)));
    final cipher = FileCipher(crypto.fileKey);
    final root = Directory('${tmp.path}/files');
    final cache = Directory('${tmp.path}/cache');
    final store = failPutAt == null
        ? AttachmentStore(
            root: root,
            cache: cache,
            cipher: cipher,
            storage: _Storage(),
          )
        : _FlakyStore(
            root: root,
            cache: cache,
            cipher: cipher,
            storage: _Storage(),
            failAt: failPutAt,
          );
    final items = DriftItemRepository(db, Ok(crypto), clock);
    return _Env._(tmp, db, crypto, store, items, SaveItem(items, clock));
  }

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
    String itemId,
    Uint8List bytes, {
    Uint8List? thumb,
    String kind = 'PHOTO',
    String mimeType = 'image/jpeg',
  }) async {
    final put = await store.put(
      id,
      bytes,
      thumb ?? Uint8List.fromList([1, 2, 3]),
    );
    final stored = (put as Ok<StoredFiles>).value;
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
            sha256: await _sha(bytes),
            source: 'GALLERY',
            createdAt: 1,
          ),
        );
  }

  Future<void> close() async {
    await db.close();
    await tmp.delete(recursive: true);
  }
}

const _a1 = '00000000-0000-4000-8000-0000000000a1';
const _a2 = '00000000-0000-4000-8000-0000000000a2';
const _photo = '00000000-0000-4000-8000-000000000001';
const _receipt = '00000000-0000-4000-8000-000000000002';
const _legacy = '00000000-0000-4000-8000-000000000003';

void main() {
  var now = DateTime.utc(2026, 6, 15, 10);
  late _Env source;
  late _Env target;
  late Directory work;
  late Directory restoreDir;
  late _Sync sync;

  setUp(() async {
    now = DateTime.utc(2026, 6, 15, 10);
    source = await _Env.create('src', 7, () => now);
    target = await _Env.create('dst', 9, () => now);
    work = await Directory.systemTemp.createTemp('restore_work');
    restoreDir = Directory('${work.path}/restore');
    sync = _Sync();
  });
  tearDown(() async {
    await source.close();
    await target.close();
    await work.delete(recursive: true);
  });

  Future<File> backup(
    _Env env, {
    BackupOptions options = const BackupOptions(),
  }) async {
    final events = await BackupWriter(
      source: DriftBackupSource(env.db, Ok(env.crypto), Ok(env.store)),
      dir: Directory('${work.path}/backups'),
      storage: _Storage(),
      clock: () => now,
      iterations: 1000,
    ).start(_password, options).events.toList();
    return File((events.last as BackupReady).path);
  }

  BackupReader reader({AppDatabase? db, BackupMigrator? migrator}) =>
      BackupReader(
        db: db ?? target.db,
        dir: restoreDir,
        migrator: migrator ?? const BackupMigrator(),
      );

  RestoreService service(_Env env, {AppFailure? openFailure}) => RestoreService(
    db: env.db,
    crypto: Ok(env.crypto),
    store: Ok(env.store),
    processor: AttachmentProcessor(_NoPdf()),
    reminders: sync,
    openFailure: openFailure,
  );

  Future<RestoreSession> open(File f, {BackupReader? r}) async =>
      ((await (r ?? reader()).open(f, _password)) as Ok<RestoreSession>).value;

  Future<RestoreSummary> restore(
    File f, {
    RestoreOptions options = const RestoreOptions(),
  }) async => ((await service(
    target,
  ).apply(await open(f), options)) as Ok<RestoreSummary>).value;

  RestoreError? errorOf(Result<RestoreSession> r) => r is Err<RestoreSession>
      ? (r.failure as ValidationFailure).errors.single as RestoreError
      : null;

  List<String> leftovers() => restoreDir.existsSync()
      ? [for (final e in restoreDir.listSync()) e.path]
      : [];

  Future<void> addMember(_Env env, String id, String name) => env.db
      .into(env.db.householdMembers)
      .insert(
        HouseholdMembersCompanion.insert(id: id, name: name, createdAt: 1),
      );

  Future<void> assign(_Env env, String itemId, String memberId) =>
      (env.db.update(env.db.items)..where((t) => t.id.equals(itemId))).write(
        ItemsCompanion(responsibleMemberId: Value(memberId)),
      );

  Future<void> addCoverage(
    _Env env,
    String id,
    String itemId, {
    required int end,
    int? deletedAt,
  }) async {
    await env.db
        .into(env.db.coverages)
        .insert(
          CoveragesCompanion.insert(
            id: id,
            itemId: itemId,
            kind: 'EXTENDED_WARRANTY',
            startDate: 1,
            endDate: end,
            createdAt: 1,
            updatedAt: 1,
            deletedAt: Value(deletedAt),
          ),
        );
    await env.db.refreshCoverageEnd(itemId);
  }

  DriftClaimRepository claimsOf(_Env env) =>
      DriftClaimRepository(env.db, Ok(env.crypto), () => now);
  DriftRepairRepository repairsOf(_Env env) =>
      DriftRepairRepository(env.db, Ok(env.crypto), () => now);

  Claim claim(String id, String itemId, ClaimStatus status) => Claim(
    id: id,
    itemId: itemId,
    date: DateTime.utc(2026, 6, 1),
    status: status,
    description: 'Màn hình sọc',
    reference: 'RMA-7',
    createdAt: now,
    updatedAt: now,
  );

  test('claims come back readable, with their fault photos', () async {
    final tv = await source.add('TV');
    await claimsOf(source).save(claim(_a1, tv.id, ClaimStatus.submitted));
    await source.attach(_photo, tv.id, sampleJpg(), kind: 'FAULT_PHOTO');
    await (source.db.update(source.db.attachments))
        .write(const AttachmentsCompanion(serviceEventId: Value(_a1)));

    await restore(await backup(source));

    final back = await claimsOf(target).find(_a1);
    expect(
      (back!.status, back.description, back.reference, back.date),
      (
        ClaimStatus.submitted,
        'Màn hình sọc',
        'RMA-7',
        DateTime.utc(2026, 6, 1),
      ),
    );
    final file = await target.db.select(target.db.attachments).getSingle();
    expect((file.kind, file.serviceEventId), ('FAULT_PHOTO', _a1));
  });

  test('a repair comes back with every field', () async {
    final tv = await source.add('TV');
    final repair = Repair(
      id: _a1,
      itemId: tv.id,
      date: DateTime.utc(2026, 6, 1),
      description: 'Thay bo nguồn',
      provider: 'Tiệm Ba',
      cost: const Money(350000, 'VND'),
      warrantyEnd: DateTime.utc(2026, 9, 1),
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
    await repairsOf(source).save(repair);

    await restore(await backup(source));

    final back = await repairsOf(target).find(_a1);
    expect(
      (back!.date, back.description, back.provider, back.cost),
      (repair.date, repair.description, repair.provider, repair.cost),
    );
    expect(back.warrantyEnd, repair.warrantyEnd);
  });

  test('maintenance plans and their records come back', () async {
    final ac = await source.add('AC');
    final reminders = DriftReminderStore(source.db);
    await reminders.save(
      newCustomReminder(
        id: maintenanceReminderId(_a1),
        itemId: ac.id,
        title: 'Clean the air filter',
        dueDay: toEpochDay(now),
        timeOfDay: 540,
        repeatDays: 90,
        now: now,
        type: ReminderType.maintenance,
      ),
    );
    await ReminderController(
      reminders,
      () async {},
      () => now,
      newId: () => _a2,
    ).markDone((await reminders.find(maintenanceReminderId(_a1)))!);
    final before = DriftMaintenanceRepository(
      source.db,
      Ok(source.crypto),
      () => now,
    );
    final record = (await before.watchByItem(ac.id).first).single;
    await before.save(record.copyWith(note: 'Very dusty', provider: 'Ba'));

    await restore(await backup(source));

    final back = await DriftMaintenanceRepository(
      target.db,
      Ok(target.crypto),
      () => now,
    ).watchByItem(ac.id).first;
    expect(
      (back.single.id, back.single.title, back.single.date),
      (_a1, 'Clean the air filter', record.date),
    );
    expect((back.single.note, back.single.provider), ('Very dusty', 'Ba'));
    final next = (await DriftReminderStore(
      target.db,
    ).find(maintenanceReminderId(_a2)))!.reminder;
    expect(
      (next.isOpen, next.repeatDays, next.dueDate),
      (true, 90, toEpochDay(now) + 90),
    );
  });

  test('restoring twice does not double the claims', () async {
    final tv = await source.add('TV');
    await claimsOf(source).save(claim(_a1, tv.id, ClaimStatus.resolved));
    final file = await backup(source);

    await restore(file);
    await restore(await backup(source));

    expect(await target.db.select(target.db.serviceEvents).get(), hasLength(1));
  });

  test('an item keeps one open claim: the backup\'s second one and its '
      'photo are left out, its closed ones come in', () async {
    final tv = await source.add('TV');
    await restore(await backup(source));
    await claimsOf(target).save(claim(_a2, tv.id, ClaimStatus.draft));
    await claimsOf(source).save(claim(_legacy, tv.id, ClaimStatus.resolved));
    await claimsOf(source).save(claim(_a1, tv.id, ClaimStatus.submitted));
    await source.attach(_photo, tv.id, sampleJpg(), kind: 'FAULT_PHOTO');
    await (source.db.update(source.db.attachments))
        .write(const AttachmentsCompanion(serviceEventId: Value(_a1)));

    await restore(await backup(source));

    final events = await target.db.select(target.db.serviceEvents).get();
    expect({for (final e in events) e.id}, {_a2, _legacy});
    expect(await target.db.select(target.db.attachments).get(), isEmpty);
    expect(
      await claimsOf(target).save(claim(_a2, tv.id, ClaimStatus.submitted)),
      isA<Ok<Claim>>(),
    );
  });

  test('coverages come back and move the coverage end', () async {
    final tv = await source.add('TV');
    await addCoverage(source, _a1, tv.id, end: 30000);
    await addCoverage(source, _a2, tv.id, end: 40000, deletedAt: 5);

    await restore(await backup(source));

    final coverages = await target.db.select(target.db.coverages).get();
    expect(
      [for (final c in coverages) (c.id, c.itemId, c.endDate)],
      [(_a1, tv.id, 30000)],
    );
    final item = await target.db.select(target.db.items).getSingle();
    expect(item.coverageEnd, 30000);
  });

  test('restoring twice does not double the coverages', () async {
    final tv = await source.add('TV');
    await addCoverage(source, _a1, tv.id, end: 30000);
    final file = await backup(source);

    await restore(file);
    await restore(await backup(source));

    expect(await target.db.select(target.db.coverages).get(), hasLength(1));
  });

  test('an item kept as it is here keeps its own coverages', () async {
    final tv = await source.add('TV');
    await restore(await backup(source));
    await addCoverage(target, _a2, tv.id, end: 25000);
    await addCoverage(source, _a1, tv.id, end: 30000);

    await restore(await backup(source));

    final coverages = await target.db.select(target.db.coverages).get();
    expect([for (final c in coverages) (c.id, c.endDate)], [(_a2, 25000)]);
    final item = await target.db.select(target.db.items).getSingle();
    expect(item.coverageEnd, 25000);
  });

  test('an item replaced by a newer one takes its coverages too', () async {
    final tv = await source.add('TV');
    await addCoverage(source, _a1, tv.id, end: 30000);
    await restore(await backup(source));
    await addCoverage(target, _a2, tv.id, end: 50000);
    await (source.db.update(source.db.coverages))
        .write(const CoveragesCompanion(endDate: Value(40000)));
    await (source.db.update(source.db.items)).write(
      ItemsCompanion(updatedAt: Value(now.millisecondsSinceEpoch + 1000)),
    );

    final summary = await restore(
      await backup(source),
      options: const RestoreOptions(replaceIfNewer: true),
    );

    expect(summary.replaced, 1);
    final coverages = await target.db.select(target.db.coverages).get();
    expect([for (final c in coverages) (c.id, c.endDate)], [(_a1, 40000)]);
    final item = await target.db.select(target.db.items).getSingle();
    expect(item.coverageEnd, 40000);
  });

  test('members come back, matched by name against local ones', () async {
    await addMember(source, 'm1', 'Mum');
    await addMember(source, 'm2', 'Dad');
    final tv = await source.add('TV');
    final fan = await source.add('Fan');
    await assign(source, tv.id, 'm1');
    await assign(source, fan.id, 'm2');
    await addMember(target, 'local', 'mum');

    await restore(await backup(source));

    final members = await target.db.select(target.db.householdMembers).get();
    expect(
      {for (final m in members) m.id: m.name},
      {'local': 'mum', 'm2': 'Dad'},
    );
    final owners = {
      for (final r in await target.db.select(target.db.items).get())
        r.id: r.responsibleMemberId,
    };
    expect(owners, {tv.id: 'local', fan.id: 'm2'});
  });

  test('a backup without members keeps the one picked here', () async {
    final tv = await source.add('TV');
    final file = await backup(source);
    await restore(file);
    await addMember(target, 'm', 'Mum');
    await assign(target, tv.id, 'm');
    await (source.db.update(source.db.items)).write(
      ItemsCompanion(updatedAt: Value(now.millisecondsSinceEpoch + 1000)),
    );

    final session = await open(await backup(source));
    session.tables.remove('household_members');
    final result = await service(target)
        .apply(session, const RestoreOptions(replaceIfNewer: true));

    expect((result as Ok<RestoreSummary>).value.replaced, 1);
    final row = await target.db.select(target.db.items).getSingle();
    expect(row.responsibleMemberId, 'm');
  });

  test('no row this app writes is taken for damaged', () async {
    await addMember(source, 'm1', 'M' * 40);
    final full = ((await source.save(
      Item(
        id: '',
        name: ' ${'N' * 158} ',
        brand: 'B' * 80,
        model: 'M' * 80,
        serial: 'S' * 64,
        barcode: '1' * 64,
        purchaseDate: DateTime.utc(1990),
        price: const Money(0, 'VND'),
        retailer: 'R' * 120,
        invoiceNo: 'I' * 64,
        warranty: const WarrantyMonths(600),
        notes: 'n' * 2000,
        reminderOffsetsOverride: const [60, 30, 14, 7, 1, 0],
      ),
    )) as Ok<Item>).value;
    await assign(source, full.id, 'm1');
    await source.save(
      Item(
        id: '',
        name: 'Until',
        purchaseDate: DateTime.utc(2026, 6, 15),
        warranty: WarrantyUntil(DateTime.utc(2100, 12, 31)),
        remindersEnabled: false,
        reminderOffsetsOverride: const [],
      ),
    );
    await source.attach(_a1, full.id, sampleJpg());
    final reminder = Reminder(
      id: warrantyReminderId(full.id, 30),
      itemId: full.id,
      type: ReminderType.warrantyAuto,
      title: 'T' * 200,
      dueDate: toEpochDay(DateTime.utc(2039, 12, 1)),
      timeOfDay: 1439,
      repeatDays: 365,
      status: ReminderStatus.dismissed,
      snoozedUntil: toEpochDay(DateTime.utc(2039, 12, 3)),
      lastNotifiedOn: toEpochDay(DateTime.utc(2039, 12, 1)),
      notificationId: stableNotificationId('x'),
      createdAt: now,
      updatedAt: now,
    );
    for (final r in [
      reminder,
      reminder.copyWith(
        id: '44444444-4444-4444-8444-444444444444',
        itemId: null,
        type: ReminderType.custom,
        status: ReminderStatus.open,
      ),
    ]) {
      await source.db.into(source.db.reminders).insert(reminderToCompanion(r));
    }

    final session = await open(await backup(source));
    expect(session.preview.damaged, 0);
    expect(session.preview.newItems, 2);
    expect(
      [
        for (final t in ['reminders', 'attachments', 'household_members'])
          session.tables[t]!.length,
      ],
      [2, 1, 1],
    );
    await session.dispose();
  });

  test(
    'a backup written under a kept key restores with its password',
    () async {
      final washer = await source.add('Washer', serial: 'SN-SECRET-9');
      await source.attach(_a1, washer.id, sampleJpg());
      final key = await BackupCipher(iterations: 1000).deriveKey(_password);
      // The writer's own iteration count plays no part: the key brings its own.
      final events = await BackupWriter(
        source: DriftBackupSource(
          source.db,
          Ok(source.crypto),
          Ok(source.store),
        ),
        dir: Directory('${work.path}/backups'),
        storage: _Storage(),
        clock: () => now,
      ).startWithKey(key, const BackupOptions()).events.toList();
      final file = File((events.last as BackupReady).path);

      final summary = await restore(file);

      expect([summary.added, summary.replaced, summary.skipped], [1, 0, 0]);
      final back = (await target.items.get(washer.id) as Ok<Item>).value;
      expect(back.serial, 'SN-SECRET-9');
      expect(await target.db.select(target.db.attachments).get(), hasLength(1));
      expect(
        errorOf(await reader().open(file, 'another long password')),
        RestoreError.wrongPassword,
      );
    },
  );

  test('items, fields and files come back and match', () async {
    final washer = await source.add(
      'Washer',
      serial: 'SN-SECRET-9',
      notes: 'bought at the mall',
    );
    final photo = sampleJpg();
    final big = sampleJpg(w: 640, h: 480);
    await source.attach(_a1, washer.id, photo);
    await source.attach(_a2, washer.id, big);

    final file = await backup(source);
    final session = await open(file);
    expect(session.preview.newItems, 1);
    expect(session.preview.existingItems, 0);
    expect(session.preview.missingFiles, isEmpty);
    await session.dispose();

    final summary = await restore(file);
    expect([summary.added, summary.replaced, summary.skipped], [1, 0, 0]);

    final back = (await target.items.get(washer.id) as Ok<Item>).value;
    expect(back.name, 'Washer');
    expect(back.serial, 'SN-SECRET-9');
    expect(back.invoiceNo, 'INV-1');
    expect(back.notes, 'bought at the mall');
    expect(back.price, const Money(1000, 'VND'));

    final rows = await target.db.select(target.db.attachments).get();
    expect(rows.map((r) => r.id).toSet(), {_a1, _a2});
    for (final r in rows) {
      final original = r.id == _a1 ? photo : big;
      final read = await target.store.readBytes(r.id, r.blobPath);
      final bytes = (read as Ok<Uint8List>).value;
      expect(bytes, original);
      expect(await _sha(bytes), r.sha256);
      expect(r.thumbPath, isNotNull);
    }
    expect(sync.syncAllCalls, 1);
    expect(leftovers(), isEmpty);
  });

  test('a PNG comes back as the PNG it was, with a thumbnail', () async {
    final washer = await source.add('Washer');
    final png = Uint8List.fromList(
      img.encodePng(img.Image(width: 40, height: 30, numChannels: 4)),
    );
    await source.attach(_a1, washer.id, png, mimeType: 'image/png');

    await restore(await backup(source));

    final row = await target.db.select(target.db.attachments).getSingle();
    expect(row.mimeType, 'image/png');
    final read = await target.store.readBytes(row.id, row.blobPath);
    expect((read as Ok<Uint8List>).value, png);
    expect(row.thumbPath, isNotNull);
  });

  test('thumbnails only restores photos as thumbnails and receipts in full, '
      'with size, hash and type taken from the restored bytes', () async {
    final washer = await source.add('Washer');
    final thumb = sampleJpg(w: 32, h: 32);
    final receipt = sampleJpg(w: 640, h: 480);
    final mislabelled = sampleJpg(w: 64, h: 64);
    await source.attach(_photo, washer.id, sampleJpg(), thumb: thumb);
    await source.attach(
      _receipt,
      washer.id,
      receipt,
      thumb: thumb,
      kind: 'RECEIPT',
    );
    // A PDF that older backups wrote as its JPEG thumbnail.
    await source.attach(
      _legacy,
      washer.id,
      mislabelled,
      thumb: thumb,
      mimeType: 'application/pdf',
    );

    final file = await backup(
      source,
      options: const BackupOptions(thumbnailsOnly: true),
    );
    final session = await open(file);
    expect(session.preview.hasThumbnails, isTrue);
    await session.dispose();
    await restore(file);

    final rows = {
      for (final r in await target.db.select(target.db.attachments).get())
        r.id: r,
    };
    final expected = {_photo: thumb, _receipt: receipt, _legacy: mislabelled};
    for (final MapEntry(key: id, value: bytes) in expected.entries) {
      final r = rows[id]!;
      final read = await target.store.readBytes(id, r.blobPath);
      expect((read as Ok<Uint8List>).value, bytes, reason: id);
      expect(r.sizeBytes, bytes.length, reason: id);
      expect(r.sha256, await _sha(bytes), reason: id);
      expect(r.mimeType, 'image/jpeg', reason: id);
    }
  });

  test('a full backup has no thumbnails', () async {
    final washer = await source.add('Washer');
    await source.attach(_a1, washer.id, sampleJpg());
    final session = await open(await backup(source));
    expect(session.preview.hasThumbnails, isFalse);
    await session.dispose();
  });

  test('a file entry without its own flag follows the old global one', () {
    expect(isThumbnailEntry({'id': 'a'}, {'thumbnailsOnly': true}), isTrue);
    expect(isThumbnailEntry({'id': 'a'}, {'thumbnailsOnly': false}), isFalse);
    expect(isThumbnailEntry({'id': 'a'}, {}), isFalse);
    expect(
      isThumbnailEntry({'thumbnail': false}, {'thumbnailsOnly': true}),
      isFalse,
    );
    expect(
      isThumbnailEntry({'thumbnail': true}, {'thumbnailsOnly': false}),
      isTrue,
    );
  });

  test('apply reports progress over the planned files', () async {
    final washer = await source.add('Washer');
    await source.attach(_a1, washer.id, sampleJpg());
    await source.attach(_a2, washer.id, sampleJpg(w: 64, h: 48));
    final session = await open(await backup(source));
    final seen = <(int, int)>[];
    final result = await service(target).apply(
      session,
      const RestoreOptions(),
      (done, total) => seen.add((done, total)),
    );
    expect(result, isA<Ok<RestoreSummary>>());
    expect(seen, [(0, 2), (1, 2), (2, 2)]);
  });

  test(
    'a free backup restores all 60 items and lists the missing file',
    () async {
      final first = await source.add('Item 0');
      for (var i = 1; i < 60; i++) {
        await source.add('Item $i');
      }
      await source.attach(_a1, first.id, sampleJpg());

      final file = await backup(
        source,
        options: const BackupOptions(includeFiles: false),
      );
      final session = await open(file);
      expect(session.preview.attachmentsIncluded, isFalse);
      expect(session.preview.missingFiles, [_a1]);
      expect(session.preview.newItems, 60);

      final result = await service(target).apply(session);
      final summary = (result as Ok<RestoreSummary>).value;
      expect(summary.added, 60);
      expect(summary.skippedAttachments, 1);
      expect(await target.items.countLive(), 60);
      expect(await target.db.select(target.db.attachments).get(), isEmpty);
      expect(leftovers(), isEmpty);
    },
  );

  test(
    'existing data stays, and replace-if-newer touches only newer items',
    () async {
      final a = await source.add('A old');
      final b = await source.add('B');
      await restore(await backup(source));
      final mine = await target.add('Only here', serial: 'LOCAL');

      now = now.add(const Duration(days: 1));
      await (source.db.update(
        source.db.items,
      )..where((t) => t.id.equals(a.id))).write(
        ItemsCompanion(
          name: const Value('A new'),
          updatedAt: Value(now.millisecondsSinceEpoch),
        ),
      );
      final file = await backup(source);

      final plain = await restore(file);
      expect([plain.added, plain.replaced, plain.skipped], [0, 0, 2]);
      expect((await target.items.get(a.id) as Ok<Item>).value.name, 'A old');

      final newer = await restore(
        file,
        options: const RestoreOptions(replaceIfNewer: true),
      );
      expect([newer.added, newer.replaced, newer.skipped], [0, 1, 1]);
      expect((await target.items.get(a.id) as Ok<Item>).value.name, 'A new');
      expect((await target.items.get(b.id) as Ok<Item>).value.name, 'B');
      final kept = (await target.items.get(mine.id) as Ok<Item>).value;
      expect(kept.serial, 'LOCAL');
    },
  );

  test('after a key reset, untouched items get their encrypted fields and '
      'files back; items edited since are left alone', () async {
    final washer = await source.add(
      'Washer',
      serial: 'SN-9',
      notes: 'bought at the mall',
    );
    await source.attach(_a1, washer.id, sampleJpg());
    final edited = await source.add('Kettle', serial: 'SN-K');
    final file = await backup(source);
    await restore(file);

    now = now.add(const Duration(hours: 1));
    await KeyReset(
      db: target.db,
      dataDir: Directory('${target.tmp.path}/files'),
      replaceKey: () async {},
      clock: () => now,
    )();
    now = now.add(const Duration(hours: 1));
    await (target.db.update(
      target.db.items,
    )..where((t) => t.id.equals(edited.id))).write(
      ItemsCompanion(
        name: const Value('Kettle 2'),
        updatedAt: Value(now.millisecondsSinceEpoch),
      ),
    );

    final summary = await restore(file);
    expect([summary.added, summary.replaced, summary.repaired], [0, 0, 1]);
    expect(summary.skipped, 1);

    final back = (await target.items.get(washer.id) as Ok<Item>).value;
    expect(back.serial, 'SN-9');
    expect(back.notes, 'bought at the mall');
    expect(back.invoiceNo, 'INV-1');
    final rows = await target.db.select(target.db.attachments).get();
    expect(rows.map((r) => r.id), [_a1]);
    final kept = (await target.items.get(edited.id) as Ok<Item>).value;
    expect(kept.name, 'Kettle 2');
    expect(kept.serial, isNull);
    expect(
      (await target.db.readSettings()).containsKey(keyResetNoticeKey),
      isFalse,
    );

    final again = await restore(file);
    expect([again.repaired, again.skipped], [0, 2]);
  });

  test(
    'a failure while writing files leaves database and disk as they were',
    () async {
      final failing = await _Env.create('flaky', 11, () => now, failPutAt: 2);
      addTearDown(failing.close);
      final item = await source.add('Washer');
      await source.attach(_a1, item.id, sampleJpg());
      await source.attach(_a2, item.id, sampleJpg(w: 80));
      final file = await backup(source);

      final opened = await reader(db: failing.db).open(file, _password);
      final result = await service(failing)
          .apply((opened as Ok<RestoreSession>).value);

      expect(result, isA<Err<RestoreSummary>>());
      expect(await failing.db.select(failing.db.items).get(), isEmpty);
      expect(await failing.db.select(failing.db.attachments).get(), isEmpty);
      final dir = Directory('${failing.tmp.path}/files');
      expect(
        dir.existsSync()
            ? dir.listSync(recursive: true).whereType<File>().toList()
            : <File>[],
        isEmpty,
      );
      expect(leftovers(), isEmpty);
    },
  );

  test(
    'a scheduler failing after the commit does not fail the restore',
    () async {
      await source.add('Washer');
      sync.failing = true;
      final summary = await restore(await backup(source));
      expect(summary.added, 1);
    },
  );

  test(
    'a database that failed to open is refused and the session disposed',
    () async {
      final washer = await source.add('Washer');
      await source.attach(_a1, washer.id, sampleJpg());
      final file = await backup(source);
      const failure = UnknownFailure('db open failed');

      final result = await service(
        target,
        openFailure: failure,
      ).apply(await open(file));

      expect((result as Err<RestoreSummary>).failure, same(failure));
      expect(await target.db.select(target.db.items).get(), isEmpty);
      expect(await target.db.select(target.db.attachments).get(), isEmpty);
      expect(sync.syncAllCalls, 0);
      expect(leftovers(), isEmpty);
    },
  );

  group('errors', () {
    test('not a backup', () async {
      final f = File('${work.path}/junk.swbackup')
        ..writeAsBytesSync(List.filled(200, 5));
      expect(
        errorOf(await reader().open(f, _password)),
        RestoreError.notABackup,
      );
      expect(leftovers(), isEmpty);
    });

    test('newer header version', () async {
      await source.add('Washer');
      final f = await backup(source);
      f.writeAsBytesSync(f.readAsBytesSync()..[4] = 2);
      expect(
        errorOf(await reader().open(f, _password)),
        RestoreError.newerVersion,
      );
    });

    test('wrong password', () async {
      await source.add('Washer');
      final f = await backup(source);
      expect(
        errorOf(await reader().open(f, 'another long password')),
        RestoreError.wrongPassword,
      );
      expect(leftovers(), isEmpty);
    });

    test('cut short', () async {
      await source.add('Washer');
      final f = await backup(source);
      final bytes = f.readAsBytesSync();
      f.writeAsBytesSync(bytes.sublist(0, bytes.length - 20));
      expect(
        errorOf(await reader().open(f, _password)),
        RestoreError.corrupted,
      );
      expect(leftovers(), isEmpty);
    });
  });

  group('hand-made backups', () {
    Future<File> handmade(
      Map<String, Object> manifest,
      Map<String, List<int>> files,
    ) async {
      final zip = Archive();
      void add(String name, List<int> bytes) =>
          zip.addFile(ArchiveFile(name, bytes.length, bytes));
      add(
        'manifest.json',
        utf8.encode(
          jsonEncode({
            'format': backupFormat,
            'formatVersion': 1,
            'schemaVersion': AppDatabase.latestSchemaVersion,
            ...manifest,
          }),
        ),
      );
      files.forEach(add);
      final out = File('${work.path}/hand.swbackup');
      final sink = out.openWrite();
      await sink.addStream(
        BackupCipher(iterations: 1000)
            .encrypt(Stream.value(ZipEncoder().encode(zip)), _password),
      );
      await sink.close();
      return out;
    }

    List<int> itemLine(String id, Map<String, Object?> extra) => utf8.encode(
      jsonEncode({
        'id': id,
        'name': 'Thing',
        'remindersEnabled': true,
        'createdAt': 1,
        'updatedAt': 1,
        'rev': 0,
        'searchKey': '',
        'nameKey': '',
        ...extra,
      }),
    );

    test('schema newer than the app', () async {
      final f = await handmade({'schemaVersion': 99}, {});
      expect(
        errorOf(await reader().open(f, _password)),
        RestoreError.newerVersion,
      );
    });

    test('another format is not a backup', () async {
      final f = await handmade({'format': 'something-else'}, {});
      expect(
        errorOf(await reader().open(f, _password)),
        RestoreError.notABackup,
      );
    });

    test('a manifest declaring more than 8 MiB is corrupted', () async {
      final f = await handmade({'pad': 'x' * ((8 << 20) + 1)}, {});
      expect(
        errorOf(await reader().open(f, _password)),
        RestoreError.corrupted,
      );
      expect(leftovers(), isEmpty);
    });

    test('a table declaring more than 64 MiB is corrupted', () async {
      final f = await handmade({}, {
        'data/items.jsonl': Uint8List((64 << 20) + 1),
      });
      expect(
        errorOf(await reader().open(f, _password)),
        RestoreError.corrupted,
      );
      expect(leftovers(), isEmpty);
    });

    test('a file over the attachment cap is listed as corrupted', () async {
      final big = Uint8List(maxAttachmentBytes + 1);
      final f = await handmade(
        {
          'files': [
            {
              'id': _a1,
              'path': 'files/$_a1',
              'sha256': 'x',
              'size': big.length,
            },
          ],
        },
        {
          'data/items.jsonl': itemLine(_i1, {}),
          'data/attachments.jsonl': utf8.encode(
            jsonEncode({
              'id': _a1,
              'itemId': _i1,
              'kind': 'PHOTO',
              'mimeType': 'image/jpeg',
              'fileName': 'a.jpg',
              'sizeBytes': big.length,
              'sha256': 'x',
              'source': 'GALLERY',
              'createdAt': 1,
              'rev': 0,
            }),
          ),
          'files/$_a1': big,
        },
      );
      expect((await open(f)).preview.corruptedFiles, [_a1]);
    });

    test('a file that fails its sha256 is listed and skipped', () async {
      final photo = sampleJpg();
      final f = await handmade(
        {
          'files': [
            {'id': _a1, 'path': 'files/$_a1', 'sha256': 'bad', 'size': 1},
          ],
        },
        {
          'data/items.jsonl': itemLine(_i1, {}),
          'data/attachments.jsonl': utf8.encode(
            jsonEncode({
              'id': _a1,
              'itemId': _i1,
              'kind': 'PHOTO',
              'mimeType': 'image/jpeg',
              'fileName': 'a.jpg',
              'sizeBytes': photo.length,
              'sha256': 'bad',
              'source': 'GALLERY',
              'createdAt': 1,
              'rev': 0,
            }),
          ),
          'files/$_a1': photo,
        },
      );
      final session = await open(f);
      expect(session.preview.corruptedFiles, [_a1]);
      final result = await service(target).apply(session);
      final summary = (result as Ok<RestoreSummary>).value;
      expect(summary.added, 1);
      expect(summary.skippedAttachments, 1);
      expect(await target.db.select(target.db.attachments).get(), isEmpty);
    });

    Future<File> withAttachment(String id, String path) async {
      final pdf = utf8.encode('%PDF-1.4');
      final sha = await _sha(pdf);
      return handmade(
        {
          'files': [
            {'id': id, 'path': path, 'sha256': sha, 'size': pdf.length},
          ],
        },
        {
          'data/items.jsonl': itemLine(_i1, {}),
          'data/attachments.jsonl': utf8.encode(
            jsonEncode({
              'id': id,
              'itemId': _i1,
              'kind': 'RECEIPT',
              'mimeType': 'application/pdf',
              'fileName': 'a.pdf',
              'sizeBytes': pdf.length,
              'sha256': sha,
              'source': 'FILE',
              'createdAt': 1,
              'rev': 0,
            }),
          ),
          path: pdf,
        },
      );
    }

    test(
      'an attachment id that is a path is rejected and touches no file',
      () async {
        final victim = File('${target.store.root.path}/attachments/$_a1.enc')
          ..createSync(recursive: true)
          ..writeAsBytesSync([1, 2, 3]);
        final id = '../attachments/$_a1';
        final f = await withAttachment(id, 'files/$id');
        expect(
          errorOf(await reader().open(f, _password)),
          RestoreError.corrupted,
        );
        expect(victim.readAsBytesSync(), [1, 2, 3]);
      },
    );

    test('a file entry whose path is not files/<id> is rejected', () async {
      final f = await withAttachment(_a1, 'files/other');
      expect(
        errorOf(await reader().open(f, _password)),
        RestoreError.corrupted,
      );
    });

    test('a file the processor rejects still counts as done', () async {
      final junk = Uint8List.fromList(utf8.encode('not an image'));
      final sha = await _sha(junk);
      final f = await handmade(
        {
          'files': [
            {
              'id': _a1,
              'path': 'files/$_a1',
              'sha256': sha,
              'size': junk.length,
            },
          ],
        },
        {
          'data/items.jsonl': itemLine(_i1, {}),
          'data/attachments.jsonl': utf8.encode(
            jsonEncode({
              'id': _a1,
              'itemId': _i1,
              'kind': 'PHOTO',
              'mimeType': 'image/jpeg',
              'fileName': 'a.jpg',
              'sizeBytes': junk.length,
              'sha256': sha,
              'source': 'GALLERY',
              'createdAt': 1,
              'rev': 0,
            }),
          ),
          'files/$_a1': junk,
        },
      );
      final seen = <(int, int)>[];
      final result = await service(target).apply(
        await open(f),
        const RestoreOptions(),
        (done, total) => seen.add((done, total)),
      );
      expect((result as Ok<RestoreSummary>).value.skippedAttachments, 1);
      expect(seen, [(0, 1), (1, 1)]);
    });

    test(
      'damaged rows are left out and counted, and the list still loads',
      () async {
        final f = await handmade({}, {
          'data/items.jsonl': [
            ...itemLine(_i1, {}),
            ...utf8.encode('\n'),
            ...itemLine(_i2, {'reminderOffsetsOverride': 'x'}),
            ...utf8.encode('\n'),
            ...itemLine(_i3, {'createdAt': 9000000000000000}),
            ...utf8.encode('\n'),
            ...itemLine(_i4, {'purchaseDate': 1000000000}),
          ],
        });
        final session = await open(f);
        expect(session.preview.newItems, 1);
        expect(session.preview.damaged, 3);

        final result = await service(target).apply(session);
        final summary = (result as Ok<RestoreSummary>).value;
        expect([summary.added, summary.damaged], [1, 3]);
        expect((await target.items.watchAll().first).map((i) => i.id), [_i1]);
      },
    );

    test(
      'rows sharing an id keep the first and count the rest as damaged',
      () async {
        final f = await handmade({}, {
          'data/items.jsonl': [
            ...itemLine(_i1, {'name': 'First'}),
            10,
            ...itemLine(_i1, {'name': 'Second'}),
          ],
        });
        final session = await open(f);
        expect(session.preview.damaged, 1);

        final result = await service(target).apply(session);
        expect((result as Ok<RestoreSummary>).value.added, 1);
        expect((await target.items.get(_i1) as Ok<Item>).value.name, 'First');
      },
    );

    test(
      'a constraint failure while writing is reported as corrupted',
      () async {
        await target.db.customStatement(
          'CREATE TRIGGER refuse BEFORE INSERT ON items '
          "BEGIN SELECT RAISE(ABORT, 'no'); END",
        );
        final session = await open(
          await handmade({}, {'data/items.jsonl': itemLine(_i1, {})}),
        );
        final result = await service(target).apply(session);

        final failure = (result as Err<RestoreSummary>).failure;
        expect(failure, isA<ValidationFailure>());
        expect((failure as ValidationFailure).errors, [RestoreError.corrupted]);
      },
    );

    test('a damaged newer copy does not replace the item here', () async {
      await service(target).apply(
        await open(
          await handmade({}, {
            'data/items.jsonl': itemLine(_i1, {'name': 'Local'}),
          }),
        ),
      );
      final session = await open(
        await handmade({}, {
          'data/items.jsonl': itemLine(_i1, {
            'name': 'Newer',
            'updatedAt': 2,
            'reminderOffsetsOverride': 'x',
          }),
        }),
      );
      final result = await service(target)
          .apply(session, const RestoreOptions(replaceIfNewer: true));

      final summary = (result as Ok<RestoreSummary>).value;
      expect([summary.replaced, summary.damaged], [0, 1]);
      expect((await target.items.get(_i1) as Ok<Item>).value.name, 'Local');
    });

    test('a backup from before coverages still restores', () async {
      final f = await handmade(
        {'schemaVersion': 7},
        {
          'data/items.jsonl': itemLine(_i1, {
            'warrantyEnd': 20000,
            'categoryId': 'c',
            'roomId': 'r',
            'responsibleMemberId': 'm',
          }),
          'data/categories.jsonl': utf8.encode(
            jsonEncode({
              'id': 'c',
              'name': 'Bikes',
              'iconKey': 'k',
              'isSystem': false,
              'isHidden': false,
              'sortOrder': 0,
              'createdAt': 1,
            }),
          ),
          'data/rooms.jsonl': utf8.encode(
            jsonEncode({
              'id': 'r',
              'name': 'Shed',
              'iconKey': 'k',
              'isSystem': false,
              'isHidden': false,
              'sortOrder': 0,
              'createdAt': 1,
            }),
          ),
          'data/household_members.jsonl': utf8.encode(
            jsonEncode({'id': 'm', 'name': 'Mum', 'createdAt': 1}),
          ),
        },
      );
      final result = await service(target).apply(await open(f));
      expect(result, isA<Ok<RestoreSummary>>());
      final item = await target.db.select(target.db.items).getSingle();
      expect(
        (
          item.coverageEnd,
          item.categoryId,
          item.roomId,
          item.responsibleMemberId,
        ),
        (20000, 'c', 'r', 'm'),
      );
      // It has no data/service_events.jsonl either.
      expect(await target.db.select(target.db.serviceEvents).get(), isEmpty);
    });

    test('a coverage of an item that is not there is left out', () async {
      final f = await handmade({}, {
        'data/items.jsonl': itemLine(_i1, {}),
        'data/coverages.jsonl': utf8.encode(
          [
            for (final (id, item) in [(_a1, _i1), (_a2, _i2)])
              jsonEncode({
                'id': id,
                'itemId': item,
                'kind': 'EXTENDED_WARRANTY',
                'startDate': 1,
                'endDate': 2,
                'createdAt': 1,
                'updatedAt': 1,
                'rev': 0,
              }),
          ].join('\n'),
        ),
      });
      final result = await service(target).apply(await open(f));
      expect(result, isA<Ok<RestoreSummary>>());
      final coverages = await target.db.select(target.db.coverages).get();
      expect([for (final c in coverages) c.id], [_a1]);
    });

    test('rows of an older schema go through the migration steps', () async {
      final f = await handmade(
        {'schemaVersion': 3},
        {
          'data/items.jsonl': itemLine(_i1, {'title': 'Old'}),
        },
      );
      final migrator = BackupMigrator({
        3: (t) => {
          ...t,
          'items': [
            for (final r in t['items']!) {...r, 'name': '${r['title']}+3'},
          ],
        },
        4: (t) => {
          ...t,
          'items': [
            for (final r in t['items']!) {...r, 'name': '${r['name']}+4'},
          ],
        },
      });
      final session = await open(f, r: reader(migrator: migrator));
      await service(target).apply(session);
      expect((await target.items.get(_i1) as Ok<Item>).value.name, 'Old+3+4');
    });
  });
}
