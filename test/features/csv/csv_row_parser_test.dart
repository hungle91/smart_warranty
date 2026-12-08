import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/csv/domain/csv_fields.dart';
import 'package:smart_warranty/features/csv/domain/csv_header_map.dart';
import 'package:smart_warranty/features/csv/domain/csv_row_parser.dart';
import 'package:smart_warranty/features/items/domain/item_validation.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';

final _today = DateTime.utc(2026, 6, 15);

const _columns = {
  CsvField.name: 0,
  CsvField.purchaseDate: 1,
  CsvField.price: 2,
  CsvField.currency: 3,
  CsvField.warrantyMonths: 4,
  CsvField.warrantyEnd: 5,
};

CsvRowOutcome? _parse(
  List<String> cells, {
  CsvMapping mapping = const CsvMapping(_columns),
}) => parseCsvRow(cells, 3, mapping, fallbackCurrency: 'VND', today: _today);

CsvDraft _draft(List<String> cells, {CsvMapping? mapping}) =>
    (mapping == null ? _parse(cells) : _parse(cells, mapping: mapping))
        as CsvDraft;

CsvInvalidRow _invalid(List<String> cells) => _parse(cells) as CsvInvalidRow;

void main() {
  test('a blank row is skipped', () {
    expect(_parse(['', ' ', '']), isNull);
  });

  test('reads ISO, dotted and slashed dates, day first', () {
    for (final text in ['2025-12-31', '31.12.2025', '31/12/2025']) {
      expect(
        _draft(['TV', text, '', '', '', '']).item.purchaseDate,
        DateTime.utc(2025, 12, 31),
        reason: text,
      );
    }
  });

  test('an impossible or unknown date is invalid with its row number', () {
    for (final text in ['31/02/2025', '12-31-2025', 'soon']) {
      final bad = _invalid(['TV', text, '', '', '', '']);
      expect(bad.row, 3);
      expect(bad.reasons, [CsvRowError.dateInvalid], reason: text);
    }
  });

  test('reads prices written in either decimal style', () {
    Money? price(String text, String currency) =>
        _draft(['TV', '', text, currency, '', '']).item.price;
    expect(price('1234.56', 'USD'), const Money(123456, 'USD'));
    expect(price('1.234,56', 'EUR'), const Money(123456, 'EUR'));
    expect(price('1,234.56', 'USD'), const Money(123456, 'USD'));
    expect(price('1.500.000', 'VND'), const Money(1500000, 'VND'));
    expect(price('12,5 €', 'EUR'), const Money(1250, 'EUR'));
  });

  test(
    'currency comes from the column, then the header, then the fallback',
    () {
      expect(
        _draft(['a', '', '5', 'eur', '', '']).item.price,
        const Money(500, 'EUR'),
      );
      expect(
        _draft(
          ['a', '', '5'],
          mapping: const CsvMapping({
            CsvField.name: 0,
            CsvField.price: 2,
          }, headerCurrency: 'GBP'),
        ).item.price,
        const Money(500, 'GBP'),
      );
      expect(
        _draft(
          ['a', '', '5000'],
          mapping: const CsvMapping({CsvField.name: 0, CsvField.price: 2}),
        ).item.price,
        const Money(5000, 'VND'),
      );
    },
  );

  test('a three-decimal currency keeps its fraction', () {
    expect(
      _draft(['TV', '', '1.234', 'KWD', '', '']).item.price,
      const Money(1234, 'KWD'),
    );
    expect(
      _draft(['TV', '', '1.234', 'VND', '', '']).item.price,
      const Money(1234, 'VND'),
    );
  });

  test('a price over the cap is unreadable', () {
    expect(_invalid(['a', '', '9' * 20, 'USD', '', '']).reasons, [
      CsvRowError.priceUnreadable,
    ]);
    expect(_invalid(['a', '', '184467440737095516', 'USD', '', '']).reasons, [
      CsvRowError.priceUnreadable,
    ]);
    expect(_invalid(['a', '', '10000000000.01', 'USD', '', '']).reasons, [
      ItemError.priceTooLarge,
    ]);
  });

  test('an unreadable or negative price is invalid', () {
    expect(_invalid(['a', '', 'abc', '', '', '']).reasons, [
      CsvRowError.priceUnreadable,
    ]);
    expect(_invalid(['a', '', '-5', 'USD', '', '']).reasons, [
      ItemError.priceNegative,
    ]);
  });

  test(
    'months win when there is a purchase date, else the end date is used',
    () {
      expect(
        _draft(['a', '2025-01-01', '', '', '12', '2030-01-01']).item.warranty,
        const WarrantyMonths(12),
      );
      expect(
        _draft(['a', '', '', '', '12', '2030-01-01']).item.warranty,
        WarrantyUntil(DateTime.utc(2030, 1, 1)),
      );
      expect(
        _draft(['a', '', '', '', '', '2030-01-01']).item.warranty,
        WarrantyUntil(DateTime.utc(2030, 1, 1)),
      );
    },
  );

  test('months without any date fail the item rules', () {
    expect(_invalid(['a', '', '', '', '12', '']).reasons, [
      ItemError.purchaseDateRequiredForMonths,
    ]);
  });

  test('removes the formula guard from text cells only', () {
    const mapping = CsvMapping({CsvField.name: 0, CsvField.price: 1});
    final draft = _draft(["'=SUM(A1)", '5'], mapping: mapping);
    expect(draft.item.name, '=SUM(A1)');
    expect(_draft(["'plain", '5'], mapping: mapping).item.name, "'plain");
  });

  test('a name that really starts with a quote survives the guard', () {
    expect(guardFormula("'=x"), "''=x");
    expect(unguardFormula("''=x"), "'=x");
    expect(unguardFormula(guardFormula("'+1")), "'+1");
    expect(guardFormula("'plain"), "'plain");
  });

  test('guard round-trips values led by a tab or carriage return', () {
    for (final v in ['\t=x', '\r+1', "'\t@x", '\tplain']) {
      expect(guardFormula(v), "'$v");
      expect(unguardFormula(guardFormula(v)), v);
    }
  });

  test('carries the id and the names to resolve later', () {
    const mapping = CsvMapping({
      CsvField.id: 0,
      CsvField.name: 1,
      CsvField.category: 2,
      CsvField.room: 3,
    });
    final draft = _draft([' abc ', 'TV', ' Laptop ', ''], mapping: mapping);
    expect(draft.id, 'abc');
    expect(draft.categoryName, 'Laptop');
    expect(draft.roomName, isNull);
  });

  test('collects item errors and over-long category names', () {
    const mapping = CsvMapping({CsvField.name: 0, CsvField.category: 1});
    final bad = _parse(['', 'x' * 41], mapping: mapping) as CsvInvalidRow;
    expect(bad.reasons, [
      ItemError.nameRequired,
      CsvRowError.categoryNameTooLong,
    ]);
  });

  test('a missing mapped cell reads as empty', () {
    expect(_draft(['TV']).item.name, 'TV');
  });

  test(
    'parseCsvRows skips blank rows, numbers rows from 2, lowercases ids',
    () {
      const mapping = CsvMapping({CsvField.name: 0, CsvField.id: 1});
      final parsed = parseCsvRows(
        [
          ['', ''],
          ['TV', '0A1B2C3D-0000-4000-8000-00000000ABCD'],
          ['', 'orphan'],
        ],
        mapping,
        fallbackCurrency: 'VND',
        today: _today,
      );
      expect(parsed.invalid.single.row, 4);
      expect(parsed.drafts.single.draft.item.name, 'TV');
      expect(parsed.drafts.single.id, '0a1b2c3d-0000-4000-8000-00000000abcd');
    },
  );
}
