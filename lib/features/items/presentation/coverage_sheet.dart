import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/utils/money_format.dart';
import '../domain/coverage.dart';
import '../domain/dates.dart';
import '../domain/money.dart';
import 'coverage_text.dart';

/// What the sheet was closed with: the coverage to keep, or none to remove it.
typedef CoverageSheetResult = ({Coverage? coverage});

const _returnDayChips = [7, 14, 30];
const _extendedMonthChips = [12, 24, 36];

/// Adds a coverage of [kind], or edits [existing]. Null when dismissed.
Future<CoverageSheetResult?> showCoverageSheet(
  BuildContext context, {
  required CoverageKind kind,
  required DateTime defaultStart,
  required String currency,
  required String locale,
  Coverage? existing,
}) => showAppSheet<CoverageSheetResult>(
  context: context,
  title: coverageKindName(AppLocalizations.of(context), kind),
  isScrollControlled: true,
  builder: (_) => _CoverageSheet(
    kind: kind,
    defaultStart: defaultStart,
    currency: currency,
    locale: locale,
    existing: existing,
  ),
);

class _CoverageSheet extends StatefulWidget {
  const _CoverageSheet({
    required this.kind,
    required this.defaultStart,
    required this.currency,
    required this.locale,
    required this.existing,
  });

  final CoverageKind kind;
  final DateTime defaultStart;
  final String currency;
  final String locale;
  final Coverage? existing;

  @override
  State<_CoverageSheet> createState() => _CoverageSheetState();
}

class _CoverageSheetState extends State<_CoverageSheet> {
  late final _label = TextEditingController(text: widget.existing?.label);
  late final _provider = TextEditingController(text: widget.existing?.provider);
  late final TextEditingController _cost;
  late String _currency;
  late DateTime _start;
  DateTime? _end;
  var _submitted = false;

  bool get _extended => widget.kind == CoverageKind.extendedWarranty;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final cost = existing?.cost;
    _currency = cost?.currency ?? widget.currency;
    _cost = TextEditingController(
      text: cost == null
          ? ''
          : formatMinor(cost.minor, cost.currency, widget.locale),
    );
    _start = dateOnly(existing?.start ?? widget.defaultStart);
    _end = existing?.end;
  }

  @override
  void dispose() {
    _label.dispose();
    _provider.dispose();
    _cost.dispose();
    super.dispose();
  }

  DateTime _endAfter(int amount) => _extended
      ? plusMonths(_start, amount)
      : _start.add(Duration(days: amount));

  bool get _costInvalid =>
      _cost.text.trim().isNotEmpty &&
      parseMinor(_cost.text, _currency, widget.locale) == null;

  String? _endError(AppLocalizations l) {
    final end = _end;
    if (end == null) return l.errCoverageEndRequired;
    return end.isBefore(_start) ? l.errCoverageEndBeforeStart : null;
  }

  void _save() {
    final l = AppLocalizations.of(context);
    setState(() => _submitted = true);
    if (_endError(l) != null || _costInvalid) return;
    String? text(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final minor = parseMinor(_cost.text, _currency, widget.locale);
    Navigator.of(context).pop<CoverageSheetResult>((
      coverage: Coverage(
        id: widget.existing?.id ?? '',
        kind: widget.kind,
        label: _extended ? text(_label) : null,
        start: _start,
        end: _end!,
        provider: _extended ? text(_provider) : null,
        cost: _extended && minor != null ? Money(minor, _currency) : null,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final endError = _submitted ? _endError(l) : null;
    const gap = SizedBox(height: Space.lg);
    final limit = [LengthLimitingTextInputFormatter(coverageTextLimit)];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_extended) ...[
            LabeledField(
              label: l.coverageNameLabel,
              child: TextField(
                controller: _label,
                inputFormatters: limit,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                decoration: boxDecoration(context),
              ),
            ),
            gap,
            DateField(
              label: l.coverageStartLabel,
              value: _start,
              locale: widget.locale,
              clearTooltip: l.clearDate,
              onChanged: (d) {
                if (d != null) setState(() => _start = d);
              },
            ),
            gap,
          ],
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final n in _extended ? _extendedMonthChips : _returnDayChips)
                ChoiceChip(
                  label: Text(
                    _extended ? l.coverageMonthsChip(n) : l.coverageDaysChip(n),
                  ),
                  selected: _end == _endAfter(n),
                  onSelected: (_) => setState(() => _end = _endAfter(n)),
                ),
            ],
          ),
          gap,
          DateField(
            label: _extended ? l.coverageEndLabel : l.coverageReturnEndLabel,
            value: _end,
            locale: widget.locale,
            clearTooltip: l.clearDate,
            error: endError == null ? null : fieldError(context, endError),
            onChanged: (d) => setState(() => _end = d),
          ),
          if (_extended) ...[
            gap,
            LabeledField(
              label: l.coverageProviderLabel,
              child: TextField(
                controller: _provider,
                inputFormatters: limit,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: boxDecoration(context),
              ),
            ),
            gap,
            MoneyField(
              controller: _cost,
              label: l.coverageCostLabel,
              currency: _currency,
              error: _submitted && _costInvalid
                  ? fieldError(context, l.errPriceInvalid)
                  : null,
              onChanged: (_) {
                if (_submitted) setState(() {});
              },
              onBlur: () {},
              onCurrencyChanged: (c) => setState(() => _currency = c),
            ),
          ],
          gap,
          Row(
            children: [
              if (widget.existing != null)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: () =>
                      Navigator.of(context)
                          .pop<CoverageSheetResult>((coverage: null)),
                  child: Text(l.actionDelete),
                ),
              const Spacer(),
              FilledButton(onPressed: _save, child: Text(l.actionSave)),
            ],
          ),
        ],
      ),
    );
  }
}
