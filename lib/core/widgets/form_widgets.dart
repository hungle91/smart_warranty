import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/comfort.dart';
import '../../app/theme/motion.dart';
import '../../app/theme/phosphor_icons.dart';
import '../../app/theme/shadows.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/spacing.dart';
import '../utils/money_format.dart';
import 'currency_picker.dart';

Widget fieldError(BuildContext context, String text) {
  final color = Theme.of(context).colorScheme.error;
  return Row(
    children: [
      Icon(AppIcons.warningCircle, size: 16, color: color),
      const SizedBox(width: 4),
      Flexible(
        child: Text(text, style: TextStyle(color: color)),
      ),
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
    duration: motionDuration(context, Motion.base),
    curve: Motion.curve,
  );
  if (target.mounted) focus?.requestFocus();
}

/// The field box comes from the theme's `inputDecorationTheme`; this only
/// sizes it for a [LabeledField] (design 06-item-form: 48 dp fields, 56 dp
/// when [large]).
InputDecoration boxDecoration(
  BuildContext context, {
  bool large = false,
  Widget? error,
  Widget? suffixIcon,
  String? suffixText,
}) => InputDecoration(
  contentPadding: EdgeInsets.all(large ? 16 : 12),
  error: error,
  suffixIcon: suffixIcon,
  suffixText: suffixText,
);

/// Search fields are the deliberate exception to the form box: a pill with a
/// magnifier and a hint instead of a label, like the Home search bar.
InputDecoration searchDecoration(BuildContext context, String hint) {
  final c = Theme.of(context).colorScheme;
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(Radii.full)),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    prefixIcon: const Icon(AppIcons.magnifyingGlass),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: border(c.outline),
    enabledBorder: border(c.outline),
    focusedBorder: border(c.primary, 2),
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
    this.oneLineLabel = false,
  });

  final String label;
  final Widget child;
  final bool large;
  final String? requiredHint;

  /// Off for a child with its own controls (a menu with an expand button),
  /// so they stay separate nodes.
  final bool mergeSemantics;

  /// Ends a long label with an ellipsis so the box lines up with its
  /// neighbour's; the merged semantics still read the whole [label].
  final bool oneLineLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final base = theme.textTheme.labelLarge!.copyWith(
      color: large ? null : scheme.onSurfaceVariant,
    );
    final hint = requiredHint;
    final field = mergeSemantics
        ? MergeSemantics(
            child: Semantics(label: label, hint: hint, child: child),
          )
        : child;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: large ? 6 : 4),
          // Without the merge, the visible label is what names the field.
          child: ExcludeSemantics(
            excluding: mergeSemantics,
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
              maxLines: oneLineLabel ? 1 : null,
              overflow: oneLineLabel ? TextOverflow.ellipsis : null,
            ),
          ),
        ),
        field,
      ],
    );
  }
}

/// White rounded section with a title (design e1 shadow, light theme only).
/// [icon] is decoration beside the title; [hint] is one line under it;
/// [trailing] is a control at the end of the title row.
class FormCard extends StatelessWidget {
  const FormCard({
    super.key,
    required this.title,
    required this.children,
    this.icon,
    this.hint,
    this.trailing,
  });

  final String title;
  final List<Widget> children;
  final IconData? icon;
  final String? hint;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final icon = this.icon;
    final hint = this.hint;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(Radii.lg),
        boxShadow: Shadows.e1Of(context),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(Space.sm),
                        child: Icon(
                          icon,
                          size: 20,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                  ?trailing,
                ],
              ),
              if (hint != null) ...[
                const SizedBox(height: Space.sm),
                Text(
                  hint,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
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
    this.focusNode,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String label;
  final String currency;

  /// Null for a fixed currency, shown inside the price box.
  final ValueChanged<String>? onCurrencyChanged;
  final ValueChanged<String> onChanged;
  final VoidCallback onBlur;
  final Widget? error;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final onCurrencyChanged = this.onCurrencyChanged;
    final fixed = onCurrencyChanged == null;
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
          LengthLimitingTextInputFormatter(24),
        ],
        style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
        readOnly: readOnly,
        decoration:
            boxDecoration(
              context,
              error: error,
              suffixText: fixed ? currency : null,
            ).copyWith(
              // Otherwise the suffix is hidden while the box is empty.
              floatingLabelBehavior: fixed
                  ? FloatingLabelBehavior.always
                  : null,
            ),
        onChanged: onChanged,
      ),
    );
    if (fixed) return LabeledField(label: label, child: price);
    final theme = Theme.of(context);
    final picker = Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.md),
        onTap: () async {
          final code = await showCurrencyPicker(context, currency);
          if (code != null && code != currency) onCurrencyChanged(code);
        },
        child: InputDecorator(
          decoration: boxDecoration(context).copyWith(
            contentPadding: const EdgeInsetsDirectional.fromSTEB(12, 12, 6, 12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  currency,
                  style: theme.textTheme.bodyLarge!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                AppIcons.caretDown,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
    final currencyLabel = AppLocalizations.of(context).fieldCurrency;
    // Beside the price, the picker is too narrow at large text.
    if (textScaleAtLeast(context, 1.3)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledField(label: label, child: price),
          const SizedBox(height: Space.md),
          LabeledField(label: currencyLabel, child: picker),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: LabeledField(label: label, oneLineLabel: true, child: price),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(104),
          child: LabeledField(
            label: currencyLabel,
            oneLineLabel: true,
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
    this.firstDate,
    this.lastDate,
    this.error,
    this.focusNode,
  });

  final String label;
  final DateTime? value;

  /// Focusing it does not open the picker.
  final FocusNode? focusNode;
  final String locale;
  final ValueChanged<DateTime?> onChanged;
  final String clearTooltip;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final Widget? error;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final first = firstDate ?? DateTime(1990);
    final last = lastDate ?? DateTime(2100);
    var initial = value ?? DateTime(now.year, now.month, now.day);
    if (initial.isAfter(last)) initial = last;
    if (initial.isBefore(first)) initial = first;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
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
      borderRadius: BorderRadius.circular(Radii.md),
      onTap: () => _pick(context),
      child: InputDecorator(
        isEmpty: date == null,
        decoration: boxDecoration(context, error: error, suffixIcon: suffix),
        child: Text(
          date == null ? '' : formatDate(date, locale),
          style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
        ),
      ),
    );
    return LabeledField(label: label, child: box);
  }
}

class PrimaryBar extends StatelessWidget {
  const PrimaryBar({
    super.key,
    required this.label,
    required this.saving,
    required this.onPressed,
    this.docked = false,
    this.outlined = false,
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

  /// For a way out, such as cancelling running work.
  final bool outlined;

  /// Null disables the button.
  final VoidCallback? onPressed;

  /// Design 06 bar: container fill, e2 shadow (light only).
  final bool docked;

  /// Optional outlined button before the main one (docked bar only).
  final String? secondaryLabel;
  final IconData? secondaryIcon;
  final VoidCallback? onSecondary;

  /// Both buttons equally wide; otherwise the main one takes two thirds.
  final bool even;

  @override
  Widget build(BuildContext context) {
    final onTap = saving ? null : onPressed;
    final child = saving
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              semanticsLabel: AppLocalizations.of(context).actionProcessing,
            ),
          )
        : Text(label);
    Widget button = SizedBox(
      width: double.infinity,
      child: outlined
          ? OutlinedButton(
              style: primaryActionStyle,
              onPressed: onTap,
              child: child,
            )
          : FilledButton(
              style: primaryActionStyle,
              onPressed: onTap,
              child: child,
            ),
    );
    if (docked && secondaryLabel != null) {
      final secondary = OutlinedButton.icon(
        style: primaryActionStyle,
        onPressed: onSecondary,
        icon: secondaryIcon == null ? null : Icon(secondaryIcon, size: 20),
        label: Text(secondaryLabel!),
      );
      // Side by side, large text breaks the labels inside a word.
      button = textScaleAtLeast(context, 1.3)
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                button,
                const SizedBox(height: Space.sm),
                secondary,
              ],
            )
          : Row(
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
        boxShadow: Shadows.e2Of(context),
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
