import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_strip_controller.dart';
import 'package:smart_warranty/features/attachments/application/pending_capture_store.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_picker.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/items/application/room_sweep_controller.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_validation.dart';
import 'package:smart_warranty/features/items/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';

class _Entitlement extends EntitlementNotifier {
  _Entitlement(this.initial);

  final Entitlement initial;

  @override
  Entitlement build() => initial;

  void grant() => state = Entitlement.premium;
}

class _GatedSave implements SaveItem {
  final gate = Completer<Result<Item>>();
  var calls = 0;

  @override
  Future<Result<Item>> call(Item item) {
    calls++;
    return gate.future;
  }
}

void main() {
  late FakeItemRepo repo;
  late FakeAttachmentBackend files;
  late ProviderContainer container;

  RoomSweepController ctrl() => container.read(roomSweepProvider.notifier);
  RoomSweepState view() => container.read(roomSweepProvider);
  AttachmentStripState strip() =>
      container.read(attachmentStripProvider(roomSweepStripKey));

  Future<void> start({
    int existing = 0,
    Entitlement entitlement = Entitlement.free,
    SaveItem? save,
  }) async {
    repo = FakeItemRepo(
      items: [
        for (var i = 0; i < existing; i++) Item(id: 'old$i', name: 'Old $i'),
      ],
    );
    container = ProviderContainer(
      overrides: [
        ...files.overrides,
        itemRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 6, 15, 9)),
        entitlementProvider.overrideWith(() => _Entitlement(entitlement)),
        if (save != null) saveItemProvider.overrideWithValue(save),
      ],
    );
    addTearDown(container.dispose);
    container.listen(roomSweepProvider, (_, _) {});
    await pumpEventQueue();
  }

  setUp(() => files = FakeAttachmentBackend());

  group('name from the category', () {
    setUp(start);

    test('fills an empty name', () {
      ctrl().pickCategory('sys_cat_television', 'TV');
      expect(view().name, 'TV');
      expect(view().categoryId, 'sys_cat_television');
    });

    test('follows the category until the user types a name', () {
      ctrl()
        ..pickCategory('sys_cat_television', 'TV')
        ..pickCategory('sys_cat_laptop', 'Laptop');
      expect(view().name, 'Laptop');
      ctrl()
        ..setName('ThinkPad')
        ..pickCategory('sys_cat_television', 'TV');
      expect(view().name, 'ThinkPad');
    });

    test('"Other" and no category name nothing', () {
      ctrl().pickCategory('sys_cat_other', 'Other');
      expect(view().name, '');
      ctrl()
        ..pickCategory('sys_cat_television', 'TV')
        ..pickCategory(null, null);
      expect(view().name, '');
      expect(view().categoryId, isNull);
    });
  });

  test('saving stores photo, room and category, and keeps the room', () async {
    await start();
    ctrl()
      ..pickRoom('sys_room_living')
      ..pickCategory('sys_cat_television', 'TV');
    await ctrl().takePhoto(PickSource.camera);
    final result = await ctrl().save();

    expect(result, isA<SweepSaved>());
    final item = repo.created.single;
    expect(item.name, 'TV');
    expect(item.roomId, 'sys_room_living');
    expect(item.categoryId, 'sys_cat_television');
    expect(files.applied.single.$1, item.id);
    expect(files.applied.single.$4, [AttachmentKind.photo]);

    expect(view().roomId, 'sys_room_living');
    expect(view().stage, SweepStage.item);
    expect(view().blank, isTrue);
    expect(strip().staged, isEmpty);
    expect(view().savedIds, [item.id]);
  });

  test('a second photo replaces the first', () async {
    await start();
    ctrl().pickRoom(null);
    await ctrl().takePhoto(PickSource.camera);
    await ctrl().takePhoto(PickSource.camera);
    expect(strip().staged.single.id, 'staged-2');
    expect(files.discarded, ['staged-1']);
  });

  test('cancelling the camera keeps the first photo', () async {
    await start();
    ctrl().pickRoom(null);
    await ctrl().takePhoto(PickSource.camera);
    files.picker.next = (_) => const Ok(null);
    await ctrl().takePhoto(PickSource.camera);
    expect(strip().staged.single.id, 'staged-1');
  });

  test('without a name nothing is saved and the name is in error', () async {
    await start();
    ctrl().pickRoom(null);
    await ctrl().takePhoto(PickSource.camera);
    expect(await ctrl().save(), isA<SweepInvalid>());
    expect(repo.created, isEmpty);
    expect(view().nameError, ItemError.nameRequired);
    expect(strip().staged, hasLength(1));
    ctrl().setName('T');
    expect(view().nameError, isNull);
  });

  test('a photo that cannot be attached does not lose the item', () async {
    await start();
    files.applyFailures = 1;
    ctrl()
      ..pickRoom(null)
      ..setName('TV');
    await ctrl().takePhoto(PickSource.camera);
    final result = await ctrl().save();
    expect((result as SweepSaved).failedPhotos, 1);
    expect(view().savedIds, hasLength(1));
  });

  test('a failed save keeps what was entered', () async {
    final save = _GatedSave();
    await start(save: save);
    ctrl()
      ..pickRoom(null)
      ..setName('TV');
    await ctrl().takePhoto(PickSource.camera);
    save.gate.complete(const Err(UnknownFailure()));
    expect(await ctrl().save(), isA<SweepFailed>());
    expect(view().name, 'TV');
    expect(view().saving, isFalse);
    expect(strip().staged, hasLength(1));
    expect(files.applied, isEmpty);
  });

  test('a second save while one runs does nothing', () async {
    final save = _GatedSave();
    await start(save: save);
    ctrl()
      ..pickRoom(null)
      ..setName('TV');
    final first = ctrl().save();
    expect(await ctrl().save(), isA<SweepBusy>());
    save.gate.complete(const Ok(Item(id: 'i', name: 'TV')));
    await first;
    expect(save.calls, 1);
  });

  test('nothing is saved while the photo is processed', () async {
    await start();
    ctrl()
      ..pickRoom(null)
      ..setName('TV');
    files.picker.gate = Completer<void>();
    final photo = ctrl().takePhoto(PickSource.camera);
    await pumpEventQueue();
    expect(await ctrl().save(), isA<SweepBusy>());
    files.picker.gate!.complete();
    await photo;
    expect(await ctrl().save(), isA<SweepSaved>());
  });

  group('Free limit', () {
    test('blocks after the 25th item', () async {
      await start(existing: 23);
      ctrl()
        ..pickRoom(null)
        ..setName('24');
      await ctrl().save();
      expect(view().gate, isA<Allowed>());
      ctrl().setName('25');
      await ctrl().save();
      expect(view().gate, isA<Blocked>());
    });

    test('blocks at once with 25 items, until Premium is bought', () async {
      await start(existing: 25);
      expect(view().gate, isA<Blocked>());
      (container.read(entitlementProvider.notifier) as _Entitlement).grant();
      await pumpEventQueue();
      expect(view().gate, isA<Allowed>());
    });

    test('does not apply to Premium', () async {
      await start(existing: 40, entitlement: Entitlement.premium);
      expect(view().gate, isA<Allowed>());
    });
  });

  test('a photo taken before the app was killed comes back', () async {
    files.captures.value = const PendingCapture(
      formKey: roomSweepStripKey,
      kind: AttachmentKind.photo,
    );
    files.picker.lost = Ok(
      PickedInput(
        name: 'lost.jpg',
        bytes: sampleJpg(),
        source: AttachmentSource.camera,
      ),
    );
    await start();
    expect(strip().staged.single.fileName, 'lost.jpg');
  });
}
