import 'dart:math';

import '../../../core/utils/ids.dart';
import '../../../core/utils/money_format.dart'
    show currencyDigits, maxPriceMinor;
import '../../household/domain/household_member.dart';
import '../../items/domain/item.dart';
import '../../items/domain/item_validation.dart';
import '../../items/domain/money.dart';
import '../../items/domain/warranty_period.dart';
import '../../taxonomy/domain/classifier.dart';
import 'csv_fields.dart';
import 'csv_header_map.dart';

enum CsvRowError {
  dateInvalid,
  priceUnreadable,
  monthsUnreadable,
  categoryNameTooLong,
  roomNameTooLong,
  memberNameTooLong,
}

sealed class CsvRowOutcome {
  const CsvRowOutcome();
}

/// An item to add, still waiting for its id, category, room and member.
class CsvDraft extends CsvRowOutcome {
  const CsvDraft({
    required this.item,
    this.id,
    this.categoryName,
    this.roomName,
    this.memberName,
  });

  final Item item;
  final String? id;
  final String? categoryName;
  final String? roomName;
  final String? memberName;
}

class CsvInvalidRow extends CsvRowOutcome {
  const CsvInvalidRow(this.row, this.reasons);

  /// 1-based row of the file; the header is row 1.
  final int row;

  /// [ItemError] and [CsvRowError] values.
  final List<Enum> reasons;
}

typedef ParsedCsvRows = ({
  List<CsvInvalidRow> invalid,
  List<({CsvDraft draft, String? id})> drafts,
});

/// Record `i` of [rows] is row `i + 2` of the file. Touches no state, so the
/// import can run it in an isolate.
ParsedCsvRows parseCsvRows(
  List<List<String>> rows,
  CsvMapping mapping, {
  required String fallbackCurrency,
  required DateTime today,
}) {
  final invalid = <CsvInvalidRow>[];
  final drafts = <({CsvDraft draft, String? id})>[];
  for (final (i, cells) in rows.indexed) {
    final outcome = parseCsvRow(
      cells,
      i + 2,
      mapping,
      fallbackCurrency: fallbackCurrency,
      today: today,
    );
    switch (outcome) {
      case null:
        break;
      case CsvInvalidRow():
        invalid.add(outcome);
      case CsvDraft(:final id):
        final usable = id != null && isUuid(id) ? id.toLowerCase() : null;
        drafts.add((draft: outcome, id: usable));
    }
  }
  return (invalid: invalid, drafts: drafts);
}

/// Null for a row with no content at all.
CsvRowOutcome? parseCsvRow(
  List<String> cells,
  int row,
  CsvMapping mapping, {
  required String fallbackCurrency,
  required DateTime today,
}) {
  if (cells.every((c) => c.trim().isEmpty)) return null;

  String? raw(CsvField f) {
    final i = mapping.columns[f];
    if (i == null || i >= cells.length) return null;
    final v = cells[i].trim();
    return v.isEmpty ? null : v;
  }

  String? text(CsvField f) {
    final v = raw(f);
    return v == null ? null : unguardFormula(v);
  }

  final errors = <CsvRowError>[];

  DateTime? date(CsvField f) {
    final v = raw(f);
    if (v == null) return null;
    final parsed = _parseDate(v);
    if (parsed == null) errors.add(CsvRowError.dateInvalid);
    return parsed;
  }

  final purchase = date(CsvField.purchaseDate);
  final end = date(CsvField.warrantyEnd);

  int? months;
  final monthsText = raw(CsvField.warrantyMonths);
  if (monthsText != null) {
    months = int.tryParse(monthsText);
    if (months == null) errors.add(CsvRowError.monthsUnreadable);
  }

  Money? price;
  final priceText = raw(CsvField.price);
  if (priceText != null) {
    final currency =
        (raw(CsvField.currency) ?? mapping.headerCurrency ?? fallbackCurrency)
            .toUpperCase();
    final minor = _parseMinor(priceText, currencyDigits[currency] ?? 2);
    if (minor == null) {
      errors.add(CsvRowError.priceUnreadable);
    } else {
      price = Money(minor, currency);
    }
  }

  final category = text(CsvField.category);
  if ((category?.length ?? 0) > classifierNameMaxLength) {
    errors.add(CsvRowError.categoryNameTooLong);
  }
  final room = text(CsvField.room);
  if ((room?.length ?? 0) > classifierNameMaxLength) {
    errors.add(CsvRowError.roomNameTooLong);
  }

  final member = text(CsvField.responsible);
  if ((member?.length ?? 0) > memberNameMaxLength) {
    errors.add(CsvRowError.memberNameTooLong);
  }

  final item = Item(
    id: '',
    name: text(CsvField.name) ?? '',
    brand: text(CsvField.brand),
    model: text(CsvField.model),
    serial: text(CsvField.serial),
    barcode: text(CsvField.barcode),
    purchaseDate: purchase,
    price: price,
    retailer: text(CsvField.retailer),
    invoiceNo: text(CsvField.invoiceNo),
    warranty: months != null && (purchase != null || end == null)
        ? WarrantyMonths(months)
        : end != null
        ? WarrantyUntil(end)
        : null,
    notes: text(CsvField.notes),
  );
  final reasons = <Enum>[...validateItem(item, today), ...errors];
  if (reasons.isNotEmpty) return CsvInvalidRow(row, reasons);
  return CsvDraft(
    item: item,
    id: text(CsvField.id),
    categoryName: category,
    roomName: room,
    memberName: member,
  );
}

final _isoPattern = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})(?:[T ].*)?$');
final _dayFirst = RegExp(r'^(\d{1,2})[./](\d{1,2})[./](\d{4})$');

DateTime? _parseDate(String text) {
  int y, m, d;
  final iso = _isoPattern.firstMatch(text);
  if (iso != null) {
    (y, m, d) = (
      int.parse(iso.group(1)!),
      int.parse(iso.group(2)!),
      int.parse(iso.group(3)!),
    );
  } else {
    final dayFirst = _dayFirst.firstMatch(text);
    if (dayFirst == null) return null;
    (d, m, y) = (
      int.parse(dayFirst.group(1)!),
      int.parse(dayFirst.group(2)!),
      int.parse(dayFirst.group(3)!),
    );
  }
  final date = DateTime.utc(y, m, d);
  return date.year == y && date.month == m && date.day == d ? date : null;
}

/// The last `.` or `,` is the decimal mark when it appears once and at most
/// two digits (the currency's own count if larger) follow it; any other
/// separator groups thousands.
int? _parseMinor(String text, int digits) {
  final cleaned = text.replaceAll(RegExp(r'[^0-9.,\-]'), '');
  final negative = cleaned.startsWith('-');
  final body = cleaned.replaceAll('-', '');
  if (body.isEmpty || RegExp(r'^[.,]*$').hasMatch(body)) return null;

  final last = body.lastIndexOf(RegExp(r'[.,]'));
  var whole = body;
  var fraction = '';
  if (last >= 0) {
    final after = body.length - last - 1;
    final mark = body[last];
    final repeated = mark.allMatches(body).length > 1;
    if (after >= 1 && after <= (digits > 2 ? digits : 2) && !repeated) {
      whole = body.substring(0, last);
      fraction = body.substring(last + 1);
    }
  }
  whole = whole.replaceAll(RegExp(r'[.,]'), '');
  final wholeValue = whole.isEmpty ? 0 : int.tryParse(whole);
  if (wholeValue == null || wholeValue > maxPriceMinor) return null;

  final scale = pow(10, digits).toInt();
  final padded = fraction.padRight(digits + 1, '0');
  var minor = wholeValue * scale;
  if (digits > 0) minor += int.parse(padded.substring(0, digits));
  if (padded.codeUnitAt(digits) >= 0x35) minor += 1;
  return negative ? -minor : minor;
}
