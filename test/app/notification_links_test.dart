import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/notification_links.dart';
import 'package:smart_warranty/app/router.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/checkup/presentation/checkup_page.dart';
import 'package:smart_warranty/features/items/application/home_query.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_health.dart';
import 'package:smart_warranty/features/items/presentation/home_overview.dart';
import 'package:smart_warranty/features/items/presentation/home_page.dart';
import 'package:smart_warranty/features/items/presentation/item_detail_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reminders/domain/notification_link.dart';
import 'package:smart_warranty/features/reminders/presentation/reminders_page.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../support/attachment_fakes.dart';
import '../support/fakes.dart';
import '../support/reminder_fakes.dart';

class _Asked extends HomeRequestController {
  _Asked(this._request);

  final HomeRequest _request;

  @override
  HomeRequest? build() => _request;
}

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  const id = '0f8fad5b-d9cb-469f-a165-70867728950e';
  late GoRouter router;

  Future<void> pumpApp(
    WidgetTester tester, {
    List<Item>? items,
    HomeRequest? asked,
  }) async {
    router = createRouter();
    final attachments = FakeAttachmentBackend();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...attachments.overrides,
          if (asked != null)
            homeRequestProvider.overrideWith(() => _Asked(asked)),
          ...reminderOverrides(FakeReminderStore()),
          itemRepositoryProvider.overrideWithValue(
            FakeItemRepo(
              items: items ?? [Item(id: id, name: 'Tủ lạnh LG')],
            ),
          ),
          initialSettingsProvider.overrideWithValue(const {}),
          settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(),
          ),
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

  Future<void> open(
    WidgetTester tester,
    String? payload, {
    bool exists = true,
    bool covered = false,
  }) async {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await openNotificationLink(
      router,
      (_) async => exists,
      payload,
      isCovered: (_) async => covered,
      clearHomeFilters: container
          .read(homeFiltersProvider.notifier)
          .clearFilters,
      askHome: container.read(homeRequestProvider.notifier).ask,
    );
    await tester.pumpAndSettle();
  }

  String location() =>
      router.routerDelegate.currentConfiguration.uri.toString();

  testWidgets('a valid item payload opens the detail, Back returns Home', (
    tester,
  ) async {
    await pumpApp(tester);
    await open(tester, 'sw://item/$id?r=warranty%3A$id%3A7');
    expect(find.byType(ItemDetailPage), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(ItemDetailPage), findsNothing);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('a warranty reminder opens the check-up over the detail', (
    tester,
  ) async {
    await pumpApp(tester);
    await open(tester, 'sw://item/$id?r=warranty%3A$id%3A30', covered: true);
    expect(find.byType(CheckupPage), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(CheckupPage), findsNothing);
    expect(find.byType(ItemDetailPage), findsOneWidget);
  });

  testWidgets('a malformed id is refused and lands on Home', (tester) async {
    await pumpApp(tester);
    await open(tester, 'sw://item/not-an-id');
    expect(location(), '/');
  });

  testWidgets('a deleted item lands on Home', (tester) async {
    await pumpApp(tester);
    await open(tester, 'sw://item/$id', exists: false);
    expect(location(), '/');
  });

  testWidgets('item reminders open over the detail, Back returns to it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);
    router.push('/item/$id');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reminders (0 upcoming)'));
    await tester.pumpAndSettle();
    expect(find.byType(RemindersPage), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Reminders'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.text('Tủ lạnh LG'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(RemindersPage), findsNothing);
    expect(find.byType(ItemDetailPage), findsOneWidget);
  });

  testWidgets('the reminders tab ignores an item filter in the link', (
    tester,
  ) async {
    await pumpApp(tester);
    router.go('/reminders?item=$id');
    await tester.pumpAndSettle();
    final page = tester.widget<RemindersPage>(find.byType(RemindersPage));
    expect(page.itemId, isNull);
  });

  testWidgets('only the monthly digest clears the Home filters', (
    tester,
  ) async {
    await pumpApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    container
        .read(homeFiltersProvider.notifier)
        .showMissing(MissingInfo.receipt);
    router.go('/settings');
    await tester.pumpAndSettle();

    await open(tester, 'sw://item/$id');
    expect(container.read(homeFiltersProvider).missing, MissingInfo.receipt);

    await open(tester, 'sw://home');
    expect(location(), '/');
    expect(container.read(homeFiltersProvider).missing, isNull);
    expect(find.byType(OverviewCard), findsOneWidget);
  });

  testWidgets('the reminders payload opens the reminders tab', (tester) async {
    await pumpApp(tester);
    await open(tester, 'sw://reminders');
    expect(location(), '/reminders');
  });

  testWidgets('the scan shortcut opens the quick add sheet on Home', (
    tester,
  ) async {
    await pumpApp(tester);
    router.go('/settings');
    await tester.pumpAndSettle();

    await open(tester, 'sw://scan');
    expect(location(), '/');
    expect(find.text('Add an item'), findsOneWidget);
  });

  testWidgets('the search shortcut clears the filters and focuses search', (
    tester,
  ) async {
    await pumpApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    container
        .read(homeFiltersProvider.notifier)
        .showMissing(MissingInfo.receipt);
    router.go('/settings');
    await tester.pumpAndSettle();

    await open(tester, 'sw://search');
    await tester.pump(const Duration(seconds: 1));
    expect(location(), '/');
    expect(container.read(homeFiltersProvider).missing, isNull);
    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(SearchBar),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.focusNode.hasFocus, isTrue);
  });

  testWidgets('a shortcut that starts the app is served once Home has loaded', (
    tester,
  ) async {
    await pumpApp(tester, asked: HomeRequest.search);
    await tester.pump(const Duration(seconds: 1));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(SearchBar),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.focusNode.hasFocus, isTrue);
    expect(container.read(homeRequestProvider), isNull);
  });

  test('a shortcut only opens Home while nothing can be added', () {
    for (final payload in ['sw://add', 'sw://scan', 'sw://search']) {
      expect(shortcutOrHome(payload, allowed: false), isNull);
      expect(shortcutOrHome(payload, allowed: true), payload);
    }
    expect(shortcutOrHome('sw://item/$id', allowed: false), 'sw://item/$id');
    expect(shortcutOrHome(null, allowed: false), isNull);
  });

  test('a request to Home is served once', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(homeRequestProvider.notifier).ask(HomeRequest.quickAdd);
    expect(
      container.read(homeRequestProvider.notifier).take(),
      HomeRequest.quickAdd,
    );
    expect(container.read(homeRequestProvider.notifier).take(), isNull);
  });
}
