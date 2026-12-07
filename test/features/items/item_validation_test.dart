import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/utils/currencies.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_validation.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);
final today = d(2026, 6, 15);

Item item({
  String name = 'Tủ lạnh',
  DateTime? purchase,
  Money? price,
  WarrantyPeriod? warranty,
}) => Item(
  id: 'x',
  name: name,
  purchaseDate: purchase,
  price: price,
  warranty: warranty,
);

void main() {
  group('validateItem', () {
    final cases = <String, (Item, List<ItemError>)>{
      'valid minimal': (item(), []),
      'blank name': (item(name: '   '), [ItemError.nameRequired]),
      'name 160 ok': (item(name: 'a' * 160), []),
      'name 161': (item(name: 'a' * 161), [ItemError.nameTooLong]),
      'purchase today ok': (item(purchase: today), []),
      'purchase tomorrow': (
        item(purchase: d(2026, 6, 16)),
        [ItemError.purchaseInFuture],
      ),
      'price 0 ok': (item(price: const Money(0, 'VND')), []),
      'price negative': (
        item(price: const Money(-1, 'VND')),
        [ItemError.priceNegative],
      ),
      'price at cap ok': (item(price: const Money(maxPriceMinor, 'USD')), []),
      'price over cap': (
        item(price: const Money(maxPriceMinor + 1, 'USD')),
        [ItemError.priceTooLarge],
      ),
      'currency lowercase': (
        item(price: const Money(1, 'vnd')),
        [ItemError.currencyInvalid],
      ),
      'months 0 ok': (
        item(purchase: today, warranty: const WarrantyMonths(0)),
        [],
      ),
      'months 600 ok': (
        item(purchase: today, warranty: const WarrantyMonths(600)),
        [],
      ),
      'months 601': (
        item(purchase: today, warranty: const WarrantyMonths(601)),
        [ItemError.monthsOutOfRange],
      ),
      'months -1': (
        item(purchase: today, warranty: const WarrantyMonths(-1)),
        [ItemError.monthsOutOfRange],
      ),
      'months without purchase': (
        item(warranty: const WarrantyMonths(12)),
        [ItemError.purchaseDateRequiredForMonths],
      ),
      'until without purchase ok': (
        item(warranty: WarrantyUntil(d(2027, 1, 1))),
        [],
      ),
      'until == purchase ok': (
        item(purchase: d(2026, 1, 1), warranty: WarrantyUntil(d(2026, 1, 1))),
        [],
      ),
      'until before purchase': (
        item(purchase: d(2026, 1, 2), warranty: WarrantyUntil(d(2026, 1, 1))),
        [ItemError.endBeforePurchase],
      ),
    };
    cases.forEach((name, c) {
      test(name, () => expect(validateItem(c.$1, today), c.$2));
    });
  });

  group('text length limits', () {
    final cases = <ItemError, Item Function(String)>{
      ItemError.retailerTooLong: (v) => item().copyWith(retailer: v),
      ItemError.brandTooLong: (v) => item().copyWith(brand: v),
      ItemError.modelTooLong: (v) => item().copyWith(model: v),
      ItemError.serialTooLong: (v) => item().copyWith(serial: v),
      ItemError.barcodeTooLong: (v) => item().copyWith(barcode: v),
      ItemError.invoiceNoTooLong: (v) => item().copyWith(invoiceNo: v),
      ItemError.notesTooLong: (v) => item().copyWith(notes: v),
    };
    cases.forEach((error, build) {
      final max = itemTextLimits[error]!;
      test('${error.name}: $max ok, ${max + 1} rejected', () {
        expect(validateItem(build('a' * max), today), isEmpty);
        expect(validateItem(build('a' * (max + 1)), today), [error]);
      });
    });
  });

  group('warrantyEnd', () {
    final cases = <String, (DateTime, int, DateTime)>{
      '31/01 + 1 → 28/02/2025': (d(2025, 1, 31), 1, d(2025, 2, 28)),
      '31/01 + 1 → 29/02/2024 (leap)': (d(2024, 1, 31), 1, d(2024, 2, 29)),
      '31/03 + 1 → 30/04': (d(2026, 3, 31), 1, d(2026, 4, 30)),
      '29/02/2024 + 12 → 28/02/2025': (d(2024, 2, 29), 12, d(2025, 2, 28)),
      '29/02/2024 + 48 → 29/02/2028': (d(2024, 2, 29), 48, d(2028, 2, 29)),
      '15/11 + 3 crosses year': (d(2025, 11, 15), 3, d(2026, 2, 15)),
      '31/12 + 2 → 28/02': (d(2025, 12, 31), 2, d(2026, 2, 28)),
      'months 0 = purchase': (d(2026, 5, 5), 0, d(2026, 5, 5)),
    };
    cases.forEach((name, c) {
      test(name, () {
        final i = item(purchase: c.$1, warranty: WarrantyMonths(c.$2));
        expect(i.warrantyEnd, c.$3);
      });
    });

    test('until mode returns given end; none returns null', () {
      expect(
        item(warranty: WarrantyUntil(d(2027, 1, 1))).warrantyEnd,
        d(2027, 1, 1),
      );
      expect(item(purchase: today).warrantyEnd, isNull);
    });
  });

  test('epochDay round-trips', () {
    expect(fromEpochDay(toEpochDay(d(2024, 2, 29))), d(2024, 2, 29));
  });

  test('domain has no Flutter imports', () {
    final files = Directory('lib/features/items/domain')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final f in files) {
      expect(f.readAsStringSync(), isNot(contains('package:flutter/')));
      expect(f.readAsStringSync(), isNot(contains('material_ui')));
    }
  });
}
