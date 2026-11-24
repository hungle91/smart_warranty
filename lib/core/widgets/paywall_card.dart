import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/spacing.dart';
import '../entitlements/feature_gate.dart';

/// Opens the paywall. Resolves to true only when the user became Premium;
/// closing or going back gives false and leaves the caller's data untouched.
Future<bool> openPaywall(BuildContext context, BlockReason? reason) async {
  final path = reason == null ? '/paywall' : '/paywall?reason=${reason.code}';
  return await context.push<bool>(path) ?? false;
}

/// Inline card shown where a Free limit applies, never as a pop-up.
class PaywallCard extends StatelessWidget {
  const PaywallCard({
    super.key,
    required this.reason,
    required this.title,
    this.body,
    this.onResult,
  });

  final BlockReason reason;
  final String title;
  final String? body;
  final ValueChanged<bool>? onResult;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            if (body != null) ...[
              const SizedBox(height: Space.xs),
              Text(body!, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: Space.md),
            FilledButton.tonal(
              onPressed: () async {
                final premium = await openPaywall(context, reason);
                onResult?.call(premium);
              },
              child: Text(AppLocalizations.of(context).paywallCardAction),
            ),
          ],
        ),
      ),
    );
  }
}
