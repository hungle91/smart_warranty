import 'dart:convert';

import '../../../core/db/app_database.dart';
import '../domain/coverage.dart';
import '../domain/dates.dart';
import '../domain/item.dart';
import '../domain/money.dart';
import '../domain/warranty_period.dart';

/// The item a stored row describes, with its encrypted fields already
/// decrypted by the caller.
Item itemFromRow(
  ItemRow row, {
  String? serial,
  String? invoiceNo,
  String? notes,
}) {
  DateTime ms(int v) => DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
  final WarrantyPeriod? warranty = row.warrantyMonths != null
      ? WarrantyMonths(row.warrantyMonths!)
      : row.warrantyEnd != null
      ? WarrantyUntil(fromEpochDay(row.warrantyEnd!))
      : null;
  return Item(
    id: row.id,
    name: row.name,
    categoryId: row.categoryId,
    roomId: row.roomId,
    responsibleMemberId: row.responsibleMemberId,
    brand: row.brand,
    model: row.model,
    serial: serial,
    barcode: row.barcode,
    purchaseDate: row.purchaseDate == null
        ? null
        : fromEpochDay(row.purchaseDate!),
    price: row.priceMinor == null || row.currency == null
        ? null
        : Money(row.priceMinor!, row.currency!),
    retailer: row.retailer,
    invoiceNo: invoiceNo,
    warranty: warranty,
    notes: notes,
    remindersEnabled: row.remindersEnabled,
    reminderOffsetsOverride: row.reminderOffsetsOverride == null
        ? null
        : (jsonDecode(row.reminderOffsetsOverride!) as List).cast<int>(),
    createdAt: ms(row.createdAt),
    updatedAt: ms(row.updatedAt),
    deletedAt: row.deletedAt == null ? null : ms(row.deletedAt!),
    rev: row.rev,
  );
}

/// Null when the row's kind is one this version does not know.
Coverage? coverageFromRow(CoverageRow row) {
  final kind = CoverageKind.fromCode(row.kind);
  if (kind == null) return null;
  return Coverage(
    id: row.id,
    kind: kind,
    label: row.label,
    start: fromEpochDay(row.startDate),
    end: fromEpochDay(row.endDate),
    provider: row.provider,
    cost: row.costMinor == null || row.currency == null
        ? null
        : Money(row.costMinor!, row.currency!),
  );
}
