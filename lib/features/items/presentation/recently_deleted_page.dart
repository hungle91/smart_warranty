import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../../taxonomy/providers.dart';
import '../domain/deleted_retention.dart';
import '../domain/item.dart';
import '../providers.dart';

class RecentlyDeletedPage extends ConsumerWidget {
  const RecentlyDeletedPage({super.key});

  Future<void> _restore(BuildContext context, WidgetRef ref, Item item) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(restoreItemProvider)(item.id);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result is Err ? l.errGeneric : l.itemRestored(item.name),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final now = ref.watch(clockProvider)();
    final items = ref.watch(deletedItemsProvider);
    final rooms = {
      for (final c
          in ref
                  .watch(classifiersProvider((ClassifierKind.room, true)))
                  .value ??
              const <Classifier>[])
        c.id: c,
    };
    final list = items.value;
    return Scaffold(
      appBar: AppBar(title: Text(l.recentlyDeletedTitle)),
      body: list == null
          ? items.hasError
                ? ErrorState(
                    onRetry: () => ref.invalidate(deletedItemsProvider),
                  )
                : const Center(child: CircularProgressIndicator())
          : list.isEmpty
          ? EmptyState(
              icon: AppIcons.trash,
              title: l.recentlyDeletedEmpty,
              description: l.recentlyDeletedNote,
            )
          : ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(Space.lg),
                  child: Text(
                    l.recentlyDeletedNote,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                // The stream's cutoff is fixed when it starts, so a page left
                // open can outlive an item's restore window.
                for (final item in list)
                  if (restoreDaysLeft(item.deletedAt!, now)
                      case final daysLeft?)
                    _DeletedTile(
                      key: ValueKey(item.id),
                      item: item,
                      roomName: switch (rooms[item.roomId]) {
                        final room? => classifierDisplayName(l, room),
                        null => null,
                      },
                      meta: l.deletedMeta(
                        formatDate(item.deletedAt!.toLocal(), locale),
                        daysLeft,
                      ),
                      onRestore: () => _restore(context, ref, item),
                    ),
              ],
            ),
    );
  }
}

class _DeletedTile extends StatelessWidget {
  const _DeletedTile({
    super.key,
    required this.item,
    required this.roomName,
    required this.meta,
    required this.onRestore,
  });

  final Item item;
  final String? roomName;
  final String meta;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final brand = item.brand;
    final parts = [if (brand != null && brand.isNotEmpty) brand, ?roomName];
    final stacked = textScaleAtLeast(context, 1.3);
    final details = Text(
      [if (parts.isNotEmpty) parts.join(' · '), meta].join('\n'),
    );
    final restore = Semantics(
      button: true,
      label: l.restoreItemSemantics(item.name),
      excludeSemantics: true,
      onTap: onRestore,
      child: TextButton(onPressed: onRestore, child: Text(l.actionRestore)),
    );
    return ListTile(
      isThreeLine: parts.isNotEmpty,
      title: Text(item.name),
      subtitle: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [details, restore],
            )
          : details,
      trailing: stacked ? null : restore,
    );
  }
}
