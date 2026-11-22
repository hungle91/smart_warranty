import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:image/image.dart' as img;
import 'package:smart_warranty/core/files/attachment_store.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_use_cases.dart';
import 'package:smart_warranty/features/attachments/application/pending_capture_store.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_picker.dart';
import 'package:smart_warranty/features/attachments/providers.dart';

Uint8List sampleJpg({int w = 64, int h = 48}) {
  final image = img.Image(width: w, height: h);
  img.fill(image, color: img.ColorRgb8(10, 120, 200));
  return img.encodeJpg(image);
}

class FakePicker implements AttachmentPicker {
  FakePicker();

  Result<PickedInput?> lost = const Ok(null);

  @override
  Future<Result<PickedInput?>> retrieveLost() async => lost;

  final requested = <PickSource>[];
  Result<PickedInput?> Function(PickSource source) next = (source) => Ok(
    PickedInput(
      name: 'photo.jpg',
      bytes: sampleJpg(),
      source: source == PickSource.camera
          ? AttachmentSource.camera
          : AttachmentSource.gallery,
    ),
  );
  Completer<void>? gate;

  @override
  Future<Result<PickedInput?>> pick(PickSource source) async {
    requested.add(source);
    await gate?.future;
    return next(source);
  }
}

class _FakeStage implements StageAttachment {
  _FakeStage(this.backend);
  final FakeAttachmentBackend backend;

  @override
  Future<Result<StagedAttachment>> call({
    required Uint8List bytes,
    required String fileName,
    required AttachmentKind kind,
    required AttachmentSource source,
  }) async {
    final failure = backend.stageFailure;
    if (failure != null) return Err(failure);
    final id = 'staged-${backend.staged.length + 1}';
    final staged = StagedAttachment(
      id: id,
      kind: kind,
      source: source,
      fileName: fileName,
      mimeType: 'image/jpeg',
      sizeBytes: bytes.length,
      sha256: 'x',
      files: StoredFiles(
        blobPath: 'staging/$id.enc',
        thumbPath: 'staging/$id.thumb.enc',
      ),
      thumbnail: sampleJpg(w: 32, h: 32),
    );
    backend.staged.add(staged);
    return Ok(staged);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAdd implements AddAttachment {
  _FakeAdd(this.backend);
  final FakeAttachmentBackend backend;

  @override
  Future<Result<Attachment>> call({
    required String itemId,
    required Uint8List bytes,
    required String fileName,
    required AttachmentKind kind,
    required AttachmentSource source,
  }) async {
    final failure = backend.addFailure;
    if (failure != null) return Err(failure);
    backend.added.add((itemId, kind, fileName));
    return Ok(
      Attachment(
        id: 'added-${backend.added.length}',
        itemId: itemId,
        kind: kind,
        mimeType: 'image/jpeg',
        fileName: fileName,
        blobPath: 'attachments/x.enc',
        sizeBytes: bytes.length,
        sha256: 'x',
        source: source,
        createdAt: DateTime.utc(2026, 6, 15),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDiscard implements DiscardStaged {
  _FakeDiscard(this.backend);
  final FakeAttachmentBackend backend;

  @override
  Future<void> call(Iterable<StagedAttachment> staged) async {
    backend.discarded.addAll(staged.map((s) => s.id));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeApply implements ApplyAttachmentChanges {
  _FakeApply(this.backend);
  final FakeAttachmentBackend backend;

  @override
  Future<int> call(
    String itemId, {
    required List<StagedAttachment> add,
    required Iterable<String> removeIds,
  }) async {
    backend.applied.add((
      itemId,
      [for (final a in add) a.id],
      removeIds.toList(),
      [for (final a in add) a.kind],
    ));
    return backend.applyFailures;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakePendingCaptureStore implements PendingCaptureStore {
  PendingCapture? value;

  @override
  Future<PendingCapture?> load() async => value;

  @override
  Future<void> save(PendingCapture capture) async => value = capture;

  @override
  Future<void> clear() async => value = null;
}

/// Replaces the attachment pipeline with in-memory fakes for widget tests.
class FakeAttachmentBackend {
  final picker = FakePicker();
  final captures = FakePendingCaptureStore();
  final staged = <StagedAttachment>[];
  final discarded = <String>[];
  final applied =
      <(String, List<String>, List<String>, List<AttachmentKind>)>[];
  final existing = <String, List<Attachment>>{};
  final added = <(String, AttachmentKind, String)>[];
  final images = <String, Uint8List>{};
  AppFailure? stageFailure;
  AppFailure? addFailure;
  int applyFailures = 0;

  List<Override> get overrides => [
    attachmentPickerProvider.overrideWithValue(picker),
    pendingCaptureStoreProvider.overrideWithValue(captures),
    stageAttachmentProvider.overrideWithValue(_FakeStage(this)),
    discardStagedProvider.overrideWithValue(_FakeDiscard(this)),
    addAttachmentProvider.overrideWithValue(_FakeAdd(this)),
    applyAttachmentChangesProvider.overrideWithValue(_FakeApply(this)),
    itemAttachmentsProvider.overrideWith(
      (ref, id) => Stream.value(existing[id] ?? const []),
    ),
    attachmentThumbnailProvider.overrideWith((ref, id) async => null),
    attachmentImageProvider.overrideWith((ref, id) async => images[id]),
  ];
}
