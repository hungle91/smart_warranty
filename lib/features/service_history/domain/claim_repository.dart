import '../../../core/utils/result.dart';
import 'claim.dart';

abstract interface class ClaimRepository {
  /// Live claims of an item, the open one first, then newest first.
  Stream<List<Claim>> watchByItem(String itemId);

  /// Null when the claim is gone or deleted.
  Future<Claim?> find(String id);

  /// Inserts or updates. Refuses a second open claim for the same item with
  /// [ClaimError.openClaimExists].
  Future<Result<Claim>> save(Claim claim);

  Future<Result<void>> softDelete(String id);
}
