import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/reports/domain/ownership.dart';
import 'package:smart_warranty/features/reports/domain/report.dart';

final _today = DateTime.utc(2026, 6, 15);

OwnedItem _item(
  String id, {
  int? price,
  String currency = 'USD',
  DateTime? bought,
  DateTime? coveredUntil,
  String? categoryId,
  List<ServiceCost> costs = const [],
}) => OwnedItem(
  id: id,
  name: id,
  categoryId: categoryId,
  price: price == null ? null : Money(price, currency),
  purchaseDate: bought,
  coverageEnd: coveredUntil,
  costs: costs,
);

ServiceCost _repair(int minor, {String currency = 'USD', DateTime? on}) =>
    ServiceCost(
      date: on ?? DateTime.utc(2025, 3, 1),
      cost: Money(minor, currency),
      isRepair: true,
    );

ServiceCost _upkeep(int minor) => ServiceCost(
  date: DateTime.utc(2026, 1, 1),
  cost: Money(minor, 'USD'),
  isRepair: false,
);

Ownership _of(
  List<OwnedItem> items, {
  String currency = 'USD',
  Map<String, int> lifetimes = const {},
}) =>
    ownershipOf(items, currency: currency, today: _today, lifetimes: lifetimes);

void main() {
  test('total is purchase plus repairs plus maintenance', () {
    final o = _of([
      _item('tv', price: 1000, costs: [_repair(300), _upkeep(50)]),
    ]);
    final row = o.rows.single;
    expect((row.purchase, row.repairs, row.maintenance), (1000, 300, 50));
    expect(row.total, 1350);
    expect(o.total, 1350);
  });

  test('cost per year divides by the years owned, at least one', () {
    final o = _of([
      _item('old', price: 4000, bought: DateTime.utc(2022, 6, 15)),
      _item('new', price: 900, bought: DateTime.utc(2026, 6, 1)),
      _item('undated', price: 100000),
    ]);
    expect(
      [for (final r in o.rows) (r.item.id, r.perYear)],
      [('old', 1000), ('new', 900), ('undated', null)],
    );
  });

  test('other currencies are never converted or added in', () {
    final items = [
      _item('a', price: 1000, costs: [_repair(500000, currency: 'VND')]),
      _item('b', price: 2000000, currency: 'VND'),
    ];
    expect(_of(items).total, 1000);
    expect(_of(items, currency: 'VND').total, 2500000);
    expect(ownershipCurrencies(items, 'USD'), ['USD', 'VND']);
    expect(ownershipCurrencies(items, 'VND'), ['VND', 'USD']);
    expect(ownershipCurrencies(items, 'EUR'), ['VND', 'USD']);
  });

  test('spending goes to the year of each purchase and service', () {
    final o = _of([
      _item(
        'a',
        price: 1000,
        bought: DateTime.utc(2024, 1, 1),
        costs: [_repair(200), _upkeep(30)],
      ),
      _item('b', price: 70),
    ]);
    expect(o.byYear, [(2026, 30), (2025, 200), (2024, 1000), (null, 70)]);
  });

  test('spending by category counts items', () {
    final o = _of([
      _item('a', price: 100, categoryId: 'x', costs: [_repair(10)]),
      _item('b', price: 5, categoryId: 'x'),
      _item('c', price: 7),
    ]);
    final bars = valueBreakdown(o.categories, 'USD').bars;
    expect(bars, const [
      GroupBar(id: 'x', name: null, minor: 115, count: 2),
      UnassignedBar(minor: 7, count: 1),
    ]);
  });

  test('share of purchase value still under warranty', () {
    final o = _of([
      _item('in', price: 300, coveredUntil: _today),
      _item('out', price: 700, coveredUntil: DateTime.utc(2026, 6, 14)),
      _item('free', costs: [_repair(999)]),
    ]);
    expect(o.coveredPercent, 30);
    expect(
      _of([
        _item('a', costs: [_repair(1)]),
      ]).coveredPercent,
      isNull,
    );
  });

  test('estimated value falls evenly over the lifetime and stops at 0', () {
    final o = _of(
      [
        _item(
          'half',
          price: 1000,
          categoryId: 'x',
          bought: DateTime.utc(2024, 6, 15),
        ),
        _item(
          'gone',
          price: 500,
          categoryId: 'x',
          bought: DateTime.utc(2010, 1, 1),
        ),
        _item('undated', price: 800),
      ],
      lifetimes: {'x': 4},
    );
    expect(o.estimated, 500);
    expect(o.undated, 1);
    expect(_of([_item('a', price: 1)]).estimated, isNull);
  });

  test('a category without a chosen lifetime uses its default', () {
    expect(lifetimeOf('sys_cat_laptop', const {}), 5);
    expect(lifetimeOf('sys_cat_laptop', const {'sys_cat_laptop': 7}), 7);
    expect(lifetimeOf(null, const {'': 9}), 9);
    expect(lifetimeOf('my own', const {}), otherLifetimeYears);
  });

  test('stored lifetimes that are not sensible are ignored', () {
    expect(parseLifetimes('{"a":3,"b":0,"c":31,"d":"5"}'), {'a': 3});
    expect(parseLifetimes('[1]'), isEmpty);
    expect(parseLifetimes('nonsense'), isEmpty);
    expect(parseLifetimes(null), isEmpty);
    expect(parseLifetimes(encodeLifetimes({'a': 3})), {'a': 3});
  });

  test('repairs warn from half the price, in the price currency only', () {
    const price = Money(1000, 'USD');
    int? of(List<Money> repairs) => repairWarning(price, repairs);
    expect(of(const [Money(400, 'USD'), Money(200, 'USD')]), 60);
    expect(of(const [Money(500, 'USD')]), 50);
    expect(of(const [Money(490, 'USD')]), isNull);
    expect(of(const [Money(900000, 'VND')]), isNull);
    expect(of(const []), isNull);
    expect(repairWarning(null, const [Money(1, 'USD')]), isNull);
    expect(
      repairWarning(const Money(0, 'USD'), const [Money(1, 'USD')]),
      isNull,
    );
  });

  test('worth showing once an item is dated and priced, or serviced', () {
    final day = DateTime.utc(2025);
    expect(hasOwnershipData(const []), isFalse);
    expect(hasOwnershipData([_item('a', price: 100)]), isFalse);
    expect(hasOwnershipData([_item('a', price: 0, bought: day)]), isFalse);
    expect(
      hasOwnershipData([
        _item('a', costs: [_repair(0)]),
      ]),
      isFalse,
    );
    expect(hasOwnershipData([_item('a', price: 100, bought: day)]), isTrue);
    expect(
      hasOwnershipData([
        _item('a', costs: [_repair(1)]),
      ]),
      isTrue,
    );
  });
}
