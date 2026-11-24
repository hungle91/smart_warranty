import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/phosphor_icons.dart';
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
  });

  final TextEditingController controller;
  final String label;
  final String currency;
  final ValueChanged<String> onCurrencyChanged;
  final ValueChanged<String> onChanged;
  final VoidCallback onBlur;
  final Widget? error;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Focus(
            onFocusChange: (focused) {
              if (!focused) onBlur();
            },
            child: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\-]')),
              ],
              decoration: InputDecoration(labelText: label, error: error),
              onChanged: onChanged,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(104),
          child: DropdownButtonFormField<String>(
            key: ValueKey(currency),
            initialValue: currency,
            items: [
              for (final c in currencyDigits.keys)
                DropdownMenuItem(value: c, child: Text(c)),
            ],
            onChanged: (v) {
              if (v != null) onCurrencyChanged(v);
            },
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
  });

  final String label;
  final DateTime? value;
  final String locale;
  final ValueChanged<DateTime?> onChanged;
  final String clearTooltip;
  final DateTime? lastDate;
  final Widget? error;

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
    return InkWell(
      onTap: () => _pick(context),
      child: InputDecorator(
        isEmpty: date == null,
        decoration: InputDecoration(
          labelText: label,
          error: error,
          suffixIcon: date == null
              ? const Icon(AppIcons.calendarBlank)
              : IconButton(
                  tooltip: clearTooltip,
                  icon: const Icon(AppIcons.xCircle),
                  onPressed: () => onChanged(null),
                ),
        ),
        child: Text(date == null ? '' : formatDate(date, locale)),
      ),
    );
  }
}

class PrimaryBar extends StatelessWidget {
  const PrimaryBar({
    super.key,
    required this.label,
    required this.saving,
    required this.onPressed,
  });

  final String label;
  final bool saving;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 3,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: saving ? null : onPressed,
              child: saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(label),
            ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: expanded,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(title, style: Theme.of(context).textTheme.titleMedium),
            trailing: Icon(expanded ? AppIcons.caretUp : AppIcons.caretDown),
            onTap: onToggle,
          ),
        ),
        if (expanded) ...children,
      ],
    );
  }
}
