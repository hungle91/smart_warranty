import 'dart:async';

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
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/core/widgets/form_widgets.dart';
import 'package:smart_warranty/core/widgets/paywall_card.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/presentation/same_receipt_page.dart';
import 'package:smart_warranty/features/items/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';
import '../../support/finders.dart';
import '../../support/reminder_fakes.dart';

final _tv = Item(
  id: 'tv',
  name: 'Tivi',
  purchaseDate: DateTime.utc(2026, 6, 1),
  price: const Money(30000000, 'VND'),
  retailer: 'Điện Máy Xanh',
  invoiceNo: 'HD-1',
);

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeItemRepo repo;
  late FakeAttachmentBackend files;
  late _Entitlement entitlement;

  Future<void> pump(
    WidgetTester tester, {
    Item? source,
    int others = 0,
    bool premium = false,
    Completer<void>? saveGate,
    String id = 'tv',
    double textScale = 1,
    Size size = const Size(800, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    repo = _GatedRepo(
      saveGate,
      items: [
        source ?? _tv,
        for (var i = 0; i < others; i++) Item(id: 'old$i', name: 'Old $i'),
      ],
    );
    files = FakeAttachmentBackend();
    entitlement = _Entitlement(
      premium ? Entitlement.premium : Entitlement.free,
    );
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/item/$id/same-receipt'),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          path: '/item/:id/same-receipt',
          builder: (_, state) =>
              SameReceiptPage(itemId: state.pathParameters['id']!),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...files.overrides,
          ...reminderOverrides(FakeReminderStore()),
          itemRepositoryProvider.overrideWithValue(repo),
          entitlementProvider.overrideWith(() => entitlement),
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
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, String label, String text) =>
      tester.enterText(labeledTextField(label), text);

  testWidgets('two more items and the corrected first price', (tester) async {
    await pump(tester);
    expect(find.text('01/06/2026'), findsOneWidget);
    expect(find.text('Điện Máy Xanh'), findsOneWidget);
    expect(find.text('HD-1'), findsOneWidget);
    expect(find.text('30.000.000'), findsOneWidget);
    expect(find.byType(DateField), findsNothing);

    await enter(tester, 'Giá của Tivi', '15000000');
    await enter(tester, 'Tên đồ', 'Loa');
    await enter(tester, 'Giá', '5000000');
    await enter(tester, 'Số tháng bảo hành', '12');
    await tapText(tester, 'Món tiếp theo');
    expect(find.text('Đã lưu Loa'), findsOneWidget);
    expect(find.text('Loa'), findsNothing);
    expect(find.text('12'), findsNothing);

    await enter(tester, 'Tên đồ', 'Tủ lạnh');
    await tapText(tester, 'Xong');
    expect(find.text('open'), findsOneWidget);
    expect(find.text('Đã thêm 2 món'), findsOneWidget);
    expect(repo.created.map((i) => i.name), ['Loa', 'Tủ lạnh']);
    expect(repo.created.first.price, const Money(5000000, 'VND'));
    expect(repo.created.first.warranty, const WarrantyMonths(12));
    expect(repo.updated.single.price, const Money(15000000, 'VND'));
    expect(files.receiptCopies, hasLength(2));
  });

  testWidgets('Done with nothing entered closes without a message', (
    tester,
  ) async {
    await pump(tester);
    await tapText(tester, 'Xong');
    expect(find.text('open'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(repo.created, isEmpty);
  });

  testWidgets('a missing name keeps the page with an error', (tester) async {
    await pump(tester);
    await enter(tester, 'Giá', '5000000');
    await tapText(tester, 'Xong');
    expect(find.text('Cần nhập tên'), findsOneWidget);
    expect(repo.created, isEmpty);
  });

  testWidgets('a receipt that cannot be copied is reported', (tester) async {
    await pump(tester);
    files.copyFailures = 1;
    await enter(tester, 'Tên đồ', 'Loa');
    await tapText(tester, 'Món tiếp theo');
    expect(find.textContaining('1 tệp chưa gắn được'), findsOneWidget);
    expect(repo.created, hasLength(1));
  });

  testWidgets('asks for the purchase date only when the item has none', (
    tester,
  ) async {
    await pump(tester, source: _tv.copyWith(purchaseDate: null));
    expect(find.byType(DateField), findsOneWidget);
    await enter(tester, 'Tên đồ', 'Loa');
    await enter(tester, 'Số tháng bảo hành', '12');
    await tapText(tester, 'Món tiếp theo');
    expect(repo.created, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('nothing can be typed while an item is saved', (tester) async {
    final gate = Completer<void>();
    await pump(tester, saveGate: gate);
    await enter(tester, 'Tên đồ', 'Loa');
    await tester.tap(find.text('Món tiếp theo'));
    await tester.pump();
    TextField name() => tester.widget(labeledTextField('Tên đồ'));
    expect(name().readOnly, isTrue);
    gate.complete();
    await tester.pumpAndSettle();
    expect(name().readOnly, isFalse);
  });

  testWidgets('leaving with something entered asks first', (tester) async {
    await pump(tester);
    await enter(tester, 'Tên đồ', 'Loa');
    await tester.pump();
    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tapText(tester, 'Bỏ');
    expect(find.text('open'), findsOneWidget);
    expect(repo.created, isEmpty);
  });

  testWidgets('at the Free limit the first price can still be corrected', (
    tester,
  ) async {
    await pump(tester, others: 24);
    expect(find.byType(PaywallCard), findsOneWidget);
    expect(find.text('Món tiếp theo'), findsNothing);
    await enter(tester, 'Giá của Tivi', '15000000');
    await tapText(tester, 'Xong');
    expect(repo.updated.single.price, const Money(15000000, 'VND'));
    expect(find.text('Đã lưu Tivi'), findsOneWidget);
  });

  testWidgets('Done asks before it drops an item typed before the limit', (
    tester,
  ) async {
    await pump(tester, others: 24, premium: true);
    await enter(tester, 'Tên đồ', 'Loa');
    entitlement.lapse();
    await tester.pumpAndSettle();
    expect(find.byType(PaywallCard), findsOneWidget);
    await tapText(tester, 'Xong');
    expect(find.byType(AlertDialog), findsOneWidget);
    await tapText(tester, 'Tiếp tục sửa');
    expect(find.byType(SameReceiptPage), findsOneWidget);
    await tapText(tester, 'Xong');
    await tapText(tester, 'Bỏ');
    expect(find.text('open'), findsOneWidget);
    expect(repo.created, isEmpty);
  });

  testWidgets('an item that is gone shows why', (tester) async {
    await pump(tester, id: 'missing');
    expect(find.byType(TextField), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits a small phone at 200% text', (tester) async {
    await pump(tester, textScale: 2, size: const Size(360, 640));
    await enter(tester, 'Tên đồ', 'Loa');
    await tapText(tester, 'Xong');
    expect(repo.created, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('every tap target has a name and is large enough', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });
}

class _Entitlement extends EntitlementNotifier {
  _Entitlement(this.initial);

  final Entitlement initial;

  @override
  Entitlement build() => initial;

  void lapse() => state = Entitlement.free;
}

class _GatedRepo extends FakeItemRepo {
  _GatedRepo(this.gate, {super.items});

  final Completer<void>? gate;

  @override
  Future<Result<Item>> create(Item item) async {
    await gate?.future;
    return super.create(item);
  }
}
