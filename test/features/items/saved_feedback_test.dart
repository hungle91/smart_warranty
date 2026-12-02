import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/core/default_currency.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reminders/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';
import '../../support/reminder_fakes.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  Future<void> saveForm(
    WidgetTester tester, {
    Item? existing,
    bool notificationsAllowed = true,
    Map<String, String> settings = const {},
    int attachmentFailures = 0,
    bool fromDetail = false,
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final attachments = FakeAttachmentBackend()
      ..applyFailures = attachmentFailures;
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(
          path: '/item/:id',
          builder: (_, state) =>
              Scaffold(body: Text('detail ${state.pathParameters['id']}')),
        ),
        GoRoute(
          path: '/edit',
          builder: (_, _) => ItemFormPage(itemId: existing?.id),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...attachments.overrides,
          itemRepositoryProvider.overrideWithValue(
            FakeItemRepo(existing: existing),
          ),
          draftStoreProvider.overrideWithValue(FakeDraftStore()),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(const []),
          ),
          notificationPermissionProvider.overrideWithValue(
            FakeNotificationPermission(notificationsAllowed),
          ),
          initialSettingsProvider.overrideWithValue({
            'notif_primer_done': '1',
            ...settings,
          }),
          deviceLocaleProvider.overrideWithValue('en_US'),
          clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 9)),
        ],
        child: MaterialApp.router(
          locale: const Locale('en'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    if (fromDetail) router.push('/item/${existing!.id}');
    router.push('/edit');
    await tester.pumpAndSettle();
    if (existing == null) {
      await tester.enterText(find.byType(TextField).first, 'Fridge');
      await tester.pump();
    }
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
  }

  final warranted = Item(
    id: 'i1',
    name: 'Washer',
    purchaseDate: DateTime(2026, 6, 1),
    warranty: const WarrantyMonths(12),
  );

  testWidgets('a new item is announced and View opens it', (tester) async {
    await saveForm(tester);
    expect(find.text('Saved Fridge'), findsOneWidget);
    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();
    expect(find.textContaining('detail '), findsOneWidget);
  });

  testWidgets('an item with a warranty names the next reminder', (
    tester,
  ) async {
    await saveForm(tester, existing: warranted);
    // 12 months from 2026-06-01, 30 days before the end.
    expect(
      find.textContaining('Saved Washer\nNext reminder: 5/2/2027'),
      findsOneWidget,
    );
  });

  testWidgets('no reminder is promised when notifications are blocked', (
    tester,
  ) async {
    await saveForm(tester, existing: warranted, notificationsAllowed: false);
    expect(find.text('Saved Washer'), findsOneWidget);
    expect(find.textContaining('Next reminder'), findsNothing);
  });

  testWidgets('no reminder is promised when reminders are off', (tester) async {
    await saveForm(
      tester,
      existing: warranted,
      settings: const {'reminders_enabled': '0'},
    );
    expect(find.text('Saved Washer'), findsOneWidget);
    expect(find.textContaining('Next reminder'), findsNothing);
  });

  testWidgets('no View when the form closes back to that item', (tester) async {
    await saveForm(tester, existing: warranted, fromDetail: true);
    expect(find.textContaining('Saved Washer'), findsOneWidget);
    expect(find.text('View'), findsNothing);
  });

  testWidgets('failed files share the same message', (tester) async {
    await saveForm(tester, attachmentFailures: 1);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.text('Saved Fridge\nItem saved, but 1 file could not be attached.'),
      findsOneWidget,
    );
  });
}
