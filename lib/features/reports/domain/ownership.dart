import 'dart:convert';
import 'dart:math';

import '../../items/domain/item_query.dart'
    show CurrencyTotal, orderCurrencyTotals;
import '../../items/domain/money.dart';
import 'report.dart' show GroupTotal;

/// Repairs at this share of the price are worth weighing against a new one.
const repairShareWarning = 50;

const otherLifetimeYears = 5;
const maxLifetimeYears = 30;

const _defaultLifetimeYears = {
  'sys_cat_television': 7,
  'sys_cat_mobile': 3,
  'sys_cat_laptop': 5,
  'sys_cat_air_conditioner': 10,
  'sys_cat_washing_machine': 10,
  'sys_cat_refrigerator': 12,
  'sys_cat_water_purifier': 5,
  'sys_cat_vehicle': 10,
  'sys_cat_electrical': 7,
  'sys_cat_furniture': 10,
  'sys_cat_tools': 7,
  'sys_cat_jewelry': maxLifetimeYears,
};

/// The setting that holds the lifetimes the user chose, by category id; items
/// with no category are under `''`.
const ownershipLifetimesKey = 'ownership_lifetime_years';

int lifetimeOf(String? categoryId, Map<String, int> chosen) =>
    chosen[categoryId ?? ''] ??
    _defaultLifetimeYears[categoryId] ??
    otherLifetimeYears;

/// Drops what is not a sensible lifetime: the value may come from a backup.
Map<String, int> parseLifetimes(String? stored) {
  if (stored == null) return {};
  try {
    final json = jsonDecode(stored);
    if (json is! Map) return {};
    return {
      for (final MapEntry(:key, :value) in json.entries)
        if (key is String &&
            value is int &&
            value >= 1 &&
            value <= maxLifetimeYears)
          key: value,
    };
  } on FormatException {
    return {};
  }
}

String encodeLifetimes(Map<String, int> lifetimes) => jsonEncode(lifetimes);

/// Money spent on a repair or on maintenance.
class ServiceCost {
  const ServiceCost({
    required this.date,
    required this.cost,
    required this.isRepair,
  });

  final DateTime date;
  final Money cost;
  final bool isRepair;
}

/// A live item with a price or at least one service cost.
class OwnedItem {
  const OwnedItem({
    required this.id,
    required this.name,
    this.categoryId,
    this.categoryName,
    this.purchaseDate,
    this.price,
    this.coverageEnd,
    this.costs = const [],
  });

  final String id;
  final String name;
  final String? categoryId;

  /// Null for a system category, which uses a localized default.
  final String? categoryName;
  final DateTime? purchaseDate;
  final Money? price;
  final DateTime? coverageEnd;
  final List<ServiceCost> costs;
}

/// What one item has cost, in one currency.
class ItemOwnership {
  const ItemOwnership({
    required this.item,
    required this.purchase,
    required this.repairs,
    required this.maintenance,
    required this.perYear,
  });

  final OwnedItem item;
  final int purchase;
  final int repairs;
  final int maintenance;

  /// Null without a purchase date.
  final int? perYear;

  int get total => purchase + repairs + maintenance;
}

class Ownership {
  const Ownership({
    required this.currency,
    required this.rows,
    required this.total,
    required this.byYear,
    required this.categories,
    required this.coveredPercent,
    required this.estimated,
    required this.undated,
  });

  final String currency;

  /// Highest cost per year first; items without one come last.
  final List<ItemOwnership> rows;
  final int total;

  /// Newest year first; money with no date has a null year and comes last.
  final List<(int?, int)> byYear;
  final List<GroupTotal> categories;

  /// Share of the purchase value whose warranty has not ended.
  final int? coveredPercent;

  /// Straight-line value of the priced items that have a purchase date.
  final int? estimated;

  /// Priced items left out of [estimated] for lack of a purchase date.
  final int undated;
}

/// Whether there is more to show than the total value already on the Reports
/// tab: a cost per year, or money spent after buying.
bool hasOwnershipData(List<OwnedItem> items) => items.any(
  (i) =>
      (i.purchaseDate != null && (i.price?.minor ?? 0) > 0) ||
      i.costs.any((c) => c.cost.minor > 0),
);

/// The currencies with money spent: [primary] first, then by how often.
List<String> ownershipCurrencies(List<OwnedItem> items, String primary) {
  final uses = <String, int>{};
  for (final i in items) {
    for (final m in [?i.price, for (final c in i.costs) c.cost]) {
      uses[m.currency] = (uses[m.currency] ?? 0) + 1;
    }
  }
  return [
    for (final t in orderCurrencyTotals([
      for (final MapEntry(:key, :value) in uses.entries)
        CurrencyTotal(key, value, 0),
    ], primary))
      t.currency,
  ];
}

const _daysPerYear = 365.25;

/// Only money already in [currency] counts; nothing is converted.
Ownership ownershipOf(
  List<OwnedItem> items, {
  required String currency,
  required DateTime today,
  Map<String, int> lifetimes = const {},
}) {
  final rows = <ItemOwnership>[];
  final years = <int?, int>{};
  final categories = <String?, GroupTotal>{};
  var priced = 0;
  var covered = 0;
  int? estimated;
  var undated = 0;

  for (final item in items) {
    final price = item.price?.currency == currency ? item.price!.minor : null;
    final costs = item.costs.where((c) => c.cost.currency == currency);
    if (price == null && costs.isEmpty) continue;

    final bought = item.purchaseDate;
    final age = bought == null
        ? null
        : max(0, today.difference(bought).inDays) / _daysPerYear;
    var repairs = 0;
    var maintenance = 0;
    for (final c in costs) {
      c.isRepair ? repairs += c.cost.minor : maintenance += c.cost.minor;
      years[c.date.year] = (years[c.date.year] ?? 0) + c.cost.minor;
    }
    if (price != null) {
      years[bought?.year] = (years[bought?.year] ?? 0) + price;
      priced += price;
      final end = item.coverageEnd;
      if (end != null && !end.isBefore(today)) covered += price;
      if (age == null) {
        undated++;
      } else {
        final left = max(0.0, 1 - age / lifetimeOf(item.categoryId, lifetimes));
        estimated = (estimated ?? 0) + (price * left).round();
      }
    }

    final total = (price ?? 0) + repairs + maintenance;
    rows.add(
      ItemOwnership(
        item: item,
        purchase: price ?? 0,
        repairs: repairs,
        maintenance: maintenance,
        // A first year counts whole, or a new item would look ruinous.
        perYear: age == null ? null : (total / max(1, age)).round(),
      ),
    );
    final group = categories[item.categoryId];
    categories[item.categoryId] = GroupTotal(
      id: item.categoryId,
      name: item.categoryName,
      currency: currency,
      minor: (group?.minor ?? 0) + total,
      count: (group?.count ?? 0) + 1,
    );
  }

  rows.sort((a, b) {
    final perYear = (b.perYear ?? -1).compareTo(a.perYear ?? -1);
    if (perYear != 0) return perYear;
    final total = b.total.compareTo(a.total);
    return total != 0 ? total : a.item.id.compareTo(b.item.id);
  });

  return Ownership(
    currency: currency,
    rows: rows,
    total: rows.fold(0, (s, r) => s + r.total),
    byYear: [
      for (final year
          in years.keys.toList()..sort((a, b) => (b ?? 0).compareTo(a ?? 0)))
        (year, years[year]!),
    ],
    categories: categories.values.toList(),
    coveredPercent: priced == 0 ? null : (covered * 100 / priced).round(),
    estimated: estimated,
    undated: undated,
  );
}

/// How much of [price] has gone into repairs, in percent, once that reaches
/// [repairShareWarning]. Repairs in another currency do not count.
int? repairWarning(Money? price, Iterable<Money> repairs) {
  if (price == null || price.minor <= 0) return null;
  final spent = repairs
      .where((c) => c.currency == price.currency)
      .fold(0, (s, c) => s + c.minor);
  final share = (spent * 100 / price.minor).round();
  return share >= repairShareWarning ? share : null;
}
