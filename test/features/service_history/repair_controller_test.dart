import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_use_cases.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/service_history/application/repair_controller.dart';
import 'package:smart_warranty/features/service_history/domain/repair.dart';

import '../../support/attachment_fakes.dart';
import '../../support/repair_fakes.dart';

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
      id: 'b${_next++}',
      itemId: itemId,
      serviceEventId: serviceEventId,
      kind: kind,
      mimeType: 'image/jpeg',
      fileName: fileName,
      blobPath: 'attachments/b$_next.enc',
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
  final today = DateTime.utc(2026, 12, 24);
  late FakeRepairRepository repairs;
  late FakeAttachmentRepository files;
  late RepairController controller;
  late FakeReminderSync sync;

  setUp(() {
    repairs = FakeRepairRepository();
    files = FakeAttachmentRepository(const []);
    sync = FakeReminderSync();
    var ids = 0;
    controller = RepairController(
      repairs: repairs,
      attachments: files,
      addAttachment: _Add(files),
      reminders: sync,
      clock: () => DateTime(2026, 12, 24, 9),
      newId: () => 'r${ids++}',
    );
  });

  Future<Result<Repair>> save({
    Repair? repair,
    String description = 'Thay bo nguồn',
    DateTime? date,
    DateTime? warrantyEnd,
  }) => controller.save(
    repair: repair,
    itemId: 'i1',
    date: date ?? today,
    description: description,
    provider: 'Tiệm Ba',
    cost: const Money(350000, 'VND'),
    warrantyEnd: warrantyEnd,
    today: today,
  );

  Future<Result<Attachment>> bill(Repair repair, {required bool isPremium}) =>
      controller.addBill(
        repair,
        bytes: Uint8List(3),
        fileName: 'bill.jpg',
        source: AttachmentSource.camera,
        isPremium: isPremium,
      );

  test('a new repair gets an id and is stored', () async {
    final saved = (await save() as Ok<Repair>).value;
    expect((saved.id, saved.itemId, saved.provider), ('r0', 'i1', 'Tiệm Ba'));
    expect(repairs.all.single.cost, const Money(350000, 'VND'));
  });

  test('editing keeps the id and replaces every field', () async {
    final first = (await save() as Ok<Repair>).value;
    final edited = await controller.save(
      repair: first,
      itemId: 'i1',
      date: DateTime.utc(2026, 12, 1),
      description: 'Thay tụ',
      today: today,
    );
    final stored = (edited as Ok<Repair>).value;
    expect(repairs.all, hasLength(1));
    expect(
      (stored.id, stored.description, stored.provider, stored.cost),
      ('r0', 'Thay tụ', null, null),
    );
  });

  test('an invalid repair is not stored and names its errors', () async {
    final result = await save(
      description: ' ',
      warrantyEnd: today.subtract(const Duration(days: 1)),
    );
    expect(((result as Err).failure as ValidationFailure).errors, [
      RepairError.descriptionEmpty,
      RepairError.warrantyBeforeRepair,
    ]);
    expect(repairs.all, isEmpty);
  });

  test('Free keeps one bill a repair', () async {
    final repair = (await save() as Ok<Repair>).value;
    expect(await bill(repair, isPremium: false), isA<Ok<Attachment>>());
    final second = await bill(repair, isPremium: false);
    expect(((second as Err).failure as ValidationFailure).errors, [
      RepairError.tooManyBills,
    ]);
    final stored = files.ofEvent(repair.id).single;
    expect((stored.kind, stored.itemId), (AttachmentKind.serviceBill, 'i1'));
  });

  test('Premium keeps five, counted for each repair', () async {
    final repair = (await save() as Ok<Repair>).value;
    final other = (await save() as Ok<Repair>).value;
    for (var i = 0; i < maxRepairBills; i++) {
      expect(await bill(repair, isPremium: true), isA<Ok<Attachment>>());
    }
    expect(await bill(repair, isPremium: true), isA<Err<Attachment>>());
    expect(await bill(other, isPremium: true), isA<Ok<Attachment>>());
  });

  test('deleting removes the repair and its bills only', () async {
    final repair = (await save() as Ok<Repair>).value;
    final other = (await save() as Ok<Repair>).value;
    await bill(repair, isPremium: true);
    await bill(other, isPremium: true);
    expect(await controller.delete(repair), isA<Ok<void>>());
    expect(repairs.all.single.id, other.id);
    expect(files.ofEvent(repair.id), isEmpty);
    expect(files.ofEvent(other.id), hasLength(1));
  });

  test('saving and deleting bring the reminders of the item in line', () async {
    final repair = (await save() as Ok<Repair>).value;
    expect(sync.synced, ['i1']);
    expect(sync.notified, 1);
    await save(description: ' ');
    expect(sync.synced, ['i1']);
    await controller.delete(repair);
    expect(sync.synced, ['i1', 'i1']);
    expect(sync.notified, 2);
  });

  test('a failing sync does not lose the repair', () async {
    sync.failing = true;
    expect(await save(), isA<Ok<Repair>>());
    expect(repairs.all, hasLength(1));
  });
}
