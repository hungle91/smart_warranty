import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../taxonomy/domain/classifier_choice.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../warranty/providers.dart';
import '../domain/dates.dart';
import '../domain/item.dart';
import '../domain/item_query.dart';
import '../providers.dart';

class HomeFilters {
  const HomeFilters({
    this.text = '',
    this.status = StatusFilter.all,
    this.category = ClassifierChoice.any,
    this.room = ClassifierChoice.any,
    this.sort = SortMode.expiry,
    this.clears = 0,
  });

  final String text;
  final StatusFilter status;
  final ClassifierChoice category;
  final ClassifierChoice room;
  final SortMode sort;

  /// Counts "clear filters" taps so the search box can drop typing that is
  /// still waiting for its debounce.
  final int clears;

  HomeFilters copyWith({
    String? text,
    StatusFilter? status,
    ClassifierChoice? category,
    ClassifierChoice? room,
    SortMode? sort,
    int? clears,
  }) => HomeFilters(
    text: text ?? this.text,
    status: status ?? this.status,
    category: category ?? this.category,
    room: room ?? this.room,
    sort: sort ?? this.sort,
    clears: clears ?? this.clears,
  );
}

/// Only the sort order is saved. The rest lives as long as the app does, so
/// leaving the home page and coming back keeps it.
final homeFiltersProvider =
    NotifierProvider<HomeFiltersController, HomeFilters>(
      HomeFiltersController.new,
    );

class HomeFiltersController extends Notifier<HomeFilters> {
  static const sortSettingKey = 'sort_mode';

  @override
  HomeFilters build() => HomeFilters(
    sort: SortMode.fromCode(ref.read(initialSettingsProvider)[sortSettingKey]),
  );

  void setText(String text) => state = state.copyWith(text: text);

  void setStatus(StatusFilter status) => state = state.copyWith(status: status);

  void setCategory(ClassifierChoice filter) =>
      state = state.copyWith(category: filter);

  void setRoom(ClassifierChoice filter) => state = state.copyWith(room: filter);

  Future<void> setSort(SortMode sort) async {
    state = state.copyWith(sort: sort);
    try {
      await ref.read(settingsStoreProvider).write(sortSettingKey, sort.code);
    } on Object {
      // The order still applies for this session if saving it fails.
    }
  }

  /// Shows exactly what a summary tile counts: that status, nothing else.
  void showStatus(StatusFilter status) => state = HomeFilters(
    sort: state.sort,
    status: status,
    clears: state.clears + 1,
  );

  void clearFilters() =>
      state = HomeFilters(sort: state.sort, clears: state.clears + 1);
}

/// Today's date. It moves on at midnight while the app is open and when the
/// app returns to the foreground (timers do not run while it is suspended),
/// so "expiring soon" never goes stale.
final todayProvider = NotifierProvider<TodayController, DateTime>(
  TodayController.new,
);

class TodayController extends Notifier<DateTime> with WidgetsBindingObserver {
  Timer? _midnight;

  @override
  DateTime build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
      _midnight?.cancel();
    });
    _scheduleMidnight();
    return _today();
  }

  DateTime _today() => dateOnly(ref.read(clockProvider)());

  void _scheduleMidnight() {
    _midnight?.cancel();
    final now = ref.read(clockProvider)();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(
      nextMidnight.difference(now) + const Duration(seconds: 1),
      _refresh,
    );
  }

  void _refresh() {
    final now = _today();
    if (now != state) state = now;
    _scheduleMidnight();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }
}

/// The currency whose prices come first when sorting by price.
final primaryCurrencyProvider = Provider<String>(
  (ref) => defaultCurrency(
    PlatformDispatcher.instance.locale.languageCode,
    ref.watch(initialSettingsProvider)['currency'],
  ),
);

final itemQueryProvider = Provider<ItemQuery>((ref) {
  final f = ref.watch(homeFiltersProvider);
  return ItemQuery(
    today: ref.watch(todayProvider),
    expiringSoonDays: ref.watch(expiringSoonDaysProvider),
    primaryCurrency: ref.watch(primaryCurrencyProvider),
    text: f.text,
    status: f.status,
    category: f.category,
    room: f.room,
    sort: f.sort,
  );
});

final homeItemsProvider = StreamProvider.autoDispose<List<Item>>(
  (ref) =>
      ref.watch(itemRepositoryProvider).watchList(ref.watch(itemQueryProvider)),
);

final summaryProvider = StreamProvider.autoDispose<ItemSummary>(
  (ref) => ref
      .watch(itemRepositoryProvider)
      .watchSummary(
        today: ref.watch(todayProvider),
        expiringSoonDays: ref.watch(expiringSoonDaysProvider),
        primaryCurrency: ref.watch(primaryCurrencyProvider),
      ),
);

const attentionPreviewCount = 3;

final attentionItemsProvider = StreamProvider.autoDispose<List<Item>>(
  (ref) => ref
      .watch(itemRepositoryProvider)
      .watchList(
        ItemQuery(
          today: ref.watch(todayProvider),
          expiringSoonDays: ref.watch(expiringSoonDaysProvider),
          primaryCurrency: ref.watch(primaryCurrencyProvider),
          status: StatusFilter.attention,
          limit: attentionPreviewCount,
        ),
      ),
);
