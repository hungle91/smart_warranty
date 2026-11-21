import 'item_form_state.dart';

abstract interface class ItemDraftStore {
  Future<ItemFormValues?> load(String key);
  Future<void> save(String key, ItemFormValues values);
  Future<void> clear(String key);
}
