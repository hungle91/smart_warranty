import 'item_form_state.dart';

abstract interface class ItemDraftStore {
  Future<ItemFormValues?> load(String key, String locale);
  Future<void> save(String key, ItemFormValues values, String locale);
  Future<void> clear(String key);
}
