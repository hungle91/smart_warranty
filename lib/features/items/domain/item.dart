import 'package:freezed_annotation/freezed_annotation.dart';

import 'dates.dart';
import 'money.dart';
import 'warranty_period.dart';

part 'item.freezed.dart';

@freezed
abstract class Item with _$Item {
  const Item._();

  const factory Item({
    required String id,
    required String name,
    String? categoryId,
    String? roomId,
    String? responsibleMemberId,
    String? brand,
    String? model,
    String? serial,
    String? barcode,
    DateTime? purchaseDate,
    Money? price,
    String? retailer,
    String? invoiceNo,
    WarrantyPeriod? warranty,
    String? notes,
    @Default(true) bool remindersEnabled,
    List<int>? reminderOffsetsOverride,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    @Default(0) int rev,
    @Default(true) bool encryptedFieldsLoaded,
  }) = _Item;

  bool get isNew => id.isEmpty;

  DateTime? get warrantyEnd => switch (warranty) {
    WarrantyUntil(:final end) => end,
    WarrantyMonths(:final months) =>
      purchaseDate == null ? null : plusMonths(purchaseDate!, months),
    null => null,
  };
}
