import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/domain/coverage.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/reminders/domain/notification_permission.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/reminders/domain/reminder_sync.dart';
import 'package:smart_warranty/features/reminders/presentation/notification_primer.dart';
import 'package:smart_warranty/features/reminders/presentation/reminder_card.dart';
import 'package:smart_warranty/features/reminders/presentation/reminders_page.dart';
import 'package:smart_warranty/features/reminders/providers.dart';
import 'package:smart_warranty/features/settings/presentation/settings_page.dart';

import '../../support/fakes.dart';
import '../../support/reminder_fakes.dart';

class _FakeSync implements ReminderSync {
  int syncAlls = 0;

  @override
  Future<void> syncItem(String itemId) async {}
  @override
  Future<void> syncAll() async => syncAlls++;
  @override
  Future<void> notifyChanged() async {}
}

class _FakePermission implements NotificationPermission {
  _FakePermission({this.enabled = true});

  bool enabled;
  int requests = 0;
  int openedSettings = 0;

  @override
  Future<bool> isEnabled() async => enabled;
  @override
  Future<bool> request() async {
    requests++;
    return enabled;
  }

  @override
  Future<void> openSettings() async => openedSettings++;
}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('en'),
  theme: buildTheme(Brightness.light),
  localizationsDelegates: [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
  });

  late FakeSettingsStore settingsStore;
  late _FakeSync sync;

  Future<void> pumpSettings(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    settingsStore = FakeSettingsStore();
    sync = _FakeSync();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialSettingsProvider.overrideWithValue(const {}),
          settingsStoreProvider.overrideWithValue(settingsStore),
          reminderSyncProvider.overrideWithValue(sync),
        ],
        child: _app(const SettingsPage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('settings', () {
    testWidgets('the switch is saved and reminders are synced', (tester) async {
      await pumpSettings(tester);
      await tester.tap(
        find.widgetWithText(SwitchListTile, 'Warranty reminders'),
      );
      await tester.pumpAndSettle();
      expect(settingsStore.written['reminders_enabled'], '0');
      expect(sync.syncAlls, 1);
    });

    testWidgets('the monthly summary turns off in one tap', (tester) async {
      await pumpSettings(tester);
      final row = find.widgetWithText(SwitchListTile, 'Monthly summary');
      expect(tester.widget<SwitchListTile>(row).value, isTrue);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(settingsStore.written['monthly_digest'], '0');
      expect(sync.syncAlls, 1);

      await tester.tap(
        find.widgetWithText(SwitchListTile, 'Warranty reminders'),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(row).onChanged, isNull);
    });

    testWidgets('the default offsets are chosen from chips', (tester) async {
      await pumpSettings(tester);
      expect(find.text('30, 7, 0 days before'), findsOneWidget);
      await tester.tap(find.text('Default reminder days'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, '7 days'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilterChip, '60 days'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(settingsStore.written['reminder_offsets'], '[60, 30, 0]');
      expect(sync.syncAlls, 1);
    });

    testWidgets('at least one offset has to stay chosen', (tester) async {
      await pumpSettings(tester);
      await tester.tap(find.text('Default reminder days'));
      await tester.pumpAndSettle();
      for (final label in ['30 days', '7 days', 'On the last day']) {
        await tester.tap(find.widgetWithText(FilterChip, label));
        await tester.pump();
      }
      expect(find.text('Choose at least one'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
            .onPressed,
        isNull,
      );
    });
  });

  group('permission primer', () {
    late _FakePermission permission;

    Item item(String id, {bool warranty = true, bool reminders = true}) => Item(
      id: id,
      name: id,
      warranty: warranty ? WarrantyUntil(DateTime.utc(2027, 1, 1)) : null,
      remindersEnabled: reminders,
    );

    Future<void> pumpHost(
      WidgetTester tester,
      List<Item> items, {
      bool enabled = false,
    }) async {
      permission = _FakePermission(enabled: enabled);
      settingsStore = FakeSettingsStore();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            initialSettingsProvider.overrideWithValue(const {}),
            settingsStoreProvider.overrideWithValue(settingsStore),
            notificationPermissionProvider.overrideWithValue(permission),
          ],
          child: _app(
            Consumer(
              builder: (context, ref, _) => Scaffold(
                body: Column(
                  children: [
                    for (final i in items)
                      TextButton(
                        onPressed: () =>
                            maybeShowNotificationPrimer(context, ref, i),
                        child: Text('save ${i.id}'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('it shows once, for the first item with a warranty', (
      tester,
    ) async {
      await pumpHost(tester, [item('a'), item('b')]);
      await tester.tap(find.text('save a'));
      await tester.pumpAndSettle();
      expect(find.text('Get reminded in time'), findsOneWidget);

      await tester.tap(find.text('Allow'));
      await tester.pumpAndSettle();
      expect(permission.requests, 1);
      expect(settingsStore.written['notif_primer_done'], '1');

      await tester.tap(find.text('save b'));
      await tester.pumpAndSettle();
      expect(find.text('Get reminded in time'), findsNothing);
      expect(permission.requests, 1);
    });

    testWidgets('it shows for an item with only a return window', (
      tester,
    ) async {
      final returns = item('a', warranty: false).copyWith(
        coverages: [
          Coverage(
            id: 'c',
            kind: CoverageKind.returnWindow,
            start: DateTime.utc(2026, 6, 1),
            end: DateTime.utc(2026, 6, 30),
          ),
        ],
      );
      await pumpHost(tester, [returns, item('b', warranty: false)]);
      await tester.tap(find.text('save b'));
      await tester.pumpAndSettle();
      expect(find.text('Get reminded in time'), findsNothing);

      await tester.tap(find.text('save a'));
      await tester.pumpAndSettle();
      expect(find.text('Get reminded in time'), findsOneWidget);
    });

    testWidgets('Not now does not prompt but counts as shown', (tester) async {
      await pumpHost(tester, [item('a'), item('b')]);
      await tester.tap(find.text('save a'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(permission.requests, 0);
      await tester.tap(find.text('save b'));
      await tester.pumpAndSettle();
      expect(find.text('Get reminded in time'), findsNothing);
    });

    testWidgets('no warranty, reminders off or already allowed means no '
        'prompt', (tester) async {
      await pumpHost(tester, [
        item('plain', warranty: false),
        item('muted', reminders: false),
      ]);
      await tester.tap(find.text('save plain'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('save muted'));
      await tester.pumpAndSettle();
      expect(find.text('Get reminded in time'), findsNothing);

      await pumpHost(tester, [item('a')], enabled: true);
      await tester.tap(find.text('save a'));
      await tester.pumpAndSettle();
      expect(find.text('Get reminded in time'), findsNothing);
    });
  });

  group('reminders tab', () {
    final now = DateTime(2026, 11, 18, 10);
    final today = toEpochDay(now);
    final created = DateTime.utc(2026, 1, 1);

    ScheduledReminder reminder(String name) => ScheduledReminder(
      reminder: Reminder(
        id: 'warranty:$name:7',
        itemId: name,
        type: ReminderType.warrantyAuto,
        dueDate: today + 1,
        notificationId: 1,
        createdAt: created,
        updatedAt: created,
      ),
      itemName: name,
      warrantyEnd: today + 8,
    );

    Future<_FakePermission> pumpTab(
      WidgetTester tester,
      List<ScheduledReminder> reminders, {
      bool enabled = true,
      String location = '/reminders',
    }) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final permission = _FakePermission(enabled: enabled);
      final router = GoRouter(
        initialLocation: location,
        routes: [
          GoRoute(
            path: '/reminders',
            builder: (context, state) => const RemindersPage(),
          ),
          GoRoute(
            path: '/item/:id/reminders',
            builder: (context, state) =>
                RemindersPage(itemId: state.pathParameters['id']),
          ),
          GoRoute(
            path: '/item/:id',
            builder: (context, state) =>
                Text('detail ${state.pathParameters['id']}'),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...reminderOverrides(FakeReminderStore(reminders)),
            clockProvider.overrideWithValue(() => now),
            initialSettingsProvider.overrideWithValue(const {}),
            notificationPermissionProvider.overrideWithValue(permission),
          ],
          child: MaterialApp.router(
            locale: const Locale('en'),
            theme: buildTheme(Brightness.light),
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return permission;
    }

    testWidgets('a banner shows when notifications are blocked', (
      tester,
    ) async {
      final permission = await pumpTab(tester, [
        reminder('Washer'),
      ], enabled: false);
      expect(find.text('Notifications are off'), findsOneWidget);
      await tester.tap(find.text('Turn on'));
      expect(permission.openedSettings, 1);
    });

    testWidgets('no banner when allowed or when there are no reminders', (
      tester,
    ) async {
      await pumpTab(tester, [reminder('Washer')]);
      expect(find.text('Notifications are off'), findsNothing);
      await pumpTab(tester, const [], enabled: false);
      expect(find.text('Notifications are off'), findsNothing);
    });

    Finder card(String name) => find.descendant(
      of: find.byType(ReminderCard),
      matching: find.text(name),
    );

    testWidgets('the item page lists only its reminders under an app bar', (
      tester,
    ) async {
      await pumpTab(tester, [
        reminder('Washer'),
        reminder('Fridge'),
      ], location: '/item/Washer/reminders');
      expect(card('Washer'), findsOneWidget);
      expect(card('Fridge'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Reminders'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Washer')),
        findsNothing,
      );
      expect(find.byType(InputChip), findsNothing);

      expect(
        tester.widget<ReminderCard>(find.byType(ReminderCard)).onTap,
        isNull,
      );
    });
  });
}
