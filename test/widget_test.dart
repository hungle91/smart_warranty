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
          appRestarterProvider.overrideWithValue(
            () async => calls.add('restart'),
          ),
        ],
        child: const SmartWarrantyApp(),
      ),
    );
    await tester.pumpAndSettle();
    return calls;
  }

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
    },
  );
}
