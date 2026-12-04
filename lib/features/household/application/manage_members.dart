import '../../../core/utils/result.dart';
import '../domain/household_member.dart';
import '../domain/member_repository.dart';

class ManageMembers {
  ManageMembers(this._repo);

  final MemberRepository _repo;

  Stream<List<HouseholdMember>> watchAll() => _repo.watchAll();

  Future<Result<HouseholdMember>> create(String name, String? role) async {
    final errors = await _validate(name, role);
    if (errors.isNotEmpty) return Err(ValidationFailure(null, errors));
    return _repo.create(name, role);
  }

  Future<Result<void>> update(String id, String name, String? role) async {
    final errors = await _validate(name, role, exceptId: id);
    if (errors.isNotEmpty) return Err(ValidationFailure(null, errors));
    return _repo.update(id, name, role);
  }

  Future<int> countAffectedItems(String id) => _repo.countItems(id);

  Future<Result<void>> delete(String id) => _repo.delete(id);

  Future<List<MemberError>> _validate(
    String name,
    String? role, {
    String? exceptId,
  }) async {
    final all = await _repo.list();
    return validateMember(
      name,
      role,
      all.where((m) => m.id != exceptId).map((m) => m.name),
    );
  }
}
