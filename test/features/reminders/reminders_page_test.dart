import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/features/reminders/providers.dart';
import 'package:smart_warranty/app/app.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/motion.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/reminders/presentation/reminder_card.dart';
import 'package:smart_warranty/features/reminders/presentation/reminders_page.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/golden.dart' show loadAppFonts;
import '../../support/word_breaks.dart';
import '../../support/fakes.dart';
import '../../support/reminder_fakes.dart';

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
    bool? notifications,
    String? itemId,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    store = FakeReminderStore(reminders);
    rescheduled = 0;
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => RemindersPage(itemId: itemId),
        ),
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
          if (notifications != null)
            notificationPermissionProvider.overrideWithValue(
              FakeNotificationPermission(notifications),
            ),
          clockProvider.overrideWithValue(() => now),
          initialSettingsProvider.overrideWithValue(const {}),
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
      reminder('Tv', due: today, offset: 5),
      reminder('Fan', due: today + 3, offset: 10),
      reminder('Oven', due: today + 9, offset: 10),
      reminder('Lamp', due: today + 40, offset: 10),
      reminder('Kettle', due: today - 2, offset: 5),
      reminder('Closed', due: today, status: ReminderStatus.done),
      reminder('Auto closed', due: today, status: ReminderStatus.dismissed),
    ]);
    expect(find.text('Upcoming (4)'), findsOneWidget);
    expect(find.text('Overdue (1)'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('This month'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);
    expect(find.text('Kettle'), findsNothing);
    expect(find.text('Auto closed'), findsNothing);

    await tester.tap(find.text('Overdue (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Kettle'), findsOneWidget);

    await tester.tap(find.text('Done').first);
    await tester.pumpAndSettle();
    expect(find.text('Closed'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Done'), findsNothing);
  });

  Color? doneColor(WidgetTester tester) => tester
      .widget<Material>(
        find.descendant(
          of: find.widgetWithText(FilledButton, 'Done'),
          matching: find.byType(Material),
        ),
      )
      .color;

  testWidgets('Done is filled on today and overdue cards, tonal otherwise', (
    tester,
  ) async {
    final primary = buildTheme(Brightness.light).colorScheme.primary;
    await pumpPage(tester, [reminder('Later', due: today + 1)]);
    expect(doneColor(tester), isNot(primary));

    await pumpPage(tester, [reminder('Now', due: today)]);
    expect(doneColor(tester), primary);

    await pumpPage(tester, [reminder('Kettle', due: today - 1)]);
    await tester.tap(find.text('Overdue (1)'));
    await tester.pumpAndSettle();
    expect(doneColor(tester), primary);
  });

  testWidgets(
    'the list of one item is titled Reminders with the item name in the '
    'list',
    (tester) async {
      await pumpPage(tester, [
        reminder('Washer', due: today + 1),
        reminder('Kettle', due: today + 2),
      ], itemId: 'Washer');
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
      expect(
        find.descendant(
          of: find.byType(CustomScrollView),
          matching: find.text('Washer'),
        ),
        findsNWidgets(2),
      );
      expect(find.text('Kettle'), findsNothing);
    },
  );

  testWidgets('Done gives a light haptic', (tester) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpPage(tester, [reminder('Washer', due: today + 1, offset: 20)]);
    await tester.tap(find.text('Snooze 7 days'));
    await tester.pumpAndSettle();
    expect(haptics, isEmpty);

    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    expect(haptics, ['HapticFeedbackType.lightImpact']);
  });

  testWidgets('the card shows the name, time left from today and the next '
      'reminder', (tester) async {
    await pumpPage(tester, [reminder('Washer', due: today + 1, offset: 7)]);
    expect(find.text('Washer'), findsOneWidget);
    expect(find.text('8 days left · End date: 11/26/2026'), findsOneWidget);
    expect(find.text('Next reminder: 11/19/2026, 9:00 AM'), findsOneWidget);
  });

  testWidgets('several open reminders of one item show as one card', (
    tester,
  ) async {
    await pumpPage(tester, [
      reminder('Washer', due: today + 1, offset: 7),
      reminder('Washer', due: today + 8, offset: 0),
    ]);
    expect(find.text('Upcoming (1)'), findsOneWidget);
    expect(find.text('Washer'), findsOneWidget);
    expect(find.textContaining('Later reminders:'), findsOneWidget);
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
    await tester.drag(find.text('Washer'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(store.saves, 0);
    expect(find.text('Washer'), findsOneWidget);
  });

  testWidgets('Done moves the reminder to Done and Undo brings it back', (
    tester,
  ) async {
    await pumpPage(tester, [reminder('Washer', due: today + 1, offset: 7)]);
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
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

  testWidgets('crossing the swipe threshold gives one selection click', (
    tester,
  ) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpPage(tester, [reminder('Washer', due: today + 1, offset: 30)]);
    final width = tester.getSize(find.byType(Dismissible)).width;
    final g = await tester.startGesture(tester.getCenter(find.text('Washer')));
    await g.moveBy(Offset(width * 0.5, 0));
    await tester.pump();
    expect(haptics, isEmpty);
    await g.moveBy(Offset(width * 0.5, 0));
    await tester.pump();
    await g.moveBy(Offset(width * 0.2, 0));
    await tester.pump();
    expect(haptics, ['HapticFeedbackType.selectionClick']);
    await g.moveBy(Offset(-width * 0.5, 0));
    await g.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a short swipe does nothing', (tester) async {
    await pumpPage(tester, [reminder('Washer', due: today + 1, offset: 30)]);
    final width = tester.getSize(find.byType(Dismissible)).width;
    await tester.drag(find.text('Washer'), Offset(width * 0.5, 0));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Washer'), Offset(-width * 0.5, 0));
    await tester.pumpAndSettle();
    expect(store.saves, 0);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Upcoming (1)'), findsOneWidget);
  });

  testWidgets('swiping right marks done and swiping left snoozes', (
    tester,
  ) async {
    await pumpPage(tester, [
      reminder('Washer', due: today + 1, offset: 7),
      reminder('Fridge', due: today + 2, offset: 30),
    ]);
    await tester.drag(find.text('Washer'), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(
      store.byId('warranty:Washer:7').reminder.status,
      ReminderStatus.done,
    );

    await tester.drag(find.text('Fridge'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(store.byId('warranty:Fridge:30').reminder.snoozedUntil, today + 9);
    expect(find.text('Snoozed for 7 days'), findsOneWidget);
  });

  testWidgets('Undo restores a snoozed reminder', (tester) async {
    await pumpPage(tester, [reminder('Washer', due: today + 1, offset: 30)]);
    await tester.tap(find.text('Snooze 7 days'));
    await tester.pumpAndSettle();
    expect(store.all.single.reminder.snoozedUntil, today + 8);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.all.single.reminder.snoozedUntil, isNull);
  });

  testWidgets('the empty states use the agreed wording', (tester) async {
    await pumpPage(tester, const [], locale: 'vi');
    expect(find.text('Chưa có nhắc sắp tới'), findsOneWidget);
    expect(
      find.text('Nhắc bảo hành và nhắc tự tạo sẽ hiện ở đây.'),
      findsOneWidget,
    );
    expect(find.textContaining('30 ngày'), findsNothing);
    await tester.tap(find.text('Quá hạn (0)'));
    await tester.pumpAndSettle();
    expect(find.text('Không có nhắc quá hạn'), findsOneWidget);
    expect(
      find.text('Nhắc đã quá hạn mà chưa xong sẽ hiện ở đây.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Đã xong'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có nhắc hoàn thành'), findsOneWidget);
    expect(
      find.text('Nhắc bạn đánh dấu đã xong sẽ hiện ở đây.'),
      findsOneWidget,
    );
  });

  testWidgets('tapping a card opens the item', (tester) async {
    await pumpPage(tester, [reminder('Washer', due: today + 1, offset: 7)]);
    await tester.tap(find.text('Washer'));
    await tester.pumpAndSettle();
    expect(find.text('detail Washer'), findsOneWidget);
  });

  testWidgets('a reminder past the warranty end says it expired', (
    tester,
  ) async {
    await pumpPage(tester, [reminder('Washer', due: today - 1)]);
    await tester.tap(find.text('Overdue (1)'));
    await tester.pumpAndSettle();
    expect(
      find.text('Expired yesterday · End date: 11/17/2026'),
      findsOneWidget,
    );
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

  testWidgets('the tab badge caps at 99+ and reads the real count', (
    tester,
  ) async {
    final shellStore = FakeReminderStore([
      for (var i = 0; i < 120; i++) reminder('I$i', due: today - 1, offset: 5),
    ]);
    final semantics = tester.ensureSemantics();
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
    final bar = find.byType(NavigationBar);
    expect(
      find.descendant(of: bar, matching: find.text('99+')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: bar,
        matching: find.bySemanticsLabel(
          RegExp(r'^120 reminders need attention\nReminders'),
        ),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('the title says how many need attention, as the badge counts', (
    tester,
  ) async {
    await pumpPage(tester, [
      reminder('A', due: today - 3, offset: 5),
      reminder('B', due: today, offset: 5),
      reminder('C', due: today + 1, offset: 5),
    ]);
    expect(find.text('2 reminders need attention'), findsOneWidget);
  });

  testWidgets('one needing attention reads in the singular', (tester) async {
    await pumpPage(tester, [reminder('A', due: today, offset: 5)]);
    expect(find.text('1 reminder needs attention'), findsOneWidget);
  });

  testWidgets('nothing needing attention shows no count', (tester) async {
    await pumpPage(tester, [reminder('C', due: today + 1, offset: 5)]);
    expect(find.textContaining('attention'), findsNothing);
  });

  testWidgets("one item's reminders show no attention count", (tester) async {
    await pumpPage(tester, [
      reminder('A', due: today - 3, offset: 5),
    ], itemId: 'A');
    expect(find.textContaining('attention'), findsNothing);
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

  testWidgets('another segment fades its list in', (tester) async {
    await pumpPage(tester, [
      reminder('Tv', due: today + 3, offset: 5),
      reminder('Late', due: today - 2, offset: 5),
    ]);
    double opacity() => tester
        .widget<SliverFadeTransition>(find.byType(SliverFadeTransition))
        .opacity
        .value;
    expect(opacity(), 1);

    await tester.tap(find.textContaining('Overdue'));
    await tester.pump();
    await tester.pump(Motion.fast ~/ 2);
    expect(opacity(), inExclusiveRange(0, 1));
    expect(find.text('Late'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(opacity(), 1);
  });

  testWidgets('each segment keeps its own scroll position', (tester) async {
    await pumpPage(tester, [
      for (var i = 0; i < 10; i++)
        reminder('Tv $i', due: today + 3 + i, offset: 5),
      reminder('Late', due: today - 2, offset: 5),
    ], size: const Size(360, 500));
    double offset() => tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .pixels;

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    final upcoming = offset();
    expect(upcoming, greaterThan(0));

    final bar = find.byWidgetPredicate((w) => w is SegmentedButton);
    final barElement = tester.element(bar);

    await tester.tap(find.textContaining('Overdue'));
    await tester.pumpAndSettle();
    expect(offset(), 0);
    // Kept mounted, so a screen reader or keyboard keeps its focus on it.
    expect(identical(tester.element(bar), barElement), isTrue);

    await tester.tap(find.textContaining('Upcoming'));
    await tester.pumpAndSettle();
    expect(offset(), upcoming);
  });

  // Last: the real fonts stay loaded for the rest of the file.
  group('large text', () {
    setUpAll(loadAppFonts);

    testWidgets('at 200% the title and banner scroll away and a card fits', (
      tester,
    ) async {
      // 640 dp minus the status bar and the NavigationBar of the tab.
      const height = 540.0;
      await pumpPage(
        tester,
        [
          for (var i = 0; i < 4; i++)
            reminder('Tv $i', due: today + 3 + i, offset: 5),
        ],
        textScale: 2,
        size: const Size(360, height),
        notifications: false,
      );
      expect(find.text('Turn on'), findsOneWidget);

      // A card is taller than what a pinned segment would leave.
      await tester.ensureVisible(find.byType(ReminderCard).first);
      await tester.pumpAndSettle();

      expect(find.text('Reminders').hitTestable(), findsNothing);
      final card = tester.getRect(find.byType(ReminderCard).first);
      expect(card.top, greaterThanOrEqualTo(0));
      expect(card.bottom, lessThanOrEqualTo(height));
    });

    testWidgets('segments and banner keep words whole at large text', (
      tester,
    ) async {
      await pumpPage(
        tester,
        [reminder('Tv', due: today + 3, offset: 5)],
        textScale: 2,
        size: const Size(360, 2400),
        notifications: false,
      );
      expect(find.text('Turn on'), findsOneWidget);
      expect(brokenWords(tester, find.byType(Scaffold).first), isEmpty);
    });
  });
}
