import '../../items/domain/item_query.dart' as items show CurrencyTotal;
import '../../items/domain/item_query.dart' show orderCurrencyTotals;
import 'ownership.dart' show OwnedItem;

class CurrencyTotal {
  const CurrencyTotal(this.currency, this.minor);

  final String currency;
  final int minor;

  @override
  bool operator ==(Object other) =>
      other is CurrencyTotal &&
      other.currency == currency &&
      other.minor == minor;

  @override
  int get hashCode => Object.hash(currency, minor);
}

class MonthCount {
  const MonthCount(this.year, this.month, this.count);

  final int year;
  final int month;
  final int count;

  @override
  bool operator ==(Object other) =>
      other is MonthCount &&
      other.year == year &&
      other.month == month &&
      other.count == count;

  @override
  int get hashCode => Object.hash(year, month, count);
}

class ReportSnapshot {
  const ReportSnapshot({
    required this.itemCount,
    required this.activeCount,
    required this.totals,
    required this.months,
    this.rooms = const [],
    this.categories = const [],
    this.owned = const [],
  });

  final int itemCount;

  /// Items whose warranty has not ended: ACTIVE plus EXPIRING_SOON.
  final int activeCount;

  /// One entry per currency, largest first. Never converted between currencies.
  final List<CurrencyTotal> totals;

  /// 12 entries starting at the current month.
  final List<MonthCount> months;

  final List<GroupTotal> rooms;
  final List<GroupTotal> categories;

  /// Items with money spent on them, for the cost of ownership.
  final List<OwnedItem> owned;
}

abstract interface class ReportRepository {
  Stream<ReportSnapshot> watch({
    required DateTime today,
    required String primaryCurrency,
  });
}

/// Priced, non-deleted items of one room or category in one currency.
/// [id] is null for items with no room or category; [name] is the stored
/// name, null for system entries that use a localized default.
class GroupTotal {
  const GroupTotal({
    required this.id,
    required this.name,
    required this.currency,
    required this.minor,
    required this.count,
  });

  final String? id;
  final String? name;
  final String currency;
  final int minor;
  final int count;
}

sealed class BreakdownBar {
  const BreakdownBar({required this.minor, required this.count});

  final int minor;

  /// Items behind the bar.
  final int count;
}

class GroupBar extends BreakdownBar {
  const GroupBar({
    required this.id,
    required this.name,
    required super.minor,
    required super.count,
  });

  final String id;
  final String? name;

  @override
  bool operator ==(Object other) =>
      other is GroupBar &&
      other.id == id &&
      other.name == name &&
      other.minor == minor &&
      other.count == count;

  @override
  int get hashCode => Object.hash(id, name, minor, count);
}

/// Groups past the top [breakdownTop], folded into one bar.
class RestBar extends BreakdownBar {
  const RestBar({
    required this.groups,
    required super.minor,
    required super.count,
  });

  final int groups;

  @override
  bool operator ==(Object other) =>
      other is RestBar &&
      other.groups == groups &&
      other.minor == minor &&
      other.count == count;

  @override
  int get hashCode => Object.hash(groups, minor, count);
}

class UnassignedBar extends BreakdownBar {
  const UnassignedBar({required super.minor, required super.count});

  @override
  bool operator ==(Object other) =>
      other is UnassignedBar && other.minor == minor && other.count == count;

  @override
  int get hashCode => Object.hash(minor, count);
}

class Breakdown {
  const Breakdown({
    required this.currency,
    required this.bars,
    required this.otherCurrencyItems,
  });

  /// Null when no item has a price.
  final String? currency;
  final List<BreakdownBar> bars;

  /// Priced items left out because they are in another currency.
  final int otherCurrencyItems;
}

const breakdownTop = 5;

/// One currency only, never converted: [primary] when it has priced items,
/// else the currency with the most items.
Breakdown valueBreakdown(List<GroupTotal> groups, String primary) {
  final perCurrency = <String, (int, int)>{};
  for (final g in groups) {
    final (count, minor) = perCurrency[g.currency] ?? (0, 0);
    perCurrency[g.currency] = (count + g.count, minor + g.minor);
  }
  final currency = orderCurrencyTotals([
    for (final MapEntry(:key, :value) in perCurrency.entries)
      items.CurrencyTotal(key, value.$1, value.$2),
  ], primary).firstOrNull?.currency;
  final mine = groups.where((g) => g.currency == currency);
  final named =
      [
        for (final g in mine)
          if (g.id case final id?)
            GroupBar(id: id, name: g.name, minor: g.minor, count: g.count),
      ]..sort(
        (a, b) => b.minor != a.minor ? b.minor - a.minor : a.id.compareTo(b.id),
      );
  final rest = named.length > breakdownTop + 1
      ? named.sublist(breakdownTop)
      : const <GroupBar>[];
  final unassigned = mine.where((g) => g.id == null);
  return Breakdown(
    currency: currency,
    bars: [
      ...rest.isEmpty ? named : named.take(breakdownTop),
      if (rest.isNotEmpty)
        RestBar(
          groups: rest.length,
          minor: rest.fold(0, (s, g) => s + g.minor),
          count: rest.fold(0, (s, g) => s + g.count),
        ),
      if (unassigned.isNotEmpty)
        UnassignedBar(
          minor: unassigned.fold(0, (s, g) => s + g.minor),
          count: unassigned.fold(0, (s, g) => s + g.count),
        ),
    ],
    otherCurrencyItems: perCurrency.entries
        .where((e) => e.key != currency)
        .fold(0, (s, e) => s + e.value.$1),
  );
}
