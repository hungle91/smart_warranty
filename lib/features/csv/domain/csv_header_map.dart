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
    'danh mục',
    'loại',
    'nhóm',
    'kategorie',
    'typ',
  ],
  CsvField.room: ['room', 'location', 'phòng', 'vị trí', 'raum', 'standort'],
  CsvField.responsible: [
    'responsible',
    'owner',
    'người phụ trách',
    'phụ trách',
    'verantwortlich',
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
    'số hóa đơn',
    'hóa đơn',
    'rechnungsnummer',
    'rechnungsnr',
    'rechnung',
  ],
  CsvField.warrantyMonths: [
    'warranty months',
    'warranty',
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

/// Main column names in the other app languages, so a spreadsheet written in
/// one of them still maps without manual work.
const _moreSynonyms = <CsvField, List<String>>{
  CsvField.name: [
    'nombre',
    'artículo',
    'producto',
    'article',
    'produit',
    'nome',
    'prodotto',
    'oggetto',
    'naam',
    'nazwa',
    'przedmiot',
    'ürün',
    'eşya',
    'название',
    'наименование',
    'товар',
    'nama',
    'barang',
    'produk',
    '名称',
    '名稱',
    '物品',
    '商品',
    '品名',
    'アイテム',
    '이름',
    '물품',
    'ชื่อ',
    'ชื่อสินค้า',
    'الاسم',
    'اسم',
    'नाम',
    'सामान',
  ],
  CsvField.category: [
    'categoría',
    'categorie',
    'catégorie',
    'categoria',
    'kategoria',
    'kategori',
    'категория',
    'kategorija',
    '分类',
    '分類',
    'カテゴリ',
    '카테고리',
    'หมวดหมู่',
    'الفئة',
    'فئة',
    'श्रेणी',
  ],
  CsvField.room: [
    'habitación',
    'pièce',
    'cômodo',
    'stanza',
    'kamer',
    'pokój',
    'oda',
    'комната',
    'ruangan',
    'bilik',
    '房间',
    '房間',
    '部屋',
    '방',
    'ห้อง',
    'غرفة',
    'कमरा',
  ],
  CsvField.price: [
    'precio',
    'prix',
    'preço',
    'prezzo',
    'prijs',
    'cena',
    'fiyat',
    'цена',
    'harga',
    '价格',
    '價格',
    '価格',
    '가격',
    'ราคา',
    'السعر',
    'कीमत',
  ],
  CsvField.purchaseDate: [
    'fecha de compra',
    "date d'achat",
    'data de compra',
    'data di acquisto',
    'aankoopdatum',
    'data zakupu',
    'satın alma tarihi',
    'дата покупки',
    'tanggal pembelian',
    'tarikh pembelian',
    '购买日期',
    '購買日期',
    '購入日',
    '구매일',
    'วันที่ซื้อ',
    'تاريخ الشراء',
    'खरीद की तारीख',
  ],
  CsvField.warrantyMonths: [
    'garantía',
    'garantie',
    'garantia',
    'garanzia',
    'gwarancja',
    'garanti',
    'гарантия',
    'garansi',
    'waranti',
    '保修',
    '保固',
    '保証',
    '보증',
    'ประกัน',
    'الضمان',
    'वारंटी',
  ],
  CsvField.notes: [
    'notas',
    'remarques',
    'appunti',
    'notities',
    'notatki',
    'notlar',
    'заметки',
    'catatan',
    '备注',
    '備註',
    'メモ',
    '메모',
    'หมายเหตุ',
    'ملاحظات',
    'नोट्स',
  ],
};

String _headerKey(String header) =>
    foldForSearch(header)
        .replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');

final _byKey = {
  for (final e in _synonyms.entries)
    for (final s in e.value) _headerKey(s): e.key,
  for (final e in _moreSynonyms.entries)
    for (final s in e.value) _headerKey(s): e.key,
  for (final f in CsvField.values) _headerKey(f.header): f,
};

final _currencySuffix = RegExp(r'^(.+?)[\s(\[]+([A-Za-z]{3})[)\]]?$');

class CsvMapping {
  const CsvMapping(this.columns, {this.headerCurrency});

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

const _cp1252High = [
  0x20AC, 0x81, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021, //
  0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0x8D, 0x017D, 0x8F, //
  0x90, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014, //
  0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0x9D, 0x017E, 0x0178, //
];

String _utf16(List<int> bytes, int start, {required bool bigEndian}) {
  final units = <int>[];
  for (var i = start; i + 1 < bytes.length; i += 2) {
    units.add(
      bigEndian ? bytes[i] << 8 | bytes[i + 1] : bytes[i + 1] << 8 | bytes[i],
    );
  }
  return String.fromCharCodes(units);
}

/// UTF-8 (BOM or not), UTF-16 with a BOM (Excel "Unicode Text"), and
/// Windows-1252 when the bytes are not valid UTF-8 (Excel "CSV").
String decodeCsvBytes(List<int> bytes) {
  if (bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE) {
    return _utf16(bytes, 2, bigEndian: false);
  }
  if (bytes.length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF) {
    return _utf16(bytes, 2, bigEndian: true);
  }
  String text;
  try {
    text = utf8.decode(bytes);
  } on FormatException {
    text = String.fromCharCodes([
      for (final b in bytes) b >= 0x80 && b < 0xA0 ? _cp1252High[b - 0x80] : b,
    ]);
  }
  return text.startsWith('﻿') ? text.substring(1) : text;
}

CsvAnalysis analyzeCsv(List<int> bytes) {
  final text = decodeCsvBytes(bytes);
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
    var field = _byKey[_headerKey(header)];
    String? suffix;
    if (field == null) {
      final m = _currencySuffix.firstMatch(header.trim());
      final code = m?.group(2)!.toUpperCase();
      if (m != null &&
          _byKey[_headerKey(m.group(1)!)] == CsvField.price &&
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
