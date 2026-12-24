import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:share_plus/share_plus.dart';

import '../../core/entitlements/feature_gate.dart';
import '../../core/entitlements/providers.dart';
import '../../core/files/attachment_processor.dart';
import '../../core/files/pdf_rasterizer.dart';
import '../../core/files/printing_pdf_rasterizer.dart';
import '../../core/providers.dart';
import '../../core/utils/result.dart';
import '../entitlements/providers.dart';
import '../items/providers.dart';
import 'application/attachment_share_controller.dart';
import 'application/attachment_use_cases.dart';
import 'application/pending_capture_store.dart';
import 'application/thumbnail_cache.dart';
import 'data/settings_pending_capture_store.dart';
import 'data/system_attachment_picker.dart';
import 'domain/attachment.dart';
import 'domain/attachment_picker.dart';

import 'attachment_repository_provider.dart';

export 'attachment_repository_provider.dart';

final pdfRasterizerProvider = Provider<PdfRasterizer>(
  (ref) => const PrintingPdfRasterizer(),
);

final attachmentLimitCheckProvider = Provider<AttachmentLimitCheck>((ref) {
  final check = ref.watch(featureGateProvider);
  return (itemId, kind) async {
    // Fault photos belong to a claim and bills to a repair; each has its own
    // cap.
    if (kind == AttachmentKind.faultPhoto ||
        kind == AttachmentKind.serviceBill) {
      return null;
    }
    return switch (await check(
      AttachFile(isReceipt: kind == AttachmentKind.receipt),
      itemId: itemId,
    )) {
      Blocked(:final reason) => BlockedFailure(reason),
      Allowed() => null,
    };
  };
});

final stageAttachmentProvider = Provider<StageAttachment>(
  (ref) => StageAttachment(
    store: ref.watch(attachmentStoreProvider),
    processor: AttachmentProcessor(ref.watch(pdfRasterizerProvider)),
  ),
);

final commitStagedAttachmentProvider = Provider<CommitStagedAttachment>(
  (ref) => CommitStagedAttachment(
    repo: ref.watch(attachmentRepositoryProvider),
    store: ref.watch(attachmentStoreProvider),
    clock: ref.watch(clockProvider),
    limitCheck: ref.watch(attachmentLimitCheckProvider),
  ),
);

final discardStagedProvider = Provider<DiscardStaged>(
  (ref) => DiscardStaged(ref.watch(attachmentStoreProvider)),
);

final addAttachmentProvider = Provider<AddAttachment>(
  (ref) => AddAttachment(
    items: ref.watch(itemRepositoryProvider),
    stage: ref.watch(stageAttachmentProvider),
    commit: ref.watch(commitStagedAttachmentProvider),
  ),
);

final copyReceiptsProvider = Provider<CopyReceipts>(
  (ref) => CopyReceipts(
    repo: ref.watch(attachmentRepositoryProvider),
    open: ref.watch(openAttachmentProvider),
    stage: ref.watch(stageAttachmentProvider),
    commit: ref.watch(commitStagedAttachmentProvider),
  ),
);

final applyAttachmentChangesProvider = Provider<ApplyAttachmentChanges>(
  (ref) => ApplyAttachmentChanges(
    ref.watch(commitStagedAttachmentProvider),
    ref.watch(deleteAttachmentProvider),
  ),
);

final sweepOrphanAttachmentsProvider = Provider<SweepOrphanAttachments>(
  (ref) => SweepOrphanAttachments(
    ref.watch(attachmentRepositoryProvider),
    ref.watch(attachmentStoreProvider),
    ref.watch(clockProvider),
  ),
);

final changeAttachmentKindProvider = Provider<ChangeAttachmentKind>(
  (ref) => ChangeAttachmentKind(
    ref.watch(attachmentRepositoryProvider),
    () => ref.read(entitlementProvider),
  ),
);

final deleteAttachmentProvider = Provider<DeleteAttachment>(
  (ref) => DeleteAttachment(ref.watch(attachmentRepositoryProvider)),
);

final restoreAttachmentProvider = Provider<RestoreAttachment>(
  (ref) => RestoreAttachment(ref.watch(attachmentRepositoryProvider)),
);

final watchAttachmentsProvider = Provider<WatchAttachments>(
  (ref) => WatchAttachments(ref.watch(attachmentRepositoryProvider)),
);

final openThumbnailProvider = Provider<OpenThumbnail>(
  (ref) => OpenThumbnail(
    ref.watch(attachmentRepositoryProvider),
    ref.watch(attachmentStoreProvider),
  ),
);

final openAttachmentProvider = Provider<OpenAttachment>(
  (ref) => OpenAttachment(
    ref.watch(attachmentRepositoryProvider),
    ref.watch(attachmentStoreProvider),
  ),
);

final pendingCaptureStoreProvider = Provider<PendingCaptureStore>(
  (ref) => SettingsPendingCaptureStore(ref.watch(appDatabaseProvider)),
);

final attachmentPickerProvider = Provider<AttachmentPicker>(
  (ref) => SystemAttachmentPicker(),
);

final itemAttachmentsProvider = StreamProvider.autoDispose
    .family<List<Attachment>, String>(
      (ref, itemId) => ref.watch(watchAttachmentsProvider)(itemId),
    );

/// Files of a service event, such as the fault photos of a claim.
final eventAttachmentsProvider = StreamProvider.autoDispose
    .family<List<Attachment>, String>(
      (ref, eventId) =>
          ref.watch(attachmentRepositoryProvider).watchByEvent(eventId),
    );

final watchProductPhotosProvider = Provider<WatchProductPhotos>(
  (ref) => WatchProductPhotos(ref.watch(attachmentRepositoryProvider)),
);

final productPhotosProvider =
    StreamProvider.autoDispose<Map<String, Attachment>>(
      (ref) => ref.watch(watchProductPhotosProvider)(),
    );

final thumbnailCacheProvider = Provider<ThumbnailCache>(
  (ref) => ThumbnailCache(),
);

final _thumbnailLoadProvider = FutureProvider.autoDispose
    .family<Uint8List?, String>((ref, id) async {
      // Read before the await: a card scrolled away disposes this provider
      // mid-decrypt, and the bytes should still be kept.
      final cache = ref.read(thumbnailCacheProvider);
      final r = await ref.watch(openThumbnailProvider)(id);
      if (r case Ok(:final value)) {
        cache.put(id, value);
        return value;
      }
      return null;
    });

/// Data in the first frame when the thumbnail is cached, so a card scrolled
/// back into view does not flash its placeholder. A failed read shows none.
final attachmentThumbnailProvider = Provider.autoDispose
    .family<AsyncValue<Uint8List?>, String>((ref, id) {
      if (ref.watch(thumbnailCacheProvider).lookup(id) case (:final bytes)) {
        return AsyncData(bytes);
      }
      return ref.watch(_thumbnailLoadProvider(id));
    });

final fileSharerProvider = Provider<FileSharer>(
  (ref) =>
      (file, {required name, required mimeType}) => SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, name: name, mimeType: mimeType)],
          fileNameOverrides: [name],
        ),
      ),
);

final attachmentContentProvider = FutureProvider.autoDispose
    .family<Result<AttachmentContent>, String>(
      (ref, id) => ref.watch(openAttachmentProvider)(id),
    );

/// Decrypted bytes of an attachment, or null when it cannot be read.
final attachmentBytesProvider = FutureProvider.autoDispose
    .family<Uint8List?, String>((ref, id) async {
      final r = await ref.watch(attachmentContentProvider(id).future);
      return switch (r) {
        Ok(value: InMemoryContent(:final bytes)) => bytes,
        Err() => null,
      };
    });

final attachmentByIdProvider = FutureProvider.autoDispose
    .family<Result<Attachment>, String>(
      (ref, id) => ref.watch(attachmentRepositoryProvider).get(id),
    );
