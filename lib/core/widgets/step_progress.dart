import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/comfort.dart';

/// Segmented bar over "‹current› of ‹total› · ‹label›". With [onStep] each
/// segment is a button that jumps to its step and carries its own name, in
/// place of the caption.
class StepProgress extends StatelessWidget {
  const StepProgress({
    super.key,
    required this.current,
    required this.total,
    required this.label,
    this.onStep,
    this.stepLabels = const [],
  }) : assert(onStep == null || stepLabels.length == total);

  final int current;
  final int total;
  final String label;
  final ValueChanged<int>? onStep;

  /// Names the segments for screen readers; needed with [onStep].
  final List<String> stepLabels;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = '${l.onboardingPageOf(current, total)} · $label';
    final jump = onStep;
    Widget bar(int i) => Container(
      height: 6,
      decoration: BoxDecoration(
        color: i <= current
            ? theme.colorScheme.primary
            : theme.colorScheme.outlineVariant,
        borderRadius: BorderRadius.circular(3),
      ),
    );
    final bars = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 1; i <= total; i++) ...[
          if (i > 1) SizedBox(width: jump == null ? 6 : 8),
          Expanded(
            child: jump == null
                ? bar(i)
                : Semantics(
                    button: true,
                    selected: i == current,
                    label:
                        '${l.onboardingPageOf(i, total)} · ${stepLabels[i - 1]}',
                    child: InkWell(
                      key: ValueKey('step-$i'),
                      onTap: () => jump(i),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: isComfort(context)
                              ? comfortTouchTarget
                              : 48,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              bar(i),
                              const SizedBox(height: 6),
                              ExcludeSemantics(
                                child: Text(
                                  stepLabels[i - 1],
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelMedium!.copyWith(
                                    color: i == current
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurfaceVariant,
                                    fontWeight: i == current
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ],
    );
    final caption = Text(
      text,
      style: theme.textTheme.bodyMedium!.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (jump == null) ExcludeSemantics(child: bars) else bars,
        if (jump == null) const SizedBox(height: 6),
        if (jump == null) ExcludeSemantics(child: caption),
      ],
    );
    return Semantics(
      label: text,
      explicitChildNodes: jump != null,
      // Reads the new step aloud after "next" or "back".
      liveRegion: true,
      child: column,
    );
  }
}
