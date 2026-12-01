import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/widgets/app_sheet.dart';

typedef Opener = void Function(BuildContext context);

final openers = <String, Opener>{
  'dialog': (context) => showDialog<void>(
    context: context,
    builder: (_) => const AlertDialog(content: Text('modal')),
  ),
  'sheet': (context) => showAppSheet<void>(
    context: context,
    title: 'Sheet',
    builder: (_) => const Text('modal'),
  ),
  'date picker': (context) => showDatePicker(
    context: context,
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    initialDate: DateTime(2026, 6, 15),
  ),
  'time picker': (context) => showTimePicker(
    context: context,
    initialTime: const TimeOfDay(hour: 9, minute: 0),
  ),
};

/// The surface that holds the modal: the largest Material above the barrier.
Material modalSurface(WidgetTester tester) {
  final barrier = tester.getRect(find.byType(ModalBarrier).last);
  final candidates = tester
      .widgetList<Material>(find.byType(Material))
      .where((m) => m.color != null && m.color!.a == 1)
      .toList();
  candidates.sort((a, b) {
    final ra = tester.getRect(find.byWidget(a));
    final rb = tester.getRect(find.byWidget(b));
    return (rb.width * rb.height).compareTo(ra.width * ra.height);
  });
  return candidates.firstWhere(
    (m) => tester.getRect(find.byWidget(m)) != barrier,
  );
}

BorderSide sideOf(ShapeBorder? shape) => switch (shape) {
  OutlinedBorder(:final side) => side,
  _ => BorderSide.none,
};

void main() {
  for (final brightness in Brightness.values) {
    final theme = buildTheme(brightness);
    final s = theme.colorScheme;
    final dark = brightness == Brightness.dark;

    for (final MapEntry(key: name, value: open) in openers.entries) {
      testWidgets('${brightness.name} $name: own surface, edge and scrim', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => open(context),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        final surface = modalSurface(tester);
        expect(surface.color, s.surfaceContainerHigh);
        expect(
          surface.surfaceTintColor ?? Colors.transparent,
          Colors.transparent,
        );
        final side = sideOf(surface.shape);
        if (dark) {
          expect(side.color, s.outline);
          expect(side.width, 1);
          expect(surface.elevation, 0);
        } else {
          expect(side, BorderSide.none);
          expect(surface.elevation, greaterThan(0));
        }
        expect(
          tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color,
          s.scrim,
        );
      });
    }
  }
}
