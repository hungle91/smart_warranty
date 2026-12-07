import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/app/app.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/settings/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import 'support/fakes.dart';
import 'support/reminder_fakes.dart';

void main() {
  testWidgets('app boots to Home with the empty state and bottom bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...reminderOverrides(FakeReminderStore()),
          itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
          initialSettingsProvider.overrideWithValue(const {
            'onboarding_done': 'true',
          }),
          settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(),
          ),
        ],
        child: const SmartWarrantyApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Start with your most expensive item'), findsOneWidget);
    expect(find.text('Reminders'), findsOneWidget);
  });

  testWidgets('Quick Add covers the bottom bar until it closes', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...reminderOverrides(FakeReminderStore()),
          itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
          initialSettingsProvider.overrideWithValue(const {
            'onboarding_done': 'true',
          }),
          settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(),
          ),
        ],
        child: const SmartWarrantyApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add item'));
    await tester.pumpAndSettle();
    expect(find.text('Add an item'), findsOneWidget);

    final barrier = tester.getRect(find.byType(ModalBarrier).last);
    final bar = tester.getRect(find.byType(NavigationBar));
    expect(
      barrier.contains(bar.topLeft) && barrier.contains(bar.center),
      isTrue,
    );

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Add an item'), findsNothing);
    expect(find.text('Start with your most expensive item'), findsOneWidget);
  });

  testWidgets('a lost key offers a reset that keeps the plain data', (
    tester,
  ) async {
    var resets = 0;
    var restarts = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...reminderOverrides(FakeReminderStore()),
          itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
          initialSettingsProvider.overrideWithValue(const {
            'onboarding_done': 'true',
          }),
          settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(),
          ),
          dataUnreadableProvider.overrideWithValue(true),
          keyResetProvider.overrideWithValue(() async {
            resets++;
            return const Ok(null);
          }),
          appRestarterProvider.overrideWithValue(() async => restarts++),
        ],
        child: const SmartWarrantyApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Encryption key lost'), findsOneWidget);
    expect(find.text('Restore'), findsNothing);
    expect(find.text('Start with your most expensive item'), findsNothing);

    await tester.tap(find.text('Reset key'));
    await tester.pumpAndSettle();
    expect(find.text('Reset the encryption key?'), findsOneWidget);
    expect(find.textContaining('Removed: serial numbers'), findsOneWidget);
    expect(find.textContaining('Kept: names'), findsOneWidget);
    expect(resets, 0);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Reset key'),
      ),
    );
    // The restart ends the process, so the dialog's progress bar never stops.
    await tester.pump();
    expect([resets, restarts], [1, 1]);
  });

  Future<List<String>> pumpOpenFailure(
    WidgetTester tester,
    AppFailure failure, {
    bool withSnapshot = false,
    bool withFreshStart = false,
    bool keystoreStuck = false,
  }) async {
    final calls = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...reminderOverrides(FakeReminderStore()),
          itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
          initialSettingsProvider.overrideWithValue(const {
            'onboarding_done': 'true',
          }),
          settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(),
          ),
          // The key is lost too: the open failure still wins.
          dataUnreadableProvider.overrideWithValue(true),
          cryptoServiceProvider.overrideWithValue(
            const Err(CryptoFailure('no key')),
          ),
          openFailureProvider.overrideWithValue(failure),
          if (withSnapshot)
            snapshotRestoreProvider.overrideWithValue(
              SnapshotRestore(
                takenAt: DateTime(2026, 11, 20),
                request: () async => calls.add('restore'),
              ),
            ),
          if (withFreshStart)
            freshStartProvider.overrideWithValue(
              () async => calls.add('fresh'),
            ),
          appRestarterProvider.overrideWithValue(
            () async => calls.add('restart'),
          ),
          keystoreStuckProvider.overrideWithValue(keystoreStuck),
          keyResetProvider.overrideWithValue(() async {
            calls.add('reset');
            return const Ok(null);
          }),
        ],
        child: const SmartWarrantyApp(),
      ),
    );
    await tester.pumpAndSettle();
    return calls;
  }

  testWidgets('a keystore error offers only a restart at first', (
    tester,
  ) async {
    await pumpOpenFailure(tester, const CryptoFailure('keystore error'));
    expect(find.text("Can't open your data"), findsOneWidget);
    expect(find.text('Restart app'), findsOneWidget);
    expect(find.text('Reset key'), findsNothing);
  });

  testWidgets(
    'a keystore that keeps failing also offers a key reset behind its dialog',
    (tester) async {
      final calls = await pumpOpenFailure(
        tester,
        const CryptoFailure('keystore error'),
        keystoreStuck: true,
      );
      expect(find.textContaining('Restart your phone'), findsOneWidget);
      expect(find.text('Restart app'), findsOneWidget);

      await tester.tap(find.text('Reset key'));
      await tester.pumpAndSettle();
      expect(find.text('Reset the encryption key?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(calls, isEmpty);

      await tester.tap(find.text('Reset key'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Reset key'),
        ),
      );
      // The restart ends the process, so the dialog's progress bar never stops.
      await tester.pump();
      expect(calls, ['reset', 'restart']);
    },
  );

  testWidgets('a database failure never offers a key reset', (tester) async {
    await pumpOpenFailure(
      tester,
      const UnknownFailure('db open failed'),
      keystoreStuck: true,
    );
    expect(find.text('Reset key'), findsNothing);
  });

  testWidgets(
    'a database that failed to open offers a restart, not a restore',
    (tester) async {
      final calls = await pumpOpenFailure(
        tester,
        const UnknownFailure('db open failed'),
      );
      expect(find.text("Can't open your data"), findsOneWidget);
      expect(find.text("Can't read the encrypted data"), findsNothing);
      expect(find.text('Restore'), findsNothing);
      expect(find.text('Restore earlier copy'), findsNothing);

      await tester.tap(find.text('Restart app'));
      expect(calls, ['restart']);
    },
  );

  testWidgets('a failed migration says the data is safe', (tester) async {
    await pumpOpenFailure(
      tester,
      const DbOpenFailure(DbOpenProblem.migration),
      withSnapshot: true,
    );
    expect(find.textContaining('This update'), findsOneWidget);
    expect(find.text('Restore earlier copy'), findsNothing);
    expect(find.text('Restart app'), findsOneWidget);
  });

  testWidgets(
    'a damaged file with a snapshot restores it after a confirmation',
    (tester) async {
      final calls = await pumpOpenFailure(
        tester,
        const DbOpenFailure(DbOpenProblem.corrupt),
        withSnapshot: true,
      );
      expect(find.textContaining('11/20/2026'), findsOneWidget);

      await tester.tap(find.text('Restore earlier copy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(calls, isEmpty);

      await tester.tap(find.text('Restore earlier copy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restore and restart'));
      await tester.pumpAndSettle();
      expect(calls, ['restore', 'restart']);
      expect(find.text('Restore from a backup'), findsNothing);
    },
  );

  testWidgets('a damaged file with a snapshot also offers a backup', (
    tester,
  ) async {
    final calls = await pumpOpenFailure(
      tester,
      const DbOpenFailure(DbOpenProblem.corrupt),
      withSnapshot: true,
      withFreshStart: true,
    );
    expect(find.text('Restore earlier copy'), findsOneWidget);
    expect(find.text('Restore from a backup'), findsOneWidget);

    await tester.tap(find.text('Restore from a backup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue and restart'));
    await tester.pumpAndSettle();
    expect(calls, ['fresh', 'restart']);
  });

  testWidgets('a damaged file without a snapshot sets it aside for a backup', (
    tester,
  ) async {
    final calls = await pumpOpenFailure(
      tester,
      const DbOpenFailure(DbOpenProblem.corrupt),
      withFreshStart: true,
    );
    expect(find.textContaining('damaged'), findsOneWidget);
    expect(find.text('Restore earlier copy'), findsNothing);
    expect(find.text('Restart app'), findsOneWidget);

    await tester.tap(find.text('Restore from a backup'));
    await tester.pumpAndSettle();
    expect(find.textContaining('.swbackup'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(calls, isEmpty);

    await tester.tap(find.text('Restore from a backup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue and restart'));
    await tester.pumpAndSettle();
    expect(calls, ['fresh', 'restart']);
  });

  testWidgets('a failed migration never offers a backup', (tester) async {
    await pumpOpenFailure(
      tester,
      const DbOpenFailure(DbOpenProblem.migration),
      withFreshStart: true,
    );
    expect(find.text('Restore from a backup'), findsNothing);
  });
}
