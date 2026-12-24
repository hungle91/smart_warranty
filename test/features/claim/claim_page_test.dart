import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/locale_resolver.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/providers.dart';
import 'package:smart_warranty/features/claim/presentation/claim_page.dart';
import 'package:smart_warranty/features/items/domain/coverage.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/service_history/domain/claim.dart';
import 'package:smart_warranty/features/service_history/providers.dart';
import 'package:smart_warranty/features/support_directory/domain/support_directory.dart';
import 'package:smart_warranty/features/support_directory/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/claim_fakes.dart';
import '../../support/fakes.dart';
import '../../support/golden.dart';
import '../../support/reminder_fakes.dart';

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

  late FakeReminderStore reminders;
  late FakeClaimRepository claims;
  late FakeAttachmentBackend backend;
  late FakeAttachmentRepository files;
  final launched = <Uri>[];

  Item tv({
    String? brand,
    String? serial,
    List<Coverage> coverages = const [],
  }) => Item(
    id: 'i1',
    name: 'Tivi Sony',
    brand: brand,
    serial: serial,
    retailer: 'Điện Máy Xanh',
    warranty: WarrantyUntil(DateTime.utc(2027, 1, 13)),
    coverages: coverages,
  );

  Claim claim(
    String id,
    ClaimStatus status, {
    String description = 'Màn hình sọc',
    String? reference,
    String? reminderId,
  }) => Claim(
    id: id,
    itemId: 'i1',
    date: DateTime.utc(2026, 12, 20),
    status: status,
    description: description,
    reference: reference,
    followUpReminderId: reminderId,
    createdAt: DateTime.utc(2026, 12, 20),
    updatedAt: DateTime.utc(2026, 12, 20),
  );

  Attachment file(String id, AttachmentKind kind) => Attachment(
    id: id,
    itemId: 'i1',
    kind: kind,
    mimeType: 'image/jpeg',
    fileName: '$id.jpg',
    blobPath: 'attachments/$id.enc',
    sizeBytes: 10,
    sha256: 'x',
    source: AttachmentSource.gallery,
    createdAt: DateTime.utc(2026),
  );

  Future<void> pump(
    WidgetTester tester, {
    Item? item,
    List<Claim> stored = const [],
    List<Attachment> papers = const [],
    SupportContact? contact,
    bool support = false,
    String location = '/item/i1/claim',
    String? prefill,
    Entitlement entitlement = Entitlement.premium,
    Size size = const Size(420, 2600),
    double textScale = 1,
    Locale locale = const Locale('vi'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    launched.clear();
    reminders = FakeReminderStore();
    claims = FakeClaimRepository(stored);
    files = FakeAttachmentRepository(const []);
    backend = FakeAttachmentBackend()..existing['i1'] = papers;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push(location, extra: prefill),
              child: const Text('home'),
            ),
          ),
        ),
        GoRoute(
          path: '/item/:id/claim',
          builder: (_, state) => ClaimPage(
            itemId: state.pathParameters['id']!,
            claimId: state.uri.queryParameters['c'],
            prefill: state.extra as String?,
          ),
        ),
        for (final path in [
          '/attachment/:id',
          '/item/:id/support',
          '/item/:id/edit',
          '/item/:id/claim-pack/:claimId',
          '/item/:id/service/repair',
          '/paywall',
        ])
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
          ...backend.overrides,
          ...reminderOverrides(reminders),
          attachmentRepositoryProvider.overrideWithValue(files),
          claimRepositoryProvider.overrideWithValue(claims),
          entitlementProvider.overrideWith(() => _FakeEntitlement(entitlement)),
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

  Finder fault() => find.byType(TextField).first;
  Finder save() => find.widgetWithText(FilledButton, 'Lưu');
  bool enabled(WidgetTester tester, Finder button) =>
      tester.widget<ButtonStyleButton>(button).onPressed != null;

  Future<void> describe(WidgetTester tester, String text) async {
    await tester.enterText(fault(), text);
    await tester.pump();
    await tester.tap(save());
    await tester.pumpAndSettle();
  }

  testWidgets('a new claim shows cover, missing papers and the seller', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Đồ hỏng?'), findsOneWidget);
    expect(find.text('Còn 20 ngày'), findsOneWidget);
    expect(find.text('Đang trong bảo hành chính'), findsOneWidget);
    expect(find.text('Còn thiếu'), findsNWidgets(3));
    expect(find.text('Mua tại Điện Máy Xanh'), findsOneWidget);
    expect(find.textContaining('nơi mua'), findsOneWidget);
    expect(find.text('Ghi lại yêu cầu'), findsNothing);
    expect(enabled(tester, save()), isFalse);
    expect(find.byTooltip('Xóa yêu cầu'), findsNothing);
  });

  testWidgets('an expired item names the extended warranty that covers it, '
      'and an open return window', (tester) async {
    await pump(
      tester,
      item: tv(
        coverages: [
          Coverage(
            id: 'e',
            kind: CoverageKind.extendedWarranty,
            label: 'Gói Care+',
            start: DateTime.utc(2026),
            end: DateTime.utc(2028, 1, 13),
          ),
          Coverage(
            id: 'r',
            kind: CoverageKind.returnWindow,
            start: DateTime.utc(2026, 12, 20),
            end: DateTime.utc(2026, 12, 27),
          ),
        ],
      ).copyWith(warranty: WarrantyUntil(DateTime.utc(2026, 1, 13))),
    );
    expect(find.text('Gói Care+'), findsOneWidget);
    expect(find.text('Đang trong bảo hành chính'), findsNothing);
    expect(find.text('Còn đổi trả được đến 27/12/2026'), findsOneWidget);
  });

  testWidgets('papers that are there open, missing ones lead to adding', (
    tester,
  ) async {
    await pump(
      tester,
      item: tv(serial: 'SN-1'),
      papers: [file('r1', AttachmentKind.receipt)],
    );
    expect(find.text('Đã có'), findsNWidgets(2));
    expect(find.text('Còn thiếu'), findsOneWidget);
    await tester.tap(find.text('Hóa đơn'));
    await tester.pumpAndSettle();
    expect(find.text('at /attachment/r1'), findsOneWidget);
  });

  testWidgets('a missing serial opens the form on that field', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Số serial'));
    await tester.pumpAndSettle();
    expect(find.text('at /item/i1/edit?focus=serial'), findsOneWidget);
  });

  testWidgets('saving the fault text starts a draft, sending it records the '
      'day, the reference and a follow-up reminder', (tester) async {
    await pump(tester);
    await describe(tester, 'Màn hình sọc dọc');
    expect(claims.all.single.status, ClaimStatus.draft);
    expect(claims.all.single.description, 'Màn hình sọc dọc');
    expect(find.text('Ghi lại yêu cầu'), findsOneWidget);
    expect(find.text('Chưa gửi'), findsOneWidget);
    expect(find.text('24/12/2026'), findsOneWidget);
    expect(find.text('31/12/2026'), findsOneWidget);
    expect(find.text('Đã xong'), findsNothing);

    await tester.enterText(find.byType(TextField).at(1), 'RMA-7');
    await tester.tap(find.text('Đánh dấu đã gửi'));
    await tester.pumpAndSettle();
    final sent = claims.all.single;
    expect(
      (sent.status, sent.reference, sent.date),
      (ClaimStatus.submitted, 'RMA-7', DateTime.utc(2026, 12, 24)),
    );
    final reminder = reminders.all.single.reminder;
    expect(sent.followUpReminderId, reminder.id);
    expect(
      (reminder.title, reminder.dueDate, reminder.itemId),
      (
        'Theo dõi yêu cầu bảo hành',
        toEpochDay(DateTime.utc(2026, 12, 31)),
        'i1',
      ),
    );
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(find.text('Nhắc tôi theo dõi'), findsNothing);
    expect(find.text('Đã xong'), findsOneWidget);
    expect(find.text('Bị từ chối'), findsOneWidget);
  });

  testWidgets('with the follow-up switched off no reminder is made', (
    tester,
  ) async {
    await pump(tester, stored: [claim('c1', ClaimStatus.draft)]);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.text('Ngày nhắc'), findsNothing);
    await tester.tap(find.text('Đánh dấu đã gửi'));
    await tester.pumpAndSettle();
    expect(claims.all.single.status, ClaimStatus.submitted);
    expect(reminders.all, isEmpty);
  });

  testWidgets('a claim that was honoured offers to record the repair', (
    tester,
  ) async {
    await pump(tester, stored: [claim('c1', ClaimStatus.submitted)]);
    await tester.tap(find.text('Đã xong'));
    await tester.pumpAndSettle();
    expect(claims.all.single.status, ClaimStatus.resolved);
    expect(find.text('Ghi lại lần sửa?'), findsOneWidget);

    await tester.tap(find.text('Thêm lần sửa'));
    await tester.pumpAndSettle();
    expect(find.text('at /item/i1/service/repair'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('declining the repair just leaves the page', (tester) async {
    await pump(tester, stored: [claim('c1', ClaimStatus.submitted)]);
    await tester.tap(find.text('Đã xong'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Để sau'));
    await tester.pumpAndSettle();
    expect(find.byType(ClaimPage), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('closing leaves the page, ends the reminder and can be undone', (
    tester,
  ) async {
    await pump(tester, stored: [claim('c1', ClaimStatus.draft)]);
    await tester.tap(find.text('Đánh dấu đã gửi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bị từ chối'));
    await tester.pumpAndSettle();
    expect(find.byType(ClaimPage), findsNothing);
    expect(claims.all.single.status, ClaimStatus.rejected);
    expect(reminders.all.single.reminder.status, ReminderStatus.done);

    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(claims.all.single.status, ClaimStatus.submitted);
    expect(reminders.all.single.reminder.status, ReminderStatus.open);
  });

  testWidgets('an ended claim is read only', (tester) async {
    await pump(
      tester,
      stored: [claim('c0', ClaimStatus.resolved, reference: 'RMA-1')],
      location: '/item/i1/claim?c=c0',
    );
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Màn hình sọc'), findsOneWidget);
    expect(find.text('Đã xong'), findsOneWidget);
    expect(find.text('RMA-1'), findsOneWidget);
    expect(find.text('20/12/2026'), findsOneWidget);
    expect(save(), findsNothing);
    expect(find.byTooltip('Xóa yêu cầu'), findsOneWidget);
  });

  testWidgets('a claim that is gone says so', (tester) async {
    await pump(tester, location: '/item/i1/claim?c=nope');
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Ghi lại yêu cầu'), findsNothing);
    expect(find.text('Mô tả lỗi'), findsNothing);
  });

  testWidgets('what the check-up found is offered as text and only kept '
      'once the user acts', (tester) async {
    await pump(tester, prefill: 'Không đạt: Loa rõ, không rè');
    expect(find.text('Không đạt: Loa rõ, không rè'), findsOneWidget);
    expect(enabled(tester, save()), isTrue);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ClaimPage), findsNothing);
    expect(claims.all, isEmpty);
  });

  testWidgets('typed text is saved on the way out', (tester) async {
    await pump(tester);
    await tester.enterText(fault(), 'Không lên nguồn');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ClaimPage), findsNothing);
    expect(claims.all.single.description, 'Không lên nguồn');
  });

  testWidgets('calling the hotline saves the text first', (tester) async {
    await pump(
      tester,
      item: tv(brand: 'LG'),
      support: true,
      contact: SupportContact(
        brandKey: 'lg',
        aliases: const [],
        supportUrl: Uri.parse('https://www.lg.com/vn/support'),
        phones: const ['1800 1503'],
        email: 'care@lg.example',
        verifiedOn: DateTime.utc(2026, 11, 1),
      ),
    );
    expect(find.textContaining('nơi mua'), findsNothing);
    expect(find.text('care@lg.example'), findsOneWidget);
    await tester.enterText(fault(), 'Màn hình sọc');
    await tester.pump();
    await tester.tap(find.text('Gọi 1800 1503'));
    await tester.pumpAndSettle();
    expect(launched.single.toString(), 'tel:18001503');
    expect(claims.all.single.description, 'Màn hình sọc');

    await tester.tap(find.text('Hỗ trợ hãng'));
    await tester.pumpAndSettle();
    expect(find.text('at /item/i1/support'), findsOneWidget);
  });

  group('warranty lookup', () {
    late List<String> copied;

    SupportContact lg({String? lookup}) => SupportContact(
      brandKey: 'lg',
      aliases: const [],
      supportUrl: Uri.parse('https://www.lg.com/vn/support'),
      phones: const ['1800 1503'],
      email: null,
      verifiedOn: DateTime.utc(2026, 11, 1),
      warrantyCheckUrl: lookup == null ? null : Uri.parse(lookup),
    );

    setUp(() {
      copied = [];
      const channel = MethodChannel('com.xocami.smart_warranty/window');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'copySensitive') {
          copied.add(call.arguments as String);
        }
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    });

    testWidgets('copies the serial, then opens the maker\'s page', (
      tester,
    ) async {
      await pump(
        tester,
        item: tv(brand: 'LG', serial: 'SN-ABC-1'),
        support: true,
        contact: lg(lookup: 'https://www.lg.com/vn/check-warranty'),
      );
      expect(find.text('Số serial sẽ được chép sẵn'), findsOneWidget);
      await tester.tap(find.text('Tra cứu bảo hành trên web hãng'));
      await tester.pumpAndSettle();
      expect(copied, ['SN-ABC-1']);
      expect(
        launched.single.toString(),
        'https://www.lg.com/vn/check-warranty',
      );
      expect(claims.all, isEmpty);
    });

    testWidgets('without a serial it just opens the page', (tester) async {
      await pump(
        tester,
        item: tv(brand: 'LG'),
        support: true,
        contact: lg(lookup: 'https://www.lg.com/vn/check-warranty'),
      );
      expect(find.text('Số serial sẽ được chép sẵn'), findsNothing);
      await tester.tap(find.text('Tra cứu bảo hành trên web hãng'));
      await tester.pumpAndSettle();
      expect(copied, isEmpty);
      expect(launched, hasLength(1));
    });

    testWidgets('a brand without a lookup page has no such row', (
      tester,
    ) async {
      await pump(
        tester,
        item: tv(brand: 'LG', serial: 'SN-ABC-1'),
        support: true,
        contact: lg(),
      );
      expect(find.text('Tra cứu bảo hành trên web hãng'), findsNothing);
      expect(find.text('Gọi 1800 1503'), findsOneWidget);
    });
  });

  testWidgets('calling with nothing typed starts no claim', (tester) async {
    await pump(
      tester,
      item: tv(brand: 'LG'),
      support: true,
      contact: SupportContact(
        brandKey: 'lg',
        aliases: const [],
        supportUrl: Uri.parse('https://www.lg.com/vn/support'),
        phones: const ['1800 1503'],
        email: null,
        verifiedOn: DateTime.utc(2026, 11, 1),
      ),
    );
    await tester.tap(find.text('Gọi 1800 1503'));
    await tester.pumpAndSettle();
    expect(launched, hasLength(1));
    expect(claims.all, isEmpty);
  });

  testWidgets('a fault photo starts the draft and is kept as a fault photo', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Ảnh lỗi (0/5)'), findsOneWidget);
    await tester.tap(find.text('Thêm ảnh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn ảnh từ thư viện'));
    await tester.pumpAndSettle();
    expect(claims.all.single.status, ClaimStatus.draft);
    expect(backend.added.single.$1, 'i1');
    expect(backend.added.single.$2, AttachmentKind.faultPhoto);
  });

  testWidgets('the claim file is offered once there is a claim, and opens '
      'for Pro', (tester) async {
    await pump(tester);
    expect(find.text('Xuất hồ sơ'), findsNothing);
    await describe(tester, 'Màn hình sọc');
    await tester.tap(find.text('Xuất hồ sơ'));
    await tester.pumpAndSettle();
    expect(
      find.text('at /item/i1/claim-pack/${claims.all.single.id}'),
      findsOneWidget,
    );
  });

  testWidgets('the claim file of an ended claim can still be made', (
    tester,
  ) async {
    await pump(
      tester,
      stored: [claim('c0', ClaimStatus.resolved)],
      location: '/item/i1/claim?c=c0',
    );
    await tester.tap(find.text('Xuất hồ sơ'));
    await tester.pumpAndSettle();
    expect(find.text('at /item/i1/claim-pack/c0'), findsOneWidget);
  });

  testWidgets('Free is sent to the pdf_report paywall and stays on the '
      'claim', (tester) async {
    await pump(
      tester,
      stored: [claim('c1', ClaimStatus.draft)],
      entitlement: Entitlement.free,
    );
    await tester.tap(find.text('Xuất hồ sơ'));
    await tester.pumpAndSettle();
    expect(find.text('at /paywall?reason=pdf_report'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ClaimPage), findsOneWidget);
    expect(find.textContaining('claim-pack'), findsNothing);
  });

  testWidgets('deleting asks first, then removes the claim', (tester) async {
    await pump(tester, stored: [claim('c1', ClaimStatus.draft)]);
    await tester.tap(find.byTooltip('Xóa yêu cầu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(claims.all, hasLength(1));

    await tester.tap(find.byTooltip('Xóa yêu cầu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Xóa'));
    await tester.pumpAndSettle();
    expect(claims.all, isEmpty);
    expect(find.byType(ClaimPage), findsNothing);
  });

  testWidgets('a failed save keeps the page and says so', (tester) async {
    await pump(tester);
    claims.failSaves = true;
    await describe(tester, 'Màn hình sọc');
    expect(find.byType(ClaimPage), findsOneWidget);
    expect(claims.all, isEmpty);
    expect(enabled(tester, save()), isTrue);
  });

  testWidgets('fits a small phone at 200% text in every language', (
    tester,
  ) async {
    for (final locale in AppLocalizations.supportedLocales) {
      await pump(
        tester,
        stored: [claim('c1', ClaimStatus.submitted, reference: 'RMA-7')],
        size: const Size(360, 640),
        textScale: 2,
        locale: locale,
      );
      expect(tester.takeException(), isNull, reason: localeTag(locale));
      await tester.drag(find.byType(ListView), const Offset(0, -6000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: localeTag(locale));
    }
  });
}
