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
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reminders/providers.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  final now = DateTime(2026, 6, 15, 9);
  final end = DateTime.utc(2027, 6, 15);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        cryptoServiceProvider.overrideWithValue(
          Ok(CryptoService(Uint8List.fromList(List.filled(32, 5)))),
        ),
        clockProvider.overrideWithValue(() => now),
        initialSettingsProvider.overrideWithValue(const {}),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<Item> save(Item item) async =>
      ((await container.read(saveItemProvider)(item)) as Ok<Item>).value;

  Future<Set<String>> offsetsOf(String itemId) async => {
    for (final r in await db.select(db.reminders).get())
      if (r.itemId == itemId) r.id.split(':').last,
  };

  Future<(Item, Item)> twoItems() async {
    final plain = await save(
      Item(id: '', name: 'Plain', warranty: WarrantyUntil(end)),
    );
    final custom = await save(
      Item(
        id: '',
        name: 'Custom',
        warranty: WarrantyUntil(end),
        reminderOffsetsOverride: const [14, 0],
      ),
    );
    return (plain, custom);
  }

  test('a new default reaches items without an override only', () async {
    final (plain, custom) = await twoItems();
    expect(await offsetsOf(plain.id), {'30', '7', '0'});
    expect(await offsetsOf(custom.id), {'14', '0'});

    await container.read(reminderSettingsProvider.notifier).setOffsets([60, 1]);
    expect(await offsetsOf(plain.id), {'60', '1'});
    expect(await offsetsOf(custom.id), {'14', '0'});
  });

  test('the choices are stored and read back after a restart', () async {
    await container.read(reminderSettingsProvider.notifier).setOffsets([7, 30]);
    await container.read(reminderSettingsProvider.notifier).setTimeOfDay(600);
    await container.read(reminderSettingsProvider.notifier).setEnabled(false);
    final stored = await db.readSettings();
    expect(stored['reminder_offsets'], '[30, 7]');
    expect(stored['reminder_time'], '600');
    expect(stored['reminders_enabled'], '0');

    final restarted = ProviderContainer(
      overrides: [initialSettingsProvider.overrideWithValue(stored)],
    );
    addTearDown(restarted.dispose);
    final settings = restarted.read(reminderSettingsProvider);
    expect(settings.offsets, [30, 7]);
    expect(settings.timeOfDay, 600);
    expect(settings.enabled, isFalse);
  });

  test('the reminder time reaches the stored reminders', () async {
    final (plain, _) = await twoItems();
    await container.read(reminderSettingsProvider.notifier).setTimeOfDay(600);
    final rows = await db.select(db.reminders).get();
    expect(
      rows.where((r) => r.itemId == plain.id).map((r) => r.timeOfDay).toSet(),
      {600},
    );
  });

  test(
    'switching reminders off removes them and on brings them back',
    () async {
      final (plain, custom) = await twoItems();
      await container.read(reminderSettingsProvider.notifier).setEnabled(false);
      expect(await db.select(db.reminders).get(), isEmpty);
      await container.read(reminderSettingsProvider.notifier).setEnabled(true);
      expect(await offsetsOf(plain.id), {'30', '7', '0'});
      expect(await offsetsOf(custom.id), {'14', '0'});
    },
  );

  test(
    'turning reminders off for one item removes only its reminders',
    () async {
      final (plain, custom) = await twoItems();
      await save(plain.copyWith(remindersEnabled: false));
      expect(await offsetsOf(plain.id), isEmpty);
      expect(await offsetsOf(custom.id), {'14', '0'});
    },
  );

  test('the form carries the item switch and its own offsets', () async {
    final custom = await save(
      Item(
        id: '',
        name: 'Custom',
        warranty: WarrantyUntil(end),
        reminderOffsetsOverride: const [14, 0],
      ),
    );
    final args = (
      base: custom,
      initial: ItemFormValues.fromItem(custom, 'en', 'VND'),
      locale: 'en',
      fromScan: false,
    );
    container.listen(itemFormProvider(args), (_, _) {});
    final ctrl = container.read(itemFormProvider(args).notifier);
    expect(ctrl.buildItem(ctrl.state.values).reminderOffsetsOverride, [14, 0]);

    ctrl.update((v) => v.copyWith(remindersEnabled: false));
    expect(ctrl.state.dirty, isTrue);
    expect(ctrl.buildItem(ctrl.state.values).remindersEnabled, isFalse);

    ctrl.update((v) => v.copyWith(reminderOffsets: null));
    expect(ctrl.buildItem(ctrl.state.values).reminderOffsetsOverride, isNull);
  });
}
