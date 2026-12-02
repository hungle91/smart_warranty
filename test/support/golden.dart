import 'dart:convert';

import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/comfort.dart';

/// Names that the old card layout cut at 360 dp (#91).
const longItemNames = [
  'Máy lạnh 1.5 HP Inverter Daikin',
  'Tivi QLED 55 inch Samsung',
  'Máy giặt cửa trước LG 9 kg',
  'Tủ lạnh Inverter Panasonic 322 L',
  'Laptop ThinkPad X1 Carbon Gen 12',
  'Nồi chiên không dầu Philips 6.2 L',
];

/// Loads every font in the app's manifest, so text is real glyphs and not blocks.
Future<void> loadAppFonts() async {
  final manifest =
      json.decode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(entry['family'] as String);
    for (final font in (entry['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

Future<void> setUpGoldens() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadAppFonts();
  await initializeDateFormatting();
}

Widget goldenApp({
  required Widget home,
  Brightness brightness = Brightness.light,

  /// Null keeps the platform text scale.
  double? textScale,
  bool comfort = false,
  Locale locale = const Locale('vi'),
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: buildTheme(brightness, comfort: comfort),
  locale: locale,
  localizationsDelegates: [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) {
    final media = MediaQuery.of(context);
    final system = textScale == null
        ? media.textScaler
        : TextScaler.linear(textScale);
    return MediaQuery(
      data: media.copyWith(
        textScaler: comfort ? comfortTextScaler(system) : system,
      ),
      child: child!,
    );
  },
  home: home,
);

void useGoldenSurface(WidgetTester tester, {Size size = const Size(420, 900)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
