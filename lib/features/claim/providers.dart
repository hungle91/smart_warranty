import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../attachments/providers.dart';
import '../backup/data/platform_backup_saver.dart';
import '../backup/domain/backup.dart' show BackupSaver;
import '../reminders/providers.dart';
import '../reports/providers.dart';
import '../service_history/providers.dart';
import 'application/claim_controller.dart';
import 'application/claim_pack_exporter.dart';
import 'data/claim_pack_assets.dart';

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

/// Copies a claim file to a place the user picks. The backup's "save as"
/// picker takes any file.
final claimPackSaverProvider = Provider<BackupSaver>(
  (ref) => const PlatformBackupSaver(),
);

final claimPackExporterProvider = Provider<ClaimPackExporter>(
  (ref) => ClaimPackExporter(
    exportsDir: ref.watch(reportExportsDirProvider),
    assets: ClaimPackAssets(
      repository: ref.watch(attachmentRepositoryProvider),
      open: ref.watch(openAttachmentProvider),
      rasterizer: ref.watch(pdfRasterizerProvider),
    ),
    loadFonts: ref.watch(reportFontLoaderProvider),
    rasterizer: ref.watch(pdfRasterizerProvider),
    share: ref.watch(fileSharerProvider),
    saver: ref.watch(claimPackSaverProvider),
  ),
);
