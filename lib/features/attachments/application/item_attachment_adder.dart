import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/result.dart';
import '../domain/attachment.dart';
import '../domain/attachment_picker.dart';
import '../providers.dart';
import 'pending_capture_store.dart';

/// Adds files straight to a saved item. The state is the number of files in
/// flight, for placeholder tiles.
final itemAttachmentAdderProvider = NotifierProvider.autoDispose
    .family<ItemAttachmentAdder, int, String>(ItemAttachmentAdder.new);

class ItemAttachmentAdder extends Notifier<int> {
  ItemAttachmentAdder(this.itemId);

  final String itemId;

  String get _formKey => 'detail:$itemId';

  @override
  int build() {
    Future.microtask(recoverLostCapture);
    return 0;
  }

  /// Returns the failure to show, or null on success or cancel.
  Future<AppFailure?> add(PickSource source, AttachmentKind kind) async {
    final picker = ref.read(attachmentPickerProvider);
    final captures = ref.read(pendingCaptureStoreProvider);
    final addAttachment = ref.read(addAttachmentProvider);
    state++;
    try {
      if (source == PickSource.camera) {
        await captures.save(PendingCapture(formKey: _formKey, kind: kind));
      }
      final picked = await picker.pick(source);
      if (source == PickSource.camera) await captures.clear();
      switch (picked) {
        case Err(:final failure):
          return failure;
        case Ok(value: null):
          return null;
        case Ok(:final value?):
          final added = await addAttachment(
            itemId: itemId,
            bytes: value.bytes,
            fileName: value.name,
            kind: kind,
            source: value.source,
          );
          return added is Err<Attachment> ? added.failure : null;
      }
    } finally {
      if (ref.mounted) state--;
    }
  }

  /// Adds files one after another. Stops at the Free limit, which no later
  /// file can pass; [failure] is the first thing that went wrong.
  Future<({int saved, AppFailure? failure})> addAll(
    List<InputReader> files,
    AttachmentKind kind,
  ) async {
    final addAttachment = ref.read(addAttachmentProvider);
    var saved = 0;
    AppFailure? failure;
    state += files.length;
    var waiting = files.length;
    try {
      for (final read in files) {
        final input = await read();
        final added = input == null
            ? const Err<Attachment>(NotFoundFailure('shared file gone'))
            : await addAttachment(
                itemId: itemId,
                bytes: input.bytes,
                fileName: input.name,
                kind: kind,
                source: input.source,
              );
        waiting--;
        if (ref.mounted) state--;
        switch (added) {
          case Ok():
            saved++;
          case Err(failure: final BlockedFailure blocked):
            return (saved: saved, failure: blocked);
          case Err(failure: final f):
            failure ??= f;
        }
      }
      return (saved: saved, failure: failure);
    } finally {
      if (ref.mounted) state -= waiting;
    }
  }

  @visibleForTesting
  Future<void> recoverLostCapture() async {
    if (!ref.mounted) return;
    final captures = ref.read(pendingCaptureStoreProvider);
    final picker = ref.read(attachmentPickerProvider);
    final addAttachment = ref.read(addAttachmentProvider);
    final capture = await captures.load();
    if (capture == null || capture.formKey != _formKey || !ref.mounted) return;
    // A camera launched from this screen just now wrote that marker itself.
    if (state > 0) return;
    await captures.clear();
    final lost = await picker.retrieveLost();
    if (lost is! Ok<PickedInput?> || lost.value == null) return;
    final input = lost.value!;
    if (ref.mounted) state++;
    try {
      await addAttachment(
        itemId: itemId,
        bytes: input.bytes,
        fileName: input.name,
        kind: capture.kind,
        source: AttachmentSource.camera,
      );
    } finally {
      if (ref.mounted) state--;
    }
  }
}
