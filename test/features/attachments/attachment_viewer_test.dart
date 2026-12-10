import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/core/files/pdf_rasterizer.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_share_controller.dart';
import 'package:smart_warranty/features/attachments/application/attachment_use_cases.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/presentation/attachment_pages.dart';
import 'package:smart_warranty/features/attachments/presentation/attachment_viewer_page.dart';
import 'package:smart_warranty/features/attachments/providers.dart';

import '../../support/attachment_fakes.dart';

class _FakePdf implements PdfRasterizer {
  _FakePdf(this.count);
  final int count;
  var produced = 0;
  final reloaded = <int>[];
  final _png = img.encodePng(img.Image(width: 100, height: 140));

  @override
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72}) async => null;

  @override
  Stream<PdfPageImage> pages(Uint8List pdf, {required int limit}) async* {
    for (var i = 0; i < count && i <= limit; i++) {
      produced++;
      yield PdfPageImage(png: _png, width: 100, height: 140);
    }
  }

  @override
  Future<PdfPageImage?> page(Uint8List pdf, {required int index}) async {
    reloaded.add(index);
    return PdfPageImage(png: _png, width: 100, height: 140);
  }
}

class _FakeShare implements AttachmentShare {
  static final shared = <String>[];

  @override
  Future<AppFailure?> share(Attachment a) async {
    shared.add(a.id);
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Attachment att(
  String id,
  AttachmentKind kind, {
  bool pdf = false,
  int minute = 0,
}) => Attachment(
  id: id,
  itemId: 'i1',
  kind: kind,
  mimeType: pdf ? 'application/pdf' : 'image/jpeg',
  fileName: '$id.${pdf ? 'pdf' : 'jpg'}',
  blobPath: 'attachments/$id.enc',
  sizeBytes: 10,
  sha256: 'x',
  source: AttachmentSource.gallery,
  createdAt: DateTime.utc(2026, 1, 1, 0, minute),
);

Future<void> doubleTap(WidgetTester tester, Finder finder, [Offset? at]) async {
  final point = at ?? tester.getCenter(finder);
  await tester.tapAt(point);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tapAt(point);
  await tester.pumpAndSettle();
}

void main() {
  late FakeAttachmentRepository repo;
  late Set<String> unreadable;
  late _FakePdf pdf;

  final three = [
    att('a1', AttachmentKind.photo, minute: 1),
    att('a2', AttachmentKind.receipt, minute: 2),
    att('a3', AttachmentKind.manual, minute: 3, pdf: true),
  ];

  Future<void> open(
    WidgetTester tester, {
    String startAt = 'a2',
    List<Attachment>? files,
    int pdfPages = 3,
    Set<String> broken = const {},
    Size size = const Size(800, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeAttachmentRepository(files ?? three);
    unreadable = {...broken};
    _FakeShare.shared.clear();
    pdf = _FakePdf(pdfPages);
    final bytes = sampleJpg(w: 80, h: 60);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => context.push('/attachment/$startAt'),
                child: const Text('home'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/attachment/:id',
          builder: (context, state) =>
              AttachmentViewerPage(attachmentId: state.pathParameters['id']!),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          attachmentRepositoryProvider.overrideWithValue(repo),
          attachmentBytesProvider.overrideWith(
            (ref, id) async => unreadable.contains(id) ? null : bytes,
          ),
          attachmentContentProvider.overrideWith(
            (ref, id) async => unreadable.contains(id)
                ? const Err(CryptoFailure('bad'))
                : Ok(InMemoryContent(bytes, 'image/jpeg')),
          ),
          pdfRasterizerProvider.overrideWithValue(pdf),
          attachmentShareProvider.overrideWithValue(_FakeShare()),
        ],
        child: MaterialApp.router(
          locale: const Locale('vi'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
  }

  testWidgets('the title fits at 200% text on a narrow phone', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, size: const Size(360, 800));
    expect(tester.takeException(), isNull);
    final bar = tester.getRect(find.byType(AppBar));
    for (final text in ['Hóa đơn', '2/3 · a2.jpg']) {
      final rect = tester.getRect(find.text(text));
      expect(rect.top, greaterThanOrEqualTo(bar.top), reason: text);
      expect(rect.bottom, lessThanOrEqualTo(bar.bottom), reason: text);
    }
  });

  group('paging', () {
    testWidgets('opens on the tapped file, not the first', (tester) async {
      await open(tester);
      expect(find.text('Hóa đơn'), findsOneWidget);
      expect(find.text('2/3 · a2.jpg'), findsOneWidget);
    });

    testWidgets('swiping moves to the next file', (tester) async {
      await open(tester);
      await tester.fling(find.byType(PageView), const Offset(-500, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('HDSD'), findsOneWidget);
      expect(find.text('3/3 · a3.pdf'), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(500, 0), 1500);
      await tester.pumpAndSettle();
      await tester.fling(find.byType(PageView), const Offset(500, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('Ảnh'), findsOneWidget);
      expect(find.text('1/3 · a1.jpg'), findsOneWidget);
    });

    testWidgets('a zoomed image does not page away', (tester) async {
      await open(tester);
      final viewer = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer),
      );
      viewer.transformationController!.value = Matrix4.diagonal3Values(2, 2, 1);
      viewer.onInteractionEnd!(ScaleEndDetails());
      await tester.pump();
      await tester.fling(find.byType(PageView), const Offset(-500, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('Hóa đơn'), findsOneWidget);
      expect(find.text('2/3 · a2.jpg'), findsOneWidget);

      viewer.transformationController!.value = Matrix4.identity();
      viewer.onInteractionEnd!(ScaleEndDetails());
      await tester.pump();
      await tester.fling(find.byType(PageView), const Offset(-500, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('HDSD'), findsOneWidget);
      expect(find.text('3/3 · a3.pdf'), findsOneWidget);
    });

    testWidgets('double-tap zooms the image to 2.5x and back', (tester) async {
      await open(tester);
      final controller = tester
          .widget<InteractiveViewer>(find.byType(InteractiveViewer))
          .transformationController!;
      await doubleTap(tester, find.byType(InteractiveViewer));
      expect(controller.value.getMaxScaleOnAxis(), closeTo(2.5, 0.001));
      await tester.fling(find.byType(PageView), const Offset(-500, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('2/3 · a2.jpg'), findsOneWidget);

      await doubleTap(tester, find.byType(InteractiveViewer));
      expect(controller.value.getMaxScaleOnAxis(), closeTo(1, 0.001));
      await tester.fling(find.byType(PageView), const Offset(-500, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('3/3 · a3.pdf'), findsOneWidget);
    });

    testWidgets('double-tap zooms around the tapped point', (tester) async {
      await open(tester);
      final controller = tester
          .widget<InteractiveViewer>(find.byType(InteractiveViewer))
          .transformationController!;
      final box = tester.getRect(find.byType(InteractiveViewer));
      const local = Offset(100, 200);
      await doubleTap(
        tester,
        find.byType(InteractiveViewer),
        box.topLeft + local,
      );
      expect(controller.value.getMaxScaleOnAxis(), closeTo(2.5, 0.001));
      expect(
        MatrixUtils.transformPoint(controller.value, local),
        offsetMoreOrLessEquals(local, epsilon: 0.01),
      );
    });

    testWidgets('double-tap after pinching to 3x goes back to 1x', (
      tester,
    ) async {
      await open(tester);
      final viewer = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer),
      );
      viewer.transformationController!.value = Matrix4.diagonal3Values(3, 3, 1);
      viewer.onInteractionEnd!(ScaleEndDetails());
      await tester.pump();
      await doubleTap(tester, find.byType(InteractiveViewer));
      expect(
        viewer.transformationController!.value.getMaxScaleOnAxis(),
        closeTo(1, 0.001),
      );
    });

    testWidgets('deleting a zoomed file does not lock the next one', (
      tester,
    ) async {
      await open(tester);
      final viewer = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer),
      );
      viewer.transformationController!.value = Matrix4.diagonal3Values(2, 2, 1);
      viewer.onInteractionEnd!(ScaleEndDetails());
      await tester.pump();

      await tester.tap(find.text('Xóa'));
      await tester.pumpAndSettle();
      expect(find.text('HDSD'), findsOneWidget);
      expect(find.text('2/2 · a3.pdf'), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(500, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('Ảnh'), findsOneWidget);
      expect(find.text('1/2 · a1.jpg'), findsOneWidget);
    });

    testWidgets('shows the encryption note', (tester) async {
      await open(tester);
      expect(
        find.text(
          'Tệp được mã hóa trên máy. Khi chia sẻ, một bản sao giải mã sẽ được gửi đi.',
        ),
        findsOneWidget,
      );
    });
  });

  group('change kind', () {
    testWidgets('saves the new kind', (tester) async {
      await open(tester);
      await tester.tap(find.text('Đổi loại'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Phiếu bảo hành'));
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
      expect(
        repo.all.firstWhere((a) => a.id == 'a2').kind,
        AttachmentKind.warrantyCard,
      );
      expect(find.text('Phiếu bảo hành'), findsOneWidget);
      expect(find.text('2/3 · a2.jpg'), findsOneWidget);
    });

    testWidgets('picking the current kind changes nothing', (tester) async {
      await open(tester);
      await tester.tap(find.text('Đổi loại'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(ListTile),
          matching: find.text('Hóa đơn'),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.all.firstWhere((a) => a.id == 'a2').rev, 0);
    });
  });

  group('delete', () {
    testWidgets('moves to the neighbour and Undo brings the file back', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text('Xóa'));
      await tester.pumpAndSettle();
      expect(repo.live('i1').map((a) => a.id), ['a1', 'a3']);
      expect(find.text('HDSD'), findsOneWidget);
      expect(find.text('2/2 · a3.pdf'), findsOneWidget);

      await tester.tap(find.text('Hoàn tác'));
      await tester.pumpAndSettle();
      expect(repo.live('i1').map((a) => a.id), ['a1', 'a2', 'a3']);
      expect(find.text('HDSD'), findsOneWidget);
      expect(find.text('3/3 · a3.pdf'), findsOneWidget);
    });

    testWidgets('deleting the only file closes the viewer', (tester) async {
      await open(
        tester,
        files: [att('a1', AttachmentKind.photo)],
        startAt: 'a1',
      );
      await tester.tap(find.text('Xóa'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      expect(find.textContaining('Đã xóa'), findsOneWidget);

      await tester.tap(find.text('Hoàn tác'));
      await tester.pumpAndSettle();
      expect(repo.live('i1'), hasLength(1));
    });
  });

  group('share', () {
    testWidgets('shares the file being viewed', (tester) async {
      await open(tester);
      await tester.tap(find.text('Chia sẻ'));
      await tester.pumpAndSettle();
      expect(_FakeShare.shared, ['a2']);
    });
  });

  group('unreadable file', () {
    testWidgets('says so, blocks Share but not Change type or Delete', (
      tester,
    ) async {
      await open(tester, broken: {'a2'});
      expect(find.text('Không đọc được tệp này.'), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Chia sẻ'))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Đổi loại'))
            .onPressed,
        isNotNull,
      );
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Xóa'))
            .onPressed,
        isNotNull,
      );
    });
  });

  group('PDF', () {
    testWidgets('shows pages with a page counter', (tester) async {
      await open(tester, startAt: 'a3');
      expect(find.text('Trang 1/3'), findsOneWidget);
      expect(find.byType(Image), findsWidgets);
    });

    testWidgets('long documents are cut with a note', (tester) async {
      await open(
        tester,
        files: [att('p1', AttachmentKind.manual, pdf: true)],
        startAt: 'p1',
        pdfPages: 150,
      );
      await tester.dragUntilVisible(
        find.text('Chỉ hiển thị 100 trang đầu'),
        find.byType(ListView),
        const Offset(0, -3000),
        maxIteration: 200,
      );
      expect(find.text('Chỉ hiển thị 100 trang đầu'), findsOneWidget);
    });

    testWidgets(
      'only a few pages ahead are rasterized until the reader moves',
      (tester) async {
        await open(tester, startAt: 'a3', pdfPages: 40);
        expect(pdf.produced, lessThan(10));
        expect(pdf.produced, greaterThan(0));
      },
    );

    testWidgets('pages far behind are dropped and rendered again on return', (
      tester,
    ) async {
      await open(tester, startAt: 'a3', pdfPages: 40);
      for (var i = 0; i < 14; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -700));
        await tester.pumpAndSettle();
      }
      expect(pdf.produced, greaterThan(10));
      expect(pdf.reloaded, isEmpty);
      for (var i = 0; i < 14; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, 700));
        await tester.pumpAndSettle();
      }
      expect(pdf.reloaded, contains(0));
      expect(find.text('Trang 1'), findsOneWidget);
    });

    testWidgets('pinching zooms the pages and locks swiping between files', (
      tester,
    ) async {
      await open(tester, startAt: 'a3');
      double width() => tester.getSize(find.byType(AspectRatio).first).width;
      final before = width();
      final center = tester.getCenter(find.byType(PdfPages));
      final a = await tester.startGesture(center - const Offset(60, 0));
      final b = await tester.startGesture(
        center + const Offset(60, 0),
        pointer: 2,
      );
      await a.moveBy(const Offset(-60, 0));
      await b.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(width(), greaterThan(before * 1.5));
      await a.up();
      await b.up();
      await tester.pumpAndSettle();

      await tester.fling(find.byType(PageView), const Offset(500, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('HDSD'), findsOneWidget);
      expect(find.text('3/3 · a3.pdf'), findsOneWidget);
    });

    testWidgets('double-tap zooms the pages to 2x and back', (tester) async {
      await open(tester, startAt: 'a3');
      double width() => tester.getSize(find.byType(AspectRatio).first).width;
      final before = width();
      await doubleTap(tester, find.byType(PdfPages));
      expect(width(), closeTo(before * 2 + 16, 0.5));
      await doubleTap(tester, find.byType(PdfPages));
      expect(width(), closeTo(before, 0.5));
    });

    testWidgets('the counter follows the scroll position', (tester) async {
      await open(tester, startAt: 'a3', pdfPages: 6);
      await tester.drag(find.byType(ListView), const Offset(0, -1500));
      await tester.pumpAndSettle();
      expect(find.text('Trang 1'), findsNothing);
      expect(find.text('Trang 1/6'), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text && RegExp(r'^Trang [2-6](/6)?$').hasMatch(w.data ?? ''),
        ),
        findsOneWidget,
      );
    });
  });

  group('accessibility', () {
    testWidgets('actions are labelled and the image describes the file', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      expect(find.bySemanticsLabel('Chia sẻ'), findsOneWidget);
      expect(find.bySemanticsLabel('Đổi loại'), findsOneWidget);
      expect(find.bySemanticsLabel('Xóa'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Hóa đơn, a2.jpg, tệp 2 trên 3'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('PDF pages are numbered for TalkBack', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, startAt: 'a3');
      expect(find.bySemanticsLabel('Trang 1 trên 3'), findsOneWidget);
      handle.dispose();
    });
  });

  testWidgets('actions and title fit at 360 dp with 200% text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, size: const Size(360, 640));
    expect(tester.takeException(), isNull);
  });
}
