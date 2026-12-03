import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/features/settings/presentation/danger_zone.dart';
import 'package:smart_warranty/features/settings/presentation/key_reset_dialog.dart';

void main() {
  for (final brightness in Brightness.values) {
    final theme = buildTheme(brightness);
    final scheme = theme.colorScheme;

    test('${brightness.name} error banners use a soft container', () {
      expect(scheme.errorContainer, isNot(scheme.error));
      final a = scheme.errorContainer.computeLuminance();
      final b = scheme.onErrorContainer.computeLuminance();
      final ratio = a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
      expect(ratio, greaterThanOrEqualTo(4.5));
    });

    for (final dialog in const <Widget>[WipeDialog(), KeyResetDialog()]) {
      testWidgets('${brightness.name} $dialog pairs error with onError', (
        tester,
      ) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: theme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: dialog,
            ),
          ),
        );
        final style = tester
            .widget<FilledButton>(find.byType(FilledButton))
            .style!;
        expect(style.backgroundColor!.resolve({}), scheme.error);
        expect(style.foregroundColor!.resolve({}), scheme.onError);
      });
    }
  }
}
