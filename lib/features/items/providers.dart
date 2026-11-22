import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/utils/result.dart';
import 'application/item_draft_store.dart';
import 'application/item_use_cases.dart';
import 'data/drift_item_repository.dart';
import 'data/settings_draft_store.dart';
import 'domain/item.dart';
import 'domain/item_repository.dart';

final itemRepositoryProvider = Provider<ItemRepository>(
  (ref) => DriftItemRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(cryptoServiceProvider),
    ref.watch(clockProvider),
  ),
);

final saveItemProvider = Provider<SaveItem>(
  (ref) =>
      SaveItem(ref.watch(itemRepositoryProvider), ref.watch(clockProvider)),
);

final draftStoreProvider = Provider<ItemDraftStore>(
  (ref) => SettingsDraftStore(
    ref.watch(appDatabaseProvider),
    ref.watch(cryptoServiceProvider),
  ),
);

final itemProvider = FutureProvider.autoDispose.family<Result<Item>, String>(
  (ref, id) => ref.watch(itemRepositoryProvider).get(id),
);

final itemsProvider = StreamProvider.autoDispose<List<Item>>(
  (ref) => ref.watch(itemRepositoryProvider).watchAll(),
);

final deleteItemProvider = Provider<DeleteItem>(
  (ref) => DeleteItem(ref.watch(itemRepositoryProvider)),
);

final purgeDeletedItemsProvider = Provider<PurgeDeletedItems>(
  (ref) => PurgeDeletedItems(
    ref.watch(itemRepositoryProvider),
    ref.watch(attachmentStoreProvider),
  ),
);

final restoreItemProvider = Provider<RestoreItem>(
  (ref) => RestoreItem(ref.watch(itemRepositoryProvider)),
);
