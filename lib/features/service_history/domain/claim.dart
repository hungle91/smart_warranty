import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/result.dart';

part 'claim.freezed.dart';

/// `service_events.type` of a warranty claim. Stored; never renamed.
const claimEventType = 'CLAIM';

const maxFaultPhotos = 5;
const claimDescriptionMax = 2000;
const claimReferenceMax = 80;
const claimFollowUpDays = 7;

/// The codes are stored; a status is added here, never renamed.
enum ClaimStatus {
  draft('DRAFT'),
  submitted('SUBMITTED'),
  resolved('RESOLVED'),
  rejected('REJECTED');

  const ClaimStatus(this.code);

  final String code;

  bool get isOpen => this == draft || this == submitted;

  static ClaimStatus? fromCode(String? code) {
    for (final s in values) {
      if (s.code == code) return s;
    }
    return null;
  }
}

enum ClaimError {
  descriptionTooLong,
  referenceTooLong,
  openClaimExists,
  notDraftOrSubmitted,
  notSubmitted,
  tooManyPhotos,
}

/// A warranty claim for one item: a service event of type [claimEventType].
/// [date] is the day it was created until it is sent, then the day it was
/// sent.
@freezed
abstract class Claim with _$Claim {
  const Claim._();

  const factory Claim({
    required String id,
    required String itemId,
    required DateTime date,
    @Default(ClaimStatus.draft) ClaimStatus status,
    @Default('') String description,
    String? reference,
    String? followUpReminderId,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(0) int rev,
  }) = _Claim;

  bool get isOpen => status.isOpen;
}

/// An item has at most one open claim at a time.
Claim? openClaimOf(Iterable<Claim> claims) =>
    claims.where((c) => c.isOpen).firstOrNull;

List<ClaimError> validateClaimText({
  required String description,
  String? reference,
}) => [
  if (description.trim().length > claimDescriptionMax)
    ClaimError.descriptionTooLong,
  if ((reference?.trim().length ?? 0) > claimReferenceMax)
    ClaimError.referenceTooLong,
];

Result<Claim> _invalid(ClaimError error) =>
    Err(ValidationFailure(error.name, [error]));

String? _clean(String? text) {
  final trimmed = text?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

/// The fault text of a claim that is still open.
Result<Claim> describeClaim(Claim claim, String description) {
  if (!claim.isOpen) return _invalid(ClaimError.notDraftOrSubmitted);
  final errors = validateClaimText(description: description);
  if (errors.isNotEmpty) return _invalid(errors.first);
  return Ok(claim.copyWith(description: description.trim()));
}

/// Marks a draft as sent, or corrects the day and reference of a sent one.
Result<Claim> submitClaim(
  Claim claim, {
  required DateTime date,
  String? reference,
}) {
  if (!claim.isOpen) return _invalid(ClaimError.notDraftOrSubmitted);
  final errors = validateClaimText(
    description: claim.description,
    reference: reference,
  );
  if (errors.isNotEmpty) return _invalid(errors.first);
  return Ok(
    claim.copyWith(
      status: ClaimStatus.submitted,
      date: date,
      reference: _clean(reference),
    ),
  );
}

/// Only a claim that was sent can end, as [ClaimStatus.resolved] or
/// [ClaimStatus.rejected]. A closed claim is never opened again.
Result<Claim> closeClaim(Claim claim, ClaimStatus outcome) {
  if (claim.status != ClaimStatus.submitted || outcome.isOpen) {
    return _invalid(ClaimError.notSubmitted);
  }
  return Ok(claim.copyWith(status: outcome));
}
