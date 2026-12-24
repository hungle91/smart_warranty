import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/service_history/domain/claim.dart';

Claim claim({
  String id = 'c1',
  ClaimStatus status = ClaimStatus.draft,
  String description = '',
}) => Claim(
  id: id,
  itemId: 'i1',
  date: DateTime.utc(2026, 12, 24),
  status: status,
  description: description,
  createdAt: DateTime.utc(2026, 12, 24, 9),
  updatedAt: DateTime.utc(2026, 12, 24, 9),
);

List<Enum> errorsOf(Result<Claim> r) =>
    ((r as Err<Claim>).failure as ValidationFailure).errors;

void main() {
  test('status codes are stored values and unknown ones read as null', () {
    expect(
      [for (final s in ClaimStatus.values) s.code],
      ['DRAFT', 'SUBMITTED', 'RESOLVED', 'REJECTED'],
    );
    expect(ClaimStatus.fromCode('SUBMITTED'), ClaimStatus.submitted);
    expect(ClaimStatus.fromCode('IN_REPAIR'), isNull);
    expect(ClaimStatus.fromCode(null), isNull);
  });

  test('a draft and a sent claim are open, an ended one is not', () {
    expect(
      [for (final s in ClaimStatus.values) s.isOpen],
      [true, true, false, false],
    );
    expect(
      openClaimOf([
        claim(id: 'a', status: ClaimStatus.resolved),
        claim(id: 'b', status: ClaimStatus.submitted),
      ])?.id,
      'b',
    );
    expect(openClaimOf([claim(status: ClaimStatus.rejected)]), isNull);
  });

  test('the fault text is trimmed and capped', () {
    final ok = describeClaim(claim(), '  Màn hình sọc  ') as Ok<Claim>;
    expect(ok.value.description, 'Màn hình sọc');
    expect(errorsOf(describeClaim(claim(), 'x' * (claimDescriptionMax + 1))), [
      ClaimError.descriptionTooLong,
    ]);
    expect(describeClaim(claim(), 'x' * claimDescriptionMax), isA<Ok<Claim>>());
  });

  test('a closed claim takes no new text', () {
    expect(errorsOf(describeClaim(claim(status: ClaimStatus.resolved), 'x')), [
      ClaimError.notDraftOrSubmitted,
    ]);
  });

  test('sending sets the day and the reference; blank means none', () {
    final day = DateTime.utc(2026, 12, 20);
    final sent =
        submitClaim(claim(), date: day, reference: ' RMA-7 ') as Ok<Claim>;
    expect(
      (sent.value.status, sent.value.date, sent.value.reference),
      (ClaimStatus.submitted, day, 'RMA-7'),
    );
    final blank = submitClaim(claim(), date: day, reference: '  ') as Ok<Claim>;
    expect(blank.value.reference, isNull);
  });

  test('a sent claim can have its day and reference corrected', () {
    final again = submitClaim(
      claim(status: ClaimStatus.submitted),
      date: DateTime.utc(2026, 12, 1),
      reference: 'B',
    ) as Ok<Claim>;
    expect(again.value.status, ClaimStatus.submitted);
    expect(again.value.reference, 'B');
  });

  test('a long reference or a closed claim is refused when sending', () {
    final day = DateTime.utc(2026, 12, 20);
    expect(
      errorsOf(
        submitClaim(
          claim(),
          date: day,
          reference: 'x' * (claimReferenceMax + 1),
        ),
      ),
      [ClaimError.referenceTooLong],
    );
    expect(
      errorsOf(submitClaim(claim(status: ClaimStatus.rejected), date: day)),
      [ClaimError.notDraftOrSubmitted],
    );
  });

  test('only a sent claim ends, and only as resolved or rejected', () {
    final sent = claim(status: ClaimStatus.submitted);
    expect(
      (closeClaim(sent, ClaimStatus.resolved) as Ok<Claim>).value.status,
      ClaimStatus.resolved,
    );
    expect(
      (closeClaim(sent, ClaimStatus.rejected) as Ok<Claim>).value.status,
      ClaimStatus.rejected,
    );
    expect(errorsOf(closeClaim(claim(), ClaimStatus.resolved)), [
      ClaimError.notSubmitted,
    ]);
    expect(errorsOf(closeClaim(sent, ClaimStatus.draft)), [
      ClaimError.notSubmitted,
    ]);
    expect(
      errorsOf(
        closeClaim(claim(status: ClaimStatus.resolved), ClaimStatus.rejected),
      ),
      [ClaimError.notSubmitted],
    );
  });
}
