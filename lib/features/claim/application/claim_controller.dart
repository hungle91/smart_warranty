import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../attachments/application/attachment_use_cases.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/domain/attachment_repository.dart';
import '../../items/domain/dates.dart';
import '../../reminders/application/reminder_controller.dart';
import '../../reminders/domain/notification_ports.dart';
import '../../service_history/domain/claim.dart';
import '../../service_history/domain/claim_repository.dart';

/// The follow-up reminder to create when a claim is sent.
class FollowUp {
  const FollowUp({
    required this.title,
    required this.day,
    required this.timeOfDay,
  });

  final String title;
  final DateTime day;
  final int timeOfDay;
}

/// What it takes to open a closed claim again right after closing it.
class ClaimUndo {
  const ClaimUndo(this.previous, {required this.writtenAt, this.reminder});

  final Claim previous;

  /// The `updatedAt` the close wrote; a different one means the claim changed
  /// since and Undo would overwrite that.
  final DateTime writtenAt;
  final ReminderUndo? reminder;
}

/// What the "Something broke?" page does to a claim (design section 6.16).
class ClaimController {
  ClaimController({
    required this.claims,
    required this.attachments,
    required this.addAttachment,
    required this.reminders,
    required this.reminderStore,
    required this.clock,
    String Function()? newId,
  }) : _newId = newId ?? const Uuid().v4;

  final ClaimRepository claims;
  final AttachmentRepository attachments;
  final AddAttachment addAttachment;
  final ReminderController reminders;
  final ReminderStore reminderStore;
  final Clock clock;
  final String Function() _newId;

  /// Saves the fault text. Without [claim] this starts the item's draft, so
  /// the text survives the app being closed during a call to the hotline.
  Future<Result<Claim>> saveDescription({
    Claim? claim,
    required String itemId,
    required String description,
  }) async {
    final now = clock();
    final described = describeClaim(
      claim ??
          Claim(
            id: _newId(),
            itemId: itemId,
            date: dateOnly(now),
            createdAt: now,
            updatedAt: now,
          ),
      description,
    );
    if (described is! Ok<Claim>) return described;
    return claims.save(described.value);
  }

  /// Marks a claim as sent. [followUp] is used once: a claim that already has
  /// its reminder keeps it.
  Future<Result<Claim>> submit(
    Claim claim, {
    required DateTime date,
    String? reference,
    FollowUp? followUp,
  }) async {
    final sent = submitClaim(claim, date: date, reference: reference);
    if (sent is! Ok<Claim>) return sent;
    final saved = await claims.save(sent.value);
    if (saved is! Ok<Claim> ||
        followUp == null ||
        saved.value.followUpReminderId != null) {
      return saved;
    }
    try {
      final created = await reminders.saveCustom(
        itemId: claim.itemId,
        title: followUp.title,
        dueDay: toEpochDay(followUp.day),
        timeOfDay: followUp.timeOfDay,
        repeatDays: 0,
      );
      if (created == null) return saved;
      return await claims.save(
        saved.value.copyWith(followUpReminderId: created.id),
      );
    } on Object {
      // The claim is recorded; only its reminder is missing.
      return saved;
    }
  }

  /// Ends a sent claim and closes its follow-up reminder.
  Future<Result<ClaimUndo>> close(Claim claim, ClaimStatus outcome) async {
    final closed = closeClaim(claim, outcome);
    if (closed is! Ok<Claim>) return Err((closed as Err<Claim>).failure);
    final saved = await claims.save(closed.value);
    if (saved is! Ok<Claim>) return Err((saved as Err<Claim>).failure);
    ReminderUndo? reminder;
    final id = claim.followUpReminderId;
    if (id != null) {
      try {
        final stored = await reminderStore.find(id);
        if (stored != null) reminder = await reminders.markDone(stored);
      } on Object {
        // The reminder stays open; it can be closed on the Reminders tab.
      }
    }
    return Ok(
      ClaimUndo(claim, writtenAt: saved.value.updatedAt, reminder: reminder),
    );
  }

  Future<void> undoClose(ClaimUndo undo) async {
    final current = await claims.find(undo.previous.id);
    // The DB keeps whole UTC milliseconds, so DateTime == never matches.
    if (current?.updatedAt.millisecondsSinceEpoch !=
        undo.writtenAt.millisecondsSinceEpoch) {
      return;
    }
    if (await claims.save(undo.previous) is! Ok<Claim>) return;
    final reminder = undo.reminder;
    if (reminder != null) await reminders.undo(reminder);
  }

  /// Deletes the claim, its fault photos and its follow-up reminder.
  Future<Result<void>> delete(Claim claim) async {
    final deleted = await claims.softDelete(claim.id);
    if (deleted is Err<void>) return deleted;
    for (final photo in await attachments.watchByEvent(claim.id).first) {
      await attachments.softDelete(photo.id);
    }
    final id = claim.followUpReminderId;
    if (id != null) {
      try {
        final stored = await reminderStore.find(id);
        if (stored != null) await reminders.delete(stored.reminder);
      } on Object {
        // The reminder stays; it can be deleted on the Reminders tab.
      }
    }
    return const Ok(null);
  }

  Future<Result<Attachment>> addPhoto(
    Claim claim, {
    required Uint8List bytes,
    required String fileName,
    required AttachmentSource source,
  }) async {
    if (!claim.isOpen) {
      return const Err(
        ValidationFailure('claim closed', [ClaimError.notDraftOrSubmitted]),
      );
    }
    final held = await attachments.watchByEvent(claim.id).first;
    if (held.length >= maxFaultPhotos) {
      return const Err(
        ValidationFailure('too many photos', [ClaimError.tooManyPhotos]),
      );
    }
    return addAttachment(
      itemId: claim.itemId,
      bytes: bytes,
      fileName: fileName,
      kind: AttachmentKind.faultPhoto,
      source: source,
      serviceEventId: claim.id,
    );
  }
}
