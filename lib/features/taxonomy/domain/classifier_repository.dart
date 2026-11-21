import '../../../core/utils/result.dart';
import 'classifier.dart';

abstract interface class ClassifierRepository {
  Future<List<Classifier>> list({bool includeHidden = false});
  Stream<List<Classifier>> watchAll({bool includeHidden = false});
  Future<Result<Classifier>> get(String id);
  Future<Result<Classifier>> create(String name);
  Future<Result<void>> rename(String id, String name);
  Future<Result<void>> setHidden(String id, {required bool hidden});
  Future<int> countItems(String id);
  Future<Result<void>> delete(String id);
}
