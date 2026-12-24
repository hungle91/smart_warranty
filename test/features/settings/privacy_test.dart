import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/app.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/settings/application/diagnostics.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/fakes.dart';
import '../../support/reminder_fakes.dart';

void main() {
  late FakeSettingsStore store;

  Future<void> openSettings(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...reminderOverrides(FakeReminderStore()),
          itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
          initialSettingsProvider.overrideWithValue({
            'onboarding_done': 'true',
          }),
          settingsStoreProvider.overrideWithValue(store),
          appVersionProvider.overrideWith((ref) async => '1.0.0 (1)'),
          diagnosticsProvider.overrideWith(
            (ref) async => Diagnostics(
              scheduledReminders: 4,
              lastSchedulerError: null,
              lastAppError: (
                at: DateTime(2023, 11, 14, 22, 13),
                type: 'FileSystemException',
              ),
              dataBytes: 2048,
            ),
          ),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(),
          ),
        ],
        child: const SmartWarrantyApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    store = FakeSettingsStore();
  });

  testWidgets('seven taps on Version open Diagnostics, six do not', (
    tester,
  ) async {
    await openSettings(tester);
    final version = find.text('Version');
    await tester.scrollUntilVisible(version, 200);
    // The list may still be gliding from the last drag.
    await tester.pumpAndSettle();
    await tester.ensureVisible(version);
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      await tester.tap(version);
    }
    await tester.pumpAndSettle();
    expect(find.text('Diagnostics'), findsNothing);
    await tester.tap(version);
    await tester.pumpAndSettle();
    expect(find.text('Diagnostics'), findsOneWidget);
    expect(find.text('Scheduled reminders'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('2.0 KB'), findsOneWidget);
    expect(find.text('Last scheduler error'), findsOneWidget);
    expect(find.text('Last app error'), findsOneWidget);
    expect(find.text('FileSystemException · 11/14/2023 22:13'), findsOneWidget);
  });
}
