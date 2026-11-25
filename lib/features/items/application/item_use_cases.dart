import '../../../core/analytics/analytics_service.dart';

import 'package:uuid/uuid.dart';

import '../../../core/files/attachment_store.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../domain/dates.dart';
import '../domain/item.dart';
import '../domain/item_clone.dart';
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

class DuplicateItem {
  DuplicateItem(this._save);

  final SaveItem _save;

  Future<Result<Item>> call(Item item, String name) =>
      _save(cloneItem(item, name));
}

class DeleteItem {
  DeleteItem(this._repo, [this._analytics = const NoopAnalytics()]);

  final ItemRepository _repo;
  final AnalyticsService _analytics;

  Future<Result<void>> call(String id) async {
    final result = await _repo.softDelete(id);
    if (result is Ok<void>) _analytics.itemDeleted();
    return result;
  }
}

class PurgeDeletedItems {
  PurgeDeletedItems(this._repo, this._store);

  final ItemRepository _repo;
  final Result<AttachmentStore> _store;

  Future<int> call(DateTime cutoff) async {
    final purged = await _repo.purgeDeletedBefore(cutoff);
    if (_store case Ok(:final value)) {
      await value.delete(purged.attachmentPaths);
    }
    return purged.count;
  }
}

class RestoreItem {
  RestoreItem(this._repo);

  final ItemRepository _repo;

  Future<Result<void>> call(String id) => _repo.restore(id);
}
