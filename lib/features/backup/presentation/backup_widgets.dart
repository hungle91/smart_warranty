import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/utils/result.dart';

class StepProgress extends StatelessWidget {
  const StepProgress({
    super.key,
    required this.current,
    required this.total,
    required this.label,
  });

  final int current;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = '${l.onboardingPageOf(current, total)} · $label';
    return Semantics(
      label: text,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 1; i <= total; i++) ...[
                  if (i > 1) const SizedBox(width: Space.xs),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: i <= current ? 1 : 0,
                      minHeight: 4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Space.sm),
          ExcludeSemantics(
            child: Text(text, style: Theme.of(context).textTheme.labelMedium),
          ),
        ],
      ),
    );
  }
}

class WarningCard extends StatelessWidget {
  const WarningCard({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(AppIcons.warningCircle, color: scheme.onErrorContainer),
            const SizedBox(width: Space.md),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Units stay Latin (KB/MB/GB are universal); the number follows [locale].
String formatSize(int bytes, [String? locale]) {
  const mb = 1024 * 1024;
  if (bytes >= 1024 * mb) {
    final gb = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 1,
    ).format(bytes / (1024 * mb));
    return '$gb GB';
  }
  if (bytes >= mb) return '${(bytes / mb).round()} MB';
  return '${(bytes / 1024).ceil()} KB';
}

bool isStorageFull(AppFailure? f) => f is StorageFullFailure;
