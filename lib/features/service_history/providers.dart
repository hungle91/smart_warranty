import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'data/drift_claim_repository.dart';
import 'data/drift_repair_repository.dart';
import 'domain/claim.dart';
import 'domain/claim_repository.dart';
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
