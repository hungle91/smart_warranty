import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/locale_resolver.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/checkup/presentation/checkup_page.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/support_directory/domain/support_directory.dart';
import 'package:smart_warranty/features/support_directory/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';
import '../../support/golden.dart';
import '../../support/reminder_fakes.dart';

final _now = DateTime(2026, 12, 24, 9);

void main() {
  setUpAll(setUpGoldens);
  setUpAll(() => initializeDateFormatting());

  late FakeReminderStore store;
  final launched = <Uri>[];

  Item tv({String? brand}) => Item(
    id: 'i1',
    name: 'Tivi Sony',
    brand: brand,
    categoryId: 'sys_cat_television',
    warranty: WarrantyUntil(DateTime.utc(2027, 1, 13)),
  );

  ScheduledReminder reminder(int offset, {required int due}) =>
      ScheduledReminder(
        reminder: Reminder(
          id: 'warranty:i1:$offset',
          itemId: 'i1',
          type: ReminderType.warrantyAuto,
          dueDate: due,
          notificationId: offset,
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
        itemName: 'Tivi Sony',
        warrantyEnd: due + offset,
      );

  Future<void> pump(
    WidgetTester tester, {
    Item? item,
    List<ScheduledReminder> reminders = const [],
    List<Attachment> files = const [],
    SupportContact? contact,
    bool support = false,
    Size size = const Size(420, 1400),
    double textScale = 1,
    Locale locale = const Locale('vi'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    launched.clear();
    store = FakeReminderStore(reminders);
    final attachments = FakeAttachmentBackend()..existing['i1'] = files;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/item/i1/checkup'),
              child: const Text('home'),
            ),
          ),
        ),
        GoRoute(
          path: '/item/:id/checkup',
          builder: (_, state) =>
              CheckupPage(itemId: state.pathParameters['id']!),
        ),
        for (final path in ['/attachment/:id', '/item/:id/support'])
          GoRoute(
            path: path,
            builder: (_, state) => Scaffold(body: Text('at ${state.uri}')),
          ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          ...attachments.overrides,
          ...reminderOverrides(store),
          itemRepositoryProvider.overrideWithValue(
            FakeItemRepo(items: [item ?? tv()]),
          ),
          initialSettingsProvider.overrideWithValue(const {}),
          clockProvider.overrideWithValue(() => _now),
          supportEnabledProvider.overrideWithValue(support),
          cachedSupportContactProvider.overrideWith((ref, _) async => contact),
          urlLauncherProvider.overrideWithValue((uri) async {
            launched.add(uri);
            return true;
          }),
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
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
  }

  Finder finish() => find.widgetWithText(FilledButton, 'Ổn cả');
  bool enabled(WidgetTester tester) =>
      tester.widget<FilledButton>(finish()).onPressed != null;

  Future<void> answerAllOk(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('Ổn').at(i));
      await tester.pump();
    }
  }

  testWidgets('needs every answer, then closes the due reminder with Undo', (
    tester,
  ) async {
    final today = toEpochDay(_now);
    await pump(
      tester,
      reminders: [
        reminder(30, due: today - 10),
        reminder(7, due: today + 13),
      ],
    );
    expect(find.text('Loa rõ, không rè'), findsOneWidget);
    expect(enabled(tester), isFalse);
    await answerAllOk(tester);
    expect(enabled(tester), isTrue);

    await tester.tap(finish());
    await tester.pumpAndSettle();
    expect(find.byType(CheckupPage), findsNothing);
    ReminderStatus status(int offset) =>
        store.byId('warranty:i1:$offset').reminder.status;
    expect(status(30), ReminderStatus.done);
    expect(status(7), ReminderStatus.open);

    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(status(30), ReminderStatus.open);
  });

  testWidgets('with no reminder due it only says that all is well', (
    tester,
  ) async {
    await pump(tester, reminders: [reminder(7, due: toEpochDay(_now) + 13)]);
    await answerAllOk(tester);
    await tester.tap(finish());
    await tester.pumpAndSettle();
    expect(find.text('Mọi thứ đều ổn'), findsOneWidget);
    expect(find.text('Hoàn tác'), findsNothing);
    expect(store.saves, 0);
  });

  testWidgets('a failed save keeps the page and its answers', (tester) async {
    await pump(tester, reminders: [reminder(30, due: toEpochDay(_now))]);
    store.failSaves = true;
    await answerAllOk(tester);
    await tester.tap(finish());
    await tester.pumpAndSettle();
    expect(find.byType(CheckupPage), findsOneWidget);
    expect(enabled(tester), isTrue);
  });

  testWidgets('one problem is enough to offer the claim, reminder stays open', (
    tester,
  ) async {
    await pump(
      tester,
      item: tv(brand: 'LG'),
      reminders: [reminder(30, due: toEpochDay(_now))],
      support: true,
      contact: SupportContact(
        brandKey: 'lg',
        aliases: const [],
        supportUrl: Uri.parse('https://www.lg.com/vn/support'),
        phones: const ['1800 1503'],
        email: null,
        verifiedOn: DateTime.utc(2026, 11, 1),
      ),
      files: [
        Attachment(
          id: 'r1',
          itemId: 'i1',
          kind: AttachmentKind.receipt,
          mimeType: 'image/jpeg',
          fileName: 'r1.jpg',
          blobPath: 'attachments/r1.enc',
          sizeBytes: 10,
          sha256: 'x',
          source: AttachmentSource.gallery,
          createdAt: DateTime.utc(2026),
        ),
      ],
    );
    await tester.tap(find.text('Có vấn đề').first);
    await tester.pump();
    expect(finish(), findsNothing);
    final claim = find.widgetWithText(FilledButton, 'Yêu cầu bảo hành');
    await tester.tap(claim);
    await tester.pumpAndSettle();
    expect(find.text('Hỗ trợ hãng'), findsOneWidget);
    expect(find.textContaining('nơi mua'), findsNothing);
    await tester.tap(find.text('Gọi 1800 1503'));
    await tester.pumpAndSettle();
    expect(launched, hasLength(1));

    await tester.tap(claim);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mở hóa đơn'));
    await tester.pumpAndSettle();
    expect(find.text('at /attachment/r1'), findsOneWidget);
    expect(store.saves, 0);
  });

  testWidgets('without papers or support it points to the seller', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Có vấn đề').first);
    await tester.pump();
    await tester.tap(find.text('Yêu cầu bảo hành'));
    await tester.pumpAndSettle();
    expect(find.textContaining('nơi mua'), findsOneWidget);
  });

  testWidgets('fits a small phone at 200% text in every language', (
    tester,
  ) async {
    for (final locale in AppLocalizations.supportedLocales) {
      await pump(
        tester,
        size: const Size(360, 640),
        textScale: 2,
        locale: locale,
      );
      expect(tester.takeException(), isNull, reason: localeTag(locale));
      await tester.drag(find.byType(ListView), const Offset(0, -4000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: localeTag(locale));
    }
  });
}
