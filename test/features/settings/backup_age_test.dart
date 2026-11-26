import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/features/settings/presentation/settings_page.dart';

void main() {
  final l = lookupAppLocalizations(const Locale('en'));
  final now = DateTime(2026, 11, 26, 9);

  test('no backup yet says never', () {
    expect(backupAgeText(l, null, now), 'Never');
  });

  test('earlier the same day is today', () {
    expect(backupAgeText(l, DateTime(2026, 11, 26, 0, 5), now), 'Today');
  });

  test('counts calendar days, not 24-hour periods', () {
    expect(backupAgeText(l, DateTime(2026, 11, 25, 23, 50), now), '1 day ago');
    expect(backupAgeText(l, DateTime(2026, 11, 14, 10), now), '12 days ago');
  });
}
