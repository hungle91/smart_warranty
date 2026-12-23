import '../../../core/utils/currencies.dart' show maxPriceMinor;
import 'coverage.dart';
import 'dates.dart';
import 'item.dart';
import 'money.dart';
import 'warranty_period.dart';

enum ItemError {
  nameRequired,
  nameTooLong,
  purchaseInFuture,
  endBeforePurchase,
  priceNegative,
  priceTooLarge,
  currencyInvalid,
  monthsOutOfRange,
  purchaseDateRequiredForMonths,
  priceInvalid,
  retailerTooLong,
  brandTooLong,
  modelTooLong,
  serialTooLong,
  barcodeTooLong,
  invoiceNoTooLong,
  notesTooLong,
  coverageEndBeforeStart,
  tooManyCoverages,
  returnWindowDuplicate,
  coverageTextTooLong,
  coverageCostInvalid,
}

const itemTextLimits = {
  ItemError.retailerTooLong: 120,
  ItemError.brandTooLong: 80,
  ItemError.modelTooLong: 80,
  ItemError.serialTooLong: 64,
  ItemError.barcodeTooLong: 64,
  ItemError.invoiceNoTooLong: 64,
  ItemError.notesTooLong: 2000,
};

final _currencyCode = RegExp(r'^[A-Z]{3}$');

List<ItemError> validateItem(Item item, DateTime today) {
  final errors = <ItemError>[];
  final name = item.name.trim();
  if (name.isEmpty) errors.add(ItemError.nameRequired);
  if (name.length > 160) errors.add(ItemError.nameTooLong);

  final purchase = item.purchaseDate;
  if (purchase != null && dateOnly(purchase).isAfter(dateOnly(today))) {
    errors.add(ItemError.purchaseInFuture);
  }

  void limit(String? value, ItemError error) {
    if ((value?.trim().length ?? 0) > itemTextLimits[error]!) errors.add(error);
  }

  limit(item.retailer, ItemError.retailerTooLong);
  limit(item.brand, ItemError.brandTooLong);
  limit(item.model, ItemError.modelTooLong);
  limit(item.serial, ItemError.serialTooLong);
  limit(item.barcode, ItemError.barcodeTooLong);
  limit(item.invoiceNo, ItemError.invoiceNoTooLong);
  limit(item.notes, ItemError.notesTooLong);

  final price = item.price;
  if (price != null) {
    if (price.minor < 0) errors.add(ItemError.priceNegative);
    if (price.minor > maxPriceMinor) errors.add(ItemError.priceTooLarge);
    if (!_currencyCode.hasMatch(price.currency)) {
      errors.add(ItemError.currencyInvalid);
    }
  }

  switch (item.warranty) {
    case WarrantyMonths(:final months):
      if (months < 0 || months > 600) errors.add(ItemError.monthsOutOfRange);
      if (purchase == null) errors.add(ItemError.purchaseDateRequiredForMonths);
    case WarrantyUntil(:final end):
      if (purchase != null && dateOnly(end).isBefore(dateOnly(purchase))) {
        errors.add(ItemError.endBeforePurchase);
      }
    case null:
  }

  final coverages = item.coverages;
  bool any(bool Function(Coverage) test) => coverages.any(test);
  if (any((c) => dateOnly(c.end).isBefore(dateOnly(c.start)))) {
    errors.add(ItemError.coverageEndBeforeStart);
  }
  if (coverages.length > maxCoveragesPerItem) {
    errors.add(ItemError.tooManyCoverages);
  }
  if (coverages.where((c) => c.kind == CoverageKind.returnWindow).length > 1) {
    errors.add(ItemError.returnWindowDuplicate);
  }
  bool tooLong(String? text) => (text?.trim().length ?? 0) > coverageTextLimit;
  if (any((c) => tooLong(c.label) || tooLong(c.provider))) {
    errors.add(ItemError.coverageTextTooLong);
  }
  bool badCost(Money? cost) =>
      cost != null &&
      (cost.minor < 0 ||
          cost.minor > maxPriceMinor ||
          !_currencyCode.hasMatch(cost.currency));
  if (any((c) => badCost(c.cost))) errors.add(ItemError.coverageCostInvalid);
  return errors;
}
