import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/widgets/paywall_card.dart';
import 'package:smart_warranty/core/widgets/pro_badge.dart';

Widget _app(Widget home, {GoRouter? router}) => MaterialApp.router(
  locale: const Locale('en'),
  localizationsDelegates: [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  routerConfig:
      router ??
      GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(body: home),
          ),
        ],
      ),
);

void main() {
  testWidgets('ProBadge reads as Premium and shows PRO', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(const ProBadge()));
    expect(find.text('PRO'), findsOneWidget);
    expect(tester.getSemantics(find.byType(ProBadge)).label, 'Premium');
    handle.dispose();
  });

  testWidgets('PaywallCard opens the paywall with its reason', (tester) async {
    String? seen;
    bool? outcome;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: PaywallCard(
              reason: BlockReason.itemsLimit,
              title: 'You used 25/25 free items',
              body: 'Premium has no limit.',
              onResult: (v) => outcome = v,
            ),
          ),
        ),
        GoRoute(
          path: '/paywall',
          builder: (context, state) {
            seen = state.uri.queryParameters['reason'];
            return TextButton(
              onPressed: () => context.pop(true),
              child: const Text('buy'),
            );
          },
        ),
      ],
    );
    await tester.pumpWidget(_app(const SizedBox(), router: router));
    expect(find.text('You used 25/25 free items'), findsOneWidget);
    await tester.tap(find.text('See Premium'));
    await tester.pumpAndSettle();
    expect(seen, 'items_limit');
    await tester.tap(find.text('buy'));
    await tester.pumpAndSettle();
    expect(outcome, isTrue);
  });
}
