import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../items/application/home_query.dart';
import '../items/domain/item.dart';
import '../items/domain/item_query.dart';
import '../items/providers.dart';
import '../warranty/providers.dart';
import 'application/shared_batch.dart';
import 'data/folder_shared_drop.dart';

final sharedDropProvider = Provider<SharedDrop>(
  (ref) => FolderSharedDrop(
    ref.watch(tempDirsProvider).sharedIn,
    ref.watch(clockProvider),
  ),
);

/// Items matching a search text, for choosing where shared files go.
final itemSearchProvider = StreamProvider.autoDispose
    .family<List<Item>, String>(
      (ref, text) => ref
          .watch(itemRepositoryProvider)
          .watchList(
            ItemQuery(
              today: ref.watch(todayProvider),
              expiringSoonDays: ref.watch(expiringSoonDaysProvider),
              primaryCurrency: ref.watch(primaryCurrencyProvider),
              text: text,
              sort: SortMode.name,
            ),
          ),
    );
