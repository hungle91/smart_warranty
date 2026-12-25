import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/features/shortcuts/domain/app_shortcut.dart';
import 'package:smart_warranty/features/shortcuts/presentation/shortcut_labels.dart';
import 'package:smart_warranty/features/shortcuts/providers.dart';

class _Gateway implements ShortcutGateway {
  final published = <Map<AppShortcut, String>>[];

  @override
  Future<void> start(void Function(AppShortcut shortcut) onOpen) async {}

  @override
  Future<void> setLabels(Map<AppShortcut, String> labels) async =>
      published.add(labels);
}

void main() {
  testWidgets('shortcuts follow the language of the app', (tester) async {
    final gateway = _Gateway();
    Widget app(Locale locale) => ProviderScope(
      overrides: [shortcutGatewayProvider.overrideWithValue(gateway)],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => ShortcutLabels(child: child!),
        home: const SizedBox(),
      ),
    );

    await tester.pumpWidget(app(const Locale('en')));
    await tester.pumpAndSettle();
    expect(gateway.published.single, {
      AppShortcut.scan: 'Scan a receipt',
      AppShortcut.add: 'Add item',
      AppShortcut.search: 'Search',
    });
    expect(gateway.published.single.keys, AppShortcut.values);

    await tester.pumpWidget(app(const Locale('en')));
    await tester.pumpAndSettle();
    expect(gateway.published, hasLength(1));

    await tester.pumpWidget(app(const Locale('vi')));
    await tester.pumpAndSettle();
    expect(gateway.published.last[AppShortcut.scan], 'Quét hóa đơn');
  });

  test('every shortcut opens a link the app understands', () {
    expect(
      [for (final s in AppShortcut.values) s.link],
      ['sw://scan', 'sw://add', 'sw://search'],
    );
  });
}
