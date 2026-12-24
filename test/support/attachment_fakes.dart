import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart' show AsyncData;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:image/image.dart' as img;
import 'package:smart_warranty/core/files/attachment_store.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_use_cases.dart';
import 'package:smart_warranty/features/attachments/application/pending_capture_store.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_picker.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_repository.dart';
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
    bool keepBytes = false,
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
    String? serviceEventId,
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
    await backend.applyGate?.future;
    return backend.applyFailures;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCopyReceipts implements CopyReceipts {
  _FakeCopyReceipts(this.backend);
  final FakeAttachmentBackend backend;

  @override
  Future<int> call(String fromItemId, String toItemId) async {
    backend.receiptCopies.add((fromItemId, toItemId));
    if (backend.copyThrows) throw StateError('no database');
    return backend.copyFailures;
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
  Completer<void>? applyGate;
  int applyFailures = 0;
  final receiptCopies = <(String, String)>[];
  int copyFailures = 0;
  bool copyThrows = false;

  List<Override> get overrides => [
    attachmentPickerProvider.overrideWithValue(picker),
    pendingCaptureStoreProvider.overrideWithValue(captures),
    stageAttachmentProvider.overrideWithValue(_FakeStage(this)),
    discardStagedProvider.overrideWithValue(_FakeDiscard(this)),
    addAttachmentProvider.overrideWithValue(_FakeAdd(this)),
    applyAttachmentChangesProvider.overrideWithValue(_FakeApply(this)),
    copyReceiptsProvider.overrideWithValue(_FakeCopyReceipts(this)),
    itemAttachmentsProvider.overrideWith(
      (ref, id) => Stream.value(existing[id] ?? const []),
    ),
    productPhotosProvider.overrideWith(
      (ref) => Stream.value({
        for (final MapEntry(:key, :value) in existing.entries)
          key: ?productPhotoOf(value),
      }),
    ),
    attachmentThumbnailProvider.overrideWith(
      (ref, id) => AsyncData(images[id]),
    ),
    attachmentBytesProvider.overrideWith((ref, id) async {
      await Future<void>.delayed(bytesDelay);
      return images[id];
    }),
  ];

  /// How long the full photo takes to decrypt.
  Duration bytesDelay = Duration.zero;
}

class FakeAttachmentRepository implements AttachmentRepository {
  FakeAttachmentRepository(Iterable<Attachment> initial) : all = [...initial];

  final List<Attachment> all;
  final _changes = StreamController<void>.broadcast();

  List<Attachment> live(String itemId) => [
    for (final a in all)
      if (a.itemId == itemId && a.serviceEventId == null && a.deletedAt == null)
        a,
  ];

  List<Attachment> ofEvent(String eventId) => [
    for (final a in all)
      if (a.serviceEventId == eventId && a.deletedAt == null) a,
  ];

  Attachment _replace(
    Attachment a, {
    AttachmentKind? kind,
    DateTime? deletedAt,
    bool undelete = false,
  }) => Attachment(
    id: a.id,
    itemId: a.itemId,
    serviceEventId: a.serviceEventId,
    kind: kind ?? a.kind,
    mimeType: a.mimeType,
    fileName: a.fileName,
    blobPath: a.blobPath,
    thumbPath: a.thumbPath,
    sizeBytes: a.sizeBytes,
    sha256: a.sha256,
    source: a.source,
    createdAt: a.createdAt,
    deletedAt: undelete ? null : deletedAt ?? a.deletedAt,
    rev: a.rev + 1,
  );

  Result<void> _update(String id, Attachment Function(Attachment) change) {
    final i = all.indexWhere((a) => a.id == id);
    if (i < 0) return const Err(NotFoundFailure());
    all[i] = change(all[i]);
    _changes.add(null);
    return const Ok(null);
  }

  @override
  Future<Result<Attachment>> insert(Attachment attachment) async {
    all.add(attachment);
    _changes.add(null);
    return Ok(attachment);
  }

  @override
  Future<Result<Attachment>> get(String id) async {
    final found = all.where((a) => a.id == id).firstOrNull;
    return found == null ? const Err(NotFoundFailure()) : Ok(found);
  }

  @override
  Stream<List<Attachment>> watchByItem(String itemId) =>
      _watch(() => live(itemId));

  @override
  Stream<List<Attachment>> watchByEvent(String serviceEventId) =>
      _watch(() => ofEvent(serviceEventId));

  Stream<List<Attachment>> _watch(List<Attachment> Function() read) {
    late StreamController<List<Attachment>> controller;
    StreamSubscription<void>? sub;
    controller = StreamController<List<Attachment>>(
      onListen: () {
        controller.add(read());
        sub = _changes.stream.listen((_) => controller.add(read()));
      },
      // Not returned: that future completes outside a widget test's fake
      // clock and would leave `stream.first` waiting.
      onCancel: () {
        sub?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Stream<Map<String, Attachment>> watchProductPhotos() => Stream.value({
    for (final itemId in {for (final a in all) a.itemId})
      itemId: ?productPhotoOf(live(itemId)),
  });

  @override
  Future<Result<Attachment>> changeKind(String id, AttachmentKind kind) async {
    final r = _update(id, (a) => _replace(a, kind: kind));
    return r is Err<void> ? Err(r.failure) : get(id);
  }

  @override
  Future<Result<void>> softDelete(String id) async =>
      _update(id, (a) => _replace(a, deletedAt: DateTime.utc(2026, 6, 15)));

  @override
  Future<Result<void>> restore(String id) async =>
      _update(id, (a) => _replace(a, undelete: true));

  @override
  Future<Set<String>> knownFilePaths() async => {
    for (final a in all) a.blobPath,
  };
}
