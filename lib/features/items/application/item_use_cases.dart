import 'package:uuid/uuid.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../domain/dates.dart';
import '../domain/item.dart';
import '../domain/item_repository.dart';
import '../domain/item_validation.dart';

class SaveItem {
  SaveItem(this._repo, this._clock, [Uuid? uuid])
    : _uuid = uuid ?? const Uuid();

  final ItemRepository _repo;
  final Clock _clock;
  final Uuid _uuid;

  Future<Result<Item>> call(Item item) async {
    final trimmed = item.copyWith(name: item.name.trim());
    final errors = validateItem(trimmed, dateOnly(_clock()));
    if (errors.isNotEmpty) return Err(ValidationFailure(null, errors));
    return trimmed.isNew
        ? _repo.create(trimmed.copyWith(id: _uuid.v4()))
        : _repo.update(trimmed);
  }
}

class DeleteItem {
  DeleteItem(this._repo);

  final ItemRepository _repo;

  Future<Result<void>> call(String id) => _repo.softDelete(id);
}

class RestoreItem {
  RestoreItem(this._repo);

  final ItemRepository _repo;

  Future<Result<void>> call(String id) => _repo.restore(id);
}
