import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  testWidgets('unreadable data shows a restore action instead of the list', (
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
          dataUnreadableProvider.overrideWithValue(true),
        ],
        child: const SmartWarrantyApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Can't read the encrypted data"), findsOneWidget);
    expect(find.text('Restore'), findsOneWidget);
    expect(find.text('Start with your most expensive item'), findsNothing);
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
            dbFailureProvider.overrideWithValue(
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
