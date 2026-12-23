import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/csv/domain/csv_exporter.dart';
import 'package:smart_warranty/features/items/domain/coverage.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';

final _today = DateTime.utc(2026, 6, 15);

const _header =
    'id,name,category,room,responsible,brand,model,serial,barcode,purchase_date,price,'
    'currency,retailer,invoice_no,warranty_months,warranty_end,status,notes';

List<String> _lines(String csv) => csv.substring(1).trimRight().split('\r\n');

String _export(List<Item> items, {String delimiter = ','}) =>
    const CsvExporter().export(
      items,
      categoryNames: {'c1': 'Laptop'},
      roomNames: {'r1': 'Office'},
      memberNames: {'m1': 'Mum'},
      today: _today,
      delimiter: delimiter,
    );

void main() {
  test('the default delimiter follows the decimal mark of the locale', () {
    expect(defaultCsvDelimiter('en'), ',');
    expect(defaultCsvDelimiter('vi'), ';');
    expect(defaultCsvDelimiter('de_DE'), ';');
  });

  test('starts with a BOM and the fixed header', () {
    final csv = _export(const []);
    expect(csv.codeUnitAt(0), 0xFEFF);
    expect(_lines(csv), [_header]);
  });

  test('writes one row with names, ISO dates and major-unit price', () {
    final csv = _export([
      Item(
        id: 'a1',
        name: 'Laptop',
        categoryId: 'c1',
        roomId: 'r1',
        responsibleMemberId: 'm1',
        brand: 'Dell',
        purchaseDate: DateTime.utc(2025, 12, 31),
        price: const Money(129999, 'USD'),
        warranty: const WarrantyMonths(24),
      ),
    ]);
    expect(
      _lines(csv)[1],
      'a1,Laptop,Laptop,Office,Mum,Dell,,,,2025-12-31,1299.99,USD,,,24,2027-12-31,'
      'active,',
    );
  });

  test('the status follows the coverage end, the end stays the warranty', () {
    final csv = _export([
      Item(
        id: 'a1',
        name: 'Laptop',
        purchaseDate: DateTime.utc(2024, 1, 31),
        warranty: const WarrantyMonths(12),
        coverages: [
          Coverage(
            id: 'c',
            kind: CoverageKind.extendedWarranty,
            start: DateTime.utc(2025, 2, 1),
            end: DateTime.utc(2028, 1, 31),
          ),
        ],
      ),
    ]);
    expect(
      _lines(csv)[1],
      'a1,Laptop,,,,,,,,2024-01-31,,,,,12,2025-01-31,active,',
    );
  });

  test('a zero-decimal currency has no fraction', () {
    final csv = _export([
      const Item(id: 'a', name: 'x', price: Money(1500000, 'VND')),
    ]);
    expect(_lines(csv)[1].split(',')[10], '1500000');
  });

  test('a fixed end date fills warranty_end and leaves months empty', () {
    final csv = _export([
      Item(
        id: 'a',
        name: 'x',
        warranty: WarrantyUntil(DateTime.utc(2026, 6, 20)),
      ),
    ]);
    final cells = _lines(csv)[1].split(',');
    expect(cells[14], '');
    expect(cells[15], '2026-06-20');
    expect(cells[16], 'expiringSoon');
  });

  test('prefixes formula-like text but not the price', () {
    final csv = _export([
      const Item(
        id: 'a',
        name: '=SUM(A1)',
        brand: '+1',
        notes: '@cmd',
        price: Money(-500, 'USD'),
      ),
    ]);
    final cells = _lines(csv)[1].split(',');
    expect(cells[1], "'=SUM(A1)");
    expect(cells[5], "'+1");
    expect(cells[10], '-5.00');
    expect(cells[17], "'@cmd");
  });

  test('guards id, currency and text led by a tab or carriage return', () {
    final csv = _export([
      const Item(
        id: '=1+1',
        name: '\t=1+1',
        brand: '\r=1+1',
        price: Money(100, '@x'),
      ),
    ]);
    final cells = _lines(csv)[1].split(',');
    expect(cells[0], "'=1+1");
    expect(cells[1], "'\t=1+1");
    expect(cells[11], "'@x");
    expect(csv, contains("'\r=1+1"));
  });

  test('quotes commas, quotes and line breaks', () {
    final csv = _export([
      const Item(id: 'a', name: 'TV, "big"', notes: 'line1\nline2'),
    ]);
    expect(csv, contains('"TV, ""big"""'));
    expect(csv, contains('"line1\nline2"'));
  });

  test('the semicolon delimiter quotes values that contain it', () {
    final csv = _export([const Item(id: 'a', name: 'a;b')], delimiter: ';');
    expect(_lines(csv)[0], _header.replaceAll(',', ';'));
    expect(csv, contains('"a;b"'));
  });
}
