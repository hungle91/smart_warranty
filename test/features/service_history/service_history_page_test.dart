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
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reminders/providers.dart';
import 'package:smart_warranty/features/service_history/domain/claim.dart';
import 'package:smart_warranty/features/service_history/domain/maintenance_record.dart';
import 'package:smart_warranty/features/service_history/domain/repair.dart';
import 'package:smart_warranty/features/service_history/presentation/maintenance_record_page.dart';
import 'package:smart_warranty/features/service_history/presentation/repair_form_page.dart';
import 'package:smart_warranty/features/service_history/presentation/service_history_page.dart';
import 'package:smart_warranty/features/service_history/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/claim_fakes.dart';
import '../../support/fakes.dart';
import '../../support/golden.dart';
import '../../support/maintenance_fakes.dart';
import '../../support/repair_fakes.dart';

final _now = DateTime(2026, 12, 24, 9);

class _FakeEntitlement extends EntitlementNotifier {
  _FakeEntitlement(this.initial);

  final Entitlement initial;

  @override
  Entitlement build() => initial;
}

void main() {
  setUpAll(setUpGoldens);
  setUpAll(() => initializeDateFormatting());

  late FakeRepairRepository repairs;
  late FakeMaintenanceRepository maintenance;
  late FakeAttachmentRepository files;

  Repair repair(
    String id,
    DateTime date, {
    String description = 'Thay bo nguồn',
    String? provider,
    Money? cost,
    DateTime? warrantyEnd,
  }) => Repair(
    id: id,
    itemId: 'i1',
    date: date,
    description: description,
    provider: provider,
    cost: cost,
    warrantyEnd: warrantyEnd,
    createdAt: DateTime.utc(2026, 12, 20),
    updatedAt: DateTime.utc(2026, 12, 20),
  );

  Claim claim(String id, ClaimStatus status, DateTime date) => Claim(
    id: id,
    itemId: 'i1',
    date: date,
    status: status,
    createdAt: DateTime.utc(2026, 12, 20),
    updatedAt: DateTime.utc(2026, 12, 20),
  );

  Future<void> pump(
    WidgetTester tester, {
    List<Repair> stored = const [],
    List<Claim> claims = const [],
    List<MaintenanceRecord> records = const [],
    List<Attachment> bills = const [],
    String location = '/item/i1/service',
    Entitlement entitlement = Entitlement.premium,
    Size size = const Size(420, 2000),
    double textScale = 1,
    Locale locale = const Locale('vi'),
    Money price = const Money(12000000, 'VND'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repairs = FakeRepairRepository(stored);
    maintenance = FakeMaintenanceRepository(records);
    files = FakeAttachmentRepository(bills);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push(location),
              child: const Text('home'),
            ),
          ),
        ),
        GoRoute(
          path: '/item/:id/service',
          builder: (_, state) =>
              ServiceHistoryPage(itemId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/item/:id/service/repair',
          builder: (_, state) => RepairFormPage(
            itemId: state.pathParameters['id']!,
            repairId: state.uri.queryParameters['r'],
          ),
        ),
        GoRoute(
          path: '/item/:id/service/maintenance/:recordId',
          builder: (_, state) => MaintenanceRecordPage(
            itemId: state.pathParameters['id']!,
            recordId: state.pathParameters['recordId']!,
          ),
        ),
        for (final path in ['/item/:id/claim', '/paywall', '/attachment/:id'])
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
          ...FakeAttachmentBackend().overrides,
          attachmentRepositoryProvider.overrideWithValue(files),
          repairRepositoryProvider.overrideWithValue(repairs),
          maintenanceRepositoryProvider.overrideWithValue(maintenance),
          reminderSyncProvider.overrideWithValue(FakeReminderSync()),
          claimRepositoryProvider.overrideWithValue(
            FakeClaimRepository(claims),
          ),
          entitlementProvider.overrideWith(() => _FakeEntitlement(entitlement)),
          itemRepositoryProvider.overrideWithValue(
            FakeItemRepo(
              items: [
                Item(
                  id: 'i1',
                  name: 'Tivi Sony',
                  price: price,
                  warranty: WarrantyUntil(DateTime.utc(2027, 1, 13)),
                ),
              ],
            ),
          ),
          initialSettingsProvider.overrideWithValue(const {}),
          clockProvider.overrideWithValue(() => _now),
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

  Finder saveButton() => find.widgetWithText(FilledButton, 'Lưu');

  testWidgets('an item with no history says so and offers to add a repair', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Chưa có lần sửa nào'), findsOneWidget);

    await tester.tap(find.text('Thêm lần sửa'));
    await tester.pumpAndSettle();
    expect(find.text('Ngày sửa'), findsOneWidget);
  });

  testWidgets('repairs and closed claims mix, newest first', (tester) async {
    await pump(
      tester,
      stored: [
        repair(
          'r1',
          DateTime.utc(2026, 3, 1),
          provider: 'Tiệm Ba',
          cost: const Money(350000, 'VND'),
          warrantyEnd: DateTime.utc(2026, 6, 1),
        ),
        repair('r2', DateTime.utc(2026, 9, 1), description: 'Thay tụ'),
      ],
      claims: [
        claim('c1', ClaimStatus.resolved, DateTime.utc(2026, 5, 2)),
        claim('c2', ClaimStatus.submitted, DateTime.utc(2026, 12, 1)),
      ],
    );
    final tops = [
      for (final text in [
        'Thay tụ',
        'Yêu cầu bảo hành: Đã xong',
        'Thay bo nguồn',
      ])
        tester.getTopLeft(find.text(text)).dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(find.textContaining('Đã gửi'), findsNothing);
    expect(find.textContaining('01/03/2026 · Tiệm Ba · '), findsOneWidget);
    expect(find.textContaining('Bảo hành sửa đến 01/06/2026'), findsOneWidget);

    await tester.tap(find.text('Yêu cầu bảo hành: Đã xong'));
    await tester.pumpAndSettle();
    expect(find.text('at /item/i1/claim?c=c1'), findsOneWidget);
  });

  MaintenanceRecord record({Money? cost, String? provider}) =>
      MaintenanceRecord(
        id: 'm1',
        itemId: 'i1',
        title: 'Vệ sinh lưới lọc',
        date: DateTime.utc(2026, 12, 20),
        cost: cost,
        provider: provider,
        createdAt: DateTime.utc(2026, 12, 20),
        updatedAt: DateTime.utc(2026, 12, 20),
      );

  testWidgets('repairs worth half the price suggest weighing a new one', (
    tester,
  ) async {
    await pump(
      tester,
      stored: [
        repair('r1', DateTime.utc(2026, 1, 2), cost: const Money(600, 'VND')),
      ],
      price: const Money(1000, 'VND'),
      locale: const Locale('en'),
    );
    expect(
      find.textContaining('Repairs have cost 60% of the purchase price.'),
      findsOneWidget,
    );
  });

  testWidgets('Free gets no repair or replace hint', (tester) async {
    await pump(
      tester,
      stored: [
        repair('r1', DateTime.utc(2026, 1, 2), cost: const Money(600, 'VND')),
      ],
      price: const Money(1000, 'VND'),
      entitlement: Entitlement.free,
      locale: const Locale('en'),
    );
    expect(find.textContaining('Repairs have cost'), findsNothing);
  });

  testWidgets('Free adds a cost and a place to finished maintenance', (
    tester,
  ) async {
    await pump(tester, records: [record()], entitlement: Entitlement.free);
    await tester.tap(find.text('Vệ sinh lưới lọc'));
    await tester.pumpAndSettle();
    expect(find.text('Ngày làm'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), '150000');
    await tester.enterText(find.byType(TextField).at(1), 'Tiệm Ba');
    await tester.tap(saveButton());
    await tester.pumpAndSettle();
    final saved = maintenance.all.single;
    expect(
      (saved.cost, saved.provider, saved.date),
      (const Money(150000, 'VND'), 'Tiệm Ba', DateTime.utc(2026, 12, 20)),
    );
    expect(find.textContaining('20/12/2026 · Tiệm Ba · '), findsOneWidget);
  });

  testWidgets('a save that fails keeps the form open', (tester) async {
    await pump(
      tester,
      records: [record()],
      location: '/item/i1/service/maintenance/m1',
    );
    maintenance.failSaves = true;
    await tester.enterText(find.byType(TextField).at(1), 'Tiệm Ba');
    await tester.tap(saveButton());
    await tester.pumpAndSettle();
    expect(find.text('Tiệm Ba'), findsOneWidget);
    expect(find.text('Ngày làm'), findsOneWidget);
  });

  testWidgets('finished maintenance is deleted after a question', (
    tester,
  ) async {
    await pump(tester, records: [record()]);
    await tester.tap(find.text('Vệ sinh lưới lọc'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Xóa lần bảo dưỡng'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Xóa'));
    await tester.pumpAndSettle();
    expect(maintenance.all, isEmpty);
    expect(find.text('Chưa có lần sửa nào'), findsOneWidget);
  });

  testWidgets('the maintenance form fits a small phone in every language', (
    tester,
  ) async {
    for (final locale in AppLocalizations.supportedLocales) {
      await pump(
        tester,
        records: [record(cost: const Money(1, 'VND'), provider: 'Ba')],
        location: '/item/i1/service/maintenance/m1',
        size: const Size(320, 640),
        textScale: 2,
        locale: locale,
      );
      expect(tester.takeException(), isNull, reason: '$locale');
    }
  });

  testWidgets('Free sees the repair warranty and one way to get reminded', (
    tester,
  ) async {
    final stored = [
      repair(
        'r1',
        DateTime.utc(2026, 12, 1),
        warrantyEnd: DateTime.utc(2027, 3, 1),
      ),
      repair(
        'r2',
        DateTime.utc(2026, 3, 1),
        warrantyEnd: DateTime.utc(2026, 6, 1),
      ),
      repair('r3', DateTime.utc(2026, 2, 1)),
    ];
    await pump(tester, stored: stored);
    expect(find.text('Bật nhắc với Premium'), findsNothing);

    await pump(tester, stored: stored, entitlement: Entitlement.free);
    expect(find.textContaining('Bảo hành sửa đến 01/03/2027'), findsOneWidget);
    await tester.tap(find.text('Bật nhắc với Premium'));
    await tester.pumpAndSettle();
    expect(find.text('at /paywall'), findsOneWidget);
  });

  testWidgets('a day and a line of text make a repair', (tester) async {
    await pump(tester, location: '/item/i1/service/repair');

    await tester.tap(saveButton());
    await tester.pumpAndSettle();
    expect(find.text('Hãy mô tả việc đã làm'), findsOneWidget);
    expect(repairs.all, isEmpty);

    await tester.enterText(find.byType(TextField).first, 'Thay bo nguồn');
    await tester.tap(saveButton());
    await tester.pumpAndSettle();
    final saved = repairs.all.single;
    expect(
      (saved.description, saved.date, saved.provider, saved.cost),
      ('Thay bo nguồn', DateTime.utc(2026, 12, 24), null, null),
    );
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('the details keep the place, the cost in the item\'s currency '
      'and a repair warranty counted from the repair day', (tester) async {
    await pump(tester, location: '/item/i1/service/repair');
    await tester.enterText(find.byType(TextField).first, 'Thay bo nguồn');
    await tester.tap(find.text('Thêm chi tiết'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), 'Tiệm Ba');
    await tester.enterText(find.byType(TextField).at(2), '350000');
    await tester.tap(find.text('3 tháng'));
    await tester.pumpAndSettle();
    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    final saved = repairs.all.single;
    expect(
      (saved.provider, saved.cost, saved.warrantyEnd),
      ('Tiệm Ba', const Money(350000, 'VND'), DateTime.utc(2027, 3, 24)),
    );
  });

  for (final entitlement in Entitlement.values) {
    testWidgets('typing a high repair cost warns ${entitlement.name} users '
        'only if Premium', (tester) async {
      await pump(
        tester,
        location: '/item/i1/service/repair',
        price: const Money(600000, 'VND'),
        entitlement: entitlement,
      );
      await tester.tap(find.text('Thêm chi tiết'));
      await tester.pumpAndSettle();
      final notice = find.textContaining('Đã chi 58% giá mua');
      expect(notice, findsNothing);
      await tester.enterText(find.byType(TextField).at(2), '350000');
      await tester.pumpAndSettle();
      expect(
        notice,
        entitlement == Entitlement.premium ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('an old repair opens with its details and can be deleted', (
    tester,
  ) async {
    await pump(
      tester,
      stored: [repair('r1', DateTime.utc(2026, 3, 1), provider: 'Tiệm Ba')],
      location: '/item/i1/service/repair?r=r1',
    );
    expect(find.text('Tiệm Ba'), findsOneWidget);
    expect(find.text('Thay bo nguồn'), findsOneWidget);

    await tester.tap(find.byTooltip('Xóa lần sửa'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Xóa'));
    await tester.pumpAndSettle();
    expect(repairs.all, isEmpty);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('leaving with unsaved text asks first', (tester) async {
    await pump(tester, location: '/item/i1/service/repair');
    await tester.enterText(find.byType(TextField).first, 'Thay bo nguồn');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
  });

  testWidgets('Free is sent to the paywall for a second bill', (tester) async {
    await pump(
      tester,
      stored: [repair('r1', DateTime.utc(2026, 3, 1), provider: 'Tiệm Ba')],
      location: '/item/i1/service/repair?r=r1',
      entitlement: Entitlement.free,
      bills: [
        Attachment(
          id: 'b1',
          itemId: 'i1',
          serviceEventId: 'r1',
          kind: AttachmentKind.serviceBill,
          mimeType: 'image/jpeg',
          fileName: 'b1.jpg',
          blobPath: 'attachments/b1.enc',
          sizeBytes: 10,
          sha256: 'x',
          source: AttachmentSource.gallery,
          createdAt: DateTime.utc(2026),
        ),
      ],
    );
    await tester.tap(find.text('Thêm hóa đơn'));
    await tester.pumpAndSettle();
    expect(find.text('at /paywall?reason=attachments_limit'), findsOneWidget);
  });

  testWidgets('fits a small phone at 200% text in every language', (
    tester,
  ) async {
    for (final locale in AppLocalizations.supportedLocales) {
      await pump(
        tester,
        stored: [
          repair(
            'r1',
            DateTime.utc(2026, 3, 1),
            provider: 'Tiệm Ba',
            cost: const Money(350000, 'VND'),
            warrantyEnd: DateTime.utc(2026, 6, 1),
          ),
        ],
        claims: [claim('c1', ClaimStatus.resolved, DateTime.utc(2026, 5, 2))],
        size: const Size(320, 640),
        textScale: 2,
        locale: locale,
      );
      expect(tester.takeException(), isNull, reason: '$locale history');
      await pump(
        tester,
        stored: [
          repair(
            'r1',
            DateTime.utc(2026, 3, 1),
            provider: 'Tiệm Ba',
            cost: const Money(350000, 'VND'),
            warrantyEnd: DateTime.utc(2026, 6, 1),
          ),
        ],
        location: '/item/i1/service/repair?r=r1',
        size: const Size(320, 640),
        textScale: 2,
        locale: locale,
      );
      expect(tester.takeException(), isNull, reason: '$locale form');
    }
  });
}
