import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/app.dart';
import 'package:smart_warranty/app/router.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_strip_controller.dart';
import 'package:smart_warranty/features/attachments/application/item_attachment_adder.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/entitlements/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/lock/providers.dart';
import 'package:smart_warranty/features/onboarding/providers.dart';
import 'package:smart_warranty/features/scan/application/camera_permission_gate.dart';
import 'package:smart_warranty/features/scan/providers.dart';
import 'package:smart_warranty/features/share_in/application/shared_batch.dart';
import 'package:smart_warranty/features/share_in/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';
import '../../support/lock_fakes.dart';
import '../../support/receipt_loader.dart';
import '../../support/reminder_fakes.dart';
import '../../support/scan_fakes.dart';

class _FakeDrop implements SharedDrop {
  final batches = <SharedBatch>[];
  final claimed = <String>[];
  final discarded = <String>[];
  var gone = false;

  void share(String id, List<String> names, {int leftOut = 0}) => batches.add(
    SharedBatch(
      id: id,
      files: [
        for (final n in names)
          SharedFile(name: n, read: () async => sampleJpg()),
      ],
      leftOut: leftOut,
    ),
  );

  @override
  Future<List<SharedBatch>> pending() async => List.of(batches);

  @override
  Future<SharedBatch?> claim(SharedBatch batch) async {
    batches.remove(batch);
    if (gone) return null;
    claimed.add(batch.id);
    return batch;
  }

  @override
  Future<void> discard(SharedBatch batch) async {
    batches.remove(batch);
    discarded.add(batch.id);
  }
}

const _fridge = Item(id: 'i1', name: 'LG fridge');
const _tv = Item(id: 'i2', name: 'Sony TV');

void main() {
  setUpAll(() => initializeDateFormatting());

  late _FakeDrop drop;
  late FakeAttachmentBackend backend;
  late FakeOcrGateway ocr;
  late FakeAuthGateway auth;
  late ProviderContainer container;

  setUp(() {
    auth = FakeAuthGateway();
    drop = _FakeDrop();
    backend = FakeAttachmentBackend();
    ocr = FakeOcrGateway()..lines = const ['Samsung', 'Model: QA55Q60D'];
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    List<Item> items = const [_fridge, _tv],
    Map<String, String> settings = const {onboardingDoneKey: 'true'},
    GateResult scanGate = const Allowed(),
    GateResult itemGate = const Allowed(),
    AppFailure? openFailure,
  }) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    container = ProviderContainer(
      overrides: [
        ...reminderOverrides(FakeReminderStore()),
        ...backend.overrides,
        itemRepositoryProvider.overrideWithValue(FakeItemRepo(items: items)),
        initialSettingsProvider.overrideWithValue(settings),
        settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
        classifierRepositoryProvider.overrideWith(
          (ref, kind) => FakeClassifierRepo(),
        ),
        draftStoreProvider.overrideWithValue(FakeDraftStore()),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 20, 9)),
        openFailureProvider.overrideWithValue(openFailure),
        authGatewayProvider.overrideWithValue(auth),
        secureWindowProvider.overrideWithValue(FakeSecureWindow()),
        featureGateProvider.overrideWithValue(
          (feature, {itemId}) async => switch (feature) {
            ScanReceipt() => scanGate,
            AddItem() => itemGate,
            _ => const Allowed(),
          },
        ),
        cameraPermissionGatewayProvider.overrideWithValue(
          FakeCameraPermissionGateway()..state = CameraPermission.granted,
        ),
        ocrGatewayProvider.overrideWithValue(ocr),
        ocrUsageReporterProvider.overrideWithValue(FakeUsageReporter()),
        ocrParseRunnerProvider.overrideWithValue((f) async => f()),
        receiptParserProvider.overrideWith((ref) async => loadReceiptParser()),
        sharedDropProvider.overrideWithValue(drop),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SmartWarrantyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> resume(WidgetTester tester) async {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  String path() => container.read(routerProvider).state.uri.path;
  final sheet = find.text('Shared files');

  testWidgets('a share waiting at launch is offered; closing discards it', (
    tester,
  ) async {
    drop.share('a', ['invoice.pdf'], leftOut: 2);
    await pumpApp(tester);
    expect(sheet, findsOneWidget);
    expect(find.text('invoice.pdf'), findsOneWidget);
    expect(find.textContaining('Files left out: 2'), findsOneWidget);
    await tap(tester, find.byTooltip('Close'));
    expect(sheet, findsNothing);
    expect(drop.discarded, ['a']);
  });

  testWidgets('a new item reads the first file and attaches them all', (
    tester,
  ) async {
    drop.share('a', ['1.jpg', '2.jpg', '3.jpg']);
    await pumpApp(tester);
    expect(find.text('Files: 3'), findsOneWidget);
    await tap(tester, find.text('Create a new item'));
    expect(path(), '/item/scan-review');
    expect(ocr.reads, 1);
    final strip = container.read(attachmentStripProvider(null));
    expect(strip.staged.map((s) => s.fileName).toSet(), {
      '1.jpg',
      '2.jpg',
      '3.jpg',
    });
    expect(
      container.read(attachmentStripProvider(null).notifier).receipt?.fileName,
      '1.jpg',
    );
  });

  testWidgets('retaking the receipt keeps the other shared files', (
    tester,
  ) async {
    ocr.lines = const [];
    drop.share('a', ['1.jpg', '2.jpg']);
    await pumpApp(tester);
    await tap(tester, find.text('Create a new item'));
    await tap(tester, find.text('Retake'));
    final names = container
        .read(attachmentStripProvider(null))
        .staged
        .map((s) => s.fileName);
    expect(names, ['photo.jpg', '2.jpg']);
  });

  testWidgets('without scans left the form opens with the files', (
    tester,
  ) async {
    drop.share('a', ['1.jpg', '2.jpg']);
    await pumpApp(tester, scanGate: const Blocked(BlockReason.ocrLimit));
    await tap(tester, find.text('Create a new item'));
    expect(path(), '/item/new');
    expect(ocr.reads, 0);
    expect(container.read(attachmentStripProvider(null)).staged, hasLength(2));
  });

  testWidgets('at the item limit the upgrade card shows, not the review', (
    tester,
  ) async {
    drop.share('a', ['1.jpg']);
    await pumpApp(tester, itemGate: const Blocked(BlockReason.itemsLimit));
    await tap(tester, find.text('Create a new item'));
    expect(path(), '/item/new');
    expect(ocr.reads, 0);
    expect(find.text('See Premium'), findsOneWidget);
  });

  testWidgets('an unreadable extra file is reported with its reason', (
    tester,
  ) async {
    drop.batches.add(
      SharedBatch(
        id: 'a',
        files: [
          SharedFile(name: '1.jpg', read: () async => sampleJpg()),
          SharedFile(name: '2.jpg', read: () async => null),
        ],
        leftOut: 0,
      ),
    );
    await pumpApp(tester, scanGate: const Blocked(BlockReason.ocrLimit));
    await tap(tester, find.text('Create a new item'));
    expect(container.read(attachmentStripProvider(null)).staged, hasLength(1));
    expect(find.textContaining('Something went wrong'), findsOneWidget);
  });

  testWidgets('the item page counts files still being read', (tester) async {
    final reading = Completer<Uint8List?>();
    drop.batches.add(
      SharedBatch(
        id: 'a',
        files: [SharedFile(name: '1.jpg', read: () => reading.future)],
        leftOut: 0,
      ),
    );
    await pumpApp(tester);
    await tap(tester, find.text('Attach to an existing item'));
    await tap(tester, find.widgetWithText(ListTile, 'Sony TV'));
    await tester.tap(find.widgetWithText(FilledButton, 'Attach'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(container.read(itemAttachmentAdderProvider('i2')), 1);
    reading.complete(sampleJpg());
    await tester.pumpAndSettle();
    expect(container.read(itemAttachmentAdderProvider('i2')), 0);
    expect(backend.added, hasLength(1));
  });

  testWidgets('the next share waits until the limit message is gone', (
    tester,
  ) async {
    backend.addFailure = const BlockedFailure(BlockReason.attachmentsLimit);
    drop
      ..share('a', ['1.jpg'])
      ..share('b', ['2.jpg']);
    await pumpApp(tester);
    await tap(tester, find.text('Attach to an existing item'));
    await tap(tester, find.widgetWithText(ListTile, 'Sony TV'));
    await tap(tester, find.widgetWithText(FilledButton, 'Attach'));
    expect(find.widgetWithText(SnackBarAction, 'See Premium'), findsOneWidget);
    expect(sheet, findsNothing);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('2.jpg'), findsOneWidget);
  });

  testWidgets('attaches to the item found by search, as the chosen type', (
    tester,
  ) async {
    drop.share('a', ['1.jpg', '2.jpg']);
    await pumpApp(tester);
    await tap(tester, find.text('Attach to an existing item'));
    await tester.enterText(find.byType(TextField).last, 'sony');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'LG fridge'), findsNothing);
    await tap(tester, find.widgetWithText(ListTile, 'Sony TV'));
    await tap(tester, find.widgetWithText(ChoiceChip, 'Warranty card'));
    await tap(tester, find.widgetWithText(FilledButton, 'Attach'));
    expect(backend.added, [
      ('i2', AttachmentKind.warrantyCard, '1.jpg'),
      ('i2', AttachmentKind.warrantyCard, '2.jpg'),
    ]);
    expect(path(), '/item/i2');
    expect(find.text('Files attached to Sony TV: 2'), findsOneWidget);
  });

  testWidgets('the Free limit is reported with a way to Premium', (
    tester,
  ) async {
    backend.addFailure = const BlockedFailure(BlockReason.attachmentsLimit);
    drop.share('a', ['1.jpg', '2.jpg']);
    await pumpApp(tester);
    await tap(tester, find.text('Attach to an existing item'));
    await tap(tester, find.widgetWithText(ListTile, 'Sony TV'));
    await tap(tester, find.widgetWithText(FilledButton, 'Attach'));
    expect(find.text('Files attached: 0 of 2'), findsOneWidget);
    expect(find.widgetWithText(SnackBarAction, 'See Premium'), findsOneWidget);
  });

  testWidgets('closing the item list goes back to the question', (
    tester,
  ) async {
    drop.share('a', ['1.jpg']);
    await pumpApp(tester);
    await tap(tester, find.text('Attach to an existing item'));
    await tap(tester, find.byTooltip('Close'));
    expect(sheet, findsOneWidget);
    expect(drop.discarded, isEmpty);
  });

  testWidgets('without items only a new one can be created', (tester) async {
    drop.share('a', ['1.jpg']);
    await pumpApp(tester, items: const []);
    expect(find.text('Create a new item'), findsOneWidget);
    expect(find.text('Attach to an existing item'), findsNothing);
  });

  testWidgets('shares are asked about one after another', (tester) async {
    drop
      ..share('a', ['first.jpg'])
      ..share('b', ['second.jpg']);
    await pumpApp(tester);
    expect(find.text('first.jpg'), findsOneWidget);
    await tap(tester, find.byTooltip('Close'));
    expect(find.text('second.jpg'), findsOneWidget);
    await tap(tester, find.byTooltip('Close'));
    expect(drop.discarded, ['a', 'b']);
  });

  testWidgets('waits, and says so, until an open form is closed', (
    tester,
  ) async {
    await pumpApp(tester);
    container.read(routerProvider).push('/item/new');
    await tester.pumpAndSettle();
    drop.share('a', ['1.jpg']);
    await resume(tester);
    expect(sheet, findsNothing);
    expect(find.textContaining('Shared files are waiting'), findsOneWidget);
    container.read(routerProvider).pop();
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
  });

  testWidgets('waits until an open sheet is closed', (tester) async {
    await pumpApp(tester);
    showDialog<void>(
      context: container
          .read(routerProvider)
          .routerDelegate
          .navigatorKey
          .currentContext!,
      builder: (_) => const AlertDialog(title: Text('open')),
    );
    await tester.pumpAndSettle();
    drop.share('a', ['1.jpg']);
    await resume(tester);
    expect(sheet, findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
  });

  testWidgets('waits behind the lock screen', (tester) async {
    auth.result = false;
    drop.share('a', ['1.jpg']);
    await pumpApp(
      tester,
      settings: const {onboardingDoneKey: 'true', 'app_lock_enabled': 'true'},
    );
    expect(container.read(lockControllerProvider).locked, isTrue);
    expect(drop.batches, hasLength(1));
    expect(sheet.hitTestable(), findsNothing);
    auth.result = true;
    await container.read(lockControllerProvider.notifier).unlock('');
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
  });

  testWidgets('waits until onboarding is done', (tester) async {
    drop.share('a', ['1.jpg']);
    await pumpApp(tester, settings: const {});
    expect(path(), '/onboarding');
    expect(sheet, findsNothing);
    await container.read(onboardingDoneProvider.notifier).complete();
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
  });

  testWidgets('a question taken away with its page is asked again', (
    tester,
  ) async {
    await pumpApp(tester);
    container.read(routerProvider).push('/item/i1');
    await tester.pumpAndSettle();
    drop.share('a', ['1.jpg']);
    await resume(tester);
    expect(sheet, findsOneWidget);
    container.read(routerProvider).go('/');
    await tester.pumpAndSettle();
    expect(drop.discarded, isEmpty);
    expect(sheet, findsOneWidget);
  });

  testWidgets('a notification for the page on screen does not drop the files', (
    tester,
  ) async {
    await pumpApp(tester);
    final router = container.read(routerProvider)..push('/item/i1');
    await tester.pumpAndSettle();
    drop.share('a', ['1.jpg']);
    await resume(tester);
    router
      ..go('/')
      ..push('/item/i1');
    await tester.pumpAndSettle();
    expect(drop.discarded, isEmpty);
    expect(sheet, findsOneWidget);
    await tap(tester, find.byTooltip('Close'));
    expect(drop.discarded, ['a']);
  });

  testWidgets('stays hidden while the data could not be opened', (
    tester,
  ) async {
    drop.share('a', ['1.jpg']);
    await pumpApp(tester, openFailure: const UnknownFailure('db'));
    expect(sheet, findsNothing);
    expect(drop.batches, hasLength(1));
  });

  testWidgets('a share with nothing usable is reported and dropped', (
    tester,
  ) async {
    drop.share('a', const [], leftOut: 1);
    await pumpApp(tester);
    expect(sheet, findsNothing);
    expect(find.textContaining('Files left out: 1'), findsOneWidget);
    expect(drop.discarded, ['a']);
  });

  testWidgets('files gone by the time of the choice are reported', (
    tester,
  ) async {
    drop
      ..share('a', ['1.jpg'])
      ..gone = true;
    await pumpApp(tester);
    await tap(tester, find.text('Create a new item'));
    expect(find.text('File not found.'), findsOneWidget);
    expect(path(), '/');
  });
}
