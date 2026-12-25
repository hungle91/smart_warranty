import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/widgets/form_widgets.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/maintenance/presentation/maintenance_page.dart';
import 'package:smart_warranty/features/reminders/domain/custom_reminder.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/reminders/presentation/reminder_form_page.dart';
import 'package:smart_warranty/features/reminders/providers.dart';

import '../../support/fakes.dart';
import '../../support/finders.dart';
import '../../support/golden.dart';
import '../../support/reminder_fakes.dart';

final _now = DateTime(2026, 12, 24, 9);
final _today = toEpochDay(_now);

class _Entitlement extends EntitlementNotifier {
  _Entitlement(this.initial);

  final Entitlement initial;

  @override
  Entitlement build() => initial;
}

void main() {
  setUpAll(setUpGoldens);
  setUpAll(() => initializeDateFormatting());

  late FakeReminderStore store;

  ScheduledReminder plan(String id, {String item = 'ac', int due = 10}) =>
      ScheduledReminder(
        reminder: newCustomReminder(
          id: maintenanceReminderId(id),
          itemId: item,
          title: 'Plan $id',
          dueDay: _today + due,
          timeOfDay: 540,
          repeatDays: 60,
          now: _now,
          type: ReminderType.maintenance,
        ),
        itemName: item,
        warrantyEnd: null,
      );

  Future<void> pump(
    WidgetTester tester, {
    List<ScheduledReminder> plans = const [],
    String item = 'ac',
    Entitlement entitlement = Entitlement.free,
    Size size = const Size(420, 1600),
    double textScale = 1,
    Locale locale = const Locale('en'),
    bool? notifications,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    store = FakeReminderStore(plans)..itemNames['ac'] = 'Bedroom AC';
    final router = GoRouter(
      initialLocation: '/item/$item/maintenance',
      routes: [
        GoRoute(
          path: '/item/:id/maintenance',
          builder: (_, state) =>
              MaintenancePage(itemId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/reminder/new',
          builder: (_, state) => ReminderFormPage(
            itemId: state.uri.queryParameters['item'],
            maintenance: state.uri.queryParameters['type'] == 'maintenance',
          ),
        ),
        GoRoute(
          path: '/reminder/:id/edit',
          builder: (_, state) =>
              ReminderFormPage(reminderId: state.pathParameters['id']),
        ),
        GoRoute(
          path: '/paywall',
          builder: (_, state) => Scaffold(body: Text('at ${state.uri}')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          ...reminderOverrides(store),
          notificationPermissionProvider.overrideWithValue(
            FakeNotificationPermission(notifications),
          ),
          entitlementProvider.overrideWith(() => _Entitlement(entitlement)),
          itemRepositoryProvider.overrideWithValue(
            FakeItemRepo(
              items: [
                Item(
                  id: 'ac',
                  name: 'Bedroom AC',
                  categoryId: 'sys_cat_air_conditioner',
                ),
                Item(id: 'ring', name: 'Ring', categoryId: 'sys_cat_jewelry'),
              ],
            ),
          ),
          initialSettingsProvider.overrideWithValue(const {
            'reminder_time': '600',
          }),
          clockProvider.overrideWithValue(() => _now),
        ],
        child: MaterialApp.router(
          locale: locale,
          theme: buildTheme(Brightness.light),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('one tap adds a suggested plan, and Undo removes it', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Clean the air filter'), findsOneWidget);
    expect(find.text('Suggestions – you can change them'), findsOneWidget);

    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();
    final saved = store.all.single.reminder;
    expect(saved.id, startsWith('maintenance:'));
    expect(
      (saved.type, saved.title, saved.dueDate, saved.repeatDays),
      (ReminderType.maintenance, 'Clean the air filter', _today + 90, 90),
    );
    expect((saved.itemId, saved.timeOfDay), ('ac', 600));
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Added Clean the air filter'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.all, isEmpty);
    expect(find.text('Add'), findsNWidgets(2));
  });

  testWidgets('the first plan asks for notifications once, then offers Undo', (
    tester,
  ) async {
    await pump(tester, notifications: false);
    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();
    expect(find.text('Get reminded in time'), findsOneWidget);
    expect(find.textContaining('when a reminder is due'), findsOneWidget);
    expect(store.all, hasLength(1));
    expect(find.text('Undo'), findsNothing);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Get reminded in time'), findsNothing);
    expect(store.all, hasLength(2));
  });

  testWidgets('Done plans the next one from today', (tester) async {
    await pump(tester, plans: [plan('a', due: -5)]);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    final open = store.all.where((s) => s.reminder.isOpen).single.reminder;
    expect(open.dueDate, _today + 60);
    expect(find.text('Marked as done'), findsOneWidget);
  });

  testWidgets('Free stops at a fourth item', (tester) async {
    await pump(
      tester,
      plans: [
        for (final i in ['x', 'y', 'z']) plan(i, item: i),
      ],
    );
    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();
    expect(find.text('at /paywall?reason=maintenance_limit'), findsOneWidget);
    expect(store.all, hasLength(3));
  });

  testWidgets('an item with a plan takes more, over the limit too', (
    tester,
  ) async {
    await pump(
      tester,
      plans: [
        plan('a'),
        for (final i in ['w', 'x', 'y', 'z']) plan(i, item: i),
      ],
    );
    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();
    expect(store.all, hasLength(6));
  });

  testWidgets('Premium has no limit', (tester) async {
    await pump(
      tester,
      entitlement: Entitlement.premium,
      plans: [
        for (final i in ['x', 'y', 'z']) plan(i, item: i),
      ],
    );
    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();
    expect(store.all, hasLength(4));
  });

  testWidgets('without suggestions the user adds a task of their own', (
    tester,
  ) async {
    await pump(tester, item: 'ring');
    expect(find.text('No maintenance planned'), findsOneWidget);
    await tester.tap(find.text('Add another task'));
    await tester.pumpAndSettle();
    expect(find.text('Does not repeat'), findsNothing);
    await tester.enterText(labeledTextField('Title'), 'Polish');
    await tester.enterText(labeledTextField('Days between reminders'), '365');
    await tester.tap(find.byType(DateField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final saved = store.all.single.reminder;
    expect(
      (saved.type, saved.title, saved.repeatDays, saved.itemId),
      (ReminderType.maintenance, 'Polish', 365, 'ring'),
    );
    expect(find.text('Polish'), findsOneWidget);
  });

  testWidgets('fits a small phone at 200% text in every language', (
    tester,
  ) async {
    for (final locale in AppLocalizations.supportedLocales) {
      await pump(
        tester,
        plans: [plan('a')],
        size: const Size(320, 640),
        textScale: 2,
        locale: locale,
      );
      expect(tester.takeException(), isNull, reason: '$locale');
    }
  });

  testWidgets('a plan is added to the calendar on its due day', (tester) async {
    const channel = MethodChannel('com.xocami.smart_warranty/calendar');
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      return true;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await pump(tester, plans: [plan('a', due: 10)]);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Actions for Plan a'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to calendar'));
    await tester.pumpAndSettle();
    expect(calls.single.arguments, {
      'title': 'Bedroom AC: Plan a',
      'day': DateTime.utc(2027, 1, 3).millisecondsSinceEpoch,
    });
  });
}
