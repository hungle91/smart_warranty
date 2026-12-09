import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/app/theme/status_colors.dart';
import 'package:smart_warranty/features/warranty/presentation/warranty_end_preview.dart';

final _today = DateTime.utc(2026, 6, 15);

Future<void> _pump(WidgetTester tester, DateTime end) => tester.pumpWidget(
  MaterialApp(
    locale: const Locale('en'),
    theme: buildTheme(Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: WarrantyEndPreview(
        end: end,
        today: _today,
        locale: 'en',
        expiringSoonDays: 30,
      ),
    ),
  ),
);

Icon _icon(WidgetTester tester) => tester.widget<Icon>(find.byType(Icon));

void main() {
  testWidgets('a future end date shows the active icon and tone', (
    tester,
  ) async {
    await _pump(tester, DateTime.utc(2027, 6, 15));
    expect(_icon(tester).icon, AppIcons.shieldCheck);
    expect(_icon(tester).color, StatusColors.light.active.fg);
  });

  testWidgets('an end date within the threshold shows expiring soon', (
    tester,
  ) async {
    await _pump(tester, DateTime.utc(2026, 7, 1));
    expect(_icon(tester).icon, AppIcons.clock);
    expect(_icon(tester).color, StatusColors.light.expiringSoon.fg);
  });

  testWidgets('a past end date shows the expired icon and tone', (
    tester,
  ) async {
    await _pump(tester, DateTime.utc(2026, 6, 14));
    expect(_icon(tester).icon, AppIcons.shieldSlash);
    expect(_icon(tester).color, StatusColors.light.expired.fg);
  });
}
