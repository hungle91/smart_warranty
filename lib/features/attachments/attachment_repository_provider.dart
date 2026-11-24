import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'data/drift_attachment_repository.dart';
import 'domain/attachment_repository.dart';

final attachmentRepositoryProvider = Provider<AttachmentRepository>(
  (ref) => DriftAttachmentRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);
