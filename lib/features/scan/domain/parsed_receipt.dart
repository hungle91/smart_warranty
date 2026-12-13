import 'package:freezed_annotation/freezed_annotation.dart';

part 'parsed_receipt.freezed.dart';

class ParsedField<T> {
  const ParsedField(this.value, this.confidence);

  final T value;
  final double confidence;

  @override
  bool operator ==(Object other) =>
      other is ParsedField<T> &&
      other.value == value &&
      other.confidence == confidence;

  @override
  int get hashCode => Object.hash(value, confidence);

  @override
  String toString() => '$value ($confidence)';
}

/// `total` is in minor units of `currency`, `warranty` in months.
@freezed
abstract class ParsedReceipt with _$ParsedReceipt {
  const ParsedReceipt._();

  const factory ParsedReceipt({
    ParsedField<String>? brand,
    ParsedField<String>? model,
    ParsedField<String>? serial,
    ParsedField<String>? invoiceNo,
    ParsedField<DateTime>? date,
    ParsedField<int>? total,
    ParsedField<String>? currency,
    ParsedField<String>? retailer,
    ParsedField<String>? suggestedName,
    ParsedField<String>? categoryId,
    ParsedField<int>? warranty,
  }) = _ParsedReceipt;

  bool get isEmpty =>
      brand == null &&
      model == null &&
      serial == null &&
      invoiceNo == null &&
      date == null &&
      total == null &&
      retailer == null &&
      suggestedName == null &&
      categoryId == null &&
      warranty == null;
}
