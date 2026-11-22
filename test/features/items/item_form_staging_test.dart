import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/crypto/file_cipher.dart';
import 'package:smart_warranty/core/files/attachment_store.dart';
import 'package:smart_warranty/core/files/device_storage.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/providers.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/attachment_fakes.dart';
import '../../support/fakes.dart';

class _Storage implements DeviceStorage {
  @override
  Future<int?> freeBytes(String path) async => null;
  @override
  Future<void> syncDirectory(String path) async {}
}

List<File> filesUnder(Directory d) => d.existsSync()
    ? d.listSync(recursive: true).whereType<File>().toList()
    : <File>[];

Future<void> removeDir(Directory dir) async {
  try {
    await dir.delete(recursive: true);
  } on FileSystemException {
    // A background delete of the same files may win the race.
  }
}

void main() {
  late Directory root;
  late Directory tmp;
  late AttachmentStore store;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('form_staging');
    root = Directory(p.join(tmp.path, 'docs'))..createSync();
    store = AttachmentStore(
      root: root,
      cache: Directory(p.join(tmp.path, 'cache')),
      cipher: FileCipher(
        CryptoService(Uint8List.fromList(List.filled(32, 7))).fileKey,
      ),
      storage: _Storage(),
    );
  });
  tearDown(() => removeDir(tmp));

  /// Staging runs on real I/O and an isolate, but its continuations live in
  /// the test's fake-async zone, so real waits are interleaved with pumps.
  Future<void> pumpUntil(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 200 && !done(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
    }
  }

  testWidgets('discarding a new item removes the real staged files', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final overrides = <Override>[
      itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
      draftStoreProvider.overrideWithValue(FakeDraftStore()),
      classifierRepositoryProvider.overrideWith(
        (ref, kind) => FakeClassifierRepo(),
      ),
      initialSettingsProvider.overrideWithValue(const {}),
      clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 9)),
      attachmentStoreProvider.overrideWithValue(Ok(store)),
      attachmentPickerProvider.overrideWithValue(FakePicker()),
      pendingCaptureStoreProvider.overrideWithValue(FakePendingCaptureStore()),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const ItemFormPage()),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, '+ Ảnh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn ảnh từ thư viện'));
    await tester.pump();
    await pumpUntil(tester, () => find.byType(Image).evaluate().isNotEmpty);
    await tester.pumpAndSettle();
    expect(filesUnder(Directory(p.join(root.path, 'staging'))), hasLength(2));
    expect(find.byType(Image), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.x));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Bỏ'));
    await tester.pumpAndSettle();
    await pumpUntil(tester, () => filesUnder(root).isEmpty);
    expect(filesUnder(root), isEmpty);
  });
}
