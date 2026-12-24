import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/money_format.dart';
import '../domain/coverage.dart';
import '../domain/dates.dart';
import '../domain/money.dart';
import '../domain/item.dart';
import '../domain/item_validation.dart';
import '../domain/warranty_period.dart';

part 'item_form_state.freezed.dart';

enum WarrantyMode { months, until }

/// Declaration order is the on-screen order; the first failing field wins.
enum ItemField {
  name,
  category,
  room,
  price,
  retailer,
  invoiceNo,
  purchaseDate,
  warrantyMonths,
  warrantyEnd,
  coverages,
  attachments,
  brand,
  model,
  serial,
  barcode,
  notes,
}

const basicFields = {
  ItemField.name,
  ItemField.purchaseDate,
  ItemField.warrantyMonths,
  ItemField.warrantyEnd,
  ItemField.coverages,
  ItemField.attachments,
};

const detailsFields = {
  ItemField.brand,
  ItemField.model,
  ItemField.serial,
  ItemField.barcode,
  ItemField.notes,
};

/// The add wizard's step (0-based) that shows [field].
int stepOf(ItemField field) => basicFields.contains(field)
    ? 0
    : detailsFields.contains(field)
    ? 2
    : 1;

ItemField fieldOf(ItemError e) => switch (e) {
  ItemError.nameRequired || ItemError.nameTooLong => ItemField.name,
  ItemError.purchaseInFuture ||
  ItemError.purchaseDateRequiredForMonths => ItemField.purchaseDate,
  ItemError.priceNegative ||
  ItemError.currencyInvalid ||
  ItemError.priceTooLarge ||
  ItemError.priceInvalid => ItemField.price,
  ItemError.retailerTooLong => ItemField.retailer,
  ItemError.monthsOutOfRange => ItemField.warrantyMonths,
  ItemError.endBeforePurchase => ItemField.warrantyEnd,
  ItemError.brandTooLong => ItemField.brand,
  ItemError.modelTooLong => ItemField.model,
  ItemError.serialTooLong => ItemField.serial,
  ItemError.barcodeTooLong => ItemField.barcode,
  ItemError.invoiceNoTooLong => ItemField.invoiceNo,
  ItemError.notesTooLong => ItemField.notes,
  ItemError.coverageEndBeforeStart ||
  ItemError.tooManyCoverages ||
  ItemError.returnWindowDuplicate ||
  ItemError.coverageTextTooLong ||
  ItemError.coverageCostInvalid => ItemField.coverages,
};

@freezed
abstract class ItemFormValues with _$ItemFormValues {
  const ItemFormValues._();

  const factory ItemFormValues({
    @Default('') String name,
    String? categoryId,
    String? roomId,
    String? responsibleMemberId,
    DateTime? purchaseDate,
    @Default('') String priceText,
    @Default('VND') String currency,
    @Default('') String retailer,
    @Default(WarrantyMode.months) WarrantyMode mode,
    @Default('') String monthsText,
    DateTime? untilDate,
    @Default(<Coverage>[]) List<Coverage> coverages,
    @Default('') String brand,
    @Default('') String model,
    @Default('') String serial,
    @Default('') String barcode,
    @Default('') String invoiceNo,
    @Default('') String notes,
    @Default(true) bool remindersEnabled,
    List<int>? reminderOffsets,
  }) = _ItemFormValues;

  factory ItemFormValues.fromItem(Item i, String locale, String defaultCur) {
    final price = i.price;
    final w = i.warranty;
    return ItemFormValues(
      name: i.name,
      categoryId: i.categoryId,
      roomId: i.roomId,
      responsibleMemberId: i.responsibleMemberId,
      purchaseDate: i.purchaseDate,
      priceText: price == null
          ? ''
          : formatMinor(price.minor, price.currency, locale),
      currency: price?.currency ?? defaultCur,
      retailer: i.retailer ?? '',
      mode: w is WarrantyUntil ? WarrantyMode.until : WarrantyMode.months,
      monthsText: w is WarrantyMonths ? '${w.months}' : '',
      untilDate: w is WarrantyUntil ? w.end : null,
      coverages: i.coverages,
      brand: i.brand ?? '',
      model: i.model ?? '',
      serial: i.serial ?? '',
      barcode: i.barcode ?? '',
      invoiceNo: i.invoiceNo ?? '',
      notes: i.notes ?? '',
      remindersEnabled: i.remindersEnabled,
      reminderOffsets: i.reminderOffsetsOverride,
    );
  }

  factory ItemFormValues.fromJson(Map<String, Object?> j, String locale) {
    DateTime? day(Object? v) => v == null ? null : fromEpochDay(v as int);
    final currency = j['currency'] as String? ?? 'VND';
    final minor = j['priceMinor'] as int?;
    return ItemFormValues(
      name: j['name'] as String? ?? '',
      categoryId: j['categoryId'] as String?,
      roomId: j['roomId'] as String?,
      responsibleMemberId: j['responsibleMemberId'] as String?,
      purchaseDate: day(j['purchaseDate']),
      priceText: minor == null
          ? j['priceRaw'] as String? ?? ''
          : formatMinor(minor, currency, locale),
      currency: currency,
      retailer: j['retailer'] as String? ?? '',
      mode: j['mode'] == 'until' ? WarrantyMode.until : WarrantyMode.months,
      monthsText: j['monthsText'] as String? ?? '',
      untilDate: day(j['untilDate']),
      coverages: [
        for (final c in j['coverages'] as List? ?? const [])
          ?_coverageFromJson(c as Map<String, Object?>),
      ],
      brand: j['brand'] as String? ?? '',
      model: j['model'] as String? ?? '',
      serial: j['serial'] as String? ?? '',
      barcode: j['barcode'] as String? ?? '',
      invoiceNo: j['invoiceNo'] as String? ?? '',
      notes: j['notes'] as String? ?? '',
      remindersEnabled: j['remindersEnabled'] as bool? ?? true,
      reminderOffsets: (j['reminderOffsets'] as List?)?.cast<int>(),
    );
  }

  /// The price is stored as minor units so a draft survives a locale change.
  Map<String, Object?> toJson(String locale) {
    final minor = parseMinor(priceText, currency, locale);
    return {
      'name': name,
      'categoryId': categoryId,
      'roomId': roomId,
      'responsibleMemberId': responsibleMemberId,
      'purchaseDate': purchaseDate == null ? null : toEpochDay(purchaseDate!),
      'priceMinor': minor,
      if (minor == null && priceText.trim().isNotEmpty) 'priceRaw': priceText,
      'currency': currency,
      'retailer': retailer,
      'mode': mode.name,
      'monthsText': monthsText,
      'untilDate': untilDate == null ? null : toEpochDay(untilDate!),
      'coverages': [for (final c in coverages) _coverageToJson(c)],
      'brand': brand,
      'model': model,
      'serial': serial,
      'barcode': barcode,
      'invoiceNo': invoiceNo,
      'notes': notes,
      'remindersEnabled': remindersEnabled,
      'reminderOffsets': reminderOffsets,
    };
  }
}

Map<String, Object?> _coverageToJson(Coverage c) => {
  'id': c.id,
  'kind': c.kind.code,
  'label': c.label,
  'start': toEpochDay(c.start),
  'end': toEpochDay(c.end),
  'provider': c.provider,
  'costMinor': c.cost?.minor,
  'currency': c.cost?.currency,
};

/// Null for a kind this version does not know.
Coverage? _coverageFromJson(Map<String, Object?> j) {
  final kind = CoverageKind.fromCode(j['kind'] as String? ?? '');
  if (kind == null) return null;
  final minor = j['costMinor'] as int?;
  final currency = j['currency'] as String?;
  return Coverage(
    id: j['id'] as String? ?? '',
    kind: kind,
    label: j['label'] as String?,
    start: fromEpochDay(j['start'] as int),
    end: fromEpochDay(j['end'] as int),
    provider: j['provider'] as String?,
    cost: minor == null || currency == null ? null : Money(minor, currency),
  );
}

@freezed
abstract class ItemFormView with _$ItemFormView {
  const ItemFormView._();

  const factory ItemFormView({
    required ItemFormValues values,
    required ItemFormValues initial,
    @Default(<ItemField>{}) Set<ItemField> touched,
    @Default(false) bool submitted,
    @Default(false) bool saving,
    @Default(false) bool saved,
  }) = _ItemFormView;

  bool get dirty => values != initial;
}
