import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/widgets/notice_card.dart';

void main() {
  Future<void> pump(WidgetTester tester, NoticeCard card) => tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Scaffold(body: card),
    ),
  );

  Color background(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(NoticeCard),
        matching: find.byType(DecoratedBox),
      ),
    );
    return (box.decoration as BoxDecoration).color!;
  }

  testWidgets('shows title, body and action', (tester) async {
    await pump(
      tester,
      NoticeCard(
        icon: AppIcons.cloudArrowUp,
        title: 'Back up',
        body: 'It has been a while',
        action: FilledButton.tonal(onPressed: () {}, child: const Text('Go')),
      ),
    );
    expect(find.text('Back up'), findsOneWidget);
    expect(find.text('It has been a while'), findsOneWidget);
    expect(find.text('Go'), findsOneWidget);
  });

  testWidgets('works without a title', (tester) async {
    await pump(tester, const NoticeCard(icon: AppIcons.info, body: 'Tip'));
    expect(find.text('Tip'), findsOneWidget);
  });

  testWidgets('tone picks the container color', (tester) async {
    final scheme = buildTheme(Brightness.light).colorScheme;
    await pump(tester, const NoticeCard(icon: AppIcons.info, body: 'x'));
    expect(background(tester), scheme.primaryContainer);
    await pump(
      tester,
      const NoticeCard(icon: AppIcons.lock, body: 'x', tone: NoticeTone.error),
    );
    expect(background(tester), scheme.errorContainer);
    await pump(
      tester,
      const NoticeCard(
        icon: AppIcons.warning,
        body: 'x',
        tone: NoticeTone.caution,
      ),
    );
    expect(background(tester), isNot(scheme.primaryContainer));
    expect(background(tester), isNot(scheme.errorContainer));
  });

  testWidgets('dismiss button is offered only with a handler', (tester) async {
    await pump(tester, const NoticeCard(icon: AppIcons.info, body: 'x'));
    expect(find.byTooltip('Close'), findsNothing);

    var closed = 0;
    await pump(
      tester,
      NoticeCard(
        icon: AppIcons.info,
        body: 'x',
        onDismiss: () => closed++,
        dismissLabel: 'Close',
      ),
    );
    final size = tester.getSize(find.byType(IconButton));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    final iconColor = tester.widget<IconButton>(find.byType(IconButton)).color;
    expect(
      iconColor,
      buildTheme(Brightness.light).colorScheme.onPrimaryContainer,
    );
    await tester.tap(find.byTooltip('Close'));
    expect(closed, 1);
  });
}
