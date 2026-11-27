import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../backup/presentation/backup_reminder_banner.dart';
import '../../backup/presentation/key_reset_banner.dart';
import '../../scan/presentation/quick_add_sheet.dart';
import '../../settings/presentation/key_reset_dialog.dart';
import '../../settings/providers.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../../taxonomy/providers.dart';
import '../../warranty/domain/warranty_status.dart';
import '../application/home_query.dart';
import '../domain/item.dart';
import '../providers.dart';
import 'home_empty_state.dart';
import 'home_filter_bar.dart';
import 'home_header.dart';
import 'home_overview.dart';
import 'item_card.dart';
import 'item_delete_flow.dart';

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

  Future<void> _delete(Item item) => deleteItemWithUndo(
    context,
    item,
    delete: ref.read(deleteItemProvider),
    restore: ref.read(restoreItemProvider),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = ref.watch(homeItemsProvider);
    final query = ref.watch(itemQueryProvider);
    final soonDays = query.expiringSoonDays;
    final rooms = _byId(
      ref.watch(classifiersProvider((ClassifierKind.room, true))),
    );
    final categories = _byId(
      ref.watch(classifiersProvider((ClassifierKind.category, true))),
    );
    final list = items.value;
    final unreadable = ref.watch(dataUnreadableProvider);
    final openFailure = ref.watch(openFailureProvider);
    final openFailed = openFailure != null;
    final showBar = list != null && (list.isNotEmpty || query.isFiltered);
    final summary = ref.watch(summaryProvider).value;
    final attention = ref.watch(attentionItemsProvider).value ?? const [];
    final filters = ref.watch(homeFiltersProvider);
    final narrowedBeyondStatus =
        filters.text.trim().isNotEmpty ||
        filters.category.narrows ||
        filters.room.narrows;
    final showOverview =
        !narrowedBeyondStatus &&
        list != null &&
        list.isNotEmpty &&
        summary != null;

    Widget card(Item item, {Key? key, bool hero = true}) {
      final room = rooms[item.roomId];
      return ItemCard(
        key: key ?? ValueKey(item.id),
        hero: hero,
        item: item,
        roomName: room == null ? null : classifierDisplayName(l, room),
        categoryIconKey: categories[item.categoryId]?.iconKey,
        info: warrantyInfoOf(
          item.warrantyEnd,
          query.today,
          expiringSoonDays: soonDays,
        ),
        onTap: () => context.push('/item/${item.id}'),
        onAction: (a) => switch (a) {
          ItemAction.edit => context.push('/item/${item.id}/edit'),
          ItemAction.delete => _delete(item),
        },
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const HomeHeader(),
            if (!unreadable)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: Space.lg),
                child: KeyResetBanner(),
              ),
            Expanded(
              child: switch (list) {
                // The stored data is likely intact and a restart may open
                // it; a restore or key reset now would lose it.
                _ when openFailed => _OpenFailureState(failure: openFailure),
                _ when unreadable => EmptyState(
                  icon: AppIcons.lock,
                  title: l.unreadableTitle,
                  description: l.unreadableBody,
                  action: FilledButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => const KeyResetDialog(),
                    ),
                    child: Text(l.unreadableAction),
                  ),
                ),
                null when items.hasError => ErrorState(
                  onRetry: () => ref.invalidate(homeItemsProvider),
                ),
                null => const Center(child: CircularProgressIndicator()),
                _ => Column(
                  children: [
                    if (showBar) const HomeSearchBar(),
                    Expanded(
                      child: list.isEmpty
                          ? Column(
                              children: [
                                if (showBar) const HomeFilterChips(),
                                Expanded(child: _empty(l, query.isFiltered)),
                              ],
                            )
                          : NotificationListener<ScrollNotification>(
                              onNotification: _onScroll,
                              child: ListView.builder(
                                key: const PageStorageKey('home-list'),
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                  16,
                                  8,
                                  16,
                                  96,
                                ),
                                itemCount: list.length + 1,
                                itemBuilder: (context, i) {
                                  if (i > 0) return card(list[i - 1]);
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (showOverview) ...[
                                        OverviewCard(
                                          summary: summary,
                                          activeStatus: query.status,
                                        ),
                                        const BackupReminderBanner(),
                                        const SizedBox(height: Space.sm),
                                        AttentionSection(
                                          items: query.isFiltered
                                              ? const []
                                              : attention,
                                          card: (item) => card(
                                            item,
                                            key: ValueKey(
                                              'attention-${item.id}',
                                            ),
                                            hero: false,
                                          ),
                                        ),
                                      ],
                                      const HomeFilterChips(),
                                      const SizedBox(height: Space.sm),
                                    ],
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                ),
              },
            ),
          ],
        ),
      ),
      floatingActionButton: showBar && !unreadable
          ? FloatingActionButton.extended(
              isExtended: _fabExtended,
              tooltip: l.fabAddItem,
              icon: const Icon(AppIcons.plus),
              label: Text(l.fabAddItem),
              onPressed: () => showQuickAdd(context),
            )
          : null,
    );
  }

  Widget _empty(AppLocalizations l, bool filtered) => filtered
      ? EmptyState(
          icon: AppIcons.magnifyingGlass,
          title: l.noMatchesTitle,
          action: FilledButton.tonal(
            onPressed: ref.read(homeFiltersProvider.notifier).clearFilters,
            child: Text(l.clearFilters),
          ),
        )
      : const HomeEmptyState();

  Map<String, Classifier> _byId(AsyncValue<List<Classifier>> value) => {
    for (final c in value.value ?? const <Classifier>[]) c.id: c,
  };
}

class _OpenFailureState extends ConsumerWidget {
  const _OpenFailureState({required this.failure});

  final AppFailure failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final problem = switch (failure) {
      DbOpenFailure(:final problem) => problem,
      _ => DbOpenProblem.transient,
    };
    final corrupt = problem == DbOpenProblem.corrupt;
    final restore = corrupt ? ref.watch(snapshotRestoreProvider) : null;
    final freshStart = corrupt ? ref.watch(freshStartProvider) : null;
    final date = restore == null
        ? ''
        : formatDate(
            restore.takenAt,
            Localizations.localeOf(context).toString(),
          );
    final restart = ref.read(appRestarterProvider);

    Future<void> confirm(
      String title,
      String body,
      String action,
      Future<void> Function() request,
    ) async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(child: Text(body)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.actionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      );
      if (ok != true) return;
      await request();
      await restart();
    }

    void confirmBackup(Future<void> Function() request) => confirm(
      l.dbBackupRestoreTitle,
      l.dbBackupRestoreBody,
      l.dbBackupRestoreConfirm,
      request,
    );

    return EmptyState(
      icon: AppIcons.warningCircle,
      title: l.dbUnavailableTitle,
      description: switch (problem) {
        DbOpenProblem.migration => l.dbMigrationFailedBody,
        _ when restore != null => l.dbCorruptBody(date),
        _ when freshStart != null => l.dbCorruptNoCopyBody,
        _ => l.dbUnavailableBody,
      },
      action: switch ((restore, freshStart)) {
        (null, null) => FilledButton(
          onPressed: restart,
          child: Text(l.dbUnavailableAction),
        ),
        (final restore, final freshStart) => Column(
          children: [
            if (restore != null)
              FilledButton(
                onPressed: () => confirm(
                  l.dbSnapshotRestoreTitle(date),
                  l.dbSnapshotRestoreBody(date),
                  l.dbSnapshotRestoreConfirm,
                  restore.request,
                ),
                child: Text(l.dbSnapshotRestoreAction),
              )
            else if (freshStart != null)
              FilledButton(
                onPressed: () => confirmBackup(freshStart),
                child: Text(l.dbBackupRestoreAction),
              ),
            if (restore != null && freshStart != null) ...[
              const SizedBox(height: Space.sm),
              OutlinedButton(
                onPressed: () => confirmBackup(freshStart),
                child: Text(l.dbBackupRestoreAction),
              ),
            ],
            const SizedBox(height: Space.sm),
            TextButton(onPressed: restart, child: Text(l.dbUnavailableAction)),
          ],
        ),
      },
    );
  }
}
