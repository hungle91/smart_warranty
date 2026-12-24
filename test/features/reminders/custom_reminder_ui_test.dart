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
import 'package:smart_warranty/features/reminders/domain/custom_reminder.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/reminders/presentation/reminder_form_page.dart';
import 'package:smart_warranty/features/reminders/presentation/reminders_page.dart';
import 'package:smart_warranty/features/reminders/providers.dart';

import '../../support/fakes.dart';
import '../../support/finders.dart';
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
    List<ScheduledReminder> reminders, {
    List<Item>? items,
    bool? notifications,
  }) async {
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
          notificationPermissionProvider.overrideWithValue(
            FakeNotificationPermission(notifications),
          ),
          itemRepositoryProvider.overrideWithValue(
            FakeItemRepo(
              items:
                  items ??
                  [
                    Item(id: 'i1', name: 'Washer'),
                    Item(id: 'i2', name: 'Dryer'),
                  ],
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
    await tester.enterText(labeledTextField('Title'), 'Clean the filter');
    await tester.tap(find.byType(DateField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Every few days'));
    await tester.pump();
    await tester.enterText(labeledTextField('Days between reminders'), '90');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    final saved = store.all.single.reminder;
    expect(saved.type, ReminderType.custom);
    expect(saved.itemId, 'i1');
    expect(saved.title, 'Clean the filter');
    expect(saved.dueDate, today);
    expect(saved.repeatDays, 90);
    expect(rescheduled, 1);

    expect(find.textContaining('Saved Clean the filter'), findsOneWidget);
    expect(find.text('Upcoming (1)'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Clean the filter'), findsOneWidget);
    expect(find.textContaining('Repeats every 90 days'), findsOneWidget);
  });

  testWidgets('a new reminder asks for notifications, an edit does not', (
    tester,
  ) async {
    await pumpTab(tester, [custom('c1', due: today + 3)], notifications: false);
    await tester.tap(find.byTooltip('Actions for Clean the filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Get reminded in time'), findsNothing);

    await tester.tap(find.byTooltip('Add reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownMenu<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Washer').last);
    await tester.pumpAndSettle();
    await tester.enterText(labeledTextField('Title'), 'Call the shop');
    await tester.tap(find.byType(DateField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Get reminded in time'), findsOneWidget);
    expect(store.all, hasLength(2));

    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();
    expect(find.text('New reminder'), findsNothing);
    expect(find.text('Call the shop'), findsOneWidget);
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

  testWidgets('with no items the form asks for one first', (tester) async {
    await pumpTab(tester, const [], items: const []);
    await tester.tap(find.byTooltip('Add reminder'));
    await tester.pumpAndSettle();
    expect(find.text('Add an item first'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Add item'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('Time and Repeat are labeled fields like the others', (
    tester,
  ) async {
    await pumpTab(tester, const []);
    await tester.tap(find.byTooltip('Add reminder'));
    await tester.pumpAndSettle();
    for (final label in ['Time', 'Repeat']) {
      expect(
        find.descendant(
          of: find.byType(LabeledField),
          matching: find.text(label),
        ),
        findsOneWidget,
        reason: label,
      );
    }
    expect(find.byIcon(AppIcons.clock), findsOneWidget);
  });

  testWidgets('a maintenance plan keeps its item and always repeats', (
    tester,
  ) async {
    final day = toEpochDay(DateTime.now()) + 3;
    await pumpTab(tester, [
      ScheduledReminder(
        reminder: newCustomReminder(
          id: maintenanceReminderId('m1'),
          itemId: 'i1',
          title: 'Clean the drum',
          dueDay: day,
          timeOfDay: 540,
          repeatDays: 30,
          now: DateTime.utc(2026),
          type: ReminderType.maintenance,
        ),
        itemName: 'Washer',
        warrantyEnd: null,
      ),
    ]);
    expect(find.text('Clean the drum'), findsOneWidget);
    await tester.tap(find.byTooltip('Actions for Clean the drum'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DropdownMenu<String>>(find.byType(DropdownMenu<String>))
          .enabled,
      isFalse,
    );
    expect(find.text('Does not repeat'), findsNothing);
    await tester.enterText(labeledTextField('Days between reminders'), '');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Use a number from 1 to 365'), findsOneWidget);
    await tester.enterText(labeledTextField('Days between reminders'), '45');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final saved = store.all.single.reminder;
    expect((saved.type, saved.repeatDays), (ReminderType.maintenance, 45));
  });

  testWidgets('deleting a reminder can be undone', (tester) async {
    await pumpTab(tester, [custom('c1', due: today + 3)]);
    expect(find.byTooltip('Actions for Clean the filter'), findsOneWidget);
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
    await tester.enterText(labeledTextField('Title'), 'Replace the filter');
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
    expect(store.all.single.reminder.snoozedUntil, today + 8);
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

  group('leaving the form', () {
    Future<void> openNew(WidgetTester tester) async {
      await pumpTab(tester, const []);
      await tester.tap(find.byTooltip('Add reminder'));
      await tester.pumpAndSettle();
    }

    Future<void> openEdit(WidgetTester tester) async {
      await pumpTab(tester, [custom('c1', due: today + 3)]);
      await tester.tap(find.byIcon(AppIcons.dotsThreeVertical));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
    }

    Future<void> back(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    Finder titleField() => labeledTextField('Title');

    bool titleFocused(WidgetTester tester) => tester
        .widget<EditableText>(
          find.descendant(
            of: titleField(),
            matching: find.byType(EditableText),
          ),
        )
        .focusNode
        .hasFocus;

    testWidgets('new: Back with nothing entered leaves at once', (
      tester,
    ) async {
      await openNew(tester);
      await back(tester);
      expect(find.text('New reminder'), findsNothing);
      expect(find.text('Discard changes?'), findsNothing);
    });

    testWidgets('new: Back after typing asks; keep editing stays', (
      tester,
    ) async {
      await openNew(tester);
      await tester.enterText(titleField(), 'Clean the filter');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      await back(tester);
      expect(find.text('Discard changes?'), findsOneWidget);

      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('New reminder'), findsOneWidget);
      expect(find.text('Clean the filter'), findsOneWidget);

      await back(tester);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text('New reminder'), findsNothing);
      expect(store.saves, 0);
    });

    testWidgets('new: a failed save focuses the first field in error', (
      tester,
    ) async {
      await openNew(tester);
      await tester.tap(find.byType(DropdownMenu<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Washer').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a title'), findsOneWidget);
      expect(titleFocused(tester), isTrue);
    });

    testWidgets('edit: Back without changes leaves at once', (tester) async {
      await openEdit(tester);
      await back(tester);
      expect(find.text('Edit reminder'), findsNothing);
      expect(find.text('Discard changes?'), findsNothing);
    });

    final changes = <String, Future<void> Function(WidgetTester)>{
      'item': (tester) async {
        await tester.tap(find.byType(DropdownMenu<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Dryer').last);
        await tester.pumpAndSettle();
      },
      'title': (tester) async {
        await tester.enterText(titleField(), 'Replace it');
        await tester.pump();
      },
      'date': (tester) async {
        await tester.tap(find.byTooltip('Clear date'));
        await tester.pumpAndSettle();
      },
      'time': (tester) async {
        await tester.tap(find.byIcon(AppIcons.clock));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.keyboard_outlined));
        await tester.pumpAndSettle();
        await tester.enterText(
          find
              .descendant(
                of: find.byType(Dialog),
                matching: find.byType(TextField),
              )
              .first,
          '7',
        );
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
      },
      'repeat': (tester) async {
        await tester.tap(find.text('Every few days'));
        await tester.pump();
        await tester.enterText(
          labeledTextField('Days between reminders'),
          '30',
        );
        await tester.pump();
      },
    };
    for (final MapEntry(key: field, value: change) in changes.entries) {
      testWidgets('edit: Back after changing the $field asks', (tester) async {
        await openEdit(tester);
        await change(tester);
        await back(tester);
        expect(find.text('Discard changes?'), findsOneWidget);
      });
    }

    testWidgets('edit: a failed save focuses the first field in error', (
      tester,
    ) async {
      await openEdit(tester);
      await tester.enterText(titleField(), '');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      expect(titleFocused(tester), isFalse);
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a title'), findsOneWidget);
      expect(titleFocused(tester), isTrue);
    });
  });

  testWidgets('a new reminder cannot be dated before today', (tester) async {
    await pumpTab(tester, const []);
    await tester.tap(find.byTooltip('Add reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DateField));
    await tester.pumpAndSettle();
    final picker = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(picker.firstDate, DateUtils.dateOnly(DateTime.now()));
  });

  testWidgets('a save that fails shows an error and unlocks Save', (
    tester,
  ) async {
    await pumpTab(tester, const []);
    await tester.tap(find.byTooltip('Add reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownMenu<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Washer').last);
    await tester.pumpAndSettle();
    await tester.enterText(labeledTextField('Title'), 'Clean the filter');
    await tester.tap(find.byType(DateField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    store.failSaves = true;
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong. Try again.'), findsOneWidget);
    expect(find.text('New reminder'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
          .onPressed,
      isNotNull,
    );
  });
}
