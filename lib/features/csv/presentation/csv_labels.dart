import '../../../app/l10n/app_localizations.dart';
import '../../items/domain/item_validation.dart';
import '../../items/presentation/item_error_text.dart';
import '../domain/csv_fields.dart';
import '../domain/csv_file_picker.dart';
import '../domain/csv_row_parser.dart';

String csvFieldLabel(AppLocalizations l, CsvField f) => switch (f) {
  CsvField.id => l.csvFieldId,
  CsvField.name => l.csvFieldName,
  CsvField.category => l.csvFieldCategory,
  CsvField.room => l.csvFieldRoom,
  CsvField.responsible => l.fieldResponsible,
  CsvField.brand => l.csvFieldBrand,
  CsvField.model => l.csvFieldModel,
  CsvField.serial => l.csvFieldSerial,
  CsvField.barcode => l.csvFieldBarcode,
  CsvField.purchaseDate => l.csvFieldPurchaseDate,
  CsvField.price => l.csvFieldPrice,
  CsvField.currency => l.csvFieldCurrency,
  CsvField.retailer => l.csvFieldRetailer,
  CsvField.invoiceNo => l.csvFieldInvoiceNo,
  CsvField.warrantyMonths => l.csvFieldWarrantyMonths,
  CsvField.warrantyEnd => l.csvFieldWarrantyEnd,
  CsvField.status => l.csvFieldStatus,
  CsvField.notes => l.csvFieldNotes,
};

String csvFileErrorText(AppLocalizations l, CsvFileError e) => switch (e) {
  CsvFileError.tooLarge => l.csvErrTooLarge,
  CsvFileError.unreadable => l.csvErrUnreadable,
  CsvFileError.empty => l.csvErrEmpty,
};

String csvReasonText(AppLocalizations l, Enum reason) => switch (reason) {
  ItemError() => itemErrorText(l, reason),
  CsvRowError.dateInvalid => l.csvRowDateInvalid,
  CsvRowError.priceUnreadable => l.csvRowPriceUnreadable,
  CsvRowError.monthsUnreadable => l.csvRowMonthsUnreadable,
  CsvRowError.categoryNameTooLong => l.csvRowCategoryTooLong,
  CsvRowError.roomNameTooLong => l.csvRowRoomTooLong,
  CsvRowError.memberNameTooLong => l.csvRowMemberTooLong,
  _ => l.errGeneric,
};

String csvErrorRowText(AppLocalizations l, CsvInvalidRow row) => l.csvErrorRow(
  row.row,
  row.reasons.map((r) => csvReasonText(l, r)).join('; '),
);
