import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_use_cases.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/claim/application/claim_controller.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/reminders/application/reminder_controller.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/service_history/domain/claim.dart';

import '../../support/attachment_fakes.dart';
import '../../support/claim_fakes.dart';
import '../../support/reminder_fakes.dart';

class _Add implements AddAttachment {
  _Add(this.repo);

  final FakeAttachmentRepository repo;
  var _next = 0;

  @override
  Future<Result<Attachment>> call({
    required String itemId,
    required Uint8List bytes,
    required String fileName,
    required AttachmentKind kind,
    required AttachmentSource source,
    String? serviceEventId,
  }) => repo.insert(
    Attachment(
      id: 'p${_next++}',
      itemId: itemId,
      serviceEventId: serviceEventId,
      kind: kind,
      mimeType: 'image/jpeg',
      fileName: fileName,
      blobPath: 'attachments/p$_next.enc',
      sizeBytes: bytes.length,
      sha256: 'x',
      source: source,
      createdAt: DateTime.utc(2026, 12, 24),
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final now = DateTime(2026, 12, 24, 9);
  late FakeClaimRepository claims;
  late FakeAttachmentRepository files;
  late FakeReminderStore reminders;
  late ClaimController controller;
  var reschedules = 0;

  setUp(() {
    claims = FakeClaimRepository();
    files = FakeAttachmentRepository(const []);
    reminders = FakeReminderStore();
    reschedules = 0;
    var ids = 0;
    controller = ClaimController(
      claims: claims,
      attachments: files,
      addAttachment: _Add(files),
      reminders: ReminderController(
        reminders,
        () async => reschedules++,
        () => now,
        newId: () => 'custom:r${ids++}',
      ),
      reminderStore: reminders,
      clock: () => now,
      newId: () => 'c${ids++}',
    );
  });

  Future<Claim> draft([String text = 'Màn hình sọc']) async =>
      (await controller.saveDescription(
        itemId: 'i1',
        description: text,
      ) as Ok<Claim>).value;

  FollowUp followUp() => FollowUp(
    title: 'Theo dõi yêu cầu bảo hành',
    day: DateTime.utc(2026, 12, 31),
    timeOfDay: 540,
  );

  Future<Claim> sent({bool remind = true}) async => (await controller.submit(
    await draft(),
    date: DateTime.utc(2026, 12, 24),
    reference: 'RMA-7',
    followUp: remind ? followUp() : null,
  ) as Ok<Claim>).value;

  test('the first save starts a draft dated today', () async {
    final c = await draft();
    expect(
      (c.status, c.itemId, c.date, c.description),
      (ClaimStatus.draft, 'i1', DateTime.utc(2026, 12, 24), 'Màn hình sọc'),
    );
    expect(claims.all, hasLength(1));
  });

  test('saving again changes the same claim', () async {
    final c = await draft();
    await controller.saveDescription(
      claim: c,
      itemId: 'i1',
      description: 'Sọc dọc',
    );
    expect([for (final c in claims.all) c.description], ['Sọc dọc']);
  });

  test('a second draft for the item is refused', () async {
    await draft();
    final second = await controller.saveDescription(
      itemId: 'i1',
      description: 'x',
    );
    expect(((second as Err<Claim>).failure as ValidationFailure).errors, [
      ClaimError.openClaimExists,
    ]);
  });

  test('sending records the claim and one follow-up reminder', () async {
    final c = await sent();
    expect((c.status, c.reference), (ClaimStatus.submitted, 'RMA-7'));
    final r = reminders.all.single.reminder;
    expect(c.followUpReminderId, r.id);
    expect(
      (r.type, r.itemId, r.title, r.dueDate, r.repeatDays, r.isOpen),
      (
        ReminderType.custom,
        'i1',
        'Theo dõi yêu cầu bảo hành',
        toEpochDay(DateTime.utc(2026, 12, 31)),
        0,
        true,
      ),
    );
    expect(reschedules, 1);

    await controller.submit(
      c,
      date: DateTime.utc(2026, 12, 25),
      reference: 'RMA-8',
      followUp: followUp(),
    );
    expect(reminders.all, hasLength(1));
    expect(claims.all.single.reference, 'RMA-8');
  });

  test('sending without a follow-up creates no reminder', () async {
    final c = await sent(remind: false);
    expect(c.followUpReminderId, isNull);
    expect(reminders.all, isEmpty);
  });

  test('a reminder that cannot be saved still leaves the claim sent', () async {
    reminders.failSaves = true;
    final c = await sent();
    expect((c.status, c.followUpReminderId), (ClaimStatus.submitted, null));
  });

  test('closing ends the claim and its reminder; undo opens both', () async {
    final c = await sent();
    final closed = await controller.close(c, ClaimStatus.resolved);
    expect(claims.all.single.status, ClaimStatus.resolved);
    expect(reminders.all.single.reminder.status, ReminderStatus.done);

    await controller.undoClose((closed as Ok<ClaimUndo>).value);
    expect(claims.all.single.status, ClaimStatus.submitted);
    expect(reminders.all.single.reminder.status, ReminderStatus.open);
  });

  test('undo does nothing once the claim changed again', () async {
    final c = await sent(remind: false);
    final closed = await controller.close(c, ClaimStatus.rejected);
    await claims.save(claims.all.single);
    await controller.undoClose((closed as Ok<ClaimUndo>).value);
    expect(claims.all.single.status, ClaimStatus.rejected);
  });

  test('a draft cannot be closed', () async {
    final closed = await controller.close(await draft(), ClaimStatus.resolved);
    expect(closed, isA<Err<ClaimUndo>>());
    expect(claims.all.single.status, ClaimStatus.draft);
  });

  test('a claim holds five fault photos, kept apart from the item', () async {
    final c = await draft();
    for (var i = 0; i < maxFaultPhotos; i++) {
      final added = await controller.addPhoto(
        c,
        bytes: Uint8List.fromList([i]),
        fileName: 'f$i.jpg',
        source: AttachmentSource.camera,
      );
      expect(added, isA<Ok<Attachment>>());
    }
    final sixth = await controller.addPhoto(
      c,
      bytes: Uint8List(1),
      fileName: 'f.jpg',
      source: AttachmentSource.camera,
    );
    expect(((sixth as Err<Attachment>).failure as ValidationFailure).errors, [
      ClaimError.tooManyPhotos,
    ]);
    expect(files.ofEvent(c.id), hasLength(maxFaultPhotos));
    expect(
      files.ofEvent(c.id).every((a) => a.kind == AttachmentKind.faultPhoto),
      isTrue,
    );
    expect(files.live('i1'), isEmpty);
  });

  test('a closed claim takes no more photos', () async {
    final c = await sent(remind: false);
    await controller.close(c, ClaimStatus.resolved);
    final added = await controller.addPhoto(
      claims.all.single,
      bytes: Uint8List(1),
      fileName: 'f.jpg',
      source: AttachmentSource.gallery,
    );
    expect(added, isA<Err<Attachment>>());
  });

  test('deleting removes the claim, its photos and its reminder', () async {
    final c = await sent();
    await controller.addPhoto(
      c,
      bytes: Uint8List(1),
      fileName: 'f.jpg',
      source: AttachmentSource.camera,
    );
    expect(await controller.delete(c), isA<Ok<void>>());
    expect(claims.all, isEmpty);
    expect(files.ofEvent(c.id), isEmpty);
    expect(files.all.single.deletedAt, isNotNull);
    expect(reminders.all, isEmpty);
  });
}
