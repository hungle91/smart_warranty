import 'brand_catalog.dart';
import 'parsed_receipt.dart';
import 'receipt_dates.dart';
import 'receipt_doc.dart';
import 'receipt_label.dart';
import 'receipt_names.dart';
import 'receipt_rules.dart';
import 'receipt_tokens.dart';
import 'receipt_total.dart';
import 'receipt_warranty.dart';

class ReceiptParser {
  ReceiptParser({required this.rules, required this.brands}) {
    resolveReceiptRules(rules, 'en');
  }

  final Map<String, ReceiptRules> rules;
  final BrandCatalog brands;

  /// [lines] are in reading order. [fallbackCurrency] is used for a total that
  /// shows no currency of its own.
  ParsedReceipt parse({
    required List<String> lines,
    required String locale,
    required DateTime today,
    required String fallbackCurrency,
  }) {
    final r = resolveReceiptRules(rules, locale);
    final d = ReceiptDoc(lines, r);
    final total = parseTotal(d, fallbackCurrency);
    final brand = parseBrand(d, brands);
    final matched = matchCategory(d);
    final category = matched == null ? null : ParsedField(matched.label, 0.6);
    final categoryId = matched?.categoryId;
    return ParsedReceipt(
      brand: brand,
      model: parseToken(d, r.modelLabels, needDigit: false),
      serial: parseToken(d, r.serialLabels, needDigit: true),
      invoiceNo: parseToken(d, r.invoiceLabels, needDigit: true),
      date: parseDate(d, today),
      total: total?.total,
      currency: total?.currency,
      retailer: parseRetailer(d),
      suggestedName: suggestName(brand, category),
      categoryId: categoryId == null ? null : ParsedField(categoryId, 0.6),
      warranty: parseWarranty(d),
    );
  }

  /// Reads the rating plate of a device: only brand, model and serial. The
  /// date on it is when the device was made, so it is never a purchase date.
  ParsedReceipt parseLabel({
    required List<String> lines,
    required String locale,
  }) {
    final d = ReceiptDoc(lines, resolveReceiptRules(rules, locale));
    final (:model, :serial) = parseLabelCodes(d);
    return ParsedReceipt(
      brand: parseBrand(d, brands),
      model: model == null ? null : ParsedField(model, 0.9),
      serial: serial == null ? null : ParsedField(serial, 0.9),
    );
  }
}
