import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../attachments/providers.dart';
import '../reminders/providers.dart';
import 'application/repair_controller.dart';
import 'data/drift_claim_repository.dart';
import 'data/drift_maintenance_repository.dart';
import 'data/drift_repair_repository.dart';
import 'domain/claim.dart';
import 'domain/claim_repository.dart';
import 'domain/maintenance_record.dart';
import 'domain/maintenance_repository.dart';
import 'domain/repair.dart';
import 'domain/repair_repository.dart';

final claimRepositoryProvider = Provider<ClaimRepository>(
  (ref) => DriftClaimRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(cryptoServiceProvider),
    ref.watch(clockProvider),
  ),
);

/// An item's claims, the open one first.
final itemClaimsProvider = StreamProvider.autoDispose
    .family<List<Claim>, String>(
      (ref, itemId) => ref.watch(claimRepositoryProvider).watchByItem(itemId),
    );

final repairRepositoryProvider = Provider<RepairRepository>(
  (ref) => DriftRepairRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(cryptoServiceProvider),
    ref.watch(clockProvider),
  ),
);

/// An item's repairs, newest first.
final itemRepairsProvider = StreamProvider.autoDispose
    .family<List<Repair>, String>(
      (ref, itemId) => ref.watch(repairRepositoryProvider).watchByItem(itemId),
    );

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>(
  (ref) => DriftMaintenanceRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(cryptoServiceProvider),
    ref.watch(clockProvider),
  ),
);

/// An item's maintenance records, newest first.
final itemMaintenanceProvider = StreamProvider.autoDispose
    .family<List<MaintenanceRecord>, String>(
      (ref, itemId) =>
          ref.watch(maintenanceRepositoryProvider).watchByItem(itemId),
    );

final repairControllerProvider = Provider<RepairController>(
  (ref) => RepairController(
    repairs: ref.watch(repairRepositoryProvider),
    attachments: ref.watch(attachmentRepositoryProvider),
    addAttachment: ref.watch(addAttachmentProvider),
    reminders: ref.watch(reminderSyncProvider),
    clock: ref.watch(clockProvider),
  ),
);
