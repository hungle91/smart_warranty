import 'dates.dart';
import 'item.dart';
import 'warranty_period.dart';

enum ItemError {
  nameRequired,
  nameTooLong,
  purchaseInFuture,
  endBeforePurchase,
  priceNegative,
  currencyInvalid,
  monthsOutOfRange,
  purchaseDateRequiredForMonths,
}

List<ItemError> validateItem(Item item, DateTime today) {
  final errors = <ItemError>[];
  final name = item.name.trim();
  if (name.isEmpty) errors.add(ItemError.nameRequired);
  if (name.length > 160) errors.add(ItemError.nameTooLong);

  final purchase = item.purchaseDate;
  if (purchase != null && dateOnly(purchase).isAfter(dateOnly(today))) {
    errors.add(ItemError.purchaseInFuture);
  }

  final price = item.price;
  if (price != null) {
    if (price.minor < 0) errors.add(ItemError.priceNegative);
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(price.currency)) {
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
  return errors;
}
