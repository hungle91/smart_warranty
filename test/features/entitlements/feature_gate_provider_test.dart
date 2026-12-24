import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/ocr_quota_counter.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/features/entitlements/providers.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/settings_store.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_repository.dart';
import 'package:smart_warranty/features/attachments/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/providers.dart';

import '../../support/fakes.dart';

class _Files implements AttachmentRepository {
  _Files(this.kinds);
  final List<AttachmentKind> kinds;

  @override
  Stream<List<Attachment>> watchByItem(String itemId) => Stream.value([
    for (final (i, k) in kinds.indexed)
      Attachment(
        id: '$i',
        itemId: itemId,
        kind: k,
        mimeType: 'image/jpeg',
        fileName: 'f$i.jpg',
        blobPath: 'f$i',
        sizeBytes: 1,
        sha256: '$i',
        source: AttachmentSource.gallery,
        createdAt: DateTime.utc(2026),
      ),
  ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
  });

  ProviderContainer container(
    List<AttachmentKind> kinds, {
    FakeItemRepo? items,
  }) {
    final c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 20)),
        attachmentRepositoryProvider.overrideWithValue(_Files(kinds)),
        itemRepositoryProvider.overrideWithValue(items ?? FakeItemRepo()),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<AppFailure?> add(ProviderContainer c, AttachmentKind kind) =>
      c.read(attachmentLimitCheckProvider)('item', kind);

  const photos = [
    AttachmentKind.photo,
    AttachmentKind.photo,
    AttachmentKind.photo,
  ];

  test('3 photos still allow the first invoice', () async {
    expect(await add(container(photos), AttachmentKind.receipt), isNull);
  });

  test('3 photos block a fourth photo with attachments_limit', () async {
    final failure = await add(container(photos), AttachmentKind.photo);
    expect(failure, isA<BlockedFailure>());
    expect((failure as BlockedFailure).reason, BlockReason.attachmentsLimit);
  });

  test('a fault photo of a claim is outside the file limit', () async {
    expect(await add(container(photos), AttachmentKind.faultPhoto), isNull);
  });

  test('with an invoice already stored a second invoice is blocked', () async {
    final c = container([...photos, AttachmentKind.receipt]);
    expect(await add(c, AttachmentKind.receipt), isA<BlockedFailure>());
  });

  test(
    'scan is blocked after 10 uses this month and free next month',
    () async {
      final c = container(const []);
      final counter = c.read(ocrQuotaCounterProvider);
      for (var i = 0; i < 10; i++) {
        await counter.recordUse(filled: true);
      }
      final check = c.read(featureGateProvider);
      expect(await check(const ScanReceipt()), isA<Blocked>());

      await SettingsStore(db).write(OcrQuotaCounter.monthKey, '2026-10');
      expect(await check(const ScanReceipt()), isA<Allowed>());
    },
  );

  FakeItemRepo items({required int live, required int deleted}) => FakeItemRepo(
    items: [
      for (var i = 0; i < live; i++) Item(id: 'l$i', name: 'live'),
      for (var i = 0; i < deleted; i++)
        Item(id: 'd$i', name: 'gone', deletedAt: DateTime.utc(2026)),
    ],
  );

  test('25 live plus 3 deleted items block adding', () async {
    final c = container(const [], items: items(live: 25, deleted: 3));
    final r = await c.read(featureGateProvider)(const AddItem());
    expect((r as Blocked).reason, BlockReason.itemsLimit);
  });

  test('24 live plus 3 deleted items still allow adding', () async {
    final c = container(const [], items: items(live: 24, deleted: 3));
    expect(await c.read(featureGateProvider)(const AddItem()), isA<Allowed>());
  });

  test('app lock already on stays allowed for Free', () async {
    final c = container(const []);
    final check = c.read(featureGateProvider);
    expect(await check(const EnableAppLock()), isA<Blocked>());
    await SettingsStore(db).write(appLockEnabledKey, 'true');
    expect(await check(const EnableAppLock()), isA<Allowed>());
  });
}
