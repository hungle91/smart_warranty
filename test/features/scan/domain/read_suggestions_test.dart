import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/scan/domain/form_merger.dart';
import 'package:smart_warranty/features/scan/domain/parsed_receipt.dart';
import 'package:smart_warranty/features/scan/domain/read_suggestions.dart';

ParsedField<T> f<T>(T value) => ParsedField(value, 0.9);

void main() {
  const empty = Item(id: 'i1', name: 'Tivi');

  test('empty fields start ticked, except the price and the warranty', () {
    final found = suggestionsFor(
      empty,
      ParsedReceipt(
        serial: f('0AB123'),
        date: f(DateTime(2026, 6)),
        total: f(14990000),
        currency: f('VND'),
        warranty: f(24),
      ),
    );
    expect(
      [for (final s in found) (s.field, s.value, s.selected)],
      [
        (ReceiptField.serial, '0AB123', true),
        (ReceiptField.purchaseDate, DateTime(2026, 6), true),
        (ReceiptField.price, const Money(14990000, 'VND'), false),
        (ReceiptField.warranty, 24, false),
      ],
    );
  });

  test('a different value is offered beside the current one, unticked', () {
    final found = suggestionsFor(
      empty.copyWith(serial: '0AB128', brand: 'samsung'),
      ParsedReceipt(serial: f('0AB123'), brand: f('Samsung')),
    );
    expect(found.single.field, ReceiptField.serial);
    expect(found.single.current, '0AB128');
    expect(found.single.selected, isFalse);
  });

  test('the name and the category are never offered', () {
    final parsed = ParsedReceipt(
      suggestedName: f('Tivi Samsung'),
      categoryId: f('tv'),
    );
    expect(suggestionsFor(const Item(id: '', name: ''), parsed), isEmpty);
    expect(hasReadableFields(parsed), isFalse);
  });

  test('read but already saved is not the same as nothing read', () {
    final parsed = ParsedReceipt(serial: f('0AB123'));
    expect(suggestionsFor(empty.copyWith(serial: '0AB123'), parsed), isEmpty);
    expect(hasReadableFields(parsed), isTrue);
  });

  test('confirmed values go to their fields and leave the rest', () {
    final item = withReadValues(empty.copyWith(notes: 'n'), {
      ReceiptField.brand: 'LG',
      ReceiptField.model: 'GR',
      ReceiptField.serial: 'S1',
      ReceiptField.invoiceNo: 'HD1',
      ReceiptField.purchaseDate: DateTime(2026, 6),
      ReceiptField.price: const Money(5, 'VND'),
      ReceiptField.retailer: 'DMX',
      ReceiptField.warranty: 24,
    });
    expect(
      item,
      empty.copyWith(
        notes: 'n',
        brand: 'LG',
        model: 'GR',
        serial: 'S1',
        invoiceNo: 'HD1',
        purchaseDate: DateTime(2026, 6),
        price: const Money(5, 'VND'),
        retailer: 'DMX',
        warranty: const WarrantyMonths(24),
      ),
    );
    expect(withReadValues(empty, {ReceiptField.name: 'X'}).name, 'X');
  });
}
