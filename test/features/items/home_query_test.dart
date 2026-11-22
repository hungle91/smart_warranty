import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/application/home_query.dart';
import 'package:smart_warranty/features/items/domain/item_query.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier_choice.dart';

import '../../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeSettingsStore store;
  late DateTime now;

  ProviderContainer open([Map<String, String> settings = const {}]) {
    store = FakeSettingsStore();
    now = DateTime(2026, 6, 15, 23, 30);
    final c = ProviderContainer(
      overrides: [
        initialSettingsProvider.overrideWithValue(settings),
        settingsStoreProvider.overrideWithValue(store),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('sorts by expiry unless the saved setting says otherwise', () {
    expect(open().read(homeFiltersProvider).sort, SortMode.expiry);
    expect(
      open({'sort_mode': 'price'}).read(homeFiltersProvider).sort,
      SortMode.price,
    );
    expect(
      open({'sort_mode': 'nonsense'}).read(homeFiltersProvider).sort,
      SortMode.expiry,
    );
  });

  test('choosing a sort order saves it', () async {
    final c = open();
    await c.read(homeFiltersProvider.notifier).setSort(SortMode.purchaseDate);
    expect(c.read(homeFiltersProvider).sort, SortMode.purchaseDate);
    expect(store.written, {'sort_mode': 'purchase_date'});
  });

  test(
    'search and filters are kept, and cleared without touching the sort',
    () async {
      final c = open();
      final f = c.read(homeFiltersProvider.notifier);
      await f.setSort(SortMode.name);
      f.setText('tủ');
      f.setStatus(StatusFilter.expired);
      f.setCategory(ClassifierChoice.only('cat'));
      f.setRoom(ClassifierChoice.unassigned);

      final state = c.read(homeFiltersProvider);
      expect(state.text, 'tủ');
      expect(state.status, StatusFilter.expired);
      expect(state.category, ClassifierChoice.only('cat'));
      expect(state.room, ClassifierChoice.unassigned);

      f.clearFilters();
      final cleared = c.read(homeFiltersProvider);
      expect(cleared.text, '');
      expect(cleared.status, StatusFilter.all);
      expect(cleared.category.narrows, isFalse);
      expect(cleared.room.narrows, isFalse);
      expect(cleared.sort, SortMode.name);
    },
  );

  testWidgets('today moves on at midnight without leaving the app', (
    tester,
  ) async {
    final c = open();
    c.listen(todayProvider, (_, _) {});
    expect(c.read(todayProvider), DateTime.utc(2026, 6, 15));

    now = DateTime(2026, 6, 16, 0, 0, 5);
    await tester.pump(const Duration(minutes: 31));
    expect(c.read(todayProvider), DateTime.utc(2026, 6, 16));

    now = DateTime(2026, 6, 17, 0, 0, 5);
    await tester.pump(const Duration(hours: 24));
    expect(c.read(todayProvider), DateTime.utc(2026, 6, 17));
  });

  test('the primary currency follows the saved setting', () {
    expect(open({'currency': 'EUR'}).read(primaryCurrencyProvider), 'EUR');
    expect(open().read(primaryCurrencyProvider), isIn(['VND', 'USD']));
  });

  group('"needs attention" and the sort order', () {
    test('shows the urgency order, whatever the user sorted by', () async {
      final c = open({'sort_mode': 'price'});
      final f = c.read(homeFiltersProvider.notifier);
      f.showStatus(StatusFilter.attention);
      expect(c.read(homeFiltersProvider).status, StatusFilter.attention);
      expect(c.read(homeFiltersProvider).sort, SortMode.expiry);
      expect(store.written, isEmpty);
    });

    test('gives the user\'s sort back when the filter ends', () async {
      final c = open({'sort_mode': 'price'});
      final f = c.read(homeFiltersProvider.notifier);
      f.showStatus(StatusFilter.attention);
      f.setStatus(StatusFilter.all);
      expect(c.read(homeFiltersProvider).sort, SortMode.price);
    });

    test('and when everything is cleared', () async {
      final c = open({'sort_mode': 'name'});
      final f = c.read(homeFiltersProvider.notifier);
      f.setStatus(StatusFilter.attention);
      f.clearFilters();
      expect(c.read(homeFiltersProvider).sort, SortMode.name);
      expect(c.read(homeFiltersProvider).status, StatusFilter.all);
    });

    test('a sort picked meanwhile is kept', () async {
      final c = open({'sort_mode': 'name'});
      final f = c.read(homeFiltersProvider.notifier);
      f.setStatus(StatusFilter.attention);
      await f.setSort(SortMode.price);
      f.setStatus(StatusFilter.all);
      expect(c.read(homeFiltersProvider).sort, SortMode.price);
      expect(store.written, {'sort_mode': 'price'});
    });

    test('with the default sort nothing changes', () async {
      final c = open();
      final f = c.read(homeFiltersProvider.notifier);
      f.setStatus(StatusFilter.attention);
      f.setStatus(StatusFilter.expired);
      expect(c.read(homeFiltersProvider).sort, SortMode.expiry);
    });

    test('other status filters leave the sort alone', () async {
      final c = open({'sort_mode': 'price'});
      c.read(homeFiltersProvider.notifier).showStatus(StatusFilter.expired);
      expect(c.read(homeFiltersProvider).sort, SortMode.price);
    });
  });

  test('the query carries the threshold from the settings', () {
    final c = open({'expiring_soon_days': '14'});
    expect(c.read(itemQueryProvider).expiringSoonDays, 14);
    expect(open().read(itemQueryProvider).expiringSoonDays, 30);
  });

  test('the query reports whether anything narrows the list', () {
    final c = open();
    expect(c.read(itemQueryProvider).isFiltered, isFalse);
    c.read(homeFiltersProvider.notifier).setText('  ');
    expect(c.read(itemQueryProvider).isFiltered, isFalse);
    c.read(homeFiltersProvider.notifier).setText('a');
    expect(c.read(itemQueryProvider).isFiltered, isTrue);
  });

  test('today moves on when the app returns after midnight', () {
    final c = open();
    expect(c.read(todayProvider), DateTime.utc(2026, 6, 15));
    now = DateTime(2026, 6, 16, 0, 5);
    c
        .read(todayProvider.notifier)
        .didChangeAppLifecycleState(AppLifecycleState.paused);
    expect(c.read(todayProvider), DateTime.utc(2026, 6, 15));
    c
        .read(todayProvider.notifier)
        .didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(c.read(todayProvider), DateTime.utc(2026, 6, 16));
    expect(c.read(itemQueryProvider).today, DateTime.utc(2026, 6, 16));
  });
}
