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
import 'package:smart_warranty/core/widgets/paywall_card.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/presentation/item_detail_page.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/finders.dart';
import '../../support/fakes.dart';
import '../../support/reminder_fakes.dart';

class _FakeEntitlement extends EntitlementNotifier {
  _FakeEntitlement(this.initial);

  final Entitlement initial;

  @override
  Entitlement build() => initial;

  void grant() => state = Entitlement.premium;
}

Item _item(int n) => Item(id: 'i$n', name: 'Đồ $n');

Attachment _att(String id, AttachmentKind kind, {String itemId = 'i1'}) =>
    Attachment(
      id: id,
      itemId: itemId,
      kind: kind,
      mimeType: 'image/jpeg',
      fileName: '$id.jpg',
      blobPath: 'attachments/$id.enc',
      sizeBytes: 10,
      sha256: 'x',
      source: AttachmentSource.gallery,
      createdAt: DateTime.utc(2026, 1, 1),
    );

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeItemRepo repo;
  late FakeAttachmentBackend files;

  Future<void> pump(
    WidgetTester tester, {
    required String location,
    required List<Item> items,
    Entitlement entitlement = Entitlement.free,
    Map<String, List<Attachment>> attachments = const {},
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeItemRepo(items: items);
    files = FakeAttachmentBackend()..existing.addAll(attachments);
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(path: '/item/new', builder: (_, _) => const ItemFormPage()),
        GoRoute(
          path: '/item/:id',
          builder: (_, state) =>
              ItemDetailPage(itemId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/item/:id/edit',
          builder: (_, state) =>
              ItemFormPage(itemId: state.pathParameters['id']),
        ),
        GoRoute(
          path: '/reminders',
          builder: (_, _) => const Scaffold(body: Text('reminders')),
        ),
        GoRoute(
          path: '/paywall',
          builder: (context, _) => Consumer(
            builder: (context, ref, _) => Scaffold(
              body: Column(
                children: [
                  TextButton(
                    onPressed: () {
                      (ref.read(
                        entitlementProvider.notifier,
                      ) as _FakeEntitlement).grant();
                      context.pop(true);
                    },
                    child: const Text('buy'),
                  ),
                  TextButton(
                    onPressed: () => context.pop(false),
                    child: const Text('close'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...files.overrides,
          ...reminderOverrides(FakeReminderStore()),
          itemRepositoryProvider.overrideWithValue(repo),
          draftStoreProvider.overrideWithValue(FakeDraftStore()),
          entitlementProvider.overrideWith(() => _FakeEntitlement(entitlement)),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(),
          ),
          initialSettingsProvider.overrideWithValue(const {}),
          clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 9)),
        ],
        child: MaterialApp.router(
          locale: const Locale('vi'),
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

  List<Item> items(int n) => [for (var i = 1; i <= n; i++) _item(i)];
  final limitTitle = find.text('Bạn đã dùng 25/25 đồ miễn phí');

  group('new item form', () {
    testWidgets('Free with 25 items shows the paywall card, no fields', (
      tester,
    ) async {
      await pump(tester, location: '/item/new', items: items(25));
      expect(limitTitle, findsOneWidget);
      expect(find.byType(PaywallCard), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('Free with 24 items opens the form', (tester) async {
      await pump(tester, location: '/item/new', items: items(24));
      expect(find.byType(PaywallCard), findsNothing);
      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('Premium with 40 items opens the form', (tester) async {
      await pump(
        tester,
        location: '/item/new',
        items: items(40),
        entitlement: Entitlement.premium,
      );
      expect(find.byType(PaywallCard), findsNothing);
      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('closing the paywall keeps the card, buying opens the form', (
      tester,
    ) async {
      await pump(tester, location: '/item/new', items: items(25));
      await tester.tap(find.text('Xem Premium'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('close'));
      await tester.pumpAndSettle();
      expect(limitTitle, findsOneWidget);

      await tester.tap(find.text('Xem Premium'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('buy'));
      await tester.pumpAndSettle();
      expect(find.byType(PaywallCard), findsNothing);
      expect(find.byType(TextField), findsWidgets);
    });
  });

  group('downgraded account', () {
    testWidgets('Free with 40 items still opens detail and the edit form', (
      tester,
    ) async {
      await pump(tester, location: '/item/i1', items: items(40));
      expect(find.text('Đồ 1'), findsWidgets);
      await tester.tap(find.byTooltip('Sửa'));
      await tester.pumpAndSettle();
      expect(find.byType(PaywallCard), findsNothing);
      expect(find.byType(TextField), findsWidgets);
      await tester.enterText(labeledTextField('Tên đồ'), 'Mới');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
      await tester.pumpAndSettle();
      expect(repo.updated.single.name, 'Mới');
    });
  });

  group('duplicate', () {
    Future<void> tapDuplicate(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Thao tác cho Đồ 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nhân bản'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'over the limit opens the paywall and copies nothing on close',
      (tester) async {
        await pump(tester, location: '/item/i1', items: items(25));
        await tapDuplicate(tester);
        expect(find.text('buy'), findsOneWidget);
        await tester.tap(find.text('close'));
        await tester.pumpAndSettle();
        expect(repo.created, isEmpty);
      },
    );

    testWidgets('buying Premium completes the copy', (tester) async {
      await pump(tester, location: '/item/i1', items: items(25));
      await tapDuplicate(tester);
      await tester.tap(find.text('buy'));
      await tester.pumpAndSettle();
      expect(repo.created, hasLength(1));
    });

    testWidgets('under the limit copies at once', (tester) async {
      await pump(tester, location: '/item/i1', items: items(24));
      await tapDuplicate(tester);
      expect(repo.created, hasLength(1));
    });
  });

  group('attachments on detail', () {
    final threePhotos = {
      'i1': [
        _att('a', AttachmentKind.photo),
        _att('b', AttachmentKind.photo),
        _att('c', AttachmentKind.photo),
      ],
    };

    Future<void> addFile(WidgetTester tester, {AttachmentKind? as}) async {
      await tester.tap(find.byTooltip('Thêm tệp'));
      await tester.pumpAndSettle();
      if (as == AttachmentKind.receipt) {
        await tester.tap(find.widgetWithText(ChoiceChip, 'Hóa đơn'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Chọn ảnh từ thư viện'));
      await tester.pumpAndSettle();
    }

    testWidgets('a fourth photo opens the paywall and adds nothing', (
      tester,
    ) async {
      await pump(
        tester,
        location: '/item/i1',
        items: items(1),
        attachments: threePhotos,
      );
      await addFile(tester);
      expect(find.text('buy'), findsOneWidget);
      await tester.tap(find.text('close'));
      await tester.pumpAndSettle();
      expect(files.added, isEmpty);
    });

    testWidgets('the first receipt is allowed beyond three photos', (
      tester,
    ) async {
      await pump(
        tester,
        location: '/item/i1',
        items: items(1),
        attachments: threePhotos,
      );
      await addFile(tester, as: AttachmentKind.receipt);
      expect(find.text('buy'), findsNothing);
      expect(files.added.single.$2, AttachmentKind.receipt);
    });

    testWidgets('a second receipt on a full item is blocked', (tester) async {
      await pump(
        tester,
        location: '/item/i1',
        items: items(1),
        attachments: {
          'i1': [...threePhotos['i1']!, _att('r', AttachmentKind.receipt)],
        },
      );
      await addFile(tester, as: AttachmentKind.receipt);
      expect(find.text('buy'), findsOneWidget);
    });

    testWidgets('Premium adds a fourth photo', (tester) async {
      await pump(
        tester,
        location: '/item/i1',
        items: items(1),
        attachments: threePhotos,
        entitlement: Entitlement.premium,
      );
      await addFile(tester);
      expect(files.added, hasLength(1));
    });
  });

  group('attachments in the form', () {
    testWidgets('a fourth photo opens the paywall and leaves the strip as is', (
      tester,
    ) async {
      await pump(
        tester,
        location: '/item/i1/edit',
        items: items(1),
        attachments: {
          'i1': [
            _att('a', AttachmentKind.photo),
            _att('b', AttachmentKind.photo),
            _att('c', AttachmentKind.photo),
          ],
        },
      );
      await tester.tap(find.widgetWithText(InkWell, 'Ảnh'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn ảnh từ thư viện'));
      await tester.pumpAndSettle();
      expect(find.text('buy'), findsOneWidget);
      await tester.tap(find.text('close'));
      await tester.pumpAndSettle();
      expect(files.staged, isEmpty);
      expect(find.text('Đồ 1'), findsOneWidget);
    });

    testWidgets('staged photos count towards the limit on a new item', (
      tester,
    ) async {
      await pump(tester, location: '/item/new', items: items(1));
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.widgetWithText(InkWell, 'Ảnh'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Chọn ảnh từ thư viện'));
        await tester.pumpAndSettle();
      }
      expect(files.staged, hasLength(3));
      await tester.tap(find.widgetWithText(InkWell, 'Ảnh'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn ảnh từ thư viện'));
      await tester.pumpAndSettle();
      expect(find.text('buy'), findsOneWidget);
      expect(files.staged, hasLength(3));
    });

    testWidgets('the first receipt is allowed with three staged photos', (
      tester,
    ) async {
      await pump(tester, location: '/item/new', items: items(1));
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.widgetWithText(InkWell, 'Ảnh'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Chọn ảnh từ thư viện'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.widgetWithText(InkWell, 'Hóa đơn'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn ảnh từ thư viện'));
      await tester.pumpAndSettle();
      expect(find.text('buy'), findsNothing);
      expect(files.staged, hasLength(4));
    });
  });
}
