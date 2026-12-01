import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/comfort.dart';
import 'package:smart_warranty/features/items/presentation/item_detail_widgets.dart';
import 'package:smart_warranty/features/items/presentation/item_serial_row.dart';

final l = lookupAppLocalizations(const Locale('en'));

Future<void> pumpCard(
  WidgetTester tester,
  double textScale, {
  bool comfort = false,
}) async {
  final system = TextScaler.linear(textScale);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      theme: buildTheme(Brightness.light, comfort: comfort),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(411, 891))
            .copyWith(textScaler: comfort ? comfortTextScaler(system) : system),
        child: Scaffold(
          body: SingleChildScrollView(
            child: DetailInfoCard(
              rows: [
                DetailInfoRow(label: 'Brand', value: 'LG'),
                const SerialRow(serial: 'SN-0042-9871'),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final scale in [1.5, 2.0]) {
    testWidgets('at ${scale * 100}% every row starts at the same edge', (
      tester,
    ) async {
      await pumpCard(tester, scale);
      final starts = [
        tester.getTopLeft(find.text('Brand')).dx,
        tester.getTopLeft(find.text('LG')).dx,
        tester.getTopLeft(find.text(l.fieldSerial)).dx,
        tester.getTopLeft(find.text('••••••9871')).dx,
      ];
      expect(starts.toSet(), hasLength(1), reason: '$starts');
    });
  }

  // Android reports its 130% setting as the float 1.2999999.
  for (final scale in [1.3, 1.2999999]) {
    testWidgets(
      'at $scale the serial stacks on one line with its buttons below',
      (tester) async {
        await pumpCard(tester, scale);
        final serial = find.text('••••••9871');
        final label = find.text(l.fieldSerial);
        expect(tester.getSize(serial).height, tester.getSize(label).height);
        expect(tester.getTopLeft(serial).dx, tester.getTopLeft(label).dx);
        for (final name in [l.serialShow, l.serialCopy]) {
          final button = find.widgetWithText(TextButton, name);
          expect(
            tester.getTopLeft(button).dy,
            greaterThanOrEqualTo(tester.getBottomLeft(serial).dy),
          );
          expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
        }
        await tester.tap(find.widgetWithText(TextButton, l.serialShow));
        await tester.pump();
        expect(find.text('SN-0042-9871'), findsOneWidget);

        // A plain row stays side by side until 150%.
        expect(
          tester.getCenter(find.text('LG')).dy,
          tester.getCenter(find.text('Brand')).dy,
        );
      },
    );
  }

  testWidgets('Comfort View keeps the serial whole and its buttons large', (
    tester,
  ) async {
    await pumpCard(tester, 1, comfort: true);
    final serial = find.text('••••••9871');
    expect(
      tester.getSize(serial).height,
      tester.getSize(find.text(l.fieldSerial)).height,
    );
    for (final name in [l.serialShow, l.serialCopy]) {
      final button = find.widgetWithText(TextButton, name);
      expect(
        tester.getTopLeft(button).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(serial).dy),
      );
      expect(
        tester.getSize(button).height,
        greaterThanOrEqualTo(comfortTouchTarget),
      );
    }
    await tester.tap(find.widgetWithText(TextButton, l.serialShow));
    await tester.pump();
    expect(find.text('SN-0042-9871'), findsOneWidget);
  });

  testWidgets('at 100% every row is side by side', (tester) async {
    await pumpCard(tester, 1);
    for (final (label, value) in [
      ('Brand', 'LG'),
      (l.fieldSerial, '••••••9871'),
    ]) {
      expect(
        tester.getCenter(find.text(value)).dy,
        tester.getCenter(find.text(label)).dy,
      );
      expect(
        tester.getTopLeft(find.text(value)).dx,
        greaterThan(tester.getTopRight(find.text(label)).dx),
      );
    }
  });
}
