import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/application/item_form_state.dart';
import 'package:smart_warranty/features/items/application/same_receipt_controller.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_validation.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';

class _Entitlement extends EntitlementNotifier {
  @override
  Entitlement build() => Entitlement.free;

  void grant() => state = Entitlement.premium;
}

class _Repo extends FakeItemRepo {
  _Repo({super.items});

  bool failUpdate = false;
  bool failCreate = false;
  Completer<void>? gate;

  @override
  Future<Result<Item>> update(Item item) async =>
      failUpdate ? const Err(UnknownFailure()) : super.update(item);

  @override
  Future<Result<Item>> create(Item item) async {
    await gate?.future;
    return failCreate ? const Err(UnknownFailure()) : super.create(item);
  }
}

final _tv = Item(
  id: 'tv',
  name: 'Tivi',
  categoryId: 'sys_cat_television',
  roomId: 'sys_room_living',
  brand: 'Samsung',
  purchaseDate: DateTime.utc(2026, 6, 1),
  price: const Money(30000000, 'VND'),
  retailer: 'Điện Máy Xanh',
  invoiceNo: 'HD-1',
  warranty: const WarrantyMonths(24),
);

void main() {
  late _Repo repo;
  late FakeAttachmentBackend files;
  late ProviderContainer container;
  late SameReceiptArgs args;

  SameReceiptController ctrl() =>
      container.read(sameReceiptProvider(args).notifier);
  SameReceiptState view() => container.read(sameReceiptProvider(args));
  Item stored(String id) => repo.live.singleWhere((i) => i.id == id);

  Future<void> start({Item? source, int others = 0}) async {
    final item = source ?? _tv;
    args = (source: item, locale: 'vi');
    files = FakeAttachmentBackend();
    repo = _Repo(
      items: [
        item,
        for (var i = 0; i < others; i++) Item(id: 'old$i', name: 'Old $i'),
      ],
    );
    container = ProviderContainer(
      overrides: [
        ...files.overrides,
        itemRepositoryProvider.overrideWithValue(repo),
        initialSettingsProvider.overrideWithValue(const {}),
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 6, 15, 9)),
        entitlementProvider.overrideWith(_Entitlement.new),
      ],
    );
    addTearDown(container.dispose);
    container.listen(sameReceiptProvider(args), (_, _) {});
    await pumpEventQueue();
  }

  test('an item takes the purchase and its own copy of the receipt', () async {
    await start();
    ctrl()
      ..setName('Loa')
      ..setPrice('10.000.000')
      ..setMonths('12');
    final outcome = await ctrl().save();

    final loa = repo.created.single;
    expect((outcome as SameReceiptSaved).item?.id, loa.id);
    expect(loa.name, 'Loa');
    expect(loa.price, const Money(10000000, 'VND'));
    expect(loa.warranty, const WarrantyMonths(12));
    expect(loa.purchaseDate, DateTime.utc(2026, 6, 1));
    expect(loa.retailer, 'Điện Máy Xanh');
    expect(loa.invoiceNo, 'HD-1');
    expect(loa.brand, isNull);
    expect(loa.roomId, isNull);
    expect(files.receiptCopies, [('tv', loa.id)]);
    expect(repo.updated, isEmpty);

    expect(view().blank, isTrue);
    expect(view().added, 1);
  });

  test('the corrected price of the first item is stored once', () async {
    await start();
    expect(view().sourcePriceText, '30.000.000');
    ctrl()
      ..setSourcePrice('20.000.000')
      ..setName('Loa');
    await ctrl().save();
    ctrl().setName('Tủ lạnh');
    await ctrl().save();

    expect(repo.updated, hasLength(1));
    expect(stored('tv').price, const Money(20000000, 'VND'));
    expect(stored('tv').warranty, _tv.warranty);
  });

  test('an emptied first price removes the price', () async {
    await start();
    ctrl().setSourcePrice('');
    await ctrl().save(finishing: true);
    expect(stored('tv').price, isNull);
  });

  test('other changes made to the first item meanwhile are kept', () async {
    await start();
    await repo.update(_tv.copyWith(notes: 'mới'));
    ctrl().setSourcePrice('20.000.000');
    await ctrl().save(finishing: true);
    expect(stored('tv').notes, 'mới');
    expect(stored('tv').price, const Money(20000000, 'VND'));
  });

  test('when the first price cannot be stored, no item is added', () async {
    await start();
    repo.failUpdate = true;
    ctrl()
      ..setSourcePrice('20.000.000')
      ..setName('Loa');
    expect(await ctrl().save(), isA<SameReceiptFailed>());
    expect(repo.created, isEmpty);
    expect(view().name, 'Loa');
    expect(view().saving, isFalse);
  });

  test('a failed save keeps what was entered', () async {
    await start();
    repo.failCreate = true;
    ctrl().setName('Loa');
    expect(await ctrl().save(), isA<SameReceiptFailed>());
    expect(view().name, 'Loa');
    expect(view().added, 0);
    expect(files.receiptCopies, isEmpty);
  });

  group('errors', () {
    test('stop everything, the first price included', () async {
      await start();
      ctrl()
        ..setSourcePrice('20.000.000')
        ..setPrice('1-2')
        ..setMonths('700');
      final outcome = await ctrl().save();
      expect((outcome as SameReceiptInvalid).first, ItemError.nameRequired);
      expect(view().errors, {
        ItemField.name: ItemError.nameRequired,
        ItemField.price: ItemError.priceInvalid,
        ItemField.warrantyMonths: ItemError.monthsOutOfRange,
      });
      expect(repo.updated, isEmpty);
      expect(repo.created, isEmpty);
      ctrl().setName('L');
      expect(view().errors, isNot(contains(ItemField.name)));
    });

    test('a wrong first price is marked on its own field', () async {
      await start();
      ctrl()
        ..setSourcePrice('-5')
        ..setName('Loa');
      expect(await ctrl().save(), isA<SameReceiptInvalid>());
      expect(view().sourcePriceError, ItemError.priceNegative);
      expect(view().errors, isEmpty);
      expect(repo.created, isEmpty);
    });
  });

  group('without a purchase date on the first item', () {
    setUp(
      () => start(source: _tv.copyWith(purchaseDate: null, warranty: null)),
    );

    test('months need a date', () async {
      ctrl()
        ..setName('Loa')
        ..setMonths('12');
      await ctrl().save();
      expect(view().errors, {
        ItemField.purchaseDate: ItemError.purchaseDateRequiredForMonths,
      });
    });

    test('the date stays for the next item, not on the first', () async {
      final date = DateTime.utc(2026, 5, 1);
      ctrl()
        ..setPurchaseDate(date)
        ..setName('Loa');
      await ctrl().save();
      ctrl().setName('Tủ lạnh');
      await ctrl().save();
      expect(repo.created.map((i) => i.purchaseDate), [date, date]);
      expect(stored('tv').purchaseDate, isNull);
    });
  });

  test('a picked date counts as input until an item takes it', () async {
    await start(source: _tv.copyWith(purchaseDate: null));
    expect(ctrl().hasInput, isFalse);
    ctrl().setPurchaseDate(DateTime.utc(2026, 5, 1));
    expect(ctrl().hasInput, isTrue);
    ctrl().setName('Loa');
    await ctrl().save();
    expect(ctrl().hasInput, isFalse);
  });

  group('receipts that cannot be copied', () {
    test('are reported and the item stays', () async {
      await start();
      files.copyFailures = 1;
      ctrl().setName('Loa');
      final outcome = await ctrl().save();
      expect((outcome as SameReceiptSaved).failedFiles, 1);
      expect(view().added, 1);
    });

    test('also when the list of files cannot be read', () async {
      await start();
      files.copyThrows = true;
      ctrl().setName('Loa');
      final outcome = await ctrl().save();
      expect((outcome as SameReceiptSaved).failedFiles, 1);
      expect(view().saving, isFalse);
    });
  });

  test('finishing with nothing entered adds nothing', () async {
    await start();
    final outcome = await ctrl().save(finishing: true);
    expect((outcome as SameReceiptSaved).item, isNull);
    expect(repo.created, isEmpty);
    expect(repo.updated, isEmpty);
  });

  test('a second save while one runs does nothing', () async {
    await start();
    repo.gate = Completer<void>();
    ctrl().setName('Loa');
    final first = ctrl().save();
    expect(await ctrl().save(), isA<SameReceiptBusy>());
    repo.gate!.complete();
    await first;
    expect(repo.created, hasLength(1));
  });

  group('Free limit', () {
    test('blocks after the 25th item, the first price still saves', () async {
      await start(others: 23);
      ctrl().setName('Loa');
      await ctrl().save();
      expect(view().gate, isA<Blocked>());

      ctrl()
        ..setName('Tủ lạnh')
        ..setSourcePrice('20.000.000');
      await ctrl().save(finishing: true);
      expect(repo.created, hasLength(1));
      expect(stored('tv').price, const Money(20000000, 'VND'));
    });

    test('is lifted when Premium is bought', () async {
      await start(others: 24);
      expect(view().gate, isA<Blocked>());
      (container.read(entitlementProvider.notifier) as _Entitlement).grant();
      await pumpEventQueue();
      expect(view().gate, isA<Allowed>());
    });
  });
}
