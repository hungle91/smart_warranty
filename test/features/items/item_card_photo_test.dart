import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/presentation/item_card.dart';
import 'package:smart_warranty/features/warranty/domain/warranty_status.dart';

final png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

final theme = buildTheme(Brightness.light);

Future<void> pumpCard(WidgetTester tester, Uint8List? thumbnail) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ItemCard(
          item: Item(id: 'i1', name: 'Fridge'),
          roomName: null,
          categoryIconKey: null,
          info: warrantyInfoOf(null, DateTime.utc(2026, 6, 15)),
          thumbnail: thumbnail,
          onTap: () {},
          onAction: (_) {},
        ),
      ),
    ),
  );
}

void main() {
  final photo = find.byKey(const ValueKey('photo'));
  final icon = find.byKey(const ValueKey('icon'));

  testWidgets('a thumbnail that arrives later fades in over the icon', (
    tester,
  ) async {
    await pumpCard(tester, null);
    expect(icon, findsOneWidget);
    await pumpCard(tester, png);
    await tester.pump(const Duration(milliseconds: 40));
    expect(photo, findsOneWidget);
    expect(icon, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    expect(icon, findsNothing);
  });

  testWidgets('a thumbnail that is already there shows at once', (
    tester,
  ) async {
    await pumpCard(tester, png);
    expect(photo, findsOneWidget);
    expect(icon, findsNothing);
  });
}
