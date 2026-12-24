import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../attachments/application/attachment_use_cases.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/domain/attachment_repository.dart';
import '../../items/domain/money.dart';
import '../domain/repair.dart';
import '../domain/repair_repository.dart';

/// What the repair form does to a repair (design section 6.17).
class RepairController {
  RepairController({
    required this.repairs,
    required this.attachments,
    required this.addAttachment,
    required this.clock,
    String Function()? newId,
  }) : _newId = newId ?? const Uuid().v4;

  final RepairRepository repairs;
  final AttachmentRepository attachments;
  final AddAttachment addAttachment;
  final Clock clock;
  final String Function() _newId;

  /// Stores what the form holds. Without [repair] this is a new repair of
  /// [itemId].
  Future<Result<Repair>> save({
    Repair? repair,
    required String itemId,
    required DateTime date,
    required String description,
    String? provider,
    Money? cost,
    DateTime? warrantyEnd,
    required DateTime today,
  }) async {
    final now = clock();
    final edited =
        (repair ??
                Repair(
                  id: _newId(),
                  itemId: itemId,
                  date: date,
                  description: description,
                  createdAt: now,
                  updatedAt: now,
                ))
            .copyWith(
              date: date,
              description: description,
              provider: provider,
              cost: cost,
              warrantyEnd: warrantyEnd,
            );
    final errors = validateRepair(edited, today: today);
    if (errors.isNotEmpty) return Err(ValidationFailure('repair', errors));
    return repairs.save(edited);
  }

  /// Deletes the repair and its bills.
  Future<Result<void>> delete(Repair repair) async {
    final deleted = await repairs.softDelete(repair.id);
    if (deleted is Err<void>) return deleted;
    for (final bill in await attachments.watchByEvent(repair.id).first) {
      await attachments.softDelete(bill.id);
    }
    return const Ok(null);
  }

  Future<Result<Attachment>> addBill(
    Repair repair, {
    required Uint8List bytes,
    required String fileName,
    required AttachmentSource source,
    required bool isPremium,
  }) async {
    final held = await attachments.watchByEvent(repair.id).first;
    if (held.length >= repairBillLimit(isPremium: isPremium)) {
      return const Err(
        ValidationFailure('too many bills', [RepairError.tooManyBills]),
      );
    }
    return addAttachment(
      itemId: repair.itemId,
      bytes: bytes,
      fileName: fileName,
      kind: AttachmentKind.serviceBill,
      source: source,
      serviceEventId: repair.id,
    );
  }
}
