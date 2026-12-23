import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/core/widgets/paywall_card.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/presentation/room_sweep_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/scan/application/camera_permission_gate.dart';
import 'package:smart_warranty/features/scan/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';
import '../../support/finders.dart';
import '../../support/scan_fakes.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeItemRepo repo;
  late FakeAttachmentBackend files;
  late String? editing;

  Future<void> pump(
    WidgetTester tester, {
    int existing = 0,
    Completer<void>? saveGate,
    double textScale = 1,
    Size size = const Size(800, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    editing = null;
    repo = _GatedRepo(
      saveGate,
      items: [
        for (var i = 0; i < existing; i++) Item(id: 'old$i', name: 'Old $i'),
      ],
    );
    files = FakeAttachmentBackend();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/item/sweep'),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(path: '/item/sweep', builder: (_, _) => const RoomSweepPage()),
        GoRoute(
          path: '/item/:id/edit',
          builder: (context, state) {
            editing = '${state.uri}';
            return Scaffold(appBar: AppBar(), body: const Text('edit form'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...files.overrides,
          itemRepositoryProvider.overrideWithValue(repo),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(systemClassifiers(kind)),
          ),
          initialSettingsProvider.overrideWithValue(const {}),
          clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 9)),
          cameraPermissionGatewayProvider.overrideWithValue(
            FakeCameraPermissionGateway()..state = CameraPermission.granted,
          ),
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

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text));

  Finder category(String name) => find.widgetWithText(ChoiceChip, name);

  testWidgets('two items in one room end in a list to complete', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Bạn đang ở phòng nào?'), findsOneWidget);
    await tapText(tester, 'Phòng khách');
    expect(find.text('Đã dùng 0/25 đồ miễn phí'), findsOneWidget);

    await tapText(tester, 'Chụp ảnh');
    await tap(tester, category('Tivi'));
    await tapText(tester, 'Món tiếp theo');
    expect(find.text('Đã lưu Tivi'), findsOneWidget);
    expect(find.text('Đã dùng 1/25 đồ miễn phí'), findsOneWidget);
    expect(repo.created.single.roomId, 'sys_room_living');
    expect(files.applied, hasLength(1));

    await tester.enterText(labeledTextField('Tên đồ'), 'Loa');
    await tapText(tester, 'Xong');
    expect(find.text('Đã thêm 2 món'), findsOneWidget);
    expect(
      find.text(
        '2 món chưa có bảo hành. Bổ sung để được nhắc trước khi hết hạn.',
      ),
      findsOneWidget,
    );

    await tapText(tester, 'Loa');
    expect(editing, '/item/${repo.created.last.id}/edit?focus=warrantyMonths');
    unawaited(
      repo.update(
        repo.created.last.copyWith(
          warranty: WarrantyUntil(DateTime.utc(2028, 1, 1)),
        ),
      ),
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Thêm bảo hành'), findsOneWidget);

    await tapText(tester, 'Về Trang chủ');
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('another room keeps the items added so far', (tester) async {
    await pump(tester);
    await tapText(tester, 'Phòng khách');
    await tester.enterText(labeledTextField('Tên đồ'), 'Loa');
    await tapText(tester, 'Xong');
    await tapText(tester, 'Thêm phòng khác');
    await tapText(tester, 'Bếp');
    await tester.enterText(labeledTextField('Tên đồ'), 'Lò vi sóng');
    await tapText(tester, 'Xong');
    expect(find.text('Đã thêm 2 món'), findsOneWidget);
    expect(repo.created.last.roomId, 'sys_room_kitchen');
  });

  testWidgets('backing out of another room returns to the list', (
    tester,
  ) async {
    await pump(tester);
    await tapText(tester, 'Phòng khách');
    await tester.enterText(labeledTextField('Tên đồ'), 'Loa');
    await tapText(tester, 'Xong');
    await tapText(tester, 'Thêm phòng khác');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Đã thêm 1 món'), findsOneWidget);
  });

  testWidgets('Done with nothing entered closes the page', (tester) async {
    await pump(tester);
    await tapText(tester, 'Phòng khách');
    await tapText(tester, 'Xong');
    expect(find.text('open'), findsOneWidget);
    expect(repo.created, isEmpty);
  });

  testWidgets('a photo without a name stays on the page with an error', (
    tester,
  ) async {
    await pump(tester);
    await tapText(tester, 'Phòng khách');
    await tapText(tester, 'Chụp ảnh');
    await tapText(tester, 'Xong');
    expect(find.text('Cần nhập tên'), findsOneWidget);
    expect(repo.created, isEmpty);
  });

  testWidgets('nothing can be typed or picked while an item is saved', (
    tester,
  ) async {
    final gate = Completer<void>();
    await pump(tester, saveGate: gate);
    await tapText(tester, 'Phòng khách');
    await tap(tester, category('Tivi'));
    await tester.tap(find.text('Món tiếp theo'));
    await tester.pump();
    final name = tester.widget<TextField>(labeledTextField('Tên đồ'));
    expect(name.readOnly, isTrue);
    expect(tester.widget<ChoiceChip>(category('Tivi')).onSelected, isNull);
    gate.complete();
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(labeledTextField('Tên đồ')).readOnly,
      isFalse,
    );
  });

  testWidgets('a missing name is announced', (tester) async {
    final announced = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        final map = message! as Map;
        if (map['type'] == 'announce') {
          announced.add((map['data'] as Map)['message'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    await pump(tester);
    await tapText(tester, 'Phòng khách');
    await tapText(tester, 'Món tiếp theo');
    expect(announced, contains('Cần nhập tên'));
  });

  testWidgets('leaving with an unsaved item asks first', (tester) async {
    await pump(tester);
    await tapText(tester, 'Phòng khách');
    await tap(tester, category('Tivi'));
    await tap(tester, find.byTooltip('Đóng'));
    expect(find.byType(AlertDialog), findsOneWidget);
    await tapText(tester, 'Tiếp tục sửa');
    expect(find.byType(RoomSweepPage), findsOneWidget);
    await tap(tester, find.byTooltip('Đóng'));
    await tapText(tester, 'Bỏ');
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('the 25th item shows the upgrade card, Done still works', (
    tester,
  ) async {
    await pump(tester, existing: 24);
    await tapText(tester, 'Phòng khách');
    await tester.enterText(labeledTextField('Tên đồ'), 'Loa');
    await tapText(tester, 'Món tiếp theo');
    expect(find.byType(PaywallCard), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tapText(tester, 'Xong');
    expect(find.text('Đã thêm 1 món'), findsOneWidget);
  });

  testWidgets('at 25 items the page opens on the upgrade card', (tester) async {
    await pump(tester, existing: 25);
    expect(find.byType(PaywallCard), findsOneWidget);
    expect(find.text('Phòng khách'), findsNothing);
  });

  testWidgets('fits a small phone at 200% text', (tester) async {
    await pump(tester, textScale: 2, size: const Size(360, 640));
    await tapText(tester, 'Phòng khách');
    await tap(tester, category('Tivi'));
    await tapText(tester, 'Xong');
    expect(find.text('Đã thêm 1 món'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every tap target has a name and is large enough', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    Future<void> check() async {
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    }

    await check();
    await tapText(tester, 'Phòng khách');
    await check();
    await tapText(tester, 'Chụp ảnh');
    await tap(tester, category('Tivi'));
    await check();
    await tapText(tester, 'Xong');
    await check();
    semantics.dispose();
  });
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
