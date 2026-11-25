import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_strip_controller.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_picker.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/scan/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/finders.dart';
import '../../support/fakes.dart';

void main() {
  late FakeAttachmentBackend backend;
  late ProviderContainer container;

  PickedInput receipt() => PickedInput(
    name: 'receipt.jpg',
    bytes: sampleJpg(),
    source: AttachmentSource.camera,
  );

  Future<void> pumpForm(
    WidgetTester tester, {
    required bool fromScan,
    PickedInput? handoff,
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    container = ProviderContainer(
      overrides: [
        ...backend.overrides,
        itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
        draftStoreProvider.overrideWithValue(FakeDraftStore()),
        classifierRepositoryProvider.overrideWith(
          (ref, kind) => FakeClassifierRepo(),
        ),
        initialSettingsProvider.overrideWithValue(const {}),
        clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 9)),
      ],
    );
    addTearDown(container.dispose);
    if (handoff != null) {
      container.read(scanHandoffProvider.notifier).put(handoff);
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: ItemFormPage(fromScan: fromScan),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  AttachmentStripState strip() => container.read(attachmentStripProvider(null));

  setUp(() => backend = FakeAttachmentBackend());

  testWidgets('a scanned photo opens the form with a receipt attached', (
    tester,
  ) async {
    await pumpForm(tester, fromScan: true, handoff: receipt());
    expect(strip().staged.single.kind, AttachmentKind.receipt);
    expect(strip().staged.single.source, AttachmentSource.camera);
    expect(container.read(scanHandoffProvider), isNull);
    expect(backend.picker.requested, isEmpty);
  });

  testWidgets('source=scan without a photo opens an ordinary empty form', (
    tester,
  ) async {
    await pumpForm(tester, fromScan: true);
    expect(strip().staged, isEmpty);
    expect(labeledField('Tên đồ'), findsOneWidget);
  });

  testWidgets('a photo left in the handoff is ignored by a plain form', (
    tester,
  ) async {
    await pumpForm(tester, fromScan: false, handoff: receipt());
    expect(strip().staged, isEmpty);
    expect(container.read(scanHandoffProvider), isNotNull);
  });

  testWidgets('a staging failure is shown on the form', (tester) async {
    backend.stageFailure = const UnknownFailure('boom');
    await pumpForm(tester, fromScan: true, handoff: receipt());
    expect(strip().staged, isEmpty);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
