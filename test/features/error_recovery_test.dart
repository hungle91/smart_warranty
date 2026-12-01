import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/presentation/attachment_viewer_page.dart';
import 'package:smart_warranty/features/attachments/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/presentation/item_detail_page.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/presentation/recently_deleted_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/presentation/reminders_page.dart';
import 'package:smart_warranty/features/reminders/providers.dart';
import 'package:smart_warranty/features/settings/application/diagnostics.dart';
import 'package:smart_warranty/features/settings/presentation/diagnostics_page.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../support/fakes.dart';

/// Issue #108: a load that can work on a second try offers Try again, and
/// content that is gone offers a way back.
void main() {
  setUpAll(() => initializeDateFormatting());

  Future<void> pump(
    WidgetTester tester,
    Widget page,
    List<Override> overrides, {
    bool pushed = true,
  }) async {
    final router = GoRouter(
      initialLocation: pushed ? '/' : '/page',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/page'),
              child: const Text('home'),
            ),
          ),
        ),
        GoRoute(path: '/page', builder: (_, _) => page),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
          initialSettingsProvider.overrideWithValue(const {}),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(const []),
          ),
          ...overrides,
        ],
        child: MaterialApp.router(
          locale: const Locale('en'),
          theme: buildTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (pushed) {
      await tester.tap(find.text('home'));
      await tester.pumpAndSettle();
    }
  }

  Future<void> retry(WidgetTester tester) async {
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
  }

  testWidgets('Reminders: a failed load can be tried again', (tester) async {
    var calls = 0;
    await pump(tester, const RemindersPage(), [
      scheduledRemindersProvider.overrideWith(
        (ref) => ++calls == 1
            ? Stream<List<ScheduledReminder>>.error(StateError('db'))
            : Stream.value(const []),
      ),
    ]);
    expect(find.text('Try again'), findsOneWidget);
    await retry(tester);
    expect(calls, 2);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('Recently deleted: a failed load can be tried again', (
    tester,
  ) async {
    var calls = 0;
    await pump(tester, const RecentlyDeletedPage(), [
      deletedItemsProvider.overrideWith(
        (ref) => ++calls == 1
            ? Stream<List<Item>>.error(StateError('db'))
            : Stream.value(const []),
      ),
    ]);
    expect(find.text('Try again'), findsOneWidget);
    await retry(tester);
    expect(calls, 2);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('Diagnostics: unreadable is not shown as "None"', (tester) async {
    var calls = 0;
    await pump(tester, const DiagnosticsPage(), [
      diagnosticsProvider.overrideWith((ref) async {
        if (++calls == 1) throw StateError('settings');
        return const Diagnostics(
          scheduledReminders: 3,
          lastSchedulerError: null,
          lastAppError: null,
          dataBytes: 0,
        );
      }),
    ]);
    expect(find.text('None'), findsNothing);
    expect(find.text('Try again'), findsOneWidget);
    await retry(tester);
    expect(find.text('None'), findsNWidgets(2));
  });

  group('Detail', () {
    testWidgets('a failed load can be tried again', (tester) async {
      var calls = 0;
      await pump(tester, const ItemDetailPage(itemId: 'gone'), [
        itemsProvider.overrideWith(
          (ref) => ++calls == 1
              ? Stream<List<Item>>.error(StateError('db'))
              : Stream.value(const []),
        ),
        itemProvider.overrideWith(
          (ref, id) async => const Err<Item>(NotFoundFailure()),
        ),
      ]);
      await retry(tester);
      expect(calls, 2);
      expect(find.text('Item not found.'), findsOneWidget);
    });

    List<Override> missing() => [
      itemsProvider.overrideWith((ref) => Stream.value(const [])),
      itemProvider.overrideWith(
        (ref, id) async => const Err<Item>(NotFoundFailure()),
      ),
    ];

    testWidgets('a missing item goes back to the previous page', (
      tester,
    ) async {
      await pump(tester, const ItemDetailPage(itemId: 'gone'), missing());
      expect(find.text('Item not found.'), findsOneWidget);
      await tester.tap(find.text('Go back'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('opened from a notification, it goes to Home', (tester) async {
      await pump(
        tester,
        const ItemDetailPage(itemId: 'gone'),
        missing(),
        pushed: false,
      );
      await tester.tap(find.text('Go back'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });
  });

  group('Edit item', () {
    testWidgets('a failed load can be tried again', (tester) async {
      var calls = 0;
      await pump(tester, const ItemFormPage(itemId: 'i1'), [
        itemProvider.overrideWith((ref, id) async {
          if (++calls == 1) throw StateError('db');
          return const Err<Item>(NotFoundFailure());
        }),
      ]);
      await retry(tester);
      expect(calls, 2);
      expect(find.text('Item not found.'), findsOneWidget);
      expect(find.text('Go back'), findsOneWidget);
    });

    testWidgets('unreadable data offers a way back, not Try again', (
      tester,
    ) async {
      await pump(tester, const ItemFormPage(itemId: 'i1'), [
        itemProvider.overrideWith(
          (ref, id) async => const Err<Item>(CryptoFailure()),
        ),
      ]);
      expect(find.text('Try again'), findsNothing);
      await tester.tap(find.text('Go back'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });
  });

  group('Viewer', () {
    testWidgets('a failed load can be tried again', (tester) async {
      var calls = 0;
      await pump(tester, const AttachmentViewerPage(attachmentId: 'a1'), [
        attachmentByIdProvider.overrideWith((ref, id) async {
          if (++calls == 1) throw StateError('db');
          return const Err<Attachment>(NotFoundFailure());
        }),
      ]);
      await retry(tester);
      expect(calls, 2);
      expect(find.text('File not found.'), findsOneWidget);
    });

    testWidgets('a failed list of files can be tried again', (tester) async {
      var calls = 0;
      await pump(tester, const AttachmentViewerPage(attachmentId: 'a1'), [
        attachmentStoreProvider.overrideWithValue(const Err(UnknownFailure())),
        attachmentByIdProvider.overrideWith(
          (ref, id) async => Ok(
            Attachment(
              id: 'a1',
              itemId: 'i1',
              kind: AttachmentKind.receipt,
              mimeType: 'image/png',
              fileName: 'r.png',
              blobPath: 'r.enc',
              sizeBytes: 1,
              sha256: '',
              source: AttachmentSource.camera,
              createdAt: DateTime(2026),
            ),
          ),
        ),
        itemAttachmentsProvider.overrideWith(
          (ref, itemId) => ++calls == 1
              ? Stream<List<Attachment>>.error(StateError('db'))
              : Stream.value(const []),
        ),
      ]);
      expect(find.text('Try again'), findsOneWidget);
      await retry(tester);
      expect(calls, 2);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('a missing file goes back', (tester) async {
      await pump(tester, const AttachmentViewerPage(attachmentId: 'a1'), [
        attachmentByIdProvider.overrideWith(
          (ref, id) async => const Err<Attachment>(NotFoundFailure()),
        ),
      ]);
      await tester.tap(find.text('Go back'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });
  });
}
