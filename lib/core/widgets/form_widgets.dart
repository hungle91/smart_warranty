import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/motion.dart';
import '../../app/theme/phosphor_icons.dart';
import '../../app/theme/spacing.dart';
import '../utils/money_format.dart';

Widget fieldError(BuildContext context, String text) {
  final color = Theme.of(context).colorScheme.error;
  return Row(
    children: [
      Icon(AppIcons.warningCircle, size: 16, color: color),
      const SizedBox(width: 4),
      Flexible(child: Text(text)),
    ],
  );
}

/// Scrolls the field under [key] into view, then focuses it. The form must
/// build every field (no lazy list), or [key] has no context to scroll to.
Future<void> revealField(
  BuildContext context,
  GlobalKey key,
  FocusNode? focus,
) async {
  final target = key.currentContext;
  if (target == null) return;
  await Scrollable.ensureVisible(
    target,
    alignment: 0.1,
    duration: motionDuration(context, const Duration(milliseconds: 250)),
  );
  if (target.mounted) focus?.requestFocus();
}

/// Filled input box used with a [LabeledField] (design 06-item-form: 48 dp
/// fields, 56 dp when [large]).
InputDecoration boxDecoration(
  BuildContext context, {
  bool large = false,
  Widget? error,
  Widget? suffixIcon,
  String? suffixText,
}) {
  final c = Theme.of(context).colorScheme;
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.md),
    borderSide: BorderSide(color: color, width: width),
  );
  final pad = large ? 16.0 : 12.0;
  return InputDecoration(
    isDense: true,
    filled: true,
    fillColor: c.surfaceContainer,
    contentPadding: EdgeInsets.symmetric(horizontal: pad, vertical: pad),
    border: border(c.outline, 1),
    enabledBorder: border(c.outline, 1),
    focusedBorder: border(c.primary, 2),
    errorBorder: border(c.error, 1),
    focusedErrorBorder: border(c.error, 2),
    error: error,
    suffixIcon: suffixIcon,
    suffixText: suffixText,
  );
}

/// A static label above its input. [requiredHint] adds the red `*` and the
/// "(required)" suffix; screen readers get [label] and the hint from the
/// merged semantics, not from the visible text.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.child,
    this.large = false,
    this.requiredHint,
    this.mergeSemantics = true,
    this.hideLabel = false,
  });

  final String label;
  final Widget child;
  final bool large;
  final String? requiredHint;
  final bool mergeSemantics;

  /// Keeps the label's space but paints nothing, to align with a neighbour.
  final bool hideLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final base = large
        ? theme.textTheme.labelLarge!
        : theme.textTheme.labelMedium!.copyWith(color: scheme.onSurfaceVariant);
    final hint = requiredHint;
    final field = mergeSemantics
        ? MergeSemantics(
            child: Semantics(label: label, hint: hint, child: child),
          )
        : child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: large ? 6 : 4),
          child: ExcludeSemantics(
            child: Opacity(
              opacity: hideLabel ? 0 : 1,
              child: Text.rich(
                TextSpan(
                  text: label,
                  children: [
                    if (hint != null) ...[
                      TextSpan(
                        text: ' *',
                        style: TextStyle(color: scheme.error),
                      ),
                      TextSpan(
                        text: ' ($hint)',
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
                style: base,
                maxLines: hideLabel ? 1 : null,
                overflow: hideLabel ? TextOverflow.clip : null,
              ),
            ),
          ),
        ),
        field,
      ],
    );
  }
}

/// White rounded section with a title (design e1 shadow, light theme only).
class FormCard extends StatelessWidget {
  const FormCard({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(Radii.lg),
        boxShadow: theme.brightness == Brightness.dark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0F0F172A),
                  offset: Offset(0, 1),
                  blurRadius: 2,
                ),
                BoxShadow(
                  color: Color(0x0F0F172A),
                  offset: Offset(0, 2),
                  blurRadius: 8,
                ),
              ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              for (final c in children) ...[const SizedBox(height: 12), c],
            ],
          ),
        ),
      ),
    );
  }
}

class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    required this.label,
    required this.currency,
    required this.onCurrencyChanged,
    required this.onChanged,
    required this.onBlur,
    this.error,
    this.currencyLabel,
    this.boxed = false,
    this.focusNode,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String label;
  final String currency;
  final ValueChanged<String> onCurrencyChanged;
  final ValueChanged<String> onChanged;
  final VoidCallback onBlur;
  final Widget? error;

  /// Semantics label of the currency picker when [boxed].
  final String? currencyLabel;

  /// Label above the box instead of a floating label.
  final bool boxed;

  @override
  Widget build(BuildContext context) {
    final price = Focus(
      onFocusChange: (focused) {
        if (!focused) onBlur();
      },
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\-]')),
        ],
        style: boxed
            ? const TextStyle(fontFeatures: [FontFeature.tabularFigures()])
            : null,
        decoration: boxed
            ? boxDecoration(context, error: error)
            : InputDecoration(labelText: label, error: error),
        onChanged: onChanged,
      ),
    );
    final picker = DropdownButtonFormField<String>(
      key: ValueKey(currency),
      initialValue: currency,
      isExpanded: boxed,
      iconSize: boxed ? 20 : 24,
      decoration: boxed
          ? boxDecoration(context).copyWith(
              contentPadding: const EdgeInsetsDirectional.fromSTEB(
                12,
                12,
                6,
                12,
              ),
            )
          : null,
      style: boxed
          ? Theme.of(context).textTheme.bodyLarge!
                .copyWith(fontWeight: FontWeight.w600)
          : null,
      items: [
        for (final c in currencyDigits.keys)
          DropdownMenuItem(value: c, child: Text(c)),
      ],
      onChanged: (v) {
        if (v != null) onCurrencyChanged(v);
      },
    );
    final width = MediaQuery.textScalerOf(context).scale(104);
    if (!boxed) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: price),
          const SizedBox(width: 8),
          SizedBox(width: width, child: picker),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: LabeledField(label: label, child: price),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: width,
          // A visible currency label has no l10n key yet.
          child: LabeledField(
            label: currencyLabel ?? '',
            hideLabel: true,
            child: picker,
          ),
        ),
      ],
    );
  }
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.locale,
    required this.onChanged,
    required this.clearTooltip,
    this.lastDate,
    this.error,
    this.boxed = false,
    this.focusNode,
  });

  final String label;
  final DateTime? value;

  /// Focusing it does not open the picker.
  final FocusNode? focusNode;
  final String locale;
  final ValueChanged<DateTime?> onChanged;
  final String clearTooltip;
  final DateTime? lastDate;
  final Widget? error;

  /// Label above the box instead of a floating label.
  final bool boxed;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final last = lastDate ?? DateTime(2100);
    final initial =
        value ??
        (now.isAfter(last) ? last : DateTime(now.year, now.month, now.day));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1990),
      lastDate: last,
    );
    if (picked != null) {
      onChanged(DateTime.utc(picked.year, picked.month, picked.day));
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = value;
    final suffix = date == null
        ? const Icon(AppIcons.calendarBlank)
        : IconButton(
            tooltip: clearTooltip,
            icon: const Icon(AppIcons.xCircle),
            onPressed: () => onChanged(null),
          );
    final box = InkWell(
      focusNode: focusNode,
      borderRadius: boxed ? BorderRadius.circular(Radii.md) : null,
      onTap: () => _pick(context),
      child: InputDecorator(
        isEmpty: date == null,
        decoration: boxed
            ? boxDecoration(context, error: error, suffixIcon: suffix)
            : InputDecoration(
                labelText: label,
                error: error,
                suffixIcon: suffix,
              ),
        child: Text(
          date == null ? '' : formatDate(date, locale),
          style: boxed
              ? const TextStyle(fontFeatures: [FontFeature.tabularFigures()])
              : null,
        ),
      ),
    );
    return boxed ? LabeledField(label: label, child: box) : box;
  }
}

class PrimaryBar extends StatelessWidget {
  const PrimaryBar({
    super.key,
    required this.label,
    required this.saving,
    required this.onPressed,
    this.docked = false,
    this.secondaryLabel,
    this.secondaryIcon,
    this.onSecondary,
    this.even = false,
    this.above = const [],
  });

  final String label;

  /// Hints or errors shown over the button (docked bar only).
  final List<Widget> above;
  final bool saving;

  /// Null disables the button.
  final VoidCallback? onPressed;

  /// Design 06 bar: container fill, e2 shadow (light only), 56 dp button.
  final bool docked;

  /// Optional outlined button before the main one (docked bar only).
  final String? secondaryLabel;
  final IconData? secondaryIcon;
  final VoidCallback? onSecondary;

  /// Both buttons equally wide; otherwise the main one takes two thirds.
  final bool even;

  @override
  Widget build(BuildContext context) {
    final shape = docked
        ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg))
        : null;
    Widget button = SizedBox(
      width: double.infinity,
      height: docked ? 56 : null,
      child: FilledButton(
        style: docked ? FilledButton.styleFrom(shape: shape) : null,
        onPressed: saving ? null : onPressed,
        child: saving
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label),
      ),
    );
    if (docked && secondaryLabel != null) {
      final secondary = SizedBox(
        height: 56,
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(shape: shape),
          onPressed: onSecondary,
          icon: secondaryIcon == null ? null : Icon(secondaryIcon, size: 20),
          label: Text(secondaryLabel!),
        ),
      );
      button = Row(
        children: [
          Expanded(child: secondary),
          const SizedBox(width: Space.md),
          Expanded(flex: even ? 1 : 2, child: button),
        ],
      );
    }
    if (!docked) {
      return Material(
        elevation: 3,
        child: SafeArea(
          top: false,
          child: Padding(padding: const EdgeInsets.all(16), child: button),
        ),
      );
    }
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        boxShadow: theme.brightness == Brightness.dark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x1A0F172A),
                  offset: Offset(0, -4),
                  blurRadius: 16,
                ),
              ],
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: above.isEmpty
              ? button
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final w in above)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Space.sm),
                        child: w,
                      ),
                    button,
                  ],
                ),
        ),
      ),
    );
  }
}

class CollapsibleSection extends StatelessWidget {
  const CollapsibleSection({
    super.key,
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.children,
  });

  final String title;
  final bool expanded;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1, color: theme.colorScheme.outlineVariant),
        Semantics(
          expanded: expanded,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            minTileHeight: 52,
            title: Text(title, style: theme.textTheme.labelLarge),
            trailing: Icon(
              expanded ? AppIcons.caretUp : AppIcons.caretDown,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            onTap: onToggle,
          ),
        ),
        AnimatedSize(
          duration: motionDuration(context, const Duration(milliseconds: 220)),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: expanded
              ? Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
