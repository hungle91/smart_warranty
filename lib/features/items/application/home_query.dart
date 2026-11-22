import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../warranty/providers.dart';
import '../domain/dates.dart';
import '../domain/item.dart';
import '../domain/item_query.dart';
import '../providers.dart';

class HomeFilters {
  const HomeFilters({
    this.text = '',
    this.status = StatusFilter.all,
    this.category = ClassifierFilter.any,
    this.room = ClassifierFilter.any,
    this.sort = SortMode.expiry,
    this.clears = 0,
  });

  final String text;
  final StatusFilter status;
  final ClassifierFilter category;
  final ClassifierFilter room;
  final SortMode sort;

  /// Counts "clear filters" taps so the search box can drop typing that is
  /// still waiting for its debounce.
  final int clears;

  HomeFilters copyWith({
    String? text,
    StatusFilter? status,
    ClassifierFilter? category,
    ClassifierFilter? room,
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

/// Search, filters and sort of the home list. Only the sort order survives a
/// restart; the rest lives as long as the app does, so leaving the home page
/// and coming back keeps it.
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

  void setCategory(ClassifierFilter filter) =>
      state = state.copyWith(category: filter);

  void setRoom(ClassifierFilter filter) => state = state.copyWith(room: filter);

  Future<void> setSort(SortMode sort) async {
    state = state.copyWith(sort: sort);
    try {
      await ref.read(settingsStoreProvider).write(sortSettingKey, sort.code);
    } on Object {
      // The order still applies for this session if saving it fails.
    }
  }

  void clearFilters() =>
      state = HomeFilters(sort: state.sort, clears: state.clears + 1);
}

/// The current date, refreshed when the app comes back to the foreground so
/// "expiring soon" stays right across midnight.
final todayProvider = NotifierProvider<TodayController, DateTime>(
  TodayController.new,
);

class TodayController extends Notifier<DateTime> with WidgetsBindingObserver {
  @override
  DateTime build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));
    return _now();
  }

  DateTime _now() => dateOnly(ref.read(clockProvider)());

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final now = _now();
    if (now != this.state) this.state = now;
  }
}

final itemQueryProvider = Provider<ItemQuery>((ref) {
  final f = ref.watch(homeFiltersProvider);
  return ItemQuery(
    today: ref.watch(todayProvider),
    expiringSoonDays: ref.watch(expiringSoonDaysProvider),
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
