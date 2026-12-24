import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../attachments/providers.dart';
import '../reminders/providers.dart';
import '../service_history/providers.dart';
import 'application/claim_controller.dart';

final claimControllerProvider = Provider<ClaimController>(
  (ref) => ClaimController(
    claims: ref.watch(claimRepositoryProvider),
    attachments: ref.watch(attachmentRepositoryProvider),
    addAttachment: ref.watch(addAttachmentProvider),
    reminders: ref.watch(reminderControllerProvider),
    reminderStore: ref.watch(reminderStoreProvider),
    clock: ref.watch(clockProvider),
  ),
);
