import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/core/widgets/app_sheet.dart';

Future<void> openSheet(
  WidgetTester tester, {
  double bottomInset = 0,
  bool disableAnimations = false,
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(bottom: bottomInset);
  tester.view.viewPadding = FakeViewPadding(bottom: bottomInset);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: disableAnimations),
        child: child!,
      ),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showAppSheet<void>(
              context: context,
              title: 'Pick one',
              builder: (_) => const SizedBox(key: Key('body'), height: 40),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  if (settle) await tester.pumpAndSettle();
}

void main() {
  Future<bool> settledAfter150ms(WidgetTester tester, bool reduce) async {
    await openSheet(tester, disableAnimations: reduce, settle: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 150));
    final early = tester.getTopLeft(find.byKey(const Key('body'))).dy;
    await tester.pumpAndSettle();
    return early == tester.getTopLeft(find.byKey(const Key('body'))).dy;
  }

  testWidgets('the sheet enters in 100 ms with Reduce motion', (tester) async {
    expect(await settledAfter150ms(tester, true), isTrue);
  });

  testWidgets('the sheet keeps the default entrance otherwise', (tester) async {
    expect(await settledAfter150ms(tester, false), isFalse);
  });

  test('sheets open through showAppSheet', () {
    final hits = <String>[];
    for (final e in Directory('lib').listSync(recursive: true)) {
      final path = e.path.replaceAll(r'\', '/');
      if (e is! File || !path.endsWith('.dart')) continue;
      if (path.endsWith('lib/core/widgets/app_sheet.dart')) continue;
      final lines = e.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (lines[i].contains('showModalBottomSheet')) {
          hits.add('$path:${i + 1}');
        }
      }
    }
    expect(hits, isEmpty, reason: hits.join('\n'));
  });

  testWidgets('the title is a header above the body', (tester) async {
    final handle = tester.ensureSemantics();
    await openSheet(tester);
    expect(
      tester.getSemantics(find.text('Pick one')),
      matchesSemantics(label: 'Pick one', isHeader: true),
    );
    expect(
      tester.getBottomLeft(find.text('Pick one')).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byKey(const Key('body'))).dy),
    );
    handle.dispose();
  });

  testWidgets('the close button dismisses the sheet', (tester) async {
    await openSheet(tester);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Pick one'), findsNothing);
  });

  testWidgets('the body clears the system bar with room to spare', (
    tester,
  ) async {
    await openSheet(tester, bottomInset: 24);
    final bodyBottom = tester.getBottomLeft(find.byKey(const Key('body'))).dy;
    expect(bodyBottom, lessThanOrEqualTo(800 - 24 - 16));
  });
}
