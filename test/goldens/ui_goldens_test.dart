@Tags(['golden'])
library;

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/csv/application/csv_import_controller.dart';
import 'package:smart_warranty/features/csv/presentation/csv_import_page.dart';
import 'package:smart_warranty/features/gallery/design_gallery.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_health.dart';
import 'package:smart_warranty/features/items/domain/item_query.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/presentation/home_overview.dart';
import 'package:smart_warranty/features/items/presentation/item_card.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/presentation/room_sweep_page.dart';
import 'package:smart_warranty/features/items/presentation/same_receipt_page.dart';
import 'package:smart_warranty/features/lock/presentation/lock_screen.dart';
import 'package:smart_warranty/features/backup/presentation/auto_backup_page.dart';
import 'package:smart_warranty/features/paywall/presentation/paywall_page.dart';
import 'package:smart_warranty/features/reminders/presentation/offsets_sheet.dart';
import 'package:smart_warranty/features/reminders/presentation/reminder_form_page.dart';
import 'package:smart_warranty/features/taxonomy/presentation/classifier_dialogs.dart';
import 'package:smart_warranty/features/warranty/domain/warranty_status.dart';

import '../support/golden.dart';
import '../support/screens.dart';

final _today = DateTime(2026, 6, 15, 9);
final _forced = Platform.environment['GOLDEN_FORCE'] == '1';
final _hasBaselines = Directory('test/goldens')
    .listSync()
    .any((f) => f.path.endsWith('.png'));

/// Goldens only match on the CI platform (Linux). Until the first baselines are
/// committed (Update goldens workflow), there is nothing to compare against.
final _skip = _forced
    ? null
    : !Platform.isLinux
    ? 'goldens are rendered on Linux CI only'
    : !_hasBaselines
    ? 'no baseline images yet: run the Update goldens workflow and commit them'
    : null;

String _name(Brightness b, [double scale = 1]) =>
    '${b.name}${scale == 1 ? '' : '_x${scale == scale.roundToDouble() ? scale.toStringAsFixed(0) : scale}'}';

void main() {
  setUpAll(setUpGoldens);

  Future<void> pump(
    WidgetTester tester,
    Widget body, {
    required Brightness brightness,
    double scale = 1,
    bool comfort = false,
    Size size = const Size(420, 900),
  }) async {
    useGoldenSurface(tester, size: size);
    await tester.pumpWidget(
      goldenApp(
        brightness: brightness,
        textScale: scale,
        comfort: comfort,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: RepaintBoundary(
              key: const ValueKey('shot'),
              child: Builder(
                builder: (context) => ColoredBox(
                  color: Theme.of(context).colorScheme.surface,
                  child: body,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder shot() => find.byKey(const ValueKey('shot'));

  group('ItemCard x 4 statuses', () {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets(_name(brightness, scale), skip: _skip != null, (
          tester,
        ) async {
          await pump(
            tester,
            GalleryItemCards(today: _today),
            brightness: brightness,
            scale: scale,
            size: Size(360, 700 * scale),
          );
          await expectLater(
            shot(),
            matchesGoldenFile('item_card_${_name(brightness, scale)}.png'),
          );
        });
      }
    }
  });

  group('ItemCard long names at 360 dp', () {
    for (final (scale, comfort) in [
      (1.0, false),
      (1.3, false),
      (2.0, false),
      (1.0, true),
    ]) {
      final shotName =
          '${_name(Brightness.light, scale)}${comfort ? '_comfort' : ''}';
      testWidgets(shotName, skip: _skip != null, (tester) async {
        await pump(
          tester,
          const _LongNameCards(),
          brightness: Brightness.light,
          scale: scale,
          comfort: comfort,
          size: Size(360, 900 * scale),
        );
        await expectLater(
          shot(),
          matchesGoldenFile('item_card_long_$shotName.png'),
        );
      });
    }
  });

  group('OverviewCard at 360 dp', () {
    for (final brightness in Brightness.values) {
      for (final (scale, comfort) in [
        (1.0, false),
        (2.0, false),
        (1.0, true),
      ]) {
        final shotName =
            '${_name(brightness, scale)}${comfort ? '_comfort' : ''}';
        testWidgets(shotName, skip: _skip != null, (tester) async {
          await pump(
            tester,
            ProviderScope(
              overrides: [initialSettingsProvider.overrideWithValue(const {})],
              child: const OverviewCard(
                summary: ItemSummary(
                  total: 10,
                  active: 5,
                  expiringSoon: 2,
                  expired: 2,
                ),
                health: ItemHealth(
                  total: 10,
                  missingWarranty: 1,
                  missingReceipt: 5,
                  missingPhoto: 4,
                  incomplete: 6,
                ),
                activeStatus: StatusFilter.expiringSoon,
              ),
            ),
            brightness: brightness,
            scale: scale,
            comfort: comfort,
            size: Size(360, 400 * scale),
          );
          await expectLater(
            shot(),
            matchesGoldenFile('overview_card_$shotName.png'),
          );
        });
      }
    }
  });

  for (final brightness in Brightness.values) {
    testWidgets('StatusBadge ${brightness.name}', skip: _skip != null, (
      tester,
    ) async {
      await pump(tester, const GalleryBadges(), brightness: brightness);
      await expectLater(
        shot(),
        matchesGoldenFile('status_badge_${brightness.name}.png'),
      );
    });

    testWidgets('WarrantyRing ${brightness.name}', skip: _skip != null, (
      tester,
    ) async {
      await pump(tester, const GalleryWarrantyRing(), brightness: brightness);
      await expectLater(
        shot(),
        matchesGoldenFile('warranty_ring_${brightness.name}.png'),
      );
    });

    testWidgets('Comfort View ${brightness.name}', skip: _skip != null, (
      tester,
    ) async {
      await pump(
        tester,
        Column(
          children: [
            GalleryItemCards(today: _today),
            const SizedBox(height: 16),
            const GalleryWarrantyRing(),
          ],
        ),
        brightness: brightness,
        comfort: true,
        size: const Size(360, 1600),
      );
      await expectLater(
        shot(),
        matchesGoldenFile('comfort_${brightness.name}.png'),
      );
    });

    testWidgets(
      'item form with errors ${brightness.name}',
      skip: _skip != null,
      (tester) async {
        useGoldenSurface(tester, size: const Size(420, 1100));
        await tester.pumpWidget(
          itemFormScreen(brightness: brightness, now: _today),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lưu'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(ItemFormPage),
          matchesGoldenFile('item_form_errors_${brightness.name}.png'),
        );
      },
    );

    final csvGolden = 'csv_import_map_${brightness.name}.png';
    testWidgets(
      'csv import matcher ${brightness.name}',
      // A new golden waits for its baseline from the Update goldens workflow.
      skip:
          _skip != null ||
          (!_forced && !File('test/goldens/$csvGolden').existsSync()),
      (tester) async {
        useGoldenSurface(tester, size: const Size(420, 1400));
        await tester.pumpWidget(
          csvImportScreen(brightness: brightness, now: _today),
        );
        await tester.pumpAndSettle();
        // The file is read in a real isolate, which FakeAsync cannot advance.
        final container = ProviderScope.containerOf(
          tester.element(find.byType(CsvImportPage)),
        );
        await tester.runAsync(
          container.read(csvImportProvider.notifier).pickFile,
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(CsvImportPage),
          matchesGoldenFile(csvGolden),
        );
      },
    );

    final reminderGolden = 'reminder_form_errors_${brightness.name}.png';
    testWidgets(
      'reminder form with errors ${brightness.name}',
      // A new golden waits for its baseline from the Update goldens workflow.
      skip:
          _skip != null ||
          (!_forced && !File('test/goldens/$reminderGolden').existsSync()),
      (tester) async {
        useGoldenSurface(tester, size: const Size(420, 900));
        await tester.pumpWidget(
          reminderFormScreen(brightness: brightness, now: _today),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(ReminderFormPage),
          matchesGoldenFile(reminderGolden),
        );
      },
    );

    for (final done in [false, true]) {
      final sweepGolden =
          'room_sweep_${done ? 'done' : 'item'}_${brightness.name}.png';
      testWidgets(
        'room sweep ${done ? 'summary' : 'item'} ${brightness.name}',
        // A new golden waits for its baseline from the Update goldens workflow.
        skip:
            _skip != null ||
            (!_forced && !File('test/goldens/$sweepGolden').existsSync()),
        (tester) async {
          useGoldenSurface(tester, size: const Size(420, 900));
          await tester.pumpWidget(
            roomSweepScreen(brightness: brightness, now: _today),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Phòng khách'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(ChoiceChip, 'Tivi'));
          await tester.pumpAndSettle();
          if (done) {
            await tester.tap(find.text('Xong'));
            await tester.pumpAndSettle();
            // Past the "saved" snack bar.
            await tester.pump(const Duration(seconds: 5));
            await tester.pumpAndSettle();
          }
          await expectLater(
            find.byType(RoomSweepPage),
            matchesGoldenFile(sweepGolden),
          );
        },
      );
    }

    final readSheetGolden = 'read_sheet_${brightness.name}.png';
    testWidgets(
      'read sheet ${brightness.name}',
      // A new golden waits for its baseline from the Update goldens workflow.
      skip:
          _skip != null ||
          (!_forced && !File('test/goldens/$readSheetGolden').existsSync()),
      (tester) async {
        useGoldenSurface(tester, size: const Size(420, 900));
        await tester.pumpWidget(
          readSheetScreen(brightness: brightness, now: _today),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(readSheetGolden),
        );
      },
    );

    final sameReceiptGolden = 'same_receipt_${brightness.name}.png';
    testWidgets(
      'same receipt ${brightness.name}',
      // A new golden waits for its baseline from the Update goldens workflow.
      skip:
          _skip != null ||
          (!_forced && !File('test/goldens/$sameReceiptGolden').existsSync()),
      (tester) async {
        useGoldenSurface(tester, size: const Size(420, 900));
        await tester.pumpWidget(
          sameReceiptScreen(brightness: brightness, now: _today),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).at(1), 'Loa Sony');
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(SameReceiptPage),
          matchesGoldenFile(sameReceiptGolden),
        );
      },
    );

    final lockGolden = 'lock_screen_${brightness.name}.png';
    testWidgets(
      'lock screen ${brightness.name}',
      // A new golden waits for its baseline from the Update goldens workflow.
      skip:
          _skip != null ||
          (!_forced && !File('test/goldens/$lockGolden').existsSync()),
      (tester) async {
        useGoldenSurface(tester, size: const Size(390, 844));
        await tester.pumpWidget(lockScreen(brightness: brightness));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(LockScreen),
          matchesGoldenFile(lockGolden),
        );
      },
    );

    for (final (kind, open) in <(String, void Function(BuildContext))>[
      (
        'dialog',
        (context) => showDialog<bool>(
          context: context,
          builder: (_) => const DeleteClassifierDialog(name: 'Bếp', count: 3),
        ),
      ),
      (
        'name_dialog',
        (context) => showDialog<bool>(
          context: context,
          builder: (_) => ClassifierNameDialog(
            title: 'Đổi tên danh mục',
            initial: 'Bếp',
            submit: (_) async => null,
          ),
        ),
      ),
      (
        'sheet',
        (context) => showOffsetsSheet(
          context,
          title: 'Nhắc trước',
          current: const [30, 7, 0],
        ),
      ),
    ]) {
      final modalGolden = 'modal_${kind}_${brightness.name}.png';
      testWidgets(
        '$kind over cards ${brightness.name}',
        // A new golden waits for its baseline from the Update goldens workflow.
        skip:
            _skip != null ||
            (!_forced && !File('test/goldens/$modalGolden').existsSync()),
        (tester) async {
          await pump(
            tester,
            Builder(
              builder: (context) => Column(
                children: [
                  TextButton(
                    onPressed: () => open(context),
                    child: const Text('open'),
                  ),
                  GalleryItemCards(today: _today),
                ],
              ),
            ),
            brightness: brightness,
            size: const Size(420, 900),
          );
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(modalGolden),
          );
        },
      );
    }

    testWidgets('paywall ${brightness.name}', skip: _skip != null, (
      tester,
    ) async {
      useGoldenSurface(tester, size: const Size(420, 1100));
      await tester.pumpWidget(paywallScreen(brightness: brightness));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(PaywallPage),
        matchesGoldenFile('paywall_${brightness.name}.png'),
      );
    });

    testWidgets('auto backup ${brightness.name}', skip: _skip != null, (
      tester,
    ) async {
      useGoldenSurface(tester, size: const Size(420, 1300));
      await tester.pumpWidget(autoBackupScreen(brightness: brightness));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(AutoBackupPage),
        matchesGoldenFile('auto_backup_${brightness.name}.png'),
      );
    });
  }
}

class _LongNameCards extends StatelessWidget {
  const _LongNameCards();

  @override
  Widget build(BuildContext context) {
    final today = DateTime.utc(2026, 6, 15);
    // One of each status, starting with the longest badge text.
    final ends = [
      DateTime.utc(2024, 1, 10),
      DateTime.utc(2028, 12, 1),
      DateTime.utc(2026, 6, 27),
      null,
    ];
    final items = [
      for (final (i, name) in longItemNames.indexed)
        Item(
          id: 'long-$i',
          name: name,
          brand: 'Panasonic',
          warranty: switch (ends[i % ends.length]) {
            final end? => WarrantyUntil(end),
            null => null,
          },
        ),
    ];
    return Column(
      children: [
        for (final item in items)
          ItemCard(
            item: item,
            roomName: 'Phòng khách',
            categoryIconKey: null,
            info: warrantyInfoOf(item.warrantyEnd, today),
            hero: false,
            onTap: () {},
            onAction: (_) {},
          ),
      ],
    );
  }
}
