import '../../../core/utils/result.dart';
import '../../items/application/item_use_cases.dart';
import '../../items/domain/item.dart';
import '../../items/domain/item_repository.dart';
import '../domain/form_merger.dart';
import '../domain/read_suggestions.dart';
import 'ocr_usage_reporter.dart';

/// Stores the values the user confirmed in a saved item, and charges the Free
/// scan only once they are stored.
class ApplyReadValues {
  const ApplyReadValues(this._items, this._save, this._usage);

  final ItemRepository _items;
  final SaveItem _save;
  final OcrUsageReporter _usage;

  /// Reads the item again first, so an edit made elsewhere is not undone.
  Future<Result<Item>> call(
    String itemId,
    Map<ReceiptField, Object> values,
  ) async {
    final current = await _items.get(itemId);
    if (current is! Ok<Item>) return current;
    final saved = await _save(withReadValues(current.value, values));
    if (saved is Ok) _usage.report(filled: true);
    return saved;
  }
}
