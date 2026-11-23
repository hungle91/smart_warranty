import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/crypto/file_cipher.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/files/attachment_processor.dart';
import 'package:smart_warranty/core/files/attachment_store.dart';
import 'package:smart_warranty/core/files/device_storage.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_strip_controller.dart';
import 'package:smart_warranty/features/attachments/application/pending_capture_store.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_picker.dart';
import 'package:smart_warranty/features/attachments/providers.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/items/data/drift_item_repository.dart';
import 'package:smart_warranty/features/items/domain/item.dart';

import '../../support/attachment_fakes.dart';

class _Storage implements DeviceStorage {
  @override
  Future<int?> freeBytes(String path) async => null;
  @override
  Future<void> syncDirectory(String path) async {}
}

List<String> filesUnder(Directory d) => d.existsSync()
    ? [
        for (final f in d.listSync(recursive: true).whereType<File>())
          p.relative(f.path, from: d.path),
      ]
    : [];

Future<void> removeDir(Directory dir) async {
  try {
    await dir.delete(recursive: true);
  } on FileSystemException {
    // A background delete of the same files may win the race.
  }
}

void main() {
  late Directory root;
  late AppDatabase db;
  late FakePicker picker;
  late FakePendingCaptureStore captures;
  late List<Override> overrides;
  late ProviderContainer container;
  late String itemId;
  final now = DateTime.utc(2026, 6, 15);

  AttachmentStripController ctrl() =>
      container.read(attachmentStripProvider(null).notifier);
  AttachmentStripState view() => container.read(attachmentStripProvider(null));

  setUp(() async {
    final tmp = await Directory.systemTemp.createTemp('strip_test');
    addTearDown(() => removeDir(tmp));
    root = Directory(p.join(tmp.path, 'docs'))..createSync();
    final crypto = CryptoService(Uint8List.fromList(List.filled(32, 7)));
    final store = AttachmentStore(
      root: root,
      cache: Directory(p.join(tmp.path, 'cache')),
      cipher: FileCipher(crypto.fileKey),
      storage: _Storage(),
    );
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    picker = FakePicker();
    captures = FakePendingCaptureStore();
    final items = DriftItemRepository(db, Ok(crypto), () => now);
    final saved = await SaveItem(items, () => now)(
      const Item(id: '', name: 'Tủ lạnh'),
    );
    itemId = (saved as Ok<Item>).value.id;
    overrides = [
      appDatabaseProvider.overrideWithValue(db),
      attachmentStoreProvider.overrideWithValue(Ok(store)),
      attachmentPickerProvider.overrideWithValue(picker),
      pendingCaptureStoreProvider.overrideWithValue(captures),
      clockProvider.overrideWithValue(() => now),
    ];
    container = ProviderContainer(overrides: overrides);
    addTearDown(() => container.dispose());
    container.listen(attachmentStripProvider(null), (_, _) {});
  });

  test('adding stages a file with the chosen kind and source', () async {
    final failure = await ctrl().add(PickSource.camera, AttachmentKind.receipt);
    expect(failure, isNull);
    expect(view().staged.single.kind, AttachmentKind.receipt);
    expect(view().staged.single.source, AttachmentSource.camera);
    expect(view().hasChanges, isTrue);
    expect(view().busy, isFalse);
    expect(filesUnder(root).every((f) => f.startsWith('staging')), isTrue);
  });

  test(
    'addPicked stages an already picked input without opening a picker',
    () async {
      final input = PickedInput(
        name: 'receipt.jpg',
        bytes: sampleJpg(),
        source: AttachmentSource.camera,
      );
      final failure = await ctrl().addPicked(input, AttachmentKind.receipt);
      expect(failure, isNull);
      expect(picker.requested, isEmpty);
      expect(view().staged.single.kind, AttachmentKind.receipt);
      expect(view().staged.single.source, AttachmentSource.camera);
      expect(view().busy, isFalse);
    },
  );

  test('addPicked reports a staging failure', () async {
    final input = PickedInput(
      name: 'receipt.jpg',
      bytes: Uint8List(0),
      source: AttachmentSource.gallery,
    );
    final failure = await ctrl().addPicked(input, AttachmentKind.receipt);
    expect(failure, isNotNull);
    expect(view().staged, isEmpty);
    expect(view().busy, isFalse);
  });

  test('pending is counted while a file is processed', () async {
    final seen = <int>[];
    container.listen(
      attachmentStripProvider(null),
      (_, next) => seen.add(next.pending),
    );
    await ctrl().add(PickSource.gallery, AttachmentKind.photo);
    expect(seen, containsAllInOrder([1, 0]));
  });

  test('pending is reset when the picker throws', () async {
    picker.next = (_) => throw StateError('boom');
    await expectLater(
      ctrl().add(PickSource.gallery, AttachmentKind.photo),
      throwsStateError,
    );
    expect(view().busy, isFalse);
  });

  test('cancelling the picker changes nothing', () async {
    picker.next = (_) => const Ok(null);
    expect(await ctrl().add(PickSource.gallery, AttachmentKind.photo), isNull);
    expect(view().hasChanges, isFalse);
  });

  test('a picker error is returned and nothing is staged', () async {
    picker.next = (_) => const Err(StorageFullFailure('full'));
    expect(
      await ctrl().add(PickSource.gallery, AttachmentKind.photo),
      isA<StorageFullFailure>(),
    );
    expect(view().staged, isEmpty);
  });

  test('an unsupported file is rejected without staging', () async {
    picker.next = (_) => Ok(
      PickedInput(
        name: 'x.bin',
        bytes: Uint8List.fromList(List.filled(64, 3)),
        source: AttachmentSource.file,
      ),
    );
    final failure = await ctrl().add(PickSource.pdf, AttachmentKind.manual);
    expect((failure as ValidationFailure).errors, [
      AttachmentError.unsupportedType,
    ]);
    expect(view().staged, isEmpty);
    expect(filesUnder(root), isEmpty);
  });

  test('removing a staged file deletes it', () async {
    await ctrl().add(PickSource.gallery, AttachmentKind.photo);
    await ctrl().removeStaged(view().staged.single.id);
    expect(view().staged, isEmpty);
    expect(filesUnder(root), isEmpty);
  });

  test('removing an existing attachment is only recorded', () {
    ctrl().removeExisting('att-1');
    expect(view().removedIds, {'att-1'});
    expect(view().hasChanges, isTrue);
  });

  test('disposing the form deletes what is still staged', () async {
    await ctrl().add(PickSource.gallery, AttachmentKind.photo);
    expect(filesUnder(root), isNotEmpty);
    container.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(filesUnder(root), isEmpty);
  });

  test('a file picked after the form was closed is dropped', () async {
    picker.gate = Completer<void>();
    final pending = ctrl().add(PickSource.gallery, AttachmentKind.photo);
    container.dispose();
    picker.gate!.complete();
    expect(await pending, isNull);
    expect(filesUnder(root), isEmpty);
  });

  test('apply commits staged files and removes marked ones', () async {
    await ctrl().add(PickSource.gallery, AttachmentKind.warrantyCard);
    final staged = view().staged.single;
    final failed = await ctrl().apply(itemId);
    expect(failed, 0);
    expect(view().hasChanges, isFalse);
    final rows = await db.select(db.attachments).get();
    expect(rows.single.id, staged.id);
    expect(rows.single.kind, 'WARRANTY_CARD');
    expect(
      filesUnder(root),
      unorderedEquals([
        p.join('attachments', '${staged.id}.enc'),
        p.join('thumbs', '${staged.id}.enc'),
      ]),
    );

    ctrl().removeExisting(staged.id);
    expect(await ctrl().apply(itemId), 0);
    final after = await db.select(db.attachments).get();
    expect(after.single.deletedAt, isNotNull);
  });
  group('camera lost-data recovery', () {
    PickedInput lostPhoto() => PickedInput(
      name: 'lost.jpg',
      bytes: sampleJpg(),
      source: AttachmentSource.camera,
    );

    Future<void> until(bool Function() done) async {
      for (var i = 0; i < 150 && !done(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    }

    Future<void> reopenForm() async {
      container.dispose();
      container = ProviderContainer(overrides: overrides);
      container.listen(attachmentStripProvider(null), (_, _) {});
      await pumpEventQueue();
    }

    test('the camera marks the form while open and clears it after', () async {
      picker.gate = Completer<void>();
      final pending = ctrl().add(PickSource.camera, AttachmentKind.receipt);
      await pumpEventQueue();
      expect(captures.value?.formKey, 'new');
      expect(captures.value?.kind, AttachmentKind.receipt);
      picker.gate!.complete();
      await pending;
      expect(captures.value, isNull);
    });

    test(
      'a marker written by a camera that is open now is not recovered',
      () async {
        picker.gate = Completer<void>();
        final pending = ctrl().add(PickSource.camera, AttachmentKind.photo);
        await pumpEventQueue();
        await container
            .read(attachmentStripProvider(null).notifier)
            .recoverLostCapture();
        expect(captures.value?.formKey, 'new');
        picker.gate!.complete();
        await pending;
      },
    );

    test('a gallery pick leaves no marker', () async {
      picker.gate = Completer<void>();
      final pending = ctrl().add(PickSource.gallery, AttachmentKind.photo);
      await pumpEventQueue();
      expect(captures.value, isNull);
      picker.gate!.complete();
      await pending;
    });

    test('a photo taken before the process died is staged again', () async {
      captures.value = const PendingCapture(
        formKey: 'new',
        kind: AttachmentKind.warrantyCard,
      );
      picker.lost = Ok(lostPhoto());
      await reopenForm();
      await until(() => view().staged.isNotEmpty && !view().busy);
      expect(view().staged.single.kind, AttachmentKind.warrantyCard);
      expect(view().staged.single.source, AttachmentSource.camera);
      expect(captures.value, isNull);
      expect(view().busy, isFalse);
    });

    test('a marker for another form is left alone', () async {
      captures.value = const PendingCapture(
        formKey: 'item-1',
        kind: AttachmentKind.photo,
      );
      picker.lost = Ok(lostPhoto());
      await reopenForm();
      expect(view().staged, isEmpty);
      expect(captures.value?.formKey, 'item-1');
    });

    test('a marker without lost data is cleared', () async {
      captures.value = const PendingCapture(
        formKey: 'new',
        kind: AttachmentKind.photo,
      );
      await reopenForm();
      expect(view().staged, isEmpty);
      expect(captures.value, isNull);
    });

    test('a lost photo that cannot be read is dropped quietly', () async {
      captures.value = const PendingCapture(
        formKey: 'new',
        kind: AttachmentKind.photo,
      );
      picker.lost = const Err(UnknownFailure('gone'));
      await reopenForm();
      expect(view().staged, isEmpty);
      expect(view().busy, isFalse);
    });
  });
}
