import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/core/widgets/confetti_burst.dart';
import 'package:smart_warranty/core/widgets/delayed_progress.dart';
import 'package:smart_warranty/core/widgets/form_widgets.dart';
import 'package:smart_warranty/features/items/presentation/item_serial_row.dart';
import 'package:smart_warranty/features/items/presentation/item_detail_widgets.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/files/attachment_processor.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/providers.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/taxonomy/presentation/classifier_display.dart';
import 'package:smart_warranty/features/taxonomy/domain/default_classifiers.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/presentation/item_card.dart';
import 'package:smart_warranty/features/items/presentation/item_detail_page.dart';
import 'package:smart_warranty/features/warranty/presentation/status_badge.dart';
import 'package:smart_warranty/features/warranty/presentation/warranty_meter.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/service_history/domain/claim.dart';
import 'package:smart_warranty/features/service_history/domain/repair.dart';
import 'package:smart_warranty/features/service_history/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';
import 'package:smart_warranty/features/support_directory/domain/support_directory.dart';
import 'package:smart_warranty/features/support_directory/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/claim_fakes.dart';
import '../../support/fakes.dart';
import '../../support/reminder_fakes.dart';
import '../../support/maintenance_fakes.dart';
import '../../support/repair_fakes.dart';

import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';

final today = DateTime(2026, 6, 15, 9);

/// Loads the item a few frames late, as the database does on a device.
class _SlowItemRepo extends FakeItemRepo {
  _SlowItemRepo({super.items, super.failSoftDelete});

  @override
  Stream<Item?> watchOne(String id) async* {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    yield* super.watchOne(id);
  }
}

Item item({
  String id = 'i1',
  String name = 'Tủ lạnh LG',
  WarrantyPeriod? warranty,
  DateTime? purchase,
  String? serial,
}) => Item(
  id: id,
  name: name,
  brand: 'LG',
  model: 'GN-D',
  serial: serial,
  barcode: '893123',
  purchaseDate: purchase,
  price: const Money(14990000, 'VND'),
  retailer: 'Điện Máy Xanh',
  invoiceNo: 'HD-0098214',
  warranty: warranty,
  notes: 'Mua cùng bếp từ',
);

Attachment att(
  String id,
  AttachmentKind kind, {
  bool pdf = false,
  String itemId = 'i1',
}) => Attachment(
  id: id,
  itemId: itemId,
  kind: kind,
  mimeType: pdf ? 'application/pdf' : 'image/jpeg',
  fileName: '$id.${pdf ? 'pdf' : 'jpg'}',
  blobPath: 'attachments/$id.enc',
  sizeBytes: 10,
  sha256: 'x',
  source: AttachmentSource.gallery,
  createdAt: DateTime.utc(2026, 1, 1),
);

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeItemRepo repo;
  late FakeAttachmentBackend attachments;
  late List<String> shared;
  late List<String> clipboard;
  final launched = <Uri>[];

  Future<void> pumpDetail(
    WidgetTester tester,
    List<Item> items, {
    String id = 'i1',
    String locale = 'vi',
    Map<String, List<Attachment>> files = const {},
    bool failDelete = false,
    Map<String, Uint8List> images = const {},
    FakeReminderStore? reminders,
    double textScale = 1,
    Size size = const Size(800, 2400),
    bool support = false,
    SupportContact? contact,
    bool comfort = false,
    bool seed = false,
    bool open = true,
    bool slowItem = false,
    bool created = false,
    bool reduceMotion = false,
    List<Claim> claims = const [],
    List<Repair> repairs = const [],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = slowItem
        ? _SlowItemRepo(items: items, failSoftDelete: failDelete)
        : FakeItemRepo(items: items, failSoftDelete: failDelete);
    attachments = FakeAttachmentBackend()
      ..bytesDelay = slowItem
          ? const Duration(milliseconds: 100)
          : Duration.zero
      ..existing.addAll(files)
      ..images.addAll(images);
    shared = [];
    clipboard = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.xocami.smart_warranty/window'),
      (call) async {
        if (call.method == 'copySensitive') {
          clipboard.add(call.arguments as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('com.xocami.smart_warranty/window'),
        null,
      ),
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard.add((call.arguments as Map)['text'] as String);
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
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          // Watches the product photos, as Home does under the detail page.
          builder: (context, _) => Consumer(
            builder: (context, ref, _) {
              ref.watch(productPhotosProvider);
              return Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => context.push(
                      created ? '/item/$id?created=1' : '/item/$id',
                      extra: seed ? items.firstWhere((i) => i.id == id) : null,
                    ),
                    child: const Text('home'),
                  ),
                ),
              );
            },
          ),
        ),
        GoRoute(
          path: '/item/:id',
          builder: (context, state) => ItemDetailPage(
            itemId: state.pathParameters['id']!,
            initial: state.extra as Item?,
            created: state.uri.queryParameters['created'] == '1',
          ),
        ),
        GoRoute(
          path: '/reminder/new',
          builder: (context, state) => Scaffold(
            body: Text('new reminder ${state.uri.queryParameters['item']}'),
          ),
        ),
        GoRoute(
          path: '/item/:id/reminders',
          builder: (context, state) =>
              Scaffold(body: Text('reminders ${state.pathParameters['id']}')),
        ),
        GoRoute(
          path: '/item/:id/maintenance',
          builder: (context, state) =>
              Scaffold(body: Text('maintenance ${state.pathParameters['id']}')),
        ),
        GoRoute(
          path: '/item/:id/edit',
          builder: (context, state) => Scaffold(
            body: Column(
              children: [
                Text('edit ${state.pathParameters['id']}'),
                Text('focus ${state.uri.queryParameters['focus']}'),
              ],
            ),
          ),
        ),
        GoRoute(
          path: '/item/:id/support',
          builder: (context, state) =>
              Scaffold(body: Text('support ${state.pathParameters['id']}')),
        ),
        GoRoute(
          path: '/item/:id/claim',
          builder: (_, state) => Scaffold(body: Text('claim ${state.uri}')),
        ),
        GoRoute(
          path: '/item/:id/service',
          builder: (_, state) => Scaffold(body: Text('service ${state.uri}')),
        ),
        GoRoute(
          path: '/item/:id/same-receipt',
          builder: (_, state) => Scaffold(
            body: Text('same receipt ${state.pathParameters['id']}'),
          ),
        ),
        GoRoute(
          path: '/attachment/:id',
          builder: (context, state) =>
              Scaffold(body: Text('viewer ${state.pathParameters['id']}')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...attachments.overrides,
          ...reminderOverrides(reminders ?? FakeReminderStore()),
          itemRepositoryProvider.overrideWithValue(repo),
          claimRepositoryProvider.overrideWithValue(
            FakeClaimRepository(claims),
          ),
          maintenanceRepositoryProvider.overrideWithValue(
            FakeMaintenanceRepository(),
          ),
          repairRepositoryProvider.overrideWithValue(
            FakeRepairRepository(repairs),
          ),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(),
          ),
          initialSettingsProvider.overrideWithValue(const {}),
          clockProvider.overrideWithValue(() => today),
          supportEnabledProvider.overrideWithValue(support),
          cachedSupportContactProvider.overrideWith((ref, _) async => contact),
          urlLauncherProvider.overrideWithValue((uri) async {
            launched.add(uri);
            return true;
          }),
          textSharerProvider.overrideWithValue(
            (text) async => shared.add(text),
          ),
        ],
        child: MaterialApp.router(
          locale: Locale(locale),
          theme: buildTheme(Brightness.light, comfort: comfort),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: reduceMotion,
            ),
            child: child!,
          ),
        ),
      ),
    );
    if (!open) return;
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
  }

  testWidgets('the check-up row shows only while the item is covered', (
    tester,
  ) async {
    Item until(DateTime? end) => Item(
      id: 'i1',
      name: 'Tivi',
      warranty: end == null ? null : WarrantyUntil(end),
    );
    const row = 'Kiểm tra trước khi hết bảo hành';
    final day = DateTime.utc(today.year, today.month, today.day);
    await pumpDetail(tester, [until(day)]);
    expect(find.text(row), findsOneWidget);
    await pumpDetail(tester, [
      until(day.subtract(const Duration(days: 1))),
    ], open: false);
    await tester.pumpAndSettle();
    expect(find.text(row), findsNothing);
  });

  group('just created', () {
    final item = Item(
      id: 'i1',
      name: 'Tủ lạnh LG',
      purchaseDate: DateTime(2026, 1, 1),
      warranty: const WarrantyMonths(24),
    );

    Future<void> openPage(
      WidgetTester tester, {
      bool created = false,
      bool reduceMotion = false,
    }) async {
      await pumpDetail(
        tester,
        [item],
        seed: true,
        open: false,
        created: created,
        reduceMotion: reduceMotion,
      );
      await tester.tap(find.text('home'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 110));
    }

    double badgeScale(WidgetTester tester) => tester
        .widgetList<Transform>(
          find.ancestor(
            of: find.byType(StatusBadge),
            matching: find.descendant(
              of: find.byType(WarrantyMeter),
              matching: find.byType(Transform),
            ),
          ),
        )
        .map((t) => t.transform.getMaxScaleOnAxis())
        .fold(1, math.max);

    Finder confetti() => find.descendant(
      of: find.byType(ConfettiBurst),
      matching: find.byType(CustomPaint),
    );

    /// Lets the page transition end, then samples the chip halfway its pop.
    Future<double> scaleAfterTransition(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 110));
      return badgeScale(tester);
    }

    testWidgets('a new item gets confetti and its status pops', (tester) async {
      await openPage(tester, created: true);
      expect(confetti(), findsOneWidget);
      expect(badgeScale(tester), 1, reason: 'no pop while the page comes in');
      final scale = await scaleAfterTransition(tester);
      expect(scale, greaterThan(1));
      expect(scale, lessThanOrEqualTo(1.05));
      await tester.pumpAndSettle();
      expect(badgeScale(tester), 1);
    });

    testWidgets('opened from Home it neither pops nor celebrates', (
      tester,
    ) async {
      await openPage(tester);
      expect(find.byType(ConfettiBurst), findsNothing);
      expect(await scaleAfterTransition(tester), 1);
      await tester.pumpAndSettle();
    });

    testWidgets('with Reduce motion a new item is shown still', (tester) async {
      await openPage(tester, created: true, reduceMotion: true);
      expect(confetti(), findsNothing);
      expect(await scaleAfterTransition(tester), 1);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('reminders row', () {
    final created = DateTime.utc(2026, 1, 1);
    final end = DateTime(2026, 9, 1);

    ScheduledReminder reminder(int offset) => ScheduledReminder(
      reminder: Reminder(
        id: 'warranty:i1:$offset',
        itemId: 'i1',
        type: ReminderType.warrantyAuto,
        dueDate: toEpochDay(end) - offset,
        notificationId: 1,
        createdAt: created,
        updatedAt: created,
      ),
      itemName: 'Tủ lạnh LG',
      warrantyEnd: toEpochDay(end),
    );

    testWidgets('shows the upcoming count and opens the item reminders', (
      tester,
    ) async {
      await pumpDetail(
        tester,
        [item(warranty: WarrantyUntil(end))],
        locale: 'en',
        reminders: FakeReminderStore([reminder(30), reminder(7)]),
      );
      expect(find.text('Reminders (2 upcoming)'), findsOneWidget);
      await tester.tap(find.text('Reminders (2 upcoming)'));
      await tester.pumpAndSettle();
      expect(find.text('reminders i1'), findsOneWidget);
    });

    testWidgets('says reminders are off for an item that opted out', (
      tester,
    ) async {
      await pumpDetail(tester, [
        item(warranty: WarrantyUntil(end)).copyWith(remindersEnabled: false),
      ], locale: 'en');
      expect(find.text('Warranty reminders: off'), findsOneWidget);
    });

    testWidgets('an item without a warranty still has the row, with a caret', (
      tester,
    ) async {
      await pumpDetail(tester, [item()], locale: 'en');
      expect(find.text('Reminders (0 upcoming)'), findsOneWidget);
      expect(find.byTooltip('Add reminder'), findsNothing);
      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Reminders (0 upcoming)'),
          matching: find.byIcon(AppIcons.caretRight),
        ),
        findsOneWidget,
      );
    });
  });

  group('maintenance row', () {
    ScheduledReminder plan(String id) => ScheduledReminder(
      reminder: Reminder(
        id: 'maintenance:$id',
        itemId: 'i1',
        type: ReminderType.maintenance,
        title: 'Clean',
        dueDate: toEpochDay(DateTime(2027)),
        repeatDays: 90,
        notificationId: 1,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
      itemName: 'AC',
      warrantyEnd: null,
    );

    testWidgets('counts the plans and opens them', (tester) async {
      await pumpDetail(
        tester,
        [item()],
        locale: 'en',
        reminders: FakeReminderStore([plan('a'), plan('b')]),
      );
      await tester.tap(find.text('Maintenance (2)'));
      await tester.pumpAndSettle();
      expect(find.text('maintenance i1'), findsOneWidget);
    });

    testWidgets('points to suggestions only when the category has some', (
      tester,
    ) async {
      const hint = 'See what this item needs regularly';
      await pumpDetail(tester, [
        item().copyWith(categoryId: 'sys_cat_air_conditioner'),
      ], locale: 'en');
      expect(find.text('Maintenance'), findsOneWidget);
      expect(find.text(hint), findsOneWidget);

      await pumpDetail(tester, [
        item().copyWith(categoryId: 'sys_cat_jewelry'),
      ], locale: 'en');
      expect(find.text(hint), findsNothing);
    });
  });

  group('claims rows', () {
    Claim claim(String id, ClaimStatus status, DateTime date) => Claim(
      id: id,
      itemId: 'i1',
      date: date,
      status: status,
      createdAt: date,
      updatedAt: date,
    );

    testWidgets('an item with no claim offers to start one', (tester) async {
      await pumpDetail(tester, [item()]);
      await tester.tap(find.text('Đồ hỏng?'));
      await tester.pumpAndSettle();
      expect(find.text('claim /item/i1/claim'), findsOneWidget);
    });

    testWidgets('the open claim shows its status; ended ones and repairs '
        'count on the service history row', (tester) async {
      await pumpDetail(
        tester,
        [item()],
        claims: [
          claim('c1', ClaimStatus.submitted, DateTime.utc(2026, 5, 2)),
          claim('c0', ClaimStatus.rejected, DateTime.utc(2025, 3, 9)),
        ],
        repairs: [
          Repair(
            id: 'r1',
            itemId: 'i1',
            date: DateTime.utc(2026, 3, 1),
            description: 'Thay bo nguồn',
            createdAt: DateTime.utc(2026, 3, 1),
            updatedAt: DateTime.utc(2026, 3, 1),
          ),
        ],
      );
      expect(find.text('Đồ hỏng?'), findsNothing);
      expect(find.text('Yêu cầu bảo hành: Đã gửi'), findsOneWidget);
      expect(find.text('Yêu cầu bảo hành: Bị từ chối'), findsNothing);

      await tester.tap(find.text('Lịch sử dịch vụ (2)'));
      await tester.pumpAndSettle();
      expect(find.text('service /item/i1/service'), findsOneWidget);
    });

    testWidgets('with no history the row has no count', (tester) async {
      await pumpDetail(tester, [item()]);
      expect(find.text('Lịch sử dịch vụ'), findsOneWidget);
    });
  });

  group('first frame', () {
    Finder hero() =>
        find.byWidgetPredicate((w) => w is Hero && w.tag == itemHeroTag('i1'));

    Future<void> openOneFrame(
      WidgetTester tester, {
      required bool seed,
      Map<String, List<Attachment>> files = const {},
      Map<String, Uint8List> images = const {},
    }) async {
      await pumpDetail(
        tester,
        [item()],
        files: files,
        images: images,
        seed: seed,
        open: false,
        slowItem: true,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('home'));
      // The router builds the new page a frame or two after the tap.
      for (
        var i = 0;
        i < 5 && find.byType(ItemDetailPage).evaluate().isEmpty;
        i++
      ) {
        await tester.pump();
      }
      expect(find.byType(ItemDetailPage), findsOneWidget);
    }

    testWidgets('has the Hero when opened from a list item', (tester) async {
      await openOneFrame(tester, seed: true);
      expect(hero(), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('flies the thumbnail while the photo is decrypted', (
      tester,
    ) async {
      await openOneFrame(
        tester,
        seed: true,
        files: {
          'i1': [att('p1', AttachmentKind.photo)],
        },
        images: {'p1': sampleJpg()},
      );
      expect(hero(), findsOneWidget);
      final shown = find.descendant(
        of: find.byType(DetailHero),
        matching: find.byWidgetPredicate(
          (w) => w is Image && w.image is MemoryImage,
        ),
      );
      expect(shown, findsWidgets);
      await tester.pumpAndSettle();
    });

    testWidgets('waits for the item when opened without one', (tester) async {
      await openOneFrame(tester, seed: false);
      expect(find.byType(DelayedProgress), findsOneWidget);

      expect(hero(), findsNothing);
      await tester.pumpAndSettle();
    });
  });

  group('hero and quick action', () {
    testWidgets('without a photo it is a short way to add one', (tester) async {
      await pumpDetail(tester, [item()]);
      expect(tester.getSize(find.byType(DetailHero)).height, 80);
      await tester.tap(find.text('Ảnh'));
      await tester.pumpAndSettle();
      expect(find.text('Loại tệp'), findsOneWidget);
    });

    testWidgets('the add-photo row fits the 48 dp box a Hero starts from', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Center(
              child: SizedBox.square(
                dimension: 48,
                child: DetailHero(
                  itemId: 'i1',
                  photo: null,
                  categoryIconKey: null,
                  onAddPhoto: () {},
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping the photo opens the viewer', (tester) async {
      await pumpDetail(
        tester,
        [item()],
        files: {
          'i1': [att('p1', AttachmentKind.photo)],
        },
        images: {'p1': sampleJpg(w: 160, h: 90)},
      );
      await tester.tap(find.byType(DetailHero));
      await tester.pumpAndSettle();
      expect(find.text('viewer p1'), findsOneWidget);
    });

    testWidgets('the photo is shown whole in a box capped at 220 dp', (
      tester,
    ) async {
      await pumpDetail(
        tester,
        [item()],
        files: {
          'i1': [att('p1', AttachmentKind.photo)],
        },
        images: {'p1': sampleJpg(w: 90, h: 90)},
      );
      expect(
        tester.getSize(find.byType(DetailHero)),
        const Size(800 - 32, 220),
      );
      final fits = tester
          .widgetList<Image>(
            find.descendant(
              of: find.byType(DetailHero),
              matching: find.byType(Image),
            ),
          )
          .map((i) => i.fit);
      expect(fits, [BoxFit.cover, BoxFit.contain]);
    });

    testWidgets('a single quick action takes the whole row', (tester) async {
      await pumpDetail(
        tester,
        [item()],
        files: {
          'i1': [att('r1', AttachmentKind.receipt, pdf: true)],
        },
      );
      expect(tester.getSize(find.byType(DetailQuickAction)).width, 800 - 32);
    });
  });

  group('receipt button', () {
    testWidgets('shows when the item has a receipt and opens it', (
      tester,
    ) async {
      await pumpDetail(
        tester,
        [item()],
        files: {
          'i1': [
            att('p1', AttachmentKind.photo),
            att('r1', AttachmentKind.receipt, pdf: true),
          ],
        },
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Mở hóa đơn'));
      await tester.pumpAndSettle();
      expect(find.text('viewer r1'), findsOneWidget);
    });

    testWidgets('offers to add the other items of the receipt', (tester) async {
      await pumpDetail(
        tester,
        [item()],
        files: {
          'i1': [att('r1', AttachmentKind.receipt, pdf: true)],
        },
      );
      await tester.tap(find.text('Thêm món cùng hóa đơn'));
      await tester.pumpAndSettle();
      expect(find.text('same receipt i1'), findsOneWidget);
    });

    testWidgets('is hidden without a receipt', (tester) async {
      await pumpDetail(
        tester,
        [item()],
        files: {
          'i1': [att('p1', AttachmentKind.photo)],
        },
      );
      expect(find.text('Mở hóa đơn'), findsNothing);
      expect(find.text('Thêm món cùng hóa đơn'), findsNothing);
    });
  });

  group('brand support', () {
    final lg = SupportContact(
      brandKey: 'lg',
      aliases: const [],
      supportUrl: Uri.parse('https://www.lg.com/vn/support'),
      phones: const ['1800 1503', '028 3925 3456'],
      email: null,
      verifiedOn: DateTime.utc(2026, 11, 1),
    );

    testWidgets('is hidden when the directory is off', (tester) async {
      await pumpDetail(tester, [item()], contact: lg);
      expect(find.text('Hỗ trợ hãng'), findsNothing);
      expect(find.text('Gọi bảo hành'), findsNothing);
    });

    testWidgets(
      'opens Brand support; no call button without a cached hotline',
      (tester) async {
        await pumpDetail(tester, [item()], support: true);
        expect(find.text('Gọi bảo hành'), findsNothing);
        await tester.tap(find.text('Hỗ trợ hãng'));
        await tester.pumpAndSettle();
        expect(find.text('support i1'), findsOneWidget);
      },
    );

    testWidgets('calls the first cached number', (tester) async {
      launched.clear();
      await pumpDetail(tester, [item()], support: true, contact: lg);
      await tester.tap(find.widgetWithText(FilledButton, 'Gọi bảo hành'));
      await tester.pump();
      expect(launched, [Uri.parse('tel:18001503')]);
    });
  });

  group('serial', () {
    testWidgets('is masked by default and revealed on demand', (tester) async {
      await pumpDetail(tester, [item(serial: 'SN-ABC-1234')]);
      expect(find.textContaining('••••••1234', findRichText: true), findsOne);
      expect(find.textContaining('SN-ABC', findRichText: true), findsNothing);

      await tester.tap(find.text('Hiện'));
      await tester.pump();
      expect(
        find.textContaining('SN-ABC-1234', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Ẩn'), findsOneWidget);

      await tester.tap(find.text('Ẩn'));
      await tester.pump();
      expect(find.textContaining('SN-ABC', findRichText: true), findsNothing);
    });

    testWidgets('copy puts the full serial on the clipboard', (tester) async {
      await pumpDetail(tester, [item(serial: 'SN-ABC-1234')]);
      await tester.tap(find.text('Sao chép'));
      await tester.pump();
      expect(clipboard, ['SN-ABC-1234']);
      expect(find.text('Đã sao chép số serial'), findsOneWidget);
    });

    testWidgets('stays on screen when the item changes', (tester) async {
      await pumpDetail(tester, [
        item(
          serial: 'SN-ABC-1234',
          warranty: WarrantyUntil(DateTime(2026, 9, 1)),
        ),
      ], locale: 'en');
      expect(find.text('Warranty reminders: off'), findsNothing);

      await repo.setRemindersEnabled('i1', false);
      await tester.pumpAndSettle();

      expect(find.text('Warranty reminders: off'), findsOneWidget);
      expect(find.textContaining('••••••1234', findRichText: true), findsOne);
    });

    testWidgets('no serial, no row', (tester) async {
      await pumpDetail(tester, [item()]);
      expect(find.text('Sao chép'), findsNothing);
    });
  });

  group('warranty meter', () {
    Future<void> expectMeter(
      WidgetTester tester, {
      required Item subject,
      required String remaining,
      required String status,
      String? expires,
    }) async {
      final handle = tester.ensureSemantics();
      await pumpDetail(tester, [subject]);
      expect(find.text(remaining), findsOneWidget);
      expect(find.text(status), findsOneWidget);
      final label = [status, remaining, ?expires].join('. ');
      expect(find.bySemanticsLabel(label), findsOneWidget);
      handle.dispose();
    }

    testWidgets('ACTIVE', (tester) async {
      await expectMeter(
        tester,
        subject: item(
          purchase: DateTime.utc(2026, 6, 15),
          warranty: const WarrantyMonths(24),
        ),
        remaining: 'Còn 2 năm',
        status: 'Còn bảo hành',
        expires: 'Hết hạn: 15/06/2028',
      );
    });

    testWidgets('EXPIRING_SOON', (tester) async {
      await expectMeter(
        tester,
        subject: item(warranty: WarrantyUntil(DateTime.utc(2026, 6, 25))),
        remaining: 'Còn 10 ngày',
        status: 'Sắp hết',
        expires: 'Hết hạn: 25/06/2026',
      );
    });

    testWidgets('EXPIRED', (tester) async {
      await expectMeter(
        tester,
        subject: item(warranty: WarrantyUntil(DateTime.utc(2026, 3, 10))),
        remaining: 'Hết hạn 3 tháng trước',
        status: 'Đã hết',
        expires: 'Hết hạn: 10/03/2026',
      );
    });

    testWidgets('NONE offers to add a warranty', (tester) async {
      await expectMeter(
        tester,
        subject: item(),
        remaining: 'Chưa có thông tin bảo hành',
        status: 'Chưa có thông tin',
      );
      await tester.tap(find.text('Thêm bảo hành'));
      await tester.pumpAndSettle();
      expect(find.text('edit i1'), findsOneWidget);
    });

    testWidgets('english', (tester) async {
      await pumpDetail(tester, [
        item(warranty: WarrantyUntil(DateTime.utc(2026, 6, 25))),
      ], locale: 'en');
      expect(find.text('10 days left'), findsOneWidget);
      expect(find.text('Expiring soon'), findsOneWidget);
    });
  });

  group('content', () {
    testWidgets('shows purchase info, product info and notes', (tester) async {
      await pumpDetail(
        tester,
        [item(purchase: DateTime.utc(2026, 1, 31))],
        files: {
          'i1': [
            att('p1', AttachmentKind.photo),
            att('r1', AttachmentKind.receipt),
          ],
        },
      );
      expect(find.text('LG · GN-D'), findsOneWidget);
      expect(find.text('31/01/2026'), findsOneWidget);
      expect(find.text('Điện Máy Xanh'), findsOneWidget);
      expect(find.text('HD-0098214'), findsOneWidget);
      expect(find.text('893123'), findsOneWidget);
      expect(find.text('Mua cùng bếp từ'), findsOneWidget);
      expect(find.text('Ảnh & giấy tờ (2)'), findsOneWidget);
    });

    testWidgets('facts sit in the same titled groups as the form', (
      tester,
    ) async {
      await pumpDetail(tester, [
        item(purchase: DateTime.utc(2026, 1, 31), serial: 'SN-0001234'),
      ]);
      Finder section(String title) => find.ancestor(
        of: find.text(title),
        matching: find.byType(DetailSection),
      );
      for (final text in ['31/01/2026', 'Điện Máy Xanh', 'HD-0098214']) {
        expect(
          find.descendant(of: section('Mua hàng'), matching: find.text(text)),
          findsOneWidget,
        );
      }
      final product = section('Chi tiết sản phẩm');
      for (final text in ['LG', 'GN-D', '893123']) {
        expect(
          find.descendant(of: product, matching: find.text(text)),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(of: product, matching: find.byType(SerialRow)),
        findsOneWidget,
      );
    });

    testWidgets('an empty group says so and opens the edit form', (
      tester,
    ) async {
      await pumpDetail(tester, [const Item(id: 'i1', name: 'Quạt')]);
      for (final title in [
        'Mua hàng',
        'Danh mục & phòng',
        'Chi tiết sản phẩm',
      ]) {
        expect(find.text(title), findsOneWidget);
      }
      expect(find.text('Chưa điền thông tin'), findsNWidgets(3));
      expect(find.text('Ghi chú'), findsNothing);
      expect(find.text('Ảnh & giấy tờ (0)'), findsOneWidget);
      expect(find.byType(AddFileTile), findsOneWidget);

      await tester.ensureVisible(find.text('Thêm').last);
      await tester.tap(find.text('Thêm').last);
      await tester.pumpAndSettle();
      expect(find.text('edit i1'), findsOneWidget);
      expect(find.text('focus brand'), findsOneWidget);
    });

    testWidgets('the add tile is gone once the item has files', (tester) async {
      await pumpDetail(
        tester,
        [item()],
        files: {
          'i1': [att('p1', AttachmentKind.photo)],
        },
      );
      expect(find.byType(AddFileTile), findsNothing);
    });

    testWidgets('notes sit in a card', (tester) async {
      await pumpDetail(tester, [item()]);
      expect(
        find.ancestor(
          of: find.text('Mua cùng bếp từ'),
          matching: find.byType(FormCard),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a file in the grid opens the viewer', (tester) async {
      await pumpDetail(
        tester,
        [item()],
        files: {
          'i1': [att('p1', AttachmentKind.photo)],
        },
      );
      await tester.ensureVisible(find.text('Ảnh'));
      await tester.tap(find.text('Ảnh'));
      await tester.pumpAndSettle();
      expect(find.text('viewer p1'), findsOneWidget);
    });

    testWidgets('a file and the add button can be tapped by TalkBack', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpDetail(
        tester,
        [item()],
        files: {
          'i1': [att('p1', AttachmentKind.photo)],
        },
        comfort: true,
      );
      expect(
        // The hero comes first, the grid tile second; both open the file.
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Ảnh, p1')).last),
        isSemantics(isButton: true, hasTapAction: true),
      );
      final add = tester.getSemantics(find.bySemanticsLabel('Thêm tệp'));
      expect(add, isSemantics(isButton: true, hasTapAction: true));
      expect(add.label, isNot(contains('Ảnh & giấy tờ')));
      expect(
        tester.getSemantics(find.text('Ảnh & giấy tờ (1)')).label,
        'Ảnh & giấy tờ (1)',
      );
      handle.dispose();
    });

    testWidgets('a photo that cannot be shown falls back to the icon', (
      tester,
    ) async {
      await pumpDetail(
        tester,
        [item()],
        files: {
          'i1': [att('p1', AttachmentKind.photo)],
        },
      );
      expect(
        find.byIcon(classifierIcon(customCategoryIconKey)),
        findsOneWidget,
      );
    });

    testWidgets('the main photo is shown when it can be read', (tester) async {
      final backendImage = sampleJpg(w: 160, h: 90);
      await pumpDetail(
        tester,
        [item()],
        files: {
          'i1': [att('p1', AttachmentKind.photo)],
        },
        images: {'p1': backendImage},
      );
      expect(find.byType(Image), findsWidgets);
      expect(find.byIcon(classifierIcon(customCategoryIconKey)), findsNothing);
    });

    testWidgets('an unknown item shows the not found message', (tester) async {
      await pumpDetail(tester, [item()], id: 'zzz');
      expect(find.text('Không tìm thấy đồ.'), findsOneWidget);
    });
  });

  group('menu', () {
    Future<void> openMenu(WidgetTester tester, String entry) async {
      await tester.tap(find.byTooltip('Thao tác cho Tủ lạnh LG'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(entry));
      await tester.pumpAndSettle();
    }

    testWidgets('Duplicate copies the data without serial or files', (
      tester,
    ) async {
      await pumpDetail(
        tester,
        [item(serial: 'SECRET-1', purchase: DateTime.utc(2026, 1, 31))],
        files: {
          'i1': [att('p1', AttachmentKind.photo)],
        },
      );
      await openMenu(tester, 'Nhân bản');
      final copy = repo.created.single;
      expect(copy.name, 'Tủ lạnh LG (bản sao)');
      expect(copy.serial, isNull);
      expect(copy.brand, 'LG');
      expect(copy.price, const Money(14990000, 'VND'));
      expect(copy.purchaseDate, DateTime.utc(2026, 1, 31));
      expect(attachments.applied, isEmpty);
      expect(attachments.added, isEmpty);
      expect(find.text('Đã nhân bản'), findsOneWidget);
      expect(find.text('Tủ lạnh LG (bản sao)'), findsOneWidget);
    });

    testWidgets('Share sends text without serial, invoice or notes', (
      tester,
    ) async {
      await pumpDetail(tester, [
        item(
          serial: 'SECRET-1',
          purchase: DateTime.utc(2026, 1, 31),
          warranty: WarrantyUntil(DateTime.utc(2026, 6, 25)),
        ),
      ]);
      await openMenu(tester, 'Chia sẻ thông tin');
      final text = shared.single;
      expect(text, contains('Tủ lạnh LG'));
      expect(text, contains('LG · GN-D'));
      expect(text, contains('31/01/2026'));
      expect(text, contains('Điện Máy Xanh'));
      expect(text, contains('Hết hạn: 25/06/2026'));
      expect(text, contains('Còn 10 ngày'));
      expect(text, isNot(contains('SECRET')));
      expect(text, isNot(contains('HD-0098214')));
      expect(text, isNot(contains('bếp từ')));
    });

    testWidgets('Delete goes back with an undo that restores the item', (
      tester,
    ) async {
      await pumpDetail(tester, [item()]);
      await openMenu(tester, 'Xóa');
      expect(find.text('home'), findsOneWidget);
      expect(find.textContaining('Đã xóa'), findsOneWidget);
      expect(repo.live, isEmpty);

      await tester.tap(find.text('Hoàn tác'));
      await tester.pumpAndSettle();
      expect(repo.live, hasLength(1));
    });

    testWidgets('a failed delete keeps the screen and says so', (tester) async {
      await pumpDetail(tester, [item()], failDelete: true);
      await openMenu(tester, 'Xóa');
      expect(find.text('Có lỗi xảy ra. Hãy thử lại.'), findsOneWidget);
      expect(find.text('Tủ lạnh LG'), findsOneWidget);
      expect(find.byIcon(AppIcons.pencilSimple), findsOneWidget);
      expect(repo.live, hasLength(1));
    });

    testWidgets('the pencil opens the edit form', (tester) async {
      await pumpDetail(tester, [item()]);
      await tester.tap(find.byIcon(AppIcons.pencilSimple));
      await tester.pumpAndSettle();
      expect(find.text('edit i1'), findsOneWidget);
    });
  });

  group('adding files', () {
    testWidgets('the add tile adds a file straight away with the chosen kind', (
      tester,
    ) async {
      await pumpDetail(tester, [item()]);
      await tester.ensureVisible(find.byType(AddFileTile));
      await tester.tap(find.byType(AddFileTile));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Hóa đơn'));
      await tester.pump();
      await tester.tap(find.text('Chọn ảnh từ thư viện'));
      await tester.pumpAndSettle();
      expect(attachments.added, [('i1', AttachmentKind.receipt, 'photo.jpg')]);
    });

    testWidgets('a failure shows a friendly message', (tester) async {
      await pumpDetail(tester, [item()]);
      attachments.addFailure = const StorageFullFailure();
      await tester.ensureVisible(find.byType(AddFileTile));
      await tester.tap(find.byType(AddFileTile));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn ảnh từ thư viện'));
      await tester.pumpAndSettle();
      expect(
        find.text('Bộ nhớ đầy. Hãy giải phóng dung lượng rồi thử lại.'),
        findsOneWidget,
      );
    });

    testWidgets('an oversized pick is reported', (tester) async {
      await pumpDetail(tester, [item()]);
      attachments.picker.next = (_) =>
          const Err(ValidationFailure('x', [AttachmentError.tooLarge]));
      await tester.ensureVisible(find.byType(AddFileTile));
      await tester.tap(find.byType(AddFileTile));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn ảnh từ thư viện'));
      await tester.pumpAndSettle();
      expect(find.text('Tệp quá lớn (tối đa 25 MB).'), findsOneWidget);
      expect(attachments.added, isEmpty);
    });
  });

  testWidgets('the AppBar shows the name once the title scrolls away', (
    tester,
  ) async {
    await pumpDetail(tester, [item()], size: const Size(360, 640));
    final inAppBar = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('Tủ lạnh LG'),
    );
    expect(inAppBar, findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(inAppBar, findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(inAppBar, findsNothing);
  });

  testWidgets('a longer name without scrolling rechecks the AppBar title', (
    tester,
  ) async {
    await pumpDetail(tester, [item()], size: const Size(360, 640));
    final title = find.descendant(
      of: find.byType(ListView),
      matching: find.text('Tủ lạnh LG'),
    );
    final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
    final past = tester.getBottomLeft(title).dy - appBarBottom + 1;
    await tester.drag(find.byType(ListView), Offset(0, -past));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.byType(Text)),
      findsOneWidget,
    );

    final long = 'Tủ lạnh LG ${'rất dài ' * 20}';
    await repo.update(item(name: long));
    await tester.pumpAndSettle();
    expect(find.text(long), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.byType(Text)),
      findsNothing,
    );
  });

  testWidgets('text at 200% does not overflow', (tester) async {
    await pumpDetail(
      tester,
      [item(warranty: WarrantyUntil(DateTime(2027, 9, 1)), serial: 'SN-1')],
      textScale: 2,
      size: const Size(360, 800),
    );
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('without files the add tile is the only add action', (
    tester,
  ) async {
    await pumpDetail(tester, [item()]);
    expect(find.byType(AddFileTile), findsOneWidget);
    expect(find.byTooltip('Thêm tệp'), findsNothing);
  });

  testWidgets('Add to calendar hands the last day of cover to the calendar', (
    tester,
  ) async {
    const channel = MethodChannel('com.xocami.smart_warranty/calendar');
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      return true;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await pumpDetail(tester, [
      item(warranty: WarrantyUntil(DateTime(2026, 9, 1))),
    ]);

    await tester.tap(find.text('Thêm vào lịch'));
    await tester.pumpAndSettle();
    expect(calls.single.method, 'insertAllDayEvent');
    expect(calls.single.arguments, {
      'title': 'Tủ lạnh LG: hết bảo hành',
      'day': DateTime.utc(2026, 9, 1).millisecondsSinceEpoch,
    });
  });

  testWidgets('an item whose cover is over has nothing to add to a calendar', (
    tester,
  ) async {
    await pumpDetail(tester, [
      item(warranty: WarrantyUntil(DateTime(2026, 6, 1))),
    ]);
    expect(find.text('Thêm vào lịch'), findsNothing);
  });
}
