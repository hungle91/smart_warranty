import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/items/domain/coverage.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_validation.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';

DateTime _d(int y, int m, int d) => DateTime.utc(y, m, d);

Coverage _extended(DateTime start, DateTime end) => Coverage(
  id: '',
  kind: CoverageKind.extendedWarranty,
  start: start,
  end: end,
);

Coverage _returnWindow(DateTime end) => Coverage(
  id: '',
  kind: CoverageKind.returnWindow,
  start: _d(2026, 1, 10),
  end: end,
);

Item _item({WarrantyPeriod? warranty, List<Coverage> coverages = const []}) =>
    Item(
      id: 'a',
      name: 'Tủ lạnh',
      purchaseDate: _d(2026, 1, 10),
      warranty: warranty,
      coverages: coverages,
    );

void main() {
  group('coverage end', () {
    test('is the warranty end when there is no coverage', () {
      expect(
        _item(warranty: const WarrantyMonths(12)).coverageEnd,
        _d(2027, 1, 10),
      );
      expect(_item().coverageEnd, isNull);
    });

    test('is the furthest extended warranty when that ends later', () {
      final item = _item(
        warranty: const WarrantyMonths(12),
        coverages: [
          _extended(_d(2027, 1, 11), _d(2029, 1, 10)),
          _extended(_d(2027, 1, 11), _d(2028, 1, 10)),
        ],
      );
      expect(item.coverageEnd, _d(2029, 1, 10));
      expect(item.warrantyEnd, _d(2027, 1, 10));
    });

    test('stays the warranty end when the extended one ends sooner', () {
      final item = _item(
        warranty: const WarrantyMonths(36),
        coverages: [_extended(_d(2026, 1, 10), _d(2027, 1, 10))],
      );
      expect(item.coverageEnd, _d(2029, 1, 10));
    });

    test('an extended warranty counts without a warranty of its own', () {
      final item = _item(
        coverages: [_extended(_d(2026, 1, 10), _d(2027, 1, 10))],
      );
      expect(item.coverageEnd, _d(2027, 1, 10));
    });

    test('a return window never moves it', () {
      final item = _item(
        warranty: const WarrantyMonths(1),
        coverages: [_returnWindow(_d(2026, 12, 31))],
      );
      expect(item.coverageEnd, _d(2026, 2, 10));
    });
  });

  group('validation', () {
    final today = _d(2026, 6, 15);

    test('a coverage may start and end on the same day', () {
      final item = _item(
        coverages: [_extended(_d(2026, 1, 10), _d(2026, 1, 10))],
      );
      expect(validateItem(item, today), isEmpty);
    });

    test('a coverage that ends before it starts is refused', () {
      final item = _item(
        coverages: [_extended(_d(2026, 1, 10), _d(2026, 1, 9))],
      );
      expect(validateItem(item, today), [ItemError.coverageEndBeforeStart]);
    });

    test('ten coverages fit, an eleventh does not', () {
      final one = _extended(_d(2026, 1, 10), _d(2027, 1, 10));
      expect(
        validateItem(_item(coverages: List.filled(10, one)), today),
        isEmpty,
      );
      expect(validateItem(_item(coverages: List.filled(11, one)), today), [
        ItemError.tooManyCoverages,
      ]);
    });

    test('an item has one return window at most', () {
      final item = _item(
        coverages: [
          _returnWindow(_d(2026, 1, 17)),
          _returnWindow(_d(2026, 1, 24)),
        ],
      );
      expect(validateItem(item, today), [ItemError.returnWindowDuplicate]);
    });

    test('a coverage text over 80 characters or a bad cost is refused', () {
      final base = _extended(_d(2026, 1, 10), _d(2027, 1, 10));
      List<ItemError> check(Coverage c) =>
          validateItem(_item(coverages: [c]), today);
      expect(
        check(base.copyWith(label: 'x' * 80, provider: 'y' * 80)),
        isEmpty,
      );
      expect(check(base.copyWith(label: 'x' * 81)), [
        ItemError.coverageTextTooLong,
      ]);
      expect(check(base.copyWith(provider: 'y' * 81)), [
        ItemError.coverageTextTooLong,
      ]);
      expect(check(base.copyWith(cost: const Money(-1, 'VND'))), [
        ItemError.coverageCostInvalid,
      ]);
      expect(check(base.copyWith(cost: const Money(1, 'vnd'))), [
        ItemError.coverageCostInvalid,
      ]);
    });
  });
}
