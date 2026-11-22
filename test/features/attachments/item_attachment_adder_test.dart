import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/files/attachment_processor.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/item_attachment_adder.dart';
import 'package:smart_warranty/features/attachments/application/pending_capture_store.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_picker.dart';

import '../../support/attachment_fakes.dart';

void main() {
  late FakeAttachmentBackend backend;
  late ProviderContainer container;

  ItemAttachmentAdder ctrl() =>
      container.read(itemAttachmentAdderProvider('i1').notifier);
  int inFlight() => container.read(itemAttachmentAdderProvider('i1'));

  ProviderContainer open() {
    final c = ProviderContainer(overrides: backend.overrides);
    c.listen(itemAttachmentAdderProvider('i1'), (_, _) {});
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    backend = FakeAttachmentBackend();
    container = open();
  });

  PickedInput lostPhoto() => PickedInput(
    name: 'lost.jpg',
    bytes: sampleJpg(),
    source: AttachmentSource.camera,
  );

  test('adds the picked file to the item with the chosen kind', () async {
    final failure = await ctrl().add(PickSource.gallery, AttachmentKind.manual);
    expect(failure, isNull);
    expect(backend.added, [('i1', AttachmentKind.manual, 'photo.jpg')]);
    expect(inFlight(), 0);
  });

  test('cancelling adds nothing', () async {
    backend.picker.next = (_) => const Ok(null);
    expect(await ctrl().add(PickSource.gallery, AttachmentKind.photo), isNull);
    expect(backend.added, isEmpty);
  });

  test('a picker error is returned', () async {
    backend.picker.next = (_) =>
        const Err(ValidationFailure('x', [AttachmentError.tooLarge]));
    expect(
      await ctrl().add(PickSource.gallery, AttachmentKind.photo),
      isA<ValidationFailure>(),
    );
    expect(backend.added, isEmpty);
  });

  test('a failed add is returned', () async {
    backend.addFailure = const StorageFullFailure();
    expect(
      await ctrl().add(PickSource.gallery, AttachmentKind.photo),
      isA<StorageFullFailure>(),
    );
    expect(inFlight(), 0);
  });

  test('the in-flight count is reset when the picker throws', () async {
    backend.picker.next = (_) => throw StateError('boom');
    await expectLater(
      ctrl().add(PickSource.gallery, AttachmentKind.photo),
      throwsStateError,
    );
    expect(inFlight(), 0);
  });

  test('the camera marks the item while open and clears it after', () async {
    backend.picker.gate = Completer<void>();
    final pending = ctrl().add(PickSource.camera, AttachmentKind.receipt);
    await pumpEventQueue();
    expect(backend.captures.value?.formKey, 'detail:i1');
    expect(backend.captures.value?.kind, AttachmentKind.receipt);
    backend.picker.gate!.complete();
    await pending;
    expect(backend.captures.value, isNull);
  });

  test('a gallery pick leaves no marker', () async {
    backend.picker.gate = Completer<void>();
    final pending = ctrl().add(PickSource.gallery, AttachmentKind.photo);
    await pumpEventQueue();
    expect(backend.captures.value, isNull);
    backend.picker.gate!.complete();
    await pending;
  });

  group('lost camera photo', () {
    Future<void> reopen() async {
      container.dispose();
      container = open();
      await pumpEventQueue();
    }

    test('is attached again with the kind that was chosen', () async {
      backend.captures.value = const PendingCapture(
        formKey: 'detail:i1',
        kind: AttachmentKind.warrantyCard,
      );
      backend.picker.lost = Ok(lostPhoto());
      await reopen();
      expect(backend.added, [('i1', AttachmentKind.warrantyCard, 'lost.jpg')]);
      expect(backend.captures.value, isNull);
      expect(inFlight(), 0);
    });

    test('is left alone when the marker belongs to the edit form', () async {
      backend.captures.value = const PendingCapture(
        formKey: 'i1',
        kind: AttachmentKind.photo,
      );
      backend.picker.lost = Ok(lostPhoto());
      await reopen();
      expect(backend.added, isEmpty);
      expect(backend.captures.value?.formKey, 'i1');
    });

    test('a marker without lost data is cleared', () async {
      backend.captures.value = const PendingCapture(
        formKey: 'detail:i1',
        kind: AttachmentKind.photo,
      );
      await reopen();
      expect(backend.added, isEmpty);
      expect(backend.captures.value, isNull);
    });
  });
}
