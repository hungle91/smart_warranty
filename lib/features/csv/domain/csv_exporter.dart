import 'dart:math';

import 'package:csv/csv.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/money_format.dart' show currencyDigits;
import '../../items/domain/dates.dart';
import '../../items/domain/item.dart';
import '../../items/domain/money.dart';
import '../../items/domain/warranty_period.dart';
import '../../warranty/domain/warranty_status.dart';
import 'csv_fields.dart';

/// A semicolon where the decimal mark is a comma, so spreadsheets in those
/// locales split the columns.
String defaultCsvDelimiter(String locale) =>
    NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP == ',' ? ';' : ',';

class CsvExporter {
  const CsvExporter();

  String export(
    List<Item> items, {
    required Map<String, String> categoryNames,
    required Map<String, String> roomNames,
    required Map<String, String> memberNames,
    required DateTime today,
    int expiringSoonDays = defaultExpiringSoonDays,
    String delimiter = ',',
  }) {
    final rows = <List<String>>[
      [for (final f in CsvField.values) f.header],
      for (final item in items)
        _row(
          item,
          categoryNames,
          roomNames,
          memberNames,
          today,
          expiringSoonDays,
        ),
    ];
    return Csv(fieldDelimiter: delimiter, addBom: true).encode(rows);
  }

  List<String> _row(
    Item item,
    Map<String, String> categoryNames,
    Map<String, String> roomNames,
    Map<String, String> memberNames,
    DateTime today,
    int expiringSoonDays,
  ) {
    final end = item.warrantyEnd;
    final price = item.price;
    String text(String? v) => guardFormula(v ?? '');
    return [
      for (final f in CsvField.values)
        switch (f) {
          CsvField.id => text(item.id),
          CsvField.name => text(item.name),
          CsvField.category => text(categoryNames[item.categoryId]),
          CsvField.room => text(roomNames[item.roomId]),
          CsvField.responsible => text(memberNames[item.responsibleMemberId]),
          CsvField.brand => text(item.brand),
          CsvField.model => text(item.model),
          CsvField.serial => text(item.serial),
          CsvField.barcode => text(item.barcode),
          CsvField.purchaseDate => _isoDate(item.purchaseDate),
          CsvField.price => price == null ? '' : _major(price),
          CsvField.currency => text(price?.currency),
          CsvField.retailer => text(item.retailer),
          CsvField.invoiceNo => text(item.invoiceNo),
          CsvField.warrantyMonths => switch (item.warranty) {
            WarrantyMonths(:final months) => '$months',
            _ => '',
          },
          CsvField.warrantyEnd => _isoDate(end),
          CsvField.status => warrantyInfoOf(
            item.coverageEnd,
            today,
            expiringSoonDays: expiringSoonDays,
          ).status.name,
          CsvField.notes => text(item.notes),
        },
    ];
  }
}

String _isoDate(DateTime? d) {
  if (d == null) return '';
  final day = dateOnly(d);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${day.year.toString().padLeft(4, '0')}-${two(day.month)}-${two(day.day)}';
}

String _major(Money price) {
  final digits = currencyDigits[price.currency] ?? 2;
  final abs = price.minor.abs();
  final sign = price.minor < 0 ? '-' : '';
  if (digits == 0) return '$sign$abs';
  final scale = pow(10, digits).toInt();
  return '$sign${abs ~/ scale}.${(abs % scale).toString().padLeft(digits, '0')}';
}
