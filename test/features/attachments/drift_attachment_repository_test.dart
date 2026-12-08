import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/features/attachments/data/drift_attachment_repository.dart';

void main() {
  late AppDatabase db;
  late DriftAttachmentRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftAttachmentRepository(db, () => DateTime.utc(2026, 6, 15));
    for (final id in ['i1', 'i2', 'i3']) {
      await db
          .into(db.items)
          .insert(
            ItemsCompanion.insert(id: id, name: id, createdAt: 0, updatedAt: 0),
          );
    }
  });
  tearDown(() => db.close());

  Future<void> attach(
    String id,
    String itemId, {
    required int createdAt,
    String kind = 'PHOTO',
    String mimeType = 'image/jpeg',
    bool deleted = false,
  }) => db
      .into(db.attachments)
      .insert(
        AttachmentsCompanion.insert(
          id: id,
          itemId: itemId,
          kind: kind,
          mimeType: mimeType,
          fileName: '$id.jpg',
          blobPath: 'attachments/$id.enc',
          sizeBytes: 1,
          sha256: 'x',
          source: 'GALLERY',
          createdAt: createdAt,
          deletedAt: Value(deleted ? 1 : null),
        ),
      );

  group('watchProductPhotos', () {
    test(
      'picks the oldest live photo of each item, as productPhotoOf does',
      () async {
        await attach('receipt', 'i1', createdAt: 1, kind: 'RECEIPT');
        await attach('pdf', 'i1', createdAt: 2, mimeType: 'application/pdf');
        await attach('gone', 'i1', createdAt: 3, deleted: true);
        await attach('p1', 'i1', createdAt: 4);
        await attach('p1-later', 'i1', createdAt: 5);
        await attach('p2', 'i2', createdAt: 1);
        await attach('r3', 'i3', createdAt: 1, kind: 'RECEIPT');

        final photos = await repo.watchProductPhotos().first;

        expect(
          {for (final e in photos.entries) e.key: e.value.id},
          {'i1': 'p1', 'i2': 'p2'},
        );
      },
    );

    test('emits again when a photo is removed', () async {
      await attach('p1', 'i1', createdAt: 1);
      final emitted = repo.watchProductPhotos().map((m) => m.keys.toSet());
      final expectation = expectLater(
        emitted,
        emitsInOrder([
          {'i1'},
          <String>{},
        ]),
      );
      await Future<void>.delayed(Duration.zero);
      await repo.softDelete('p1');
      await expectation;
    });
  });
}
