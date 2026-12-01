import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/spacing.dart';
import '../domain/reminder_settings.dart';
import '../../../core/widgets/app_sheet.dart';

String offsetChipLabel(AppLocalizations l, int days) =>
    days == 0 ? l.remOffsetOnDay : l.daysCount(days);

String offsetsText(AppLocalizations l, List<int> offsets) => l.remOffsetsValue(
  ([...offsets]..sort((a, b) => b.compareTo(a))).join(', '),
);

/// The chosen offsets, or null when the item should follow the defaults.
class OffsetsChoice {
  const OffsetsChoice(this.offsets);

  final List<int>? offsets;
}

/// [defaults] is null for the global setting, which has no "use default".
Future<OffsetsChoice?> showOffsetsSheet(
  BuildContext context, {
  required String title,
  required List<int> current,
  List<int>? defaults,
  bool usesDefault = false,
}) => showAppSheet<OffsetsChoice>(
  context: context,
  isScrollControlled: true,
  title: title,
  builder: (_) => _OffsetsSheet(
    current: current,
    defaults: defaults,
    usesDefault: usesDefault,
  ),
);

class _OffsetsSheet extends StatefulWidget {
  const _OffsetsSheet({
    required this.current,
    required this.defaults,
    required this.usesDefault,
  });

  final List<int> current;
  final List<int>? defaults;
  final bool usesDefault;

  @override
  State<_OffsetsSheet> createState() => _OffsetsSheetState();
}

class _OffsetsSheetState extends State<_OffsetsSheet> {
  late final Set<int> _chosen = {...widget.current};
  late bool _useDefault = widget.usesDefault;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final canPickDefault = widget.defaults != null;
    final valid = _useDefault || _chosen.isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.remOffsetsSheetHint, style: theme.textTheme.bodyMedium),
                if (canPickDefault)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.remOffsetsUseDefault),
                    value: _useDefault,
                    onChanged: (v) => setState(() => _useDefault = v),
                  ),
                const SizedBox(height: Space.md),
                Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.sm,
                  children: [
                    for (final n in ReminderSettings.offsetChoices)
                      FilterChip(
                        label: Text(offsetChipLabel(l, n)),
                        selected: _useDefault
                            ? widget.defaults!.contains(n)
                            : _chosen.contains(n),
                        onSelected: _useDefault
                            ? null
                            : (on) => setState(
                                () => on ? _chosen.add(n) : _chosen.remove(n),
                              ),
                      ),
                  ],
                ),
                if (!valid) ...[
                  const SizedBox(height: Space.sm),
                  Text(
                    l.remOffsetsNeedOne,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            Space.lg,
            Space.lg,
            Space.lg,
            0,
          ),
          child: FilledButton(
            style: primaryActionStyle,
            onPressed: valid
                ? () => Navigator.pop(
                    context,
                    OffsetsChoice(
                      _useDefault
                          ? null
                          : ([..._chosen]..sort((a, b) => b.compareTo(a))),
                    ),
                  )
                : null,
            child: Text(l.actionSave),
          ),
        ),
      ],
    );
  }
}
