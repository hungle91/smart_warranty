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

  testWidgets(
    'a database that failed to open offers a restart, not a restore',
    (tester) async {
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
            // The key is lost too: the open failure still wins.
            dataUnreadableProvider.overrideWithValue(true),
            cryptoServiceProvider.overrideWithValue(
              const Err(CryptoFailure('no key')),
            ),
            openFailureProvider.overrideWithValue(
              const UnknownFailure('db open failed'),
            ),
            appRestarterProvider.overrideWithValue(() async => restarts++),
          ],
          child: const SmartWarrantyApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text("Can't open your data"), findsOneWidget);
      expect(find.text("Can't read the encrypted data"), findsNothing);
      expect(find.text('Restore'), findsNothing);

      await tester.tap(find.text('Restart app'));
      expect(restarts, 1);
    },
  );
}
