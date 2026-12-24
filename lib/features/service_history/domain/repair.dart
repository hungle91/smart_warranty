import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/currencies.dart' show maxPriceMinor;
import '../../items/domain/money.dart';

part 'repair.freezed.dart';

/// `service_events.type` of a repair. Stored; never renamed.
const repairEventType = 'REPAIR';

const repairDescriptionMax = 2000;
const repairProviderMax = 120;

/// Bills of one repair. They do not count toward the item's file limit.
const freeRepairBills = 1;
const maxRepairBills = 5;

int repairBillLimit({required bool isPremium}) =>
    isPremium ? maxRepairBills : freeRepairBills;

enum RepairError {
  descriptionEmpty,
  descriptionTooLong,
  providerTooLong,
  dateInFuture,
  costOutOfRange,
  warrantyBeforeRepair,
  tooManyBills,
}

/// A repair of one item: a service event of type [repairEventType].
/// [warrantyEnd] is the last day the repair itself is covered. It is not part
/// of the item's coverage.
@freezed
abstract class Repair with _$Repair {
  const factory Repair({
    required String id,
    required String itemId,
    required DateTime date,
    required String description,
    String? provider,
    Money? cost,
    DateTime? warrantyEnd,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(0) int rev,
  }) = _Repair;
}

/// [today] is a UTC date, like every day in the domain.
List<RepairError> validateRepair(Repair repair, {required DateTime today}) {
  final description = repair.description.trim();
  final cost = repair.cost;
  final warrantyEnd = repair.warrantyEnd;
  return [
    if (description.isEmpty) RepairError.descriptionEmpty,
    if (description.length > repairDescriptionMax)
      RepairError.descriptionTooLong,
    if ((repair.provider?.trim().length ?? 0) > repairProviderMax)
      RepairError.providerTooLong,
    if (repair.date.isAfter(today)) RepairError.dateInFuture,
    if (cost != null && (cost.minor < 0 || cost.minor > maxPriceMinor))
      RepairError.costOutOfRange,
    if (warrantyEnd != null && warrantyEnd.isBefore(repair.date))
      RepairError.warrantyBeforeRepair,
  ];
}
