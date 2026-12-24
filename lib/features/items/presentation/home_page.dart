import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../attachments/providers.dart';
import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/press_scale.dart';
import '../../backup/presentation/backup_reminder_banner.dart';
import '../../backup/presentation/key_reset_banner.dart';
import '../../scan/presentation/quick_add_sheet.dart';
import '../../settings/presentation/key_reset_dialog.dart';
import '../../settings/providers.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../../taxonomy/providers.dart';
import '../../warranty/domain/warranty_status.dart';
import '../../reminders/domain/notification_link.dart';
import '../application/home_query.dart';
import '../domain/item.dart';
import '../domain/item_health.dart';
import '../domain/item_query.dart';
import '../providers.dart';
import 'home_empty_state.dart';
import 'home_filter_bar.dart';
import 'home_header.dart';
import 'home_overview.dart';
import 'item_card.dart';
import 'item_delete_flow.dart';
import 'missing_info.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  var _fabExtended = true;

  /// Drag distance in the current direction; negative is towards the top.
  var _dragTravel = 0.0;
  final _chipsKey = GlobalKey();
  final _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _serveRequestSoon();
  }

  /// A frame later: while another tab is in front Home cannot take the focus.
  void _serveRequestSoon() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _serveRequest())
      ..ensureVisualUpdate();
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  /// Does what a launcher shortcut asked for. Nothing can be added while the
  /// data cannot be read or written.
  void _serveRequest() {
    if (!mounted) return;
    final requests = ref.read(homeRequestProvider.notifier);
    final request = ref.read(homeRequestProvider);
    if (request == null) return;
    if (ref.read(dataUnreadableProvider) ||
        ref.read(openFailureProvider) != null) {
      requests.take();
      return;
    }
    switch (request) {
      case HomeRequest.quickAdd:
        requests.take();
        showQuickAdd(context);
      case HomeRequest.search:
        // The bar is built once the list has loaded; with no items there is
        // none, and the focus must not land on it when one is added later.
        if (_searchFocus.context == null) {
          if (!ref.read(homeItemsProvider).isLoading) requests.take();
          return;
        }
        requests.take();
        _searchFocus.requestFocus();
        // shortcut: Android drops a keyboard asked for while the app is
        // still starting, so ask once more; drop this when it no longer does.
        Future.delayed(const Duration(milliseconds: 700), () {
          if (mounted && _searchFocus.hasFocus) {
            SystemChannels.textInput.invokeMethod<void>('TextInput.show');
          }
        });
    }
  }

  /// After a tile in the overview filters the list, the results start right
  /// below the chips, which may be off screen on a short phone.
  void _showResults() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final target = _chipsKey.currentContext;
    if (target == null || !target.mounted) return;
    Scrollable.ensureVisible(
      target,
      duration: motionDuration(context, Motion.page),
      curve: Motion.curve,
    );
  });

  /// Only the list's own drags count: the chip row scrolls sideways inside it,
  /// and a finger wobbling back a pixel mid-drag is not a change of direction.
  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    var next = _fabExtended;
    if (n.metrics.pixels <= 0) {
      next = true;
      _dragTravel = 0;
    } else if (n is ScrollEndNotification) {
      _dragTravel = 0;
    } else if (n is ScrollUpdateNotification && n.dragDetails != null) {
      final delta = n.scrollDelta ?? 0;
      _dragTravel = delta * _dragTravel < 0 ? delta : _dragTravel + delta;
      if (_dragTravel.abs() >= kTouchSlop) next = _dragTravel < 0;
    }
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
    ref.listen(homeRequestProvider, (_, next) {
      if (next != null) _serveRequestSoon();
    });
    ref.listen(homeItemsProvider, (_, _) {
      if (ref.read(homeRequestProvider) != null) _serveRequestSoon();
    });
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
    // Clearing a search that found nothing leaves the empty results up until
    // the new query answers; that frame is not an empty home.
    final showBar =
        list != null &&
        (list.isNotEmpty || query.isFiltered || items.isLoading);
    final summary = ref.watch(summaryProvider).value;
    final health = ref.watch(itemHealthProvider);
    final filters = ref.watch(homeFiltersProvider);
    final narrowedBeyondStatus =
        filters.text.trim().isNotEmpty ||
        filters.category.narrows ||
        filters.room.narrows ||
        filters.responsible.narrows ||
        filters.missing != null;
    final showOverview =
        !narrowedBeyondStatus &&
        list != null &&
        list.isNotEmpty &&
        summary != null &&
        // Without it the card would grow a frame later and push the list.
        (health.hasValue || health.hasError);
    // Headers say why a just-expired item comes before ones still covered;
    // a single group, as under most status filters, needs none.
    final groups = query.sort == SortMode.expiry && list != null
        ? [for (final item in list) _groupOf(item, query)]
        : const <ExpiryGroup>[];
    final headed = groups.toSet().length > 1;
    final rows = <Object>[
      if (list != null)
        for (final (i, item) in list.indexed) ...[
          if (headed && (i == 0 || groups[i] != groups[i - 1])) groups[i],
          item,
        ],
    ];

    Widget card(Item item) {
      final room = rooms[item.roomId];
      // Watched per card, so only the rows on screen decrypt their photo.
      return Consumer(
        key: ValueKey(item.id),
        builder: (context, ref, _) {
          final photoId = ref.watch(
            productPhotosProvider.select((m) => m.value?[item.id]?.id),
          );
          return ItemCard(
            thumbnail: photoId == null
                ? null
                : ref.watch(attachmentThumbnailProvider(photoId)).value,
            item: item,
            roomName: room == null ? null : classifierDisplayName(l, room),
            categoryIconKey: categories[item.categoryId]?.iconKey,
            info: warrantyInfoOf(
              item.coverageEnd,
              query.today,
              expiringSoonDays: soonDays,
            ),
            onTap: () => switch (query.missing) {
              null => context.push('/item/${item.id}', extra: item),
              final missing => context.push(
                '/item/${item.id}/edit'
                '?focus=${missingInfoField(item, missing).name}',
              ),
            },
            onAction: (a) => switch (a) {
              ItemAction.edit => context.push('/item/${item.id}/edit'),
              ItemAction.delete => _delete(item),
            },
          );
        },
      );
    }

    final header = Column(
      children: [
        const HomeHeader(),
        if (!unreadable)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: Space.lg),
            child: KeyResetBanner(),
          ),
      ],
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        // With a list on screen nothing stays put: at large text a fixed
        // greeting, banner or search leaves room for barely one card, so the
        // search comes back on any scroll up instead. The no match state
        // shares this scroll view so typing keeps the search's focus when the
        // results run out.
        child: showBar && !openFailed && !unreadable
            ? NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: CustomScrollView(
                  key: const PageStorageKey('home-list'),
                  slivers: [
                    SliverToBoxAdapter(child: header),
                    SliverFloatingHeader(
                      animationStyle: motionStyle(context),
                      child: ColoredBox(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        child: HomeSearchBar(focusNode: _searchFocus),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: Space.sm),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _OverviewSwitcher(
                              filters: filters,
                              content: showOverview
                                  ? Column(
                                      key: const ValueKey(true),
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _inset(
                                          OverviewCard(
                                            summary: summary,
                                            health:
                                                health.value ??
                                                const ItemHealth(),
                                            activeStatus: query.status,
                                            onStatusPicked: _showResults,
                                          ),
                                        ),
                                        _inset(const BackupReminderBanner()),
                                        const SizedBox(height: Space.sm),
                                      ],
                                    )
                                  : null,
                            ),
                            HomeFilterChips(key: _chipsKey),
                            const SizedBox(height: Space.sm),
                          ],
                        ),
                      ),
                    ),
                    if (rows.isEmpty)
                      // Without a scroll body the view only scrolls when the
                      // message does not fit, so it never starts scrolled
                      // past the chips after the results run out.
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _noMatches(l),
                      )
                    else
                      SliverPadding(
                        padding: withBottomInset(
                          context,
                          const EdgeInsets.only(bottom: Space.fabClearance),
                        ),
                        sliver: SliverList.builder(
                          itemCount: rows.length,
                          itemBuilder: (context, i) => switch (rows[i]) {
                            final Item item => _inset(card(item)),
                            final ExpiryGroup group => _inset(
                              _GroupHeader(_groupTitle(l, group)),
                            ),
                            _ => const SizedBox.shrink(),
                          },
                        ),
                      ),
                  ],
                ),
              )
            : Column(
                children: [
                  header,
                  Expanded(
                    child: switch (list) {
                      // The stored data is likely intact and a restart may
                      // open it; a restore or key reset now would lose it,
                      // unless the keystore keeps failing.
                      _ when openFailed => _OpenFailureState(
                        failure: openFailure,
                      ),
                      _ when unreadable => EmptyState(
                        icon: AppIcons.lock,
                        title: l.unreadableTitle,
                        description: l.unreadableBody,
                        action: FilledButton(
                          onPressed: () => _askKeyReset(context),
                          child: Text(l.unreadableAction),
                        ),
                      ),
                      null when items.hasError => ErrorState(
                        onRetry: () => ref.invalidate(homeItemsProvider),
                      ),
                      null => const DelayedProgress(),
                      _ => const HomeEmptyState(),
                    },
                  ),
                ],
              ),
      ),
      floatingActionButton: showBar && !unreadable
          ? PressScale(
              child: FloatingActionButton.extended(
                tooltip: l.fabAddItem,
                extendedPadding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 16,
                ),
                extendedIconLabelSpacing: 0,
                icon: const Icon(AppIcons.plus),
                label: AnimatedSize(
                  duration: motionDuration(context, Motion.base),
                  curve: Motion.curve,
                  alignment: AlignmentDirectional.centerStart,
                  child: _fabExtended
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 12,
                            end: 4,
                          ),
                          child: Text(l.fabAddItem),
                        )
                      : const SizedBox.shrink(),
                ),
                onPressed: () => showQuickAdd(context),
              ),
            )
          : null,
    );
  }

  static Widget _inset(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Space.lg),
    child: child,
  );

  Widget _noMatches(AppLocalizations l) => EmptyState(
    icon: AppIcons.magnifyingGlass,
    title: l.noMatchesTitle,
    action: FilledButton.tonal(
      onPressed: ref.read(homeFiltersProvider.notifier).clearFilters,
      child: Text(l.clearFilters),
    ),
  );

  Map<String, Classifier> _byId(AsyncValue<List<Classifier>> value) => {
    for (final c in value.value ?? const <Classifier>[]) c.id: c,
  };

  static ExpiryGroup _groupOf(Item item, ItemQuery q) =>
      expiryGroupOf(item.coverageEnd, q.today, q.expiringSoonDays);

  static String _groupTitle(AppLocalizations l, ExpiryGroup group) =>
      switch (group) {
        ExpiryGroup.attention => l.attentionTitle,
        ExpiryGroup.active => l.overviewLegendActive,
        ExpiryGroup.noDate => l.statusNone,
        ExpiryGroup.expired => l.statusExpired,
      };
}

void _askKeyReset(BuildContext context) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => const KeyResetDialog(),
);

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.lg, bottom: Space.xs),
    child: Semantics(
      header: true,
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ),
  );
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
    final keystoreStuck =
        failure is CryptoFailure && ref.watch(keystoreStuckProvider);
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
        _ when keystoreStuck => l.keystoreStuckBody,
        _ => l.dbUnavailableBody,
      },
      // One width for the whole stack, so the choices read as a group.
      action: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.sm,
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
              )
            else
              FilledButton(
                onPressed: restart,
                child: Text(l.dbUnavailableAction),
              ),
            if (restore != null && freshStart != null)
              OutlinedButton(
                onPressed: () => confirmBackup(freshStart),
                child: Text(l.dbBackupRestoreAction),
              ),
            if (restore != null || freshStart != null)
              TextButton(onPressed: restart, child: Text(l.dbUnavailableAction))
            else if (keystoreStuck)
              TextButton(
                onPressed: () => _askKeyReset(context),
                child: Text(l.unreadableAction),
              ),
          ],
        ),
      ),
    );
  }
}

/// The overview above the chips, null [content] while it is hidden. Filtering
/// slides it away and clearing brings it back; data that loads after the list
/// (the summary) shows it at once, since nothing the user did moved it.
class _OverviewSwitcher extends StatefulWidget {
  const _OverviewSwitcher({required this.filters, required this.content});

  final HomeFilters filters;
  final Widget? content;

  @override
  State<_OverviewSwitcher> createState() => _OverviewSwitcherState();
}

class _OverviewSwitcherState extends State<_OverviewSwitcher> {
  var _epoch = 0;

  /// The filters changed and the overview has not answered yet: the results
  /// of a new query can arrive a frame after the filter itself.
  var _userMoved = false;

  @override
  void didUpdateWidget(_OverviewSwitcher old) {
    super.didUpdateWidget(old);
    if (!identical(old.filters, widget.filters)) _userMoved = true;
    if ((old.content == null) != (widget.content == null)) {
      // A switcher keeps the durations its controllers were made with, so a
      // change the user did not cause starts a new one instead of animating.
      if (!_userMoved) _epoch++;
      _userMoved = false;
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    key: ValueKey(_epoch),
    duration: motionDuration(context, Motion.base),
    reverseDuration: motionDuration(context, Motion.exit),
    switchInCurve: Motion.curve,
    switchOutCurve: Motion.exitCurve,
    transitionBuilder: _collapse,
    layoutBuilder: _topStart,
    child:
        widget.content ??
        const SizedBox(key: ValueKey(false), width: double.infinity),
  );

  static Widget _collapse(Widget child, Animation<double> animation) =>
      SizeTransition(
        sizeFactor: animation,
        alignment: AlignmentDirectional.topStart,
        child: FadeTransition(opacity: animation, child: child),
      );

  static Widget _topStart(Widget? current, List<Widget> previous) => Stack(
    alignment: AlignmentDirectional.topStart,
    children: [...previous, ?current],
  );
}
