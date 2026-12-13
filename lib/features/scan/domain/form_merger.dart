import '../../items/domain/item.dart';
import '../../items/domain/money.dart';
import '../../items/domain/warranty_period.dart';
import 'parsed_receipt.dart';

enum ReceiptField {
  name,
  brand,
  model,
  serial,
  invoiceNo,
  purchaseDate,
  price,
  retailer,
  warranty,
}

class FieldProposal {
  const FieldProposal(this.field, this.current, this.fromReceipt);

  final ReceiptField field;
  final Object? current;
  final Object fromReceipt;
}

class MergeResult {
  const MergeResult(this.merged, this.filled, this.proposals);

  final Item merged;
  final List<ReceiptField> filled;
  final List<FieldProposal> proposals;
}

/// Fills only empty fields. A field the user already filled with a different
/// value becomes a [FieldProposal]; the name is only ever suggested. The
/// warranty is never filled: a misread term sets a wrong reminder date, so it
/// is always a proposal (months as `int`) until the user accepts it.
class FormMerger {
  const FormMerger();

  MergeResult merge(Item current, ParsedReceipt parsed) {
    var merged = current;
    final filled = <ReceiptField>[];
    final proposals = <FieldProposal>[];

    void text(
      ReceiptField field,
      String? existing,
      String? value,
      Item Function(Item, String) apply, {
      bool propose = true,
    }) {
      if (value == null) return;
      if (existing == null || existing.trim().isEmpty) {
        merged = apply(merged, value);
        filled.add(field);
      } else if (propose &&
          existing.trim().toLowerCase() != value.trim().toLowerCase()) {
        proposals.add(FieldProposal(field, existing, value));
      }
    }

    text(
      ReceiptField.name,
      current.name,
      parsed.suggestedName?.value,
      (i, v) => i.copyWith(name: v),
      propose: false,
    );
    text(
      ReceiptField.brand,
      current.brand,
      parsed.brand?.value,
      (i, v) => i.copyWith(brand: v),
    );
    text(
      ReceiptField.model,
      current.model,
      parsed.model?.value,
      (i, v) => i.copyWith(model: v),
    );
    text(
      ReceiptField.serial,
      current.serial,
      parsed.serial?.value,
      (i, v) => i.copyWith(serial: v),
    );
    text(
      ReceiptField.invoiceNo,
      current.invoiceNo,
      parsed.invoiceNo?.value,
      (i, v) => i.copyWith(invoiceNo: v),
    );

    final date = parsed.date?.value;
    if (date != null) {
      final existing = current.purchaseDate;
      if (existing == null) {
        merged = merged.copyWith(purchaseDate: date);
        filled.add(ReceiptField.purchaseDate);
      } else if (existing.year != date.year ||
          existing.month != date.month ||
          existing.day != date.day) {
        proposals.add(FieldProposal(ReceiptField.purchaseDate, existing, date));
      }
    }

    final total = parsed.total?.value;
    final currency = parsed.currency?.value;
    if (total != null && currency != null) {
      final price = Money(total, currency);
      if (current.price == null) {
        merged = merged.copyWith(price: price);
        filled.add(ReceiptField.price);
      } else if (current.price != price) {
        proposals.add(FieldProposal(ReceiptField.price, current.price, price));
      }
    }

    text(
      ReceiptField.retailer,
      current.retailer,
      parsed.retailer?.value,
      (i, v) => i.copyWith(retailer: v),
    );

    final categoryId = parsed.categoryId?.value;
    if (categoryId != null && current.categoryId == null) {
      merged = merged.copyWith(categoryId: categoryId);
    }

    final months = parsed.warranty?.value;
    if (months != null && current.warranty != WarrantyMonths(months)) {
      proposals.add(
        FieldProposal(ReceiptField.warranty, current.warranty, months),
      );
    }

    return MergeResult(merged, filled, proposals);
  }
}
