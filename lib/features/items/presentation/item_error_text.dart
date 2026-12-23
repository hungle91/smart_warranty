import '../../../app/l10n/app_localizations.dart';
import '../../../core/utils/result.dart';
import '../domain/coverage.dart';
import '../domain/item_repository.dart';
import '../domain/item_validation.dart';

String itemErrorText(AppLocalizations l, ItemError e) => switch (e) {
  ItemError.nameRequired => l.errNameRequired,
  ItemError.nameTooLong => l.errItemNameTooLong,
  ItemError.purchaseInFuture => l.errPurchaseInFuture,
  ItemError.purchaseDateRequiredForMonths => l.errNeedPurchaseDate,
  ItemError.endBeforePurchase => l.errEndBeforePurchase,
  ItemError.priceNegative => l.errPriceNegative,
  ItemError.priceInvalid ||
  ItemError.priceTooLarge ||
  ItemError.currencyInvalid => l.errPriceInvalid,
  ItemError.monthsOutOfRange => l.errMonthsRange,
  ItemError.retailerTooLong ||
  ItemError.brandTooLong ||
  ItemError.modelTooLong ||
  ItemError.serialTooLong ||
  ItemError.barcodeTooLong ||
  ItemError.invoiceNoTooLong ||
  ItemError.notesTooLong => l.errFieldTooLong(itemTextLimits[e]!),
  ItemError.coverageEndBeforeStart => l.errCoverageEndBeforeStart,
  ItemError.tooManyCoverages => l.errTooManyCoverages(maxCoveragesPerItem),
  ItemError.returnWindowDuplicate => l.errReturnWindowDuplicate,
  ItemError.coverageTextTooLong => l.errFieldTooLong(coverageTextLimit),
  ItemError.coverageCostInvalid => l.errPriceInvalid,
};

String saveFailureText(AppLocalizations l, AppFailure f) => switch (f) {
  NotFoundFailure() => l.saveErrNotFound,
  ValidationFailure(message: staleRevisionMessage) => l.saveErrStale,
  CryptoFailure() => l.saveErrCrypto,
  StorageFullFailure() => l.saveErrStorage,
  _ => l.errGeneric,
};
