import '../../../core/utils/result.dart';
import '../domain/classifier.dart';
import '../domain/classifier_repository.dart';

typedef DisplayName = String Function(Classifier);

class ManageClassifier {
  ManageClassifier(this._repo);

  final ClassifierRepository _repo;

  Future<Result<Classifier>> create(
    String name,
    DisplayName displayName,
  ) async {
    final errors = await _validate(name, displayName);
    if (errors.isNotEmpty) return Err(ValidationFailure(null, errors));
    return _repo.create(name);
  }

  Future<Result<void>> rename(
    String id,
    String name,
    DisplayName displayName,
  ) async {
    final errors = await _validate(name, displayName, exceptId: id);
    if (errors.isNotEmpty) return Err(ValidationFailure(null, errors));
    return _repo.rename(id, name);
  }

  Future<Result<void>> setHidden(String id, {required bool hidden}) =>
      _repo.setHidden(id, hidden: hidden);

  Future<int> countAffectedItems(String id) => _repo.countItems(id);

  Future<Result<void>> delete(String id) => _repo.delete(id);

  Future<List<ClassifierError>> _validate(
    String name,
    DisplayName displayName, {
    String? exceptId,
  }) async {
    final all = await _repo.list(includeHidden: true);
    return validateClassifierName(
      name,
      all.where((c) => c.id != exceptId).map(displayName),
    );
  }
}
