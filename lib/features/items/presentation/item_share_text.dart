import '../../../app/l10n/app_localizations.dart';
import '../../../core/utils/money_format.dart';
import '../../warranty/domain/remaining_time.dart';
import '../../warranty/domain/warranty_status.dart';
import '../../warranty/presentation/remaining_text.dart';
import '../domain/item.dart';

/// Serial number, invoice number and notes are deliberately left out.
String itemShareText(
  AppLocalizations l,
  Item item, {
  required String locale,
  required DateTime today,
  required int expiringSoonDays,
}) {
  final info = warrantyInfoOf(
    item.warrantyEnd,
    today,
    expiringSoonDays: expiringSoonDays,
  );
  final product = [
    item.brand,
    item.model,
  ].where((s) => s != null && s.isNotEmpty).join(' · ');
  final purchase = item.purchaseDate;
  final price = item.price;
  final retailer = item.retailer;
  final end = info.end;
  return [
    item.name,
    if (product.isNotEmpty) product,
    if (purchase != null)
      '${l.fieldPurchaseDate}: ${formatDate(purchase, locale)}',
    if (price != null)
      '${l.fieldPrice}: ${formatPrice(price.minor, price.currency, locale)}',
    if (retailer != null && retailer.isNotEmpty)
      '${l.fieldRetailer}: $retailer',
    if (end != null) l.warrantyExpires(formatDate(end, locale)),
    remainingText(l, remainingTimeOf(info)),
  ].join('\n');
}
