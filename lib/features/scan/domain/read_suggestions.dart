import '../../items/domain/item.dart';
import '../../items/domain/money.dart';
import '../../items/domain/warranty_period.dart';
import 'form_merger.dart';
import 'parsed_receipt.dart';

/// Something read for an item that exists already. The user confirms it
/// before it is used.
class ReadSuggestion {
  const ReadSuggestion(
    this.field,
    this.value, {
    this.current,
    required this.selected,
  });

  final ReceiptField field;

  /// `String`, [DateTime], [Money], or the warranty in months.
  final Object value;

  /// What the item holds now; null when the field is empty.
  final Object? current;

  /// Whether it starts ticked.
  final bool selected;
}

/// What [parsed] adds to or changes in [current]. Only empty fields start
/// ticked. The price never does: the total of a receipt may cover several
/// items (#275). The name and category are guesses, so they are left out.
List<ReadSuggestion> suggestionsFor(Item current, ParsedReceipt parsed) {
  final merge = const FormMerger().merge(current, parsed);
  final m = merge.merged;
  Object? valueOf(ReceiptField field) => switch (field) {
    ReceiptField.brand => m.brand,
    ReceiptField.model => m.model,
    ReceiptField.serial => m.serial,
    ReceiptField.invoiceNo => m.invoiceNo,
    ReceiptField.purchaseDate => m.purchaseDate,
    ReceiptField.price => m.price,
    ReceiptField.retailer => m.retailer,
    ReceiptField.name || ReceiptField.warranty => null,
  };
  return [
    for (final field in merge.filled)
      if (valueOf(field) case final value?)
        ReadSuggestion(field, value, selected: field != ReceiptField.price),
    for (final p in merge.proposals)
      ReadSuggestion(
        p.field,
        p.fromReceipt,
        current: p.current,
        selected: false,
      ),
  ]..sort((a, b) => a.field.index.compareTo(b.field.index));
}

/// Whether [parsed] holds anything [suggestionsFor] could offer.
bool hasReadableFields(ParsedReceipt parsed) =>
    suggestionsFor(const Item(id: '', name: ''), parsed).isNotEmpty;

Item withReadValues(Item item, Map<ReceiptField, Object> values) {
  var out = item;
  for (final MapEntry(key: field, :value) in values.entries) {
    out = switch (field) {
      ReceiptField.name => out.copyWith(name: value as String),
      ReceiptField.brand => out.copyWith(brand: value as String),
      ReceiptField.model => out.copyWith(model: value as String),
      ReceiptField.serial => out.copyWith(serial: value as String),
      ReceiptField.invoiceNo => out.copyWith(invoiceNo: value as String),
      ReceiptField.purchaseDate => out.copyWith(
        purchaseDate: value as DateTime,
      ),
      ReceiptField.price => out.copyWith(price: value as Money),
      ReceiptField.retailer => out.copyWith(retailer: value as String),
      ReceiptField.warranty => out.copyWith(
        warranty: WarrantyMonths(value as int),
      ),
    };
  }
  return out;
}
