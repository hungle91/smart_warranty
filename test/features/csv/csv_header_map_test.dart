import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/csv/domain/csv_fields.dart';
import 'package:smart_warranty/features/csv/domain/csv_header_map.dart';

CsvAnalysis _analyze(String text) => analyzeCsv(utf8.encode(text));

void main() {
  _headersMapTests();
  test('maps the app_03 German headers and reads the price currency', () {
    final a = _analyze(
      'Name;Kategorie;Kaufdatum;Preis EUR;Seriennummer;Foo\n'
      'TV;Elektro;01.02.2024;499,00;SN1;x',
    );
    expect(a.mapping.columns, {
      CsvField.name: 0,
      CsvField.category: 1,
      CsvField.purchaseDate: 2,
      CsvField.price: 3,
      CsvField.serial: 4,
    });
    expect(a.mapping.headerCurrency, 'EUR');
    expect(a.unrecognized, [5]);
    expect(a.rows, [
      ['TV', 'Elektro', '01.02.2024', '499,00', 'SN1', 'x'],
    ]);
  });

  test('maps Vietnamese headers with or without accents', () {
    final a = _analyze('Tên,Danh mục,Phòng,Ngày mua,Giá,Ghi chu\na,b,c,d,e,f');
    expect(a.mapping.columns.keys, {
      CsvField.name,
      CsvField.category,
      CsvField.room,
      CsvField.purchaseDate,
      CsvField.price,
      CsvField.notes,
    });
    expect(a.unrecognized, isEmpty);
  });

  test('maps English headers and keeps the first of two matching columns', () {
    final a = _analyze('Product,Brand,Serial Number,Price,Cost\na,b,c,d,e');
    expect(a.mapping.columns[CsvField.name], 0);
    expect(a.mapping.columns[CsvField.price], 3);
    expect(a.unrecognized, [4]);
  });

  test('detects the semicolon delimiter after a BOM', () {
    final a = analyzeCsv([
      0xEF,
      0xBB,
      0xBF,
      ...utf8.encode('name;price\nTV;5'),
    ]);
    expect(a.headers, ['name', 'price']);
    expect(a.mapping.columns, {CsvField.name: 0, CsvField.price: 1});
  });

  group('encodings', () {
    const sample = 'name;price\nKühlschrank Größe;5 €';

    void expectSample(CsvAnalysis a) {
      expect(a.headers, ['name', 'price']);
      expect(a.rows.single, ['Kühlschrank Größe', '5 €']);
      expect(a.mapping.columns, {CsvField.name: 0, CsvField.price: 1});
    }

    test('UTF-16 little endian with a BOM', () {
      expectSample(
        analyzeCsv([
          0xFF,
          0xFE,
          for (final u in sample.codeUnits) ...[u & 255, u >> 8],
        ]),
      );
    });

    test('UTF-16 big endian with a BOM', () {
      expectSample(
        analyzeCsv([
          0xFE,
          0xFF,
          for (final u in sample.codeUnits) ...[u >> 8, u & 255],
        ]),
      );
    });

    test('Windows-1252 when the bytes are not valid UTF-8', () {
      final bytes = [for (final u in sample.codeUnits) u == 0x20AC ? 0x80 : u];
      expectSample(analyzeCsv(bytes));
    });
  });

  test('keeps blank rows so numbering matches the file', () {
    final a = _analyze('name,notes\r\n"a\nb",x\r\n\r\nc,d');
    expect(a.rows, [
      ['a\nb', 'x'],
      [''],
      ['c', 'd'],
    ]);
  });
}

void _headersMapTests() {
  test('main columns of the other app languages map to their field', () {
    const price = {
      'es': 'Precio',
      'fr': 'Prix',
      'it': 'Prezzo',
      'pt': 'Preço',
      'nl': 'Prijs',
      'pl': 'Cena',
      'tr': 'Fiyat',
      'ru': 'Цена',
      'id': 'Harga',
      'ms': 'Harga',
      'ja': '価格',
      'ko': '가격',
      'zh': '价格',
      'zh_TW': '價格',
      'th': 'ราคา',
      'ar': 'السعر',
      'hi': 'कीमत',
    };
    price.forEach((tag, header) {
      final a = analyzeCsv(utf8.encode('$header\n1'));
      expect(a.mapping.columns[CsvField.price], 0, reason: tag);
    });
  });

  test('short ambiguous words are not mapped', () {
    final a = analyzeCsv(utf8.encode('AD;Nom;Nota\nx;y;z'));
    expect(a.mapping.columns, isEmpty);
  });
}
