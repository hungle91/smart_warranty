import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/scan/domain/form_merger.dart';
import 'package:smart_warranty/features/scan/domain/parsed_receipt.dart';

ParsedField<T> f<T>(T v) => ParsedField(v, 0.9);

final fullReceipt = ParsedReceipt(
  brand: f('Samsung'),
  model: f('UA55AU7002'),
  serial: f('R58N1234567'),
  invoiceNo: f('INV-001'),
  date: f(DateTime(2025, 3, 4)),
  total: f(14990000),
  currency: f('VND'),
  retailer: f('Điện Máy Xanh'),
  suggestedName: f('Tivi Samsung'),
);

const merger = FormMerger();

void main() {
  const blank = Item(id: '', name: '');

  test('fills every empty field and reports them in form order', () {
    final r = merger.merge(blank, fullReceipt);
    expect(r.proposals, isEmpty);
    expect(r.filled, [
      ReceiptField.name,
      ReceiptField.brand,
      ReceiptField.model,
      ReceiptField.serial,
      ReceiptField.invoiceNo,
      ReceiptField.purchaseDate,
      ReceiptField.price,
      ReceiptField.retailer,
    ]);
    expect(r.merged.name, 'Tivi Samsung');
    expect(r.merged.brand, 'Samsung');
    expect(r.merged.model, 'UA55AU7002');
    expect(r.merged.serial, 'R58N1234567');
    expect(r.merged.invoiceNo, 'INV-001');
    expect(r.merged.purchaseDate, DateTime(2025, 3, 4));
    expect(r.merged.price, const Money(14990000, 'VND'));
    expect(r.merged.retailer, 'Điện Máy Xanh');
  });

  test('never overwrites a value the user entered', () {
    final current = blank.copyWith(
      brand: 'Sony',
      serial: 'MINE123',
      purchaseDate: DateTime(2024, 1, 1),
      price: const Money(100, 'USD'),
    );
    final r = merger.merge(current, fullReceipt);
    expect(r.merged.brand, 'Sony');
    expect(r.merged.serial, 'MINE123');
    expect(r.merged.purchaseDate, DateTime(2024, 1, 1));
    expect(r.merged.price, const Money(100, 'USD'));
    expect(r.filled, isNot(contains(ReceiptField.brand)));
    expect(r.filled, isNot(contains(ReceiptField.price)));
    expect(r.filled, containsAll([ReceiptField.model, ReceiptField.retailer]));
  });

  test('a differing existing value becomes a comparison proposal', () {
    final current = blank.copyWith(
      brand: 'Sony',
      purchaseDate: DateTime(2024, 1, 1),
      price: const Money(100, 'USD'),
    );
    final proposals = {
      for (final p in merger.merge(current, fullReceipt).proposals) p.field: p,
    };
    expect(proposals.keys, {
      ReceiptField.brand,
      ReceiptField.purchaseDate,
      ReceiptField.price,
    });
    expect(proposals[ReceiptField.brand]!.current, 'Sony');
    expect(proposals[ReceiptField.brand]!.fromReceipt, 'Samsung');
    expect(
      proposals[ReceiptField.purchaseDate]!.fromReceipt,
      DateTime(2025, 3, 4),
    );
    expect(
      proposals[ReceiptField.price]!.fromReceipt,
      const Money(14990000, 'VND'),
    );
  });

  test(
    'the same value, ignoring case, spaces and time of day, is no proposal',
    () {
      final current = blank.copyWith(
        brand: '  samsung ',
        model: 'ua55au7002',
        purchaseDate: DateTime(2025, 3, 4, 18, 30),
        price: const Money(14990000, 'VND'),
        retailer: 'ĐIỆN MÁY XANH',
      );
      final r = merger.merge(current, fullReceipt);
      expect(r.proposals, isEmpty);
      expect(r.filled, isNot(contains(ReceiptField.brand)));
      expect(r.merged.brand, '  samsung ');
    },
  );

  test('a different accent is a different value', () {
    final current = blank.copyWith(retailer: 'Dien May Xanh');
    final r = merger.merge(current, fullReceipt);
    expect(r.proposals.map((p) => p.field), [ReceiptField.retailer]);
  });

  test('same amount in another currency is a proposal', () {
    final current = blank.copyWith(price: const Money(14990000, 'USD'));
    final r = merger.merge(current, fullReceipt);
    expect(r.proposals.map((p) => p.field), [ReceiptField.price]);
  });

  test('whitespace-only counts as empty', () {
    final r = merger.merge(
      blank.copyWith(brand: '   ', name: ' '),
      fullReceipt,
    );
    expect(r.merged.brand, 'Samsung');
    expect(r.merged.name, 'Tivi Samsung');
  });

  test('the name is only suggested, never proposed', () {
    final r = merger.merge(
      blank.copyWith(name: 'Tivi phòng khách'),
      fullReceipt,
    );
    expect(r.merged.name, 'Tivi phòng khách');
    expect(r.proposals.map((p) => p.field), isNot(contains(ReceiptField.name)));
  });

  test('an empty receipt changes nothing', () {
    final current = blank.copyWith(brand: 'Sony');
    final r = merger.merge(current, const ParsedReceipt());
    expect(r.merged, current);
    expect(r.filled, isEmpty);
    expect(r.proposals, isEmpty);
  });

  test('a total without a currency is not turned into a price', () {
    final r = merger.merge(blank, ParsedReceipt(total: f(5000)));
    expect(r.merged.price, isNull);
    expect(r.filled, isEmpty);
  });

  group('category', () {
    final parsed = ParsedReceipt(categoryId: f('sys_cat_television'));

    test('sets an empty category without counting it as a found field', () {
      final r = merger.merge(blank, parsed);
      expect(r.merged.categoryId, 'sys_cat_television');
      expect(r.filled, isEmpty);
    });

    test('never touches a category the user chose, and never proposes', () {
      final r = merger.merge(
        blank.copyWith(categoryId: 'sys_cat_other'),
        parsed,
      );
      expect(r.merged.categoryId, 'sys_cat_other');
      expect(r.filled, isEmpty);
      expect(r.proposals, isEmpty);
    });
  });

  group('warranty', () {
    final parsed = ParsedReceipt(warranty: f(24));

    test('is a proposal even when the form is empty, never filled', () {
      final r = merger.merge(blank, parsed);
      expect(r.merged.warranty, isNull);
      expect(r.filled, isEmpty);
      expect(r.proposals.single.field, ReceiptField.warranty);
      expect(r.proposals.single.current, isNull);
      expect(r.proposals.single.fromReceipt, 24);
    });

    test('same months already in the form: nothing to propose', () {
      final r = merger.merge(
        blank.copyWith(warranty: const WarrantyMonths(24)),
        parsed,
      );
      expect(r.proposals, isEmpty);
    });

    test('other months or an end date: proposal against the current value', () {
      for (final current in <WarrantyPeriod>[
        const WarrantyMonths(12),
        WarrantyUntil(DateTime(2027, 1, 1)),
      ]) {
        final r = merger.merge(blank.copyWith(warranty: current), parsed);
        expect(r.merged.warranty, current);
        expect(r.proposals.single.current, current);
      }
    });
  });
}
