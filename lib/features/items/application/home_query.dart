import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reminders/domain/notification_link.dart';
import '../../taxonomy/domain/classifier_choice.dart';
import '../../../core/default_currency.dart';
import '../../../core/providers.dart';
import '../../warranty/providers.dart';
import '../../household/providers.dart';
import '../../household/domain/household_member.dart';
import '../domain/dates.dart';
import '../domain/item.dart';
import '../domain/item_health.dart';
import '../domain/item_query.dart';
import '../providers.dart';

class HomeFilters {
  const HomeFilters({
    this.text = '',
    this.status = StatusFilter.all,
    this.category = ClassifierChoice.any,
    this.room = ClassifierChoice.any,
    this.responsible = ClassifierChoice.any,
    this.missing,
    this.sort = SortMode.expiry,
    this.clears = 0,
  });

  final String text;
  final StatusFilter status;
  final ClassifierChoice category;
  final ClassifierChoice room;
  final ClassifierChoice responsible;
  final MissingInfo? missing;
  final SortMode sort;

  /// Counts "clear filters" taps so the search box can drop typing that is
  /// still waiting for its debounce.
  final int clears;

  HomeFilters copyWith({
    String? text,
    StatusFilter? status,
    ClassifierChoice? category,
    ClassifierChoice? room,
    ClassifierChoice? responsible,
    MissingInfo? Function()? missing,
    SortMode? sort,
    int? clears,
  }) => HomeFilters(
    text: text ?? this.text,
    status: status ?? this.status,
    category: category ?? this.category,
    room: room ?? this.room,
    responsible: responsible ?? this.responsible,
    missing: missing == null ? this.missing : missing(),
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
  HomeFilters build() {
    ref.listen(membersProvider, (_, next) => _dropGoneMember(next.value));
    return HomeFilters(
      sort: SortMode.fromCode(
        ref.read(initialSettingsProvider)[sortSettingKey],
      ),
    );
  }

  /// The chip is hidden while the household is empty, and a deleted member
  /// matches no item: either would leave a filter nobody can see.
  void _dropGoneMember(List<HouseholdMember>? members) {
    final chosen = state.responsible;
    if (members == null || !chosen.narrows) return;
    if (members.isNotEmpty &&
        (chosen.id == null || members.any((m) => m.id == chosen.id))) {
      return;
    }
    state = state.copyWith(responsible: ClassifierChoice.any);
  }

  void setText(String text) => state = state.copyWith(text: text);

  void setStatus(StatusFilter status) => state = state.copyWith(status: status);

  void setCategory(ClassifierChoice filter) =>
      state = state.copyWith(category: filter);

  void setRoom(ClassifierChoice filter) => state = state.copyWith(room: filter);

  void setResponsible(ClassifierChoice filter) =>
      state = state.copyWith(responsible: filter);

  void setMissing(MissingInfo? missing) =>
      state = state.copyWith(missing: () => missing);

  Future<void> setSort(SortMode sort) async {
    state = state.copyWith(sort: sort);
    try {
      await ref.read(settingsStoreProvider).write(sortSettingKey, sort.code);
    } on Object {
      // The order still applies for this session if saving it fails.
    }
  }

  /// Shows exactly what a summary tile counts: that status, nothing else.
  void showStatus(StatusFilter status) {
    state = HomeFilters(
      status: status,
      sort: state.sort,
      clears: state.clears + 1,
    );
  }

  /// Shows exactly what the completeness row counts.
  void showMissing(MissingInfo missing) {
    state = HomeFilters(
      missing: missing,
      sort: state.sort,
      clears: state.clears + 1,
    );
  }

  void clearFilters() =>
      state = HomeFilters(sort: state.sort, clears: state.clears + 1);
}

/// What a launcher shortcut wants Home to do. Held until Home takes it, as
/// Home may not be built yet when the app starts from a shortcut.
final homeRequestProvider =
    NotifierProvider<HomeRequestController, HomeRequest?>(
      HomeRequestController.new,
    );

class HomeRequestController extends Notifier<HomeRequest?> {
  @override
  HomeRequest? build() => null;

  void ask(HomeRequest request) => state = request;

  HomeRequest? take() {
    final asked = state;
    state = null;
    return asked;
  }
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
  (ref) => ref.watch(defaultCurrencyProvider),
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
    responsible: f.responsible,
    missing: f.missing,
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

final itemHealthProvider = StreamProvider.autoDispose<ItemHealth>(
  (ref) => ref.watch(itemRepositoryProvider).watchHealth(),
);
