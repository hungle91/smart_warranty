import '../../../core/utils/result.dart';
import 'household_member.dart';

abstract interface class MemberRepository {
  /// Sorted by name.
  Future<List<HouseholdMember>> list();
  Stream<List<HouseholdMember>> watchAll();
  Future<Result<HouseholdMember>> create(String name, String? role);
  Future<Result<void>> update(String id, String name, String? role);

  /// Items in "Recently deleted" count too: they lose the member as well.
  Future<int> countItems(String id);
  Future<Result<void>> delete(String id);
}
