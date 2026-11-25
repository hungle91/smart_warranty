import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/app.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/reminders/presentation/reminders_page.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/fakes.dart';
import '../../support/reminder_fakes.dart';

Future<void> confirmDialog(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(FilledButton),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('vi');
  });

  // Wednesday.
  final now = DateTime(2026, 11, 18, 10);
  final today = toEpochDay(now);
  final created = DateTime.utc(2026, 1, 1);

  ScheduledReminder reminder(
    String name, {
    required int due,
    int offset = 0,
    int? snoozedUntil,
    ReminderStatus status = ReminderStatus.open,
  }) => ScheduledReminder(
    reminder: Reminder(
      id: 'warranty:$name:$offset',
      itemId: name,
      type: ReminderType.warrantyAuto,
      dueDate: due,
      status: status,
      snoozedUntil: snoozedUntil,
      notificationId: 1,
      createdAt: created,
      updatedAt: created,
    ),
    itemName: name,
    warrantyEnd: due + offset,
  );

  late FakeReminderStore store;
  late int rescheduled;
  late GoRouter router;

  Future<void> pumpPage(
    WidgetTester tester,
    List<ScheduledReminder> reminders, {
    String locale = 'en',
    double textScale = 1,
    Size size = const Size(800, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    store = FakeReminderStore(reminders);
    rescheduled = 0;
    router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, _) => const RemindersPage()),
        GoRoute(
          path: '/item/:id',
          builder: (context, state) =>
              Scaffold(body: Text('detail ${state.pathParameters['id']}')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...reminderOverrides(store, reschedule: () async => rescheduled++),
          clockProvider.overrideWithValue(() => now),
        ],
        child: MaterialApp.router(
          locale: Locale(locale),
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

  testWidgets('reminders fall into the right segment and group', (
    tester,
  ) async {
    await pumpPage(tester, [
      reminder('Today', due: today, offset: 5),
      reminder('Week', due: today + 3, offset: 10),
      reminder('Month', due: today + 9, offset: 10),
      reminder('Later', due: today + 40, offset: 10),
      reminder('Late', due: today - 2, offset: 5),
      reminder('Closed', due: today, status: ReminderStatus.done),
      reminder('Auto closed', due: today, status: ReminderStatus.dismissed),
    ]);
    expect(find.text('Upcoming (4)'), findsOneWidget);
    expect(find.text('Overdue (1)'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('This month'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);
    expect(find.textContaining('Late warranty'), findsNothing);
    expect(find.textContaining('Auto closed'), findsNothing);

    await tester.tap(find.text('Overdue (1)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Late warranty'), findsOneWidget);

    await tester.tap(find.text('Done').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Closed warranty'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Done'), findsNothing);
  });

  testWidgets('the card shows the title, the end date and the time', (
    tester,
  ) async {
    await pumpPage(tester, [reminder('Washer', due: today + 1, offset: 7)]);
    expect(find.text('Washer warranty ends in 7 days'), findsOneWidget);
    expect(find.textContaining('Warranty ends: Thursday'), findsOneWidget);
    expect(find.textContaining('9:00 AM'), findsOneWidget);
  });

  testWidgets('several open reminders of one item show as one card', (
    tester,
  ) async {
    await pumpPage(tester, [
      reminder('Washer', due: today + 1, offset: 7),
      reminder('Washer', due: today + 8, offset: 0),
    ]);
    expect(find.text('Upcoming (1)'), findsOneWidget);
    expect(find.textContaining('Washer warranty ends'), findsOneWidget);
    expect(find.textContaining('Next reminders:'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Done'), findsOneWidget);
  });

  testWidgets('3 days left offers snoozing to the last day', (tester) async {
    await pumpPage(tester, [
      reminder('Washer', due: today, offset: 3),
    ], locale: 'vi');
    expect(find.text('Hoãn đến ngày cuối'), findsOneWidget);
    expect(find.text('Đã xong'), findsWidgets);
  });

  testWidgets('more than 7 days left offers a 7 day snooze', (tester) async {
    await pumpPage(tester, [reminder('Washer', due: today + 1, offset: 30)]);
    expect(find.text('Snooze 7 days'), findsOneWidget);
  });

  testWidgets('the last day has no snooze button and swiping left does '
      'nothing', (tester) async {
    await pumpPage(tester, [reminder('Washer', due: today)]);
    expect(find.text('Snooze 7 days'), findsNothing);
    expect(find.text('Snooze to last day'), findsNothing);
    await tester.drag(
      find.text('Washer warranty ends today'),
      const Offset(-600, 0),
    );
    await tester.pumpAndSettle();
    expect(store.saves, 0);
    expect(find.text('Washer warranty ends today'), findsOneWidget);
  });

  testWidgets('Done moves the reminder to Done and Undo brings it back', (
    tester,
  ) async {
    await pumpPage(tester, [reminder('Washer', due: today + 1, offset: 7)]);
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    expect(find.text('Mark as done?'), findsOneWidget);
    expect(store.all.single.reminder.status, ReminderStatus.open);
    await confirmDialog(tester);
    expect(store.all.single.reminder.status, ReminderStatus.done);
    expect(rescheduled, 1);
    expect(find.text('Upcoming (0)'), findsOneWidget);
    expect(find.text('Marked as done (7 days before)'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.all.single.reminder.status, ReminderStatus.open);
    expect(rescheduled, 2);
    expect(find.text('Upcoming (1)'), findsOneWidget);
  });

  testWidgets('Cancel in the confirm dialog changes nothing', (tester) async {
    await pumpPage(tester, [reminder('Washer', due: today + 1, offset: 7)]);
    await tester.tap(find.text('Snooze 7 days'));
    await tester.pumpAndSettle();
    expect(find.text('Snooze this reminder?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.saves, 0);
    expect(find.text('Upcoming (1)'), findsOneWidget);
  });

  testWidgets('swiping right marks done and swiping left snoozes', (
    tester,
  ) async {
    await pumpPage(tester, [
      reminder('Washer', due: today + 1, offset: 7),
      reminder('Fridge', due: today + 2, offset: 30),
    ]);
    await tester.drag(
      find.text('Washer warranty ends in 7 days'),
      const Offset(600, 0),
    );
    await tester.pumpAndSettle();
    await confirmDialog(tester);
    expect(
      store.byId('warranty:Washer:7').reminder.status,
      ReminderStatus.done,
    );

    await tester.drag(
      find.text('Fridge warranty ends in 30 days'),
      const Offset(-600, 0),
    );
    await tester.pumpAndSettle();
    await confirmDialog(tester);
    expect(store.byId('warranty:Fridge:30').reminder.snoozedUntil, today + 7);
    expect(find.text('Snoozed for 7 days'), findsOneWidget);
  });

  testWidgets('Undo restores a snoozed reminder', (tester) async {
    await pumpPage(tester, [reminder('Washer', due: today + 1, offset: 30)]);
    await tester.tap(find.text('Snooze 7 days'));
    await tester.pumpAndSettle();
    await confirmDialog(tester);
    expect(store.all.single.reminder.snoozedUntil, today + 7);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.all.single.reminder.snoozedUntil, isNull);
  });

  testWidgets('the empty states use the agreed wording', (tester) async {
    await pumpPage(tester, const [], locale: 'vi');
    expect(
      find.text(
        'Không có gì cần nhắc trong 30 ngày tới. Bạn đang kiểm soát tốt!',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Quá hạn (0)'));
    await tester.pumpAndSettle();
    expect(find.text('Không có nhắc nào quá hạn.'), findsOneWidget);
    await tester.tap(find.text('Đã xong'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có nhắc nào hoàn thành.'), findsOneWidget);
  });

  testWidgets('tapping a card opens the item', (tester) async {
    await pumpPage(tester, [reminder('Washer', due: today + 1, offset: 7)]);
    await tester.tap(find.text('Washer warranty ends in 7 days'));
    await tester.pumpAndSettle();
    expect(find.text('detail Washer'), findsOneWidget);
  });

  testWidgets('a reminder past the warranty end says the warranty ended', (
    tester,
  ) async {
    await pumpPage(tester, [reminder('Washer', due: today - 1)]);
    await tester.tap(find.text('Overdue (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Washer warranty has ended'), findsOneWidget);
  });

  testWidgets('the tab badge counts overdue plus due today', (tester) async {
    final shellStore = FakeReminderStore([
      reminder('A', due: today - 3, offset: 5),
      reminder('B', due: today, offset: 5),
      reminder('C', due: today + 1, offset: 5),
      reminder('D', due: today, offset: 5, status: ReminderStatus.done),
    ]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...reminderOverrides(shellStore),
          clockProvider.overrideWithValue(() => now),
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
    expect(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('2')),
      findsOneWidget,
    );
  });

  testWidgets('text at 200% does not overflow', (tester) async {
    await pumpPage(
      tester,
      [
        reminder('Today', due: today, offset: 5),
        reminder('Week', due: today + 3, offset: 10),
        reminder('Late', due: today - 2, offset: 5),
      ],
      textScale: 2,
      size: const Size(360, 800),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.textContaining('Overdue'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
