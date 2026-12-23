import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/result.dart';
import '../domain/attachment.dart';
import '../domain/attachment_picker.dart';
import '../providers.dart';
import 'attachment_use_cases.dart';
import 'pending_capture_store.dart';

class AttachmentStripState {
  const AttachmentStripState({
    this.staged = const [],
    this.removedIds = const {},
    this.pending = 0,
  });

  final List<StagedAttachment> staged;
  final Set<String> removedIds;
  final int pending;

  bool get hasChanges => staged.isNotEmpty || removedIds.isNotEmpty;
  bool get busy => pending > 0;
}

/// Attachment edits of an item form. Nothing touches the DB until [apply].
final attachmentStripProvider = NotifierProvider.autoDispose
    .family<AttachmentStripController, AttachmentStripState, String?>(
      AttachmentStripController.new,
    );

class AttachmentStripController extends Notifier<AttachmentStripState> {
  AttachmentStripController(this.itemId);

  final String? itemId;
  final _staged = <StagedAttachment>[];

  /// Files that came along with the scanned receipt; retaking it keeps them.
  final _moreIds = <String>{};

  StagedAttachment? get receipt =>
      _staged.where((s) => !_moreIds.contains(s.id)).lastOrNull;

  @override
  AttachmentStripState build() {
    final discard = ref.read(discardStagedProvider);
    ref.onDispose(() => discard(List.of(_staged)));
    Future.microtask(recoverLostCapture);
    return const AttachmentStripState();
  }

  String get _formKey => itemId ?? 'new';

  Future<AppFailure?> add(PickSource source, AttachmentKind kind) async {
    final captures = ref.read(pendingCaptureStoreProvider);
    state = _with(pending: state.pending + 1);
    try {
      if (source == PickSource.camera) {
        await captures.save(PendingCapture(formKey: _formKey, kind: kind));
      }
      final picked = await ref.read(attachmentPickerProvider).pick(source);
      if (source == PickSource.camera) await captures.clear();
      if (!ref.mounted) return null;
      final PickedInput input;
      switch (picked) {
        case Err(:final failure):
          return failure;
        case Ok(value: null):
          return null;
        case Ok(:final value?):
          input = value;
      }
      return await _stage(input, kind);
    } finally {
      if (ref.mounted) state = _with(pending: state.pending - 1);
    }
  }

  /// Stages an input that was already picked elsewhere (the Quick Add sheet).
  Future<AppFailure?> addPicked(PickedInput input, AttachmentKind kind) async {
    state = _with(pending: state.pending + 1);
    try {
      return await _stage(input, kind);
    } finally {
      if (ref.mounted) state = _with(pending: state.pending - 1);
    }
  }

  /// Stages files one after another; [failure] is the first thing that went
  /// wrong.
  Future<({int failed, AppFailure? failure})> addMore(
    List<InputReader> files,
    AttachmentKind kind,
  ) async {
    var failed = 0;
    AppFailure? failure;
    state = _with(pending: state.pending + 1);
    try {
      for (final read in files) {
        final input = await read();
        if (!ref.mounted) break;
        final wrong = input == null
            ? const NotFoundFailure('shared file gone')
            : await _stage(input, kind, more: true);
        if (!ref.mounted) break;
        if (wrong != null) {
          failed++;
          failure ??= wrong;
        }
      }
      return (failed: failed, failure: failure);
    } finally {
      if (ref.mounted) state = _with(pending: state.pending - 1);
    }
  }

  Future<AppFailure?> _stage(
    PickedInput input,
    AttachmentKind kind, {
    bool more = false,
  }) async {
    final discard = ref.read(discardStagedProvider);
    final staged = await ref.read(stageAttachmentProvider)(
      bytes: input.bytes,
      fileName: input.name,
      kind: kind,
      source: input.source,
    );
    if (!ref.mounted) {
      if (staged case Ok(:final value)) await discard([value]);
      return null;
    }
    switch (staged) {
      case Err(:final failure):
        return failure;
      case Ok(:final value):
        if (more) _moreIds.add(value.id);
        // Files are saved in this order until the Free limit, so a retaken
        // receipt goes ahead of the files that came along.
        final firstMore = more
            ? -1
            : _staged.indexWhere((s) => _moreIds.contains(s.id));
        _staged.insert(firstMore < 0 ? _staged.length : firstMore, value);
        state = _with(staged: List.of(_staged));
        return null;
    }
  }

  @visibleForTesting
  Future<void> recoverLostCapture() async {
    if (!ref.mounted) return;
    final captures = ref.read(pendingCaptureStoreProvider);
    final stageUseCase = ref.read(stageAttachmentProvider);
    final discard = ref.read(discardStagedProvider);
    final capture = await captures.load();
    if (capture == null || capture.formKey != _formKey || !ref.mounted) return;
    // A camera launched from this form just now wrote that marker itself.
    if (state.busy) return;
    await captures.clear();
    final lost = await ref.read(attachmentPickerProvider).retrieveLost();
    if (!ref.mounted || lost is! Ok<PickedInput?>) return;
    final input = lost.value;
    if (input == null) return;
    state = _with(pending: state.pending + 1);
    try {
      final staged = await stageUseCase(
        bytes: input.bytes,
        fileName: input.name,
        kind: capture.kind,
        source: AttachmentSource.camera,
      );
      if (staged is! Ok<StagedAttachment>) return;
      if (!ref.mounted) {
        await discard([staged.value]);
        return;
      }
      _staged.add(staged.value);
      state = _with(staged: List.of(_staged));
    } finally {
      if (ref.mounted) state = _with(pending: state.pending - 1);
    }
  }

  Future<void> removeStaged(String id) async {
    final index = _staged.indexWhere((s) => s.id == id);
    if (index < 0) return;
    final removed = _staged.removeAt(index);
    state = _with(staged: List.of(_staged));
    await _discardOne(removed);
  }

  void removeExisting(String id) =>
      state = _with(removedIds: {...state.removedIds, id});

  Future<int> apply(String savedItemId) async {
    final add = List.of(_staged);
    final remove = state.removedIds;
    _staged.clear();
    state = _with(staged: const [], removedIds: const {});
    return ref.read(applyAttachmentChangesProvider)(
      savedItemId,
      add: add,
      removeIds: remove,
    );
  }

  Future<void> _discardOne(StagedAttachment s) =>
      ref.read(discardStagedProvider)([s]);

  AttachmentStripState _with({
    List<StagedAttachment>? staged,
    Set<String>? removedIds,
    int? pending,
  }) => AttachmentStripState(
    staged: staged ?? state.staged,
    removedIds: removedIds ?? state.removedIds,
    pending: pending ?? state.pending,
  );
}
