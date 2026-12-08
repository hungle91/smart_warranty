import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/providers.dart';
import '../../core/utils/result.dart';
import '../reminders/providers.dart';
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
    ref.watch(reminderSyncProvider),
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

final watchedItemProvider = StreamProvider.autoDispose.family<Item?, String>(
  (ref, id) => ref.watch(itemRepositoryProvider).watchOne(id),
);

final itemsProvider = StreamProvider.autoDispose<List<Item>>(
  (ref) => ref.watch(itemRepositoryProvider).watchAll(),
);

final deletedItemsProvider = StreamProvider.autoDispose<List<Item>>(
  (ref) => ref.watch(itemRepositoryProvider).watchDeleted(),
);

final deleteItemProvider = Provider<DeleteItem>(
  (ref) => DeleteItem(ref.watch(itemRepositoryProvider)),
);

final duplicateItemProvider = Provider<DuplicateItem>(
  (ref) => DuplicateItem(ref.watch(saveItemProvider)),
);

final textSharerProvider = Provider<Future<void> Function(String text)>(
  (ref) =>
      (text) => SharePlus.instance.share(ShareParams(text: text)),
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
