import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/widgets/form_widgets.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/reminders/presentation/reminder_form_page.dart';
import 'package:smart_warranty/features/reminders/presentation/reminders_page.dart';

import '../../support/fakes.dart';
import '../../support/reminder_fakes.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
  });

  final now = DateTime.now();
  final today = toEpochDay(now);
  final created = DateTime.utc(2026, 1, 1);

  ScheduledReminder custom(
    String id, {
    required int due,
    String title = 'Clean the filter',
    int repeat = 0,
    ReminderStatus status = ReminderStatus.open,
  }) => ScheduledReminder(
    reminder: Reminder(
      id: 'custom:$id',
      itemId: 'i1',
      type: ReminderType.custom,
      title: title,
      dueDate: due,
      repeatDays: repeat,
      status: status,
      notificationId: 1,
      createdAt: created,
      updatedAt: created,
    ),
    itemName: 'Washer',
    warrantyEnd: null,
  );

  late FakeReminderStore store;
  late int rescheduled;

  Future<void> pumpTab(
    WidgetTester tester,
    List<ScheduledReminder> reminders,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    store = FakeReminderStore(reminders)..itemNames['i1'] = 'Washer';
    rescheduled = 0;
    final router = GoRouter(
      initialLocation: '/reminders',
      routes: [
        GoRoute(
          path: '/reminders',
          builder: (context, state) => const RemindersPage(),
        ),
        GoRoute(
          path: '/reminder/new',
          builder: (context, state) =>
              ReminderFormPage(itemId: state.uri.queryParameters['item']),
        ),
        GoRoute(
          path: '/reminder/:id/edit',
          builder: (context, state) =>
              ReminderFormPage(reminderId: state.pathParameters['id']),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...reminderOverrides(store, reschedule: () async => rescheduled++),
          clockProvider.overrideWithValue(DateTime.now),
          itemRepositoryProvider.overrideWithValue(
            FakeItemRepo(
              items: [Item(id: 'i1', name: 'Washer')],
            ),
          ),
          initialSettingsProvider.overrideWithValue(const {}),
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
  }

  testWidgets('creating a reminder shows it under Upcoming in its group', (
    tester,
  ) async {
    await pumpTab(tester, const []);
    await tester.tap(find.byTooltip('Add reminder'));
    await tester.pumpAndSettle();
    expect(find.text('New reminder'), findsOneWidget);

    await tester.tap(find.byType(DropdownMenu<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Washer').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Clean the filter',
    );
    await tester.tap(find.byType(DateField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Every n days'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextField, 'Days between reminders'),
      '90',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    final saved = store.all.single.reminder;
    expect(saved.type, ReminderType.custom);
    expect(saved.itemId, 'i1');
    expect(saved.title, 'Clean the filter');
    expect(saved.dueDate, today);
    expect(saved.repeatDays, 90);
    expect(rescheduled, 1);

    expect(find.text('Upcoming (1)'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Clean the filter'), findsOneWidget);
    expect(find.textContaining('Repeats every 90 days'), findsOneWidget);
  });

  testWidgets('the form says what is missing', (tester) async {
    await pumpTab(tester, const []);
    await tester.tap(find.byTooltip('Add reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Choose an item'), findsOneWidget);
    expect(find.text('Enter a title'), findsOneWidget);
    expect(find.text('Choose a date'), findsOneWidget);
    expect(store.saves, 0);
  });

  testWidgets('deleting a reminder can be undone', (tester) async {
    await pumpTab(tester, [custom('c1', due: today + 3)]);
    await tester.tap(find.byIcon(AppIcons.dotsThreeVertical));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(store.all, isEmpty);
    expect(find.text('Reminder deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.all.single.reminder.id, 'custom:c1');
    expect(find.text('Clean the filter'), findsOneWidget);
  });

  testWidgets('editing changes the title and the date moves the snooze', (
    tester,
  ) async {
    await pumpTab(tester, [custom('c1', due: today + 3)]);
    await tester.tap(find.byIcon(AppIcons.dotsThreeVertical));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit reminder'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Replace the filter',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(store.all.single.reminder.title, 'Replace the filter');
    expect(find.text('Replace the filter'), findsOneWidget);
  });

  testWidgets(
    'done on a repeating reminder adds the next one, Undo removes it',
    (tester) async {
      await pumpTab(tester, [custom('c1', due: today + 1, repeat: 30)]);
      await tester.tap(find.widgetWithText(FilledButton, 'Done'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        ),
      );
      await tester.pumpAndSettle();
      final all = store.all.map((r) => r.reminder).toList();
      expect(all.length, 2);
      expect(all.where((r) => r.status == ReminderStatus.done).length, 1);
      final next = all.firstWhere((r) => r.status == ReminderStatus.open);
      expect(next.dueDate, today + 31);
      expect(next.title, 'Clean the filter');

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(store.all.length, 1);
      expect(store.all.single.reminder.status, ReminderStatus.open);
      expect(store.all.single.reminder.id, 'custom:c1');
    },
  );

  testWidgets('snoozing a custom reminder moves it a week on', (tester) async {
    await pumpTab(tester, [custom('c1', due: today + 1)]);
    await tester.tap(find.text('Snooze 7 days'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(store.all.single.reminder.snoozedUntil, today + 7);
  });

  testWidgets('a done reminder in the Done list has no menu and no buttons', (
    tester,
  ) async {
    await pumpTab(tester, [
      custom('c1', due: today, status: ReminderStatus.done),
    ]);
    await tester.tap(find.text('Done').first);
    await tester.pumpAndSettle();
    expect(find.text('Clean the filter'), findsOneWidget);
    expect(find.byIcon(AppIcons.dotsThreeVertical), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Done'), findsNothing);
  });
}
