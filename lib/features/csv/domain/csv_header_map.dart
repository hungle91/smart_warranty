import 'dart:convert';

import 'package:csv/csv.dart';

import '../../../core/utils/money_format.dart' show currencyDigits;
import '../../../core/utils/text_fold.dart';
import 'csv_fields.dart';

const _synonyms = <CsvField, List<String>>{
  CsvField.id: ['id', 'uuid'],
  CsvField.name: [
    'name',
    'item',
    'product',
    'title',
    'tên',
    'tên sản phẩm',
    'sản phẩm',
    'tên đồ',
    'bezeichnung',
    'produkt',
    'artikel',
  ],
  CsvField.category: [
    'category',
    'type',
    'danh mục',
    'loại',
    'nhóm',
    'kategorie',
    'typ',
  ],
  CsvField.room: [
    'room',
    'location',
    'phòng',
    'vị trí',
    'raum',
    'standort',
    'ort',
  ],
  CsvField.brand: [
    'brand',
    'manufacturer',
    'make',
    'hãng',
    'thương hiệu',
    'nhãn hiệu',
    'marke',
    'hersteller',
  ],
  CsvField.model: ['model', 'mẫu', 'kiểu', 'đời', 'modell'],
  CsvField.serial: [
    'serial',
    'serial number',
    'serial no',
    'sn',
    'số serial',
    'số sê-ri',
    'số seri',
    'seri',
    'seriennummer',
    'seriennr',
  ],
  CsvField.barcode: ['barcode', 'ean', 'mã vạch', 'strichcode'],
  CsvField.purchaseDate: [
    'purchase date',
    'date of purchase',
    'bought',
    'date',
    'ngày mua',
    'kaufdatum',
    'gekauft am',
  ],
  CsvField.price: [
    'price',
    'cost',
    'amount',
    'giá',
    'giá tiền',
    'giá mua',
    'preis',
    'kosten',
  ],
  CsvField.currency: ['currency', 'tiền tệ', 'đơn vị tiền', 'währung'],
  CsvField.retailer: [
    'retailer',
    'store',
    'shop',
    'seller',
    'vendor',
    'nơi mua',
    'cửa hàng',
    'nhà bán',
    'händler',
    'geschäft',
    'verkäufer',
  ],
  CsvField.invoiceNo: [
    'invoice no',
    'invoice number',
    'invoice',
    'receipt',
    'số hóa đơn',
    'hóa đơn',
    'rechnungsnummer',
    'rechnungsnr',
    'rechnung',
  ],
  CsvField.warrantyMonths: [
    'warranty months',
    'warranty',
    'months',
    'số tháng bảo hành',
    'bảo hành',
    'thời hạn bảo hành',
    'garantie monate',
    'garantiemonate',
    'garantie',
  ],
  CsvField.warrantyEnd: [
    'warranty end',
    'warranty expiry',
    'warranty until',
    'expires',
    'hạn bảo hành',
    'hết hạn bảo hành',
    'ngày hết hạn',
    'garantieende',
    'garantie bis',
    'garantie ende',
  ],
  CsvField.status: ['status', 'trạng thái', 'zustand'],
  CsvField.notes: [
    'notes',
    'note',
    'comment',
    'comments',
    'ghi chú',
    'notizen',
    'notiz',
    'bemerkung',
    'anmerkung',
  ],
};

String _key(String header) =>
    foldForSearch(header)
        .replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');

final _byKey = {
  for (final e in _synonyms.entries)
    for (final s in e.value) _key(s): e.key,
  for (final f in CsvField.values) _key(f.header): f,
};

final _currencySuffix = RegExp(r'^(.+?)[\s(\[]+([A-Za-z]{3})[)\]]?$');

class CsvMapping {
  const CsvMapping(this.columns, {this.headerCurrency});

  /// Field to column index.
  final Map<CsvField, int> columns;

  /// The currency named in a price header such as `Preis EUR`.
  final String? headerCurrency;
}

class CsvAnalysis {
  const CsvAnalysis({
    required this.headers,
    required this.rows,
    required this.mapping,
    required this.unrecognized,
  });

  final List<String> headers;

  /// Data records. Record `i` is row `i + 2` of the file, header being row 1.
  final List<List<String>> rows;
  final CsvMapping mapping;

  /// Column indexes the dictionary could not place, for manual mapping.
  final List<int> unrecognized;
}

CsvAnalysis analyzeCsv(List<int> bytes) {
  var text = utf8.decode(bytes, allowMalformed: true);
  if (text.startsWith('﻿')) text = text.substring(1);
  final records = [
    for (final r in Csv(skipEmptyLines: false).decode(text))
      [for (final c in r) '$c'],
  ];
  if (records.isEmpty) {
    return const CsvAnalysis(
      headers: [],
      rows: [],
      mapping: CsvMapping({}),
      unrecognized: [],
    );
  }
  final headers = records.first;
  final columns = <CsvField, int>{};
  final unrecognized = <int>[];
  String? headerCurrency;
  for (final (i, header) in headers.indexed) {
    var field = _byKey[_key(header)];
    String? suffix;
    if (field == null) {
      final m = _currencySuffix.firstMatch(header.trim());
      final code = m?.group(2)!.toUpperCase();
      if (m != null &&
          _byKey[_key(m.group(1)!)] == CsvField.price &&
          currencyDigits.containsKey(code)) {
        field = CsvField.price;
        suffix = code;
      }
    }
    if (field == null || columns.containsKey(field)) {
      unrecognized.add(i);
    } else {
      columns[field] = i;
      if (suffix != null) headerCurrency = suffix;
    }
  }
  return CsvAnalysis(
    headers: headers,
    rows: records.sublist(1),
    mapping: CsvMapping(columns, headerCurrency: headerCurrency),
    unrecognized: unrecognized,
  );
}
