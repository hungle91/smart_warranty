import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/files/attachment_processor.dart';
import '../../core/files/pdf_rasterizer.dart';
import '../../core/files/printing_pdf_rasterizer.dart';
import '../../core/providers.dart';
import '../items/providers.dart';
import 'application/attachment_use_cases.dart';
import 'data/drift_attachment_repository.dart';
import 'domain/attachment_repository.dart';

final attachmentRepositoryProvider = Provider<AttachmentRepository>(
  (ref) => DriftAttachmentRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

final pdfRasterizerProvider = Provider<PdfRasterizer>(
  (ref) => const PrintingPdfRasterizer(),
);

/// S5 overrides this with the Free-tier cap (3 files per item) via FeatureGate.
final attachmentLimitCheckProvider = Provider<AttachmentLimitCheck>(
  (ref) => allowAnyAttachmentCount,
);

final addAttachmentProvider = Provider<AddAttachment>(
  (ref) => AddAttachment(
    repo: ref.watch(attachmentRepositoryProvider),
    items: ref.watch(itemRepositoryProvider),
    store: ref.watch(attachmentStoreProvider),
    processor: AttachmentProcessor(ref.watch(pdfRasterizerProvider)),
    clock: ref.watch(clockProvider),
    limitCheck: ref.watch(attachmentLimitCheckProvider),
  ),
);

final changeAttachmentKindProvider = Provider<ChangeAttachmentKind>(
  (ref) => ChangeAttachmentKind(ref.watch(attachmentRepositoryProvider)),
);

final deleteAttachmentProvider = Provider<DeleteAttachment>(
  (ref) => DeleteAttachment(ref.watch(attachmentRepositoryProvider)),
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
