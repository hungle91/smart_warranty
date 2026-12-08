import 'dart:async';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/application/item_form_controller.dart';
import 'package:smart_warranty/features/items/application/item_form_state.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/data/settings_draft_store.dart';
import 'package:smart_warranty/features/items/domain/item_validation.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/taxonomy/data/seed_defaults.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late ItemFormController ctrl;

  ItemFormController make({
    Result<CryptoService>? crypto,
    String locale = 'vi',
    SaveItem? saveItem,
  }) {
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        if (saveItem != null) saveItemProvider.overrideWithValue(saveItem),
        cryptoServiceProvider.overrideWithValue(
          crypto ?? Ok(CryptoService(Uint8List.fromList(List.filled(32, 5)))),
        ),
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 6, 15, 9)),
      ],
    );
    final args = (
      base: null,
      initial: const ItemFormValues(),
      locale: locale,
      fromScan: false,
    );
    container.listen(itemFormProvider(args), (_, _) {});
    return container.read(itemFormProvider(args).notifier);
  }

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    ctrl = make();
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  ItemFormView view() => container.read(itemFormProvider(ctrl.args));

  test(
    'empty name: submit is invalid at the name field and nothing saved',
    () async {
      final out = await ctrl.submit();
      expect((out as SubmitInvalid).firstField, ItemField.name);
      expect(ctrl.visibleErrors[ItemField.name], ItemError.nameRequired);
      expect(await db.select(db.items).get(), isEmpty);
    },
  );

  test('errors stay hidden until the field is touched or submit is tried', () {
    ctrl.update((v) => v.copyWith(name: ''));
    expect(ctrl.visibleErrors, isEmpty);
    ctrl.touch(ItemField.name);
    expect(ctrl.visibleErrors.keys, [ItemField.name]);
  });

  test('months without purchase date points at the purchase date field', () {
    ctrl.update((v) => v.copyWith(name: 'A', monthsText: '12'));
    expect(
      ctrl.errorsOf(view().values)[ItemField.purchaseDate],
      ItemError.purchaseDateRequiredForMonths,
    );
  });

  test('until mode needs no purchase date', () {
    ctrl.update(
      (v) => v.copyWith(
        name: 'A',
        mode: WarrantyMode.until,
        untilDate: DateTime.utc(2027, 1, 1),
      ),
    );
    expect(ctrl.errorsOf(view().values), isEmpty);
  });

  test('unparsable price is reported as priceInvalid', () {
    ctrl.update((v) => v.copyWith(name: 'A', priceText: 'abc'));
    expect(
      ctrl.errorsOf(view().values)[ItemField.price],
      ItemError.priceInvalid,
    );
  });

  test('first failing field follows on-screen order', () async {
    ctrl.update(
      (v) => v.copyWith(name: 'A', brand: 'b' * 81, priceText: 'abc'),
    );
    expect((await ctrl.submit() as SubmitInvalid).firstField, ItemField.price);
  });

  test(
    'buildItem maps price by locale/currency, warranty and trimmed text',
    () {
      final item = ctrl.buildItem(
        ItemFormValues(
          name: '  Tủ lạnh ',
          purchaseDate: DateTime.utc(2026, 1, 31),
          priceText: '14.990.000',
          currency: 'VND',
          monthsText: '24',
          brand: ' LG ',
          serial: '  ',
        ),
      );
      expect(item.price, const Money(14990000, 'VND'));
      expect(item.warranty, const WarrantyMonths(24));
      expect(item.warrantyEnd, DateTime.utc(2028, 1, 31));
      expect(item.brand, 'LG');
      expect(item.serial, isNull);
    },
  );

  test(
    'valid submit saves the item with the entered data and clears the draft',
    () async {
      await seedDefaults(db, DateTime.now);
      ctrl.update(
        (v) => v.copyWith(
          name: 'Máy giặt',
          categoryId: 'sys_cat_washing_machine',
          purchaseDate: DateTime.utc(2026, 3, 1),
          priceText: '8.500.000',
          monthsText: '12',
          serial: 'SN-9',
        ),
      );
      await ctrl.flushDraft();
      expect(
        await container.read(draftStoreProvider).load('new', 'vi'),
        isNotNull,
      );

      final out = await ctrl.submit();
      final saved = (out as SubmitDone).item;
      expect(saved.id, isNotEmpty);
      expect(saved.name, 'Máy giặt');
      expect(saved.price, const Money(8500000, 'VND'));
      expect(saved.warrantyEnd, DateTime.utc(2027, 3, 1));
      expect(saved.serial, 'SN-9');
      expect(view().saved, isTrue);
      expect(
        await container.read(draftStoreProvider).load('new', 'vi'),
        isNull,
      );
    },
  );

  group('while saving', () {
    late _GatedSave save;
    final values = ItemFormValues(
      name: 'Máy giặt',
      categoryId: 'sys_cat_washing_machine',
      purchaseDate: DateTime.utc(2026, 3, 1),
      monthsText: '12',
    );
    Future<ItemFormValues?> draft() =>
        container.read(draftStoreProvider).load('new', 'vi');

    setUp(() {
      container.dispose();
      save = _GatedSave();
      ctrl = make(saveItem: save);
    });

    test('no draft is written, and none is left after', () async {
      ctrl.update((_) => values);
      final submitting = ctrl.submit();
      await ctrl.flushDraft();
      expect(await draft(), isNull);

      save.gate.complete(const Ok(Item(id: 'i', name: 'Máy giặt')));
      expect(await submitting, isA<SubmitDone>());
      expect(await draft(), isNull);
    });

    test('a failed save keeps the latest values as the draft', () async {
      ctrl.update((_) => values);
      final submitting = ctrl.submit();
      ctrl.update((v) => v.copyWith(notes: 'typed while saving'));
      save.gate.complete(const Err(UnknownFailure()));
      expect(await submitting, isA<SubmitFailed>());
      expect(await draft(), values.copyWith(notes: 'typed while saving'));
    });

    test('a form closed mid-save leaves no draft behind', () async {
      ctrl.update((_) => values);
      await ctrl.flushDraft();
      final drafts = container.read(draftStoreProvider);
      final submitting = ctrl.submit();
      container.dispose();
      save.gate.complete(const Ok(Item(id: 'i', name: 'Máy giặt')));
      expect(await submitting, isA<SubmitBusy>());
      expect(await drafts.load('new', 'vi'), isNull);
      ctrl = make();
    });
  });

  test('dirty tracks changes against the initial values', () {
    expect(view().dirty, isFalse);
    ctrl.update((v) => v.copyWith(name: 'x'));
    expect(view().dirty, isTrue);
    ctrl.update((v) => v.copyWith(name: ''));
    expect(view().dirty, isFalse);
  });

  group('draft store', () {
    test('round-trips all fields', () async {
      final values = ItemFormValues(
        name: 'Tivi',
        categoryId: 'c',
        purchaseDate: DateTime.utc(2026, 2, 3),
        priceText: '1',
        mode: WarrantyMode.until,
        untilDate: DateTime.utc(2028, 2, 3),
        notes: 'ghi chú',
      );
      final store = container.read(draftStoreProvider);
      await store.save('abc', values, 'vi');
      expect(await store.load('abc', 'vi'), values);
      await store.clear('abc');
      expect(await store.load('abc', 'vi'), isNull);
    });

    test('a clear called during a save runs after it', () async {
      final store = container.read(draftStoreProvider);
      final saving = store.save('new', const ItemFormValues(name: 'x'), 'vi');
      await store.clear('new');
      await saving;
      expect(await store.load('new', 'vi'), isNull);
    });

    test('is stored encrypted, not as plaintext', () async {
      final store = container.read(draftStoreProvider);
      await store.save(
        'new',
        const ItemFormValues(name: 'BÍ-MẬT', serial: 'SN-SECRET'),
        'vi',
      );
      final row = await db.select(db.settings).getSingle();
      expect(row.key, 'draft_item_new');
      expect(row.value, isNot(contains('SECRET')));
      expect(row.value, isNot(contains('BÍ')));
    });

    test('is skipped when the crypto service is unavailable', () async {
      container.dispose();
      ctrl = make(crypto: const Err(CryptoFailure('DEK missing')));
      final store = container.read(draftStoreProvider);
      await store.save('new', const ItemFormValues(name: 'A'), 'vi');
      expect(await db.select(db.settings).get(), isEmpty);
      expect(await store.load('new', 'vi'), isNull);
    });

    test('price survives a locale change between save and restore', () async {
      final store = container.read(draftStoreProvider);
      await store.save(
        'new',
        const ItemFormValues(name: 'A', priceText: '1.250.000'),
        'vi',
      );
      final restored = await store.load('new', 'en');
      expect(restored?.priceText, '1,250,000');

      await store.save(
        'usd',
        const ItemFormValues(priceText: '1,250.50', currency: 'USD'),
        'en',
      );
      expect((await store.load('usd', 'vi'))?.priceText, '1.250,50');
    });

    test('an unparsable price is kept verbatim', () async {
      final store = container.read(draftStoreProvider);
      await store.save('new', const ItemFormValues(priceText: 'abc'), 'vi');
      expect((await store.load('new', 'en'))?.priceText, 'abc');
    });

    test('an unreadable draft row is removed on load', () async {
      await db
          .into(db.settings)
          .insert(
            SettingsCompanion.insert(
              key: 'draft_item_new',
              value: '%%not-base64%%',
            ),
          );
      final store = container.read(draftStoreProvider);
      expect(await store.load('new', 'vi'), isNull);
      expect(await db.select(db.settings).get(), isEmpty);
    });

    test('a draft encrypted with another key is removed on load', () async {
      final other = SettingsDraftStore(
        db,
        Ok(CryptoService(Uint8List.fromList(List.filled(32, 9)))),
      );
      await other.save('new', const ItemFormValues(name: 'A'), 'vi');
      final store = container.read(draftStoreProvider);
      expect(await store.load('new', 'vi'), isNull);
      expect(await db.select(db.settings).get(), isEmpty);
    });
  });
}

class _GatedSave implements SaveItem {
  final gate = Completer<Result<Item>>();

  @override
  Future<Result<Item>> call(Item item) => gate.future;
}
