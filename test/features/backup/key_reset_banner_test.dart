import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/settings_store.dart';
import 'package:smart_warranty/features/backup/presentation/key_reset_banner.dart';

import '../../support/fakes.dart';

void main() {
  Future<FakeSettingsStore> pump(WidgetTester tester, String? notice) async {
    final store = FakeSettingsStore();
    if (notice != null) store.written[keyResetNoticeKey] = notice;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsStoreProvider.overrideWithValue(store)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: KeyResetBanner()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return store;
  }

  testWidgets('hidden unless a key reset left a notice', (tester) async {
    await pump(tester, null);
    expect(find.text('Encryption key was reset'), findsNothing);
  });

  testWidgets('suggests a restore and stays dismissed', (tester) async {
    final store = await pump(tester, 'true');
    expect(find.text('Encryption key was reset'), findsOneWidget);
    expect(find.text('Restore'), findsOneWidget);

    await tester.tap(find.byTooltip('Dismiss'));
    await tester.pumpAndSettle();
    expect(find.text('Encryption key was reset'), findsNothing);
    expect(store.written[keyResetNoticeKey], 'false');
  });
}
