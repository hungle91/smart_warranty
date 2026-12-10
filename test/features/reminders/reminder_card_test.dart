import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/app/theme/status_colors.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/reminders/domain/reminder_board.dart';
import 'package:smart_warranty/features/reminders/presentation/reminder_card.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  final today = toEpochDay(DateTime.utc(2026, 11, 30));
  final created = DateTime.utc(2026, 1, 1);

  ScheduledReminder reminder(
    String name, {
    required int due,
    required int end,
    int? snoozedUntil,
    ReminderStatus status = ReminderStatus.open,
    ReminderType type = ReminderType.warrantyAuto,
    String? title,
    int repeatDays = 0,
  }) => ScheduledReminder(
    reminder: Reminder(
      id: 'warranty:$name:${end - due}',
      itemId: name,
      type: type,
      title: title ?? name,
      repeatDays: repeatDays,
      dueDate: due,
      status: status,
      snoozedUntil: snoozedUntil,
      notificationId: 1,
      createdAt: created,
      updatedAt: created,
    ),
    itemName: name,
    warrantyEnd: end,
  );

  ReminderBoard board(List<ScheduledReminder> rs) =>
      buildReminderBoard(rs, today: today, firstDayOfWeek: 1);

  Future<void> pumpCard(
    WidgetTester tester,
    ReminderEntry entry, {
    bool overdue = false,
    bool comfort = false,
    bool highlighted = false,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light, comfort: comfort),
        locale: const Locale('vi'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ReminderCard(
            entry: entry,
            overdue: overdue,
            highlighted: highlighted,
            onTap: () {},
          ),
        ),
      ),
    );
  }

  Color iconColor(WidgetTester tester) => tester
      .widget<Icon>(
        find
            .descendant(
              of: find.byType(ReminderCard),
              matching: find.byType(Icon),
            )
            .first,
      )
      .color!;

  final tvEnd = toEpochDay(DateTime.utc(2026, 12, 20));
  final phoneEnd = toEpochDay(DateTime.utc(2026, 12, 25));
  final fridgeEnd = toEpochDay(DateTime.utc(2027, 3, 15));

  testWidgets('time left counts from today, as on Home', (tester) async {
    final b = board([
      reminder('Tivi QLED', due: tvEnd - 7, end: tvEnd),
      reminder('Tivi QLED', due: tvEnd, end: tvEnd),
      reminder('Điện thoại', due: phoneEnd - 7, end: phoneEnd),
      reminder('Tủ lạnh', due: fridgeEnd - 30, end: fridgeEnd),
    ]);
    final entries = {
      for (final e in b.upcoming.expand((g) => g.entries)) e.source.itemName: e,
    };

    await pumpCard(tester, entries['Tivi QLED']!);
    expect(find.text('Tivi QLED'), findsOneWidget);
    expect(find.text('Còn 20 ngày · Hết hạn 20/12/2026'), findsOneWidget);
    expect(find.text('Nhắc lần tới: 13/12/2026, 09:00'), findsOneWidget);
    expect(find.text('Các lần nhắc sau: 20/12/2026'), findsOneWidget);
    expect(iconColor(tester), StatusColors.light.expiringSoon.fg);

    await pumpCard(tester, entries['Điện thoại']!);
    expect(find.text('Còn 25 ngày · Hết hạn 25/12/2026'), findsOneWidget);
    expect(find.text('Nhắc lần tới: 18/12/2026, 09:00'), findsOneWidget);

    await pumpCard(tester, entries['Tủ lạnh']!);
    expect(find.text('Còn 3 tháng · Hết hạn 15/3/2027'), findsOneWidget);
    expect(find.text('Nhắc lần tới: 13/2/2027, 09:00'), findsOneWidget);
    expect(iconColor(tester), isNot(StatusColors.light.expiringSoon.fg));
  });

  testWidgets('a snoozed reminder shows the day it was snoozed to', (
    tester,
  ) async {
    final b = board([
      reminder(
        'Tivi QLED',
        due: today - 1,
        end: tvEnd,
        snoozedUntil: today + 6,
      ),
    ]);
    await pumpCard(tester, b.upcoming.single.entries.single);
    expect(find.text('Còn 20 ngày · Hết hạn 20/12/2026'), findsOneWidget);
    expect(find.text('Nhắc lần tới: 6/12/2026, 09:00'), findsOneWidget);
  });

  testWidgets('a reminder due today shows today as the next reminder', (
    tester,
  ) async {
    final b = board([reminder('Tivi QLED', due: today, end: today + 7)]);
    await pumpCard(tester, b.upcoming.single.entries.single);
    expect(find.text('Còn 7 ngày · Hết hạn 7/12/2026'), findsOneWidget);
    expect(find.text('Nhắc lần tới: 30/11/2026, 09:00'), findsOneWidget);
  });

  testWidgets('the last day says so, as on Home', (tester) async {
    final b = board([reminder('Tivi QLED', due: today, end: today)]);
    await pumpCard(tester, b.upcoming.single.entries.single);
    expect(
      find.text('Hôm nay là ngày cuối bảo hành · Hết hạn 30/11/2026'),
      findsOneWidget,
    );
    expect(iconColor(tester), StatusColors.light.expiringSoon.fg);
  });

  testWidgets('an overdue reminder shows when it was due', (tester) async {
    final b = board([reminder('Tivi QLED', due: today - 2, end: today + 5)]);
    await pumpCard(tester, b.overdue.single, overdue: true);
    expect(find.text('Còn 5 ngày · Hết hạn 5/12/2026'), findsOneWidget);
    expect(find.text('Đã nhắc: 28/11/2026, 09:00'), findsOneWidget);
    expect(iconColor(tester), StatusColors.light.expiringSoon.fg);
  });

  testWidgets('an overdue reminder takes its color from the warranty', (
    tester,
  ) async {
    final b = board([
      reminder('Tủ lạnh', due: today - 2, end: fridgeEnd),
      reminder('Quạt', due: today - 3, end: today - 1),
    ]);
    final byName = {for (final e in b.overdue) e.source.itemName: e};

    await pumpCard(tester, byName['Tủ lạnh']!, overdue: true);
    expect(find.byIcon(AppIcons.warningCircle), findsOneWidget);
    expect(iconColor(tester), isNot(StatusColors.light.expired.fg));
    expect(iconColor(tester), isNot(StatusColors.light.expiringSoon.fg));

    await pumpCard(tester, byName['Quạt']!, overdue: true);
    expect(iconColor(tester), StatusColors.light.expired.fg);
  });

  testWidgets('an overdue custom reminder stays neutral', (tester) async {
    final b = board([
      reminder(
        'Vệ sinh máy lạnh',
        due: today - 2,
        end: today - 1,
        type: ReminderType.custom,
      ),
    ]);
    await pumpCard(tester, b.overdue.single, overdue: true);
    expect(find.byIcon(AppIcons.warningCircle), findsOneWidget);
    expect(iconColor(tester), isNot(StatusColors.light.expired.fg));
    expect(iconColor(tester), isNot(StatusColors.light.expiringSoon.fg));
  });

  group('a custom reminder', () {
    ScheduledReminder custom({
      required int due,
      ReminderStatus status = ReminderStatus.open,
      int repeatDays = 0,
    }) => reminder(
      'Máy lạnh',
      due: due,
      end: due + 365,
      type: ReminderType.custom,
      title: 'Vệ sinh lưới lọc',
      status: status,
      repeatDays: repeatDays,
    );

    testWidgets('shows its item, next reminder and repeat on their own lines', (
      tester,
    ) async {
      final b = board([custom(due: today + 3, repeatDays: 90)]);
      await pumpCard(tester, b.upcoming.single.entries.single);
      expect(find.text('Vệ sinh lưới lọc'), findsOneWidget);
      expect(find.text('Máy lạnh'), findsOneWidget);
      expect(find.text('Nhắc lần tới: 3/12/2026, 09:00'), findsOneWidget);
      expect(find.text('Lặp mỗi 90 ngày'), findsOneWidget);
    });

    testWidgets('without a repeat has no repeat line', (tester) async {
      final b = board([custom(due: today + 3)]);
      await pumpCard(tester, b.upcoming.single.entries.single);
      expect(find.textContaining('Lặp mỗi'), findsNothing);
    });

    testWidgets('overdue says when it reminded', (tester) async {
      final b = board([custom(due: today - 2)]);
      await pumpCard(tester, b.overdue.single, overdue: true);
      expect(find.text('Đã nhắc: 28/11/2026, 09:00'), findsOneWidget);
    });

    testWidgets('done keeps its date and time without a prefix', (
      tester,
    ) async {
      final b = board([custom(due: today - 2, status: ReminderStatus.done)]);
      await pumpCard(tester, b.done.single);
      expect(find.text('28/11/2026 · 09:00'), findsOneWidget);
      expect(find.textContaining('Đã nhắc'), findsNothing);
    });
  });

  testWidgets('a done reminder has no reminder time', (tester) async {
    final b = board([
      reminder(
        'Tivi QLED',
        due: tvEnd - 7,
        end: tvEnd,
        status: ReminderStatus.done,
      ),
    ]);
    await pumpCard(tester, b.done.single);
    expect(find.text('Còn 20 ngày · Hết hạn 20/12/2026'), findsOneWidget);
    expect(find.textContaining('Nhắc lần tới'), findsNothing);
    expect(find.textContaining('Đã nhắc'), findsNothing);
  });

  testWidgets('a highlighted card is tinted and has no border', (tester) async {
    final entry = board([reminder('Tivi QLED', due: today, end: today + 40)])
        .upcoming
        .single
        .entries
        .single;
    BoxDecoration decoration() =>
        tester
                .widget<Container>(
                  find
                      .descendant(
                        of: find.byType(ReminderCard),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;

    await pumpCard(tester, entry);
    final plain = decoration().color;
    expect(decoration().border, isNull);

    await pumpCard(tester, entry, highlighted: true);
    expect(decoration().border, isNull);
    expect(decoration().color, isNot(plain));
  });

  testWidgets('Comfort View drops the later reminder days', (tester) async {
    final b = board([
      reminder('Tivi QLED', due: tvEnd - 7, end: tvEnd),
      reminder('Tivi QLED', due: tvEnd, end: tvEnd),
    ]);
    await pumpCard(tester, b.upcoming.single.entries.single, comfort: true);
    expect(find.text('Nhắc lần tới: 13/12/2026, 09:00'), findsOneWidget);
    expect(find.textContaining('Các lần nhắc sau'), findsNothing);
  });
}
