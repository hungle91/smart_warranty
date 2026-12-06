import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/legal/domain/legal_doc.dart';
import 'package:smart_warranty/features/legal/presentation/legal_page.dart';
import 'package:smart_warranty/features/legal/providers.dart';

const _source = '''
# Privacy Policy

Intro with **bold** and [a link](https://example.com/x).

## Data

- first
- second

1. step one

Write to support@xocami.com
''';

void main() {
  late List<Uri> inApp;
  late List<Uri> external;

  Future<void> pump(
    WidgetTester tester,
    Stream<String> Function(LegalKey) text,
  ) async {
    inApp = [];
    external = [];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          legalTextProvider.overrideWith((ref, key) => text(key)),
          legalUrlOpenerProvider.overrideWithValue((u) async => inApp.add(u)),
          urlOpenerProvider.overrideWithValue((u) async => external.add(u)),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const LegalPage(doc: LegalDoc.privacy),
        ),
      ),
    );
    await tester.pump();
  }

  void tapLink(WidgetTester tester, String text) {
    final rich = tester.widgetList<RichText>(find.byType(RichText));
    for (final r in rich) {
      TextSpan? hit;
      r.text.visitChildren((s) {
        if (s is TextSpan && s.text == text) hit = s;
        return true;
      });
      if (hit != null) {
        (hit!.recognizer! as TapGestureRecognizer).onTap!();
        return;
      }
    }
    fail('no link $text');
  }

  testWidgets('shows the text under the screen title', (tester) async {
    await pump(tester, (_) => Stream.value(_source));
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Data'), findsOneWidget);
    expect(find.text('first'), findsOneWidget);
    expect(find.text('1.'), findsOneWidget);
  });

  testWidgets('shows a spinner until the first text', (tester) async {
    final c = StreamController<String>();
    addTearDown(c.close);
    await pump(tester, (_) => c.stream);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    c.add(_source);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a newer text replaces the shown one', (tester) async {
    final c = StreamController<String>();
    addTearDown(c.close);
    await pump(tester, (_) => c.stream);
    c.add('# Old title');
    await tester.pump();
    expect(find.text('Old title'), findsOneWidget);
    c.add('# New title');
    await tester.pump();
    expect(find.text('New title'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('https links open in a tab, email links outside', (tester) async {
    await pump(tester, (_) => Stream.value(_source));
    tapLink(tester, 'a link');
    tapLink(tester, 'support@xocami.com');
    expect(inApp.map((u) => u.toString()), ['https://example.com/x']);
    expect(external.map((u) => u.toString()), ['mailto:support@xocami.com']);
  });

  testWidgets('other schemes do nothing', (tester) async {
    await pump(tester, (_) => Stream.value('[x](javascript:alert(1))'));
    tapLink(tester, 'x');
    expect(inApp, isEmpty);
    expect(external, isEmpty);
  });

  testWidgets('shows a retry when nothing can be read', (tester) async {
    await pump(tester, (_) => Stream.error(Exception('x')));
    await tester.pump();
    expect(find.text('Try again'), findsOneWidget);
  });
}
