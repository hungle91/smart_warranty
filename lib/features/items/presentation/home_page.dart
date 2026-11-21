import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/empty_state.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../../taxonomy/providers.dart';
import '../domain/item.dart';
import '../providers.dart';
import 'item_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  var _fabExtended = true;

  bool _onScroll(ScrollNotification n) {
    final next = switch (n) {
      UserScrollNotification(:final direction) => switch (direction) {
        ScrollDirection.reverse => false,
        ScrollDirection.forward => true,
        ScrollDirection.idle => _fabExtended,
      },
      _ => n.metrics.pixels <= 0 ? true : _fabExtended,
    };
    if (next != _fabExtended) setState(() => _fabExtended = next);
    return false;
  }

  Future<void> _delete(Item item) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final view = View.of(context);
    final direction = Directionality.of(context);
    final result = await ref.read(deleteItemProvider)(item.id);
    if (!mounted) return;
    if (result is Err) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l.errGeneric)));
      return;
    }
    final message = l.itemDeleted(item.name);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 5),
          persist: false,
          action: SnackBarAction(
            label: l.actionUndo,
            onPressed: () => _undo(item),
          ),
        ),
      );
    SemanticsService.sendAnnouncement(
      view,
      '$message. ${l.actionUndo}',
      direction,
    );
  }

  Future<void> _undo(Item item) async {
    final result = await ref.read(restoreItemProvider)(item.id);
    if (!mounted || result is! Err) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).errGeneric)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final items = ref.watch(itemsProvider);
    final rooms = _byId(
      ref.watch(classifiersProvider((ClassifierKind.room, true))),
    );
    final categories = _byId(
      ref.watch(classifiersProvider((ClassifierKind.category, true))),
    );
    final hasItems = items.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l.homeTitle)),
      body: items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l.errGeneric)),
        data: (list) => list.isEmpty
            ? EmptyState(
                icon: AppIcons.package,
                title: l.emptyHomeTitle,
                description: l.emptyHomeBody,
                action: FilledButton(
                  onPressed: () => context.push('/item/new'),
                  child: Text(l.emptyHomeAction),
                ),
              )
            : NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final item = list[i];
                    final room = rooms[item.roomId];
                    return ItemCard(
                      key: ValueKey(item.id),
                      item: item,
                      roomName: room == null
                          ? null
                          : classifierDisplayName(l, room),
                      categoryIconKey: categories[item.categoryId]?.iconKey,
                      locale: locale,
                      onTap: () => context.push('/item/${item.id}/edit'),
                      onAction: (a) => switch (a) {
                        ItemAction.edit => context.push(
                          '/item/${item.id}/edit',
                        ),
                        ItemAction.delete => _delete(item),
                      },
                    );
                  },
                ),
              ),
      ),
      floatingActionButton: hasItems
          ? FloatingActionButton.extended(
              isExtended: _fabExtended,
              tooltip: l.fabAddItem,
              icon: const Icon(AppIcons.plus),
              label: Text(l.fabAddItem),
              onPressed: () => context.push('/item/new'),
            )
          : null,
    );
  }

  Map<String, Classifier> _byId(AsyncValue<List<Classifier>> value) => {
    for (final c in value.value ?? const <Classifier>[]) c.id: c,
  };
}
