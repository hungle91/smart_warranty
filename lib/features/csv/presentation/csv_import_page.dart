import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/count_up.dart';
import '../../../core/widgets/discard_dialog.dart';
import '../../../core/widgets/drawn_check.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../items/domain/warranty_period.dart';
import '../../items/providers.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../application/csv_import_controller.dart';
import '../domain/csv_fields.dart';
import '../domain/csv_row_parser.dart';
import 'csv_labels.dart';
import '../../../core/widgets/app_sheet.dart';

bool _stacked(BuildContext context) =>
    textScaleAtLeast(context, comfortTextFactor);

class CsvImportPage extends ConsumerWidget {
  const CsvImportPage({super.key});

  Future<void> _preview(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ref
        .read(csvImportProvider.notifier)
        .preview((c) => classifierDisplayName(l, c));
  }

  Future<void> _confirmLeave(BuildContext context) async {
    final title = AppLocalizations.of(context).csvDiscardTitle;
    if (await confirmDiscard(context, title: title) && context.mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(csvImportProvider);
    ref.listen(csvImportProvider.select((s) => s.saved), (_, saved) {
      if (saved) AppHaptics.success();
    });
    return PopScope(
      canPop: !state.busy && !state.unsaved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !state.busy) _confirmLeave(context);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l.csvImportTitle)),
        body: state.stage == CsvImportStage.pick
            ? _pick(context, ref, state)
            : ListView(
                padding: const EdgeInsets.all(Space.lg),
                children: switch (state.stage) {
                  CsvImportStage.map => _map(context, ref, state),
                  _ => _result(context, ref, state),
                },
              ),
        bottomNavigationBar: switch (state.stage) {
          CsvImportStage.pick => null,
          CsvImportStage.map => PrimaryBar(
            docked: true,
            label: l.csvImportRows(state.rowCount),
            saving: state.busy,
            onPressed: state.nameMatched ? () => _preview(context, ref) : null,
            above: [
              if (!state.nameMatched) Text(l.csvMapNameRequired),
              if (state.failed) fieldError(context, l.csvImportFailed),
            ],
          ),
          CsvImportStage.result => PrimaryBar(
            docked: true,
            // maybePop, unlike go_router's pop, asks the PopScope first.
            label: state.saved ? l.csvDone : l.actionSave,
            saving: !state.saved && state.busy,
            onPressed: state.saved
                ? () => Navigator.maybePop(context)
                : state.unsaved
                ? ref.read(csvImportProvider.notifier).save
                : null,
            secondaryLabel: state.saved ? null : l.csvDone,
            onSecondary: () => Navigator.maybePop(context),
            above: [if (state.failed) fieldError(context, l.csvImportFailed)],
          ),
        },
      ),
    );
  }

  Widget _pick(BuildContext context, WidgetRef ref, CsvImportState s) {
    final l = AppLocalizations.of(context);
    return EmptyState(
      icon: AppIcons.fileCsv,
      title: l.csvPickPrompt,
      description: l.csvPickHint,
      action: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (s.fileError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.md),
              child: fieldError(context, csvFileErrorText(l, s.fileError!)),
            ),
          FilledButton(
            style: primaryActionStyle,
            onPressed: s.busy
                ? null
                : ref.read(csvImportProvider.notifier).pickFile,
            child: Text(l.csvPickAction),
          ),
          if (s.busy)
            const Padding(
              padding: EdgeInsets.only(top: Space.md),
              child: LinearProgressIndicator(),
            ),
        ],
      ),
    );
  }

  List<Widget> _map(BuildContext context, WidgetRef ref, CsvImportState s) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final analysis = s.analysis!;
    final controller = ref.read(csvImportProvider.notifier);
    final sample = s.preview!.cells;
    final summary = [
      l.csvFileSummary(s.rowCount, analysis.headers.length),
      if (analysis.mapping.columns.isNotEmpty) l.csvAutoDetected,
    ].join(' · ');
    return [
      DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(Radii.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.lg,
            vertical: Space.md,
          ),
          child: Row(
            children: [
              Icon(AppIcons.fileText, color: scheme.onPrimaryContainer),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.fileName ?? '',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    Text(
                      summary,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: Space.lg),
      Text(l.csvMapTitle, style: theme.textTheme.titleMedium),
      const SizedBox(height: Space.md),
      for (final (i, header) in analysis.headers.indexed)
        _ColumnRow(
          index: i,
          header: header,
          sample: i < sample.length ? sample[i].trim() : '',
          field: s.assignments[i],
          flagged: s.isUnrecognised(i),
          onChanged: (f) => controller.assign(i, f),
        ),
      const SizedBox(height: Space.xl),
      Text(l.csvPreviewTitle, style: theme.textTheme.titleMedium),
      const SizedBox(height: Space.md),
      _PreviewCard(state: s),
    ];
  }

  List<Widget> _result(BuildContext context, WidgetRef ref, CsvImportState s) {
    final l = AppLocalizations.of(context);
    final r = s.result!;
    final style = Theme.of(context).textTheme.titleLarge;
    Widget row(IconData icon, String label, int count, {bool live = false}) =>
        MergeSemantics(
          child: Semantics(
            liveRegion: live,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(icon),
              title: Text(label),
              trailing: s.saved
                  ? CountUp(value: count, format: (v) => '$v', style: style)
                  : Text('$count', style: style),
            ),
          ),
        );
    return [
      if (s.saved) ...[
        const Center(child: DrawnCheck(size: 72)),
        const SizedBox(height: Space.md),
      ],
      row(
        AppIcons.checkCircle,
        s.saved ? l.csvResultAdded : l.csvResultToAdd,
        r.imported,
        live: s.saved,
      ),
      row(AppIcons.copy, l.csvResultDuplicates, r.duplicates),
      row(AppIcons.warningCircle, l.csvResultErrors, r.invalid.length),
      if (r.overLimit > 0) ...[
        const SizedBox(height: Space.lg),
        PaywallCard(
          reason: BlockReason.itemsLimit,
          title: l.csvOverLimitTitle(r.overLimit),
          body: l.csvOverLimitBody,
        ),
      ],
      if (r.invalid.isNotEmpty) ...[
        const SizedBox(height: Space.md),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => showAppSheet<void>(
              context: context,
              isScrollControlled: true,
              title: l.csvErrorsTitle,
              builder: (_) => _ErrorRows(rows: r.invalid),
            ),
            child: Text(l.csvViewErrors),
          ),
        ),
      ],
    ];
  }
}

class _ColumnRow extends StatelessWidget {
  const _ColumnRow({
    required this.index,
    required this.header,
    required this.sample,
    required this.field,
    required this.flagged,
    required this.onChanged,
  });

  final int index;
  final String header;
  final String sample;
  final CsvField? field;
  final bool flagged;
  final ValueChanged<CsvField?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final stacked = _stacked(context);
    final source = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.csvMapFileColumn, style: muted),
        Text(header, style: theme.textTheme.titleMedium),
        if (sample.isNotEmpty) Text(sample, style: muted),
        if (flagged) fieldError(context, l.csvMapUnrecognized),
      ],
    );
    // The value key rebuilds the field when another column takes its field.
    final picker = KeyedSubtree(
      key: Key('csv-col-$index'),
      child: DropdownButtonFormField<CsvField?>(
        key: ValueKey(field),
        initialValue: field,
        isExpanded: true,
        iconSize: 20,
        decoration: boxDecoration(context).copyWith(
          contentPadding: const EdgeInsetsDirectional.fromSTEB(
            Space.md,
            Space.md,
            Space.xs,
            Space.md,
          ),
        ),
        style: theme.textTheme.labelLarge,
        items: [
          DropdownMenuItem(value: null, child: Text(l.csvMapSkip)),
          for (final f in csvMappableFields)
            DropdownMenuItem(value: f, child: Text(csvFieldLabel(l, f))),
        ],
        onChanged: onChanged,
      ),
    );
    return Card(
      margin: const EdgeInsets.only(bottom: Space.sm),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.md)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.sm,
        ),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  source,
                  const SizedBox(height: Space.sm),
                  picker,
                ],
              )
            : Row(
                children: [
                  Expanded(flex: 3, child: source),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                    child: Icon(
                      AppIcons.arrowRight,
                      size: 20,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Expanded(flex: 2, child: picker),
                ],
              ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.state});

  final CsvImportState state;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final preview = state.preview!;
    final columns = {for (final e in state.assignments.entries) e.value: e.key};
    String? raw(CsvField f) {
      final i = columns[f];
      if (i == null || i >= preview.cells.length) return null;
      final v = unguardFormula(preview.cells[i].trim());
      return v.isEmpty ? null : v;
    }

    final outcome = preview.outcome;
    String? value(CsvField f) => switch (outcome) {
      CsvDraft() => _draftValue(l, locale, f, outcome),
      CsvInvalidRow() => raw(f),
    };
    final name = value(CsvField.name);
    final rows = [
      for (final f in csvMappableFields)
        if (f != CsvField.name && columns.containsKey(f))
          if (value(f) case final v?) (csvFieldLabel(l, f), v),
    ];
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final stacked = _stacked(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    name ?? l.unnamedItem,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: Space.sm),
                Text(
                  l.csvPreviewRow(preview.row),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            if (outcome case CsvInvalidRow(:final reasons)) ...[
              const SizedBox(height: Space.sm),
              fieldError(
                context,
                reasons.map((r) => csvReasonText(l, r)).join('; '),
              ),
            ],
            for (final (label, v) in rows)
              Padding(
                padding: const EdgeInsets.only(top: Space.xs),
                child: stacked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: muted),
                          Text(v, style: theme.textTheme.bodyMedium),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 2, child: Text(label, style: muted)),
                          const SizedBox(width: Space.md),
                          Expanded(
                            flex: 3,
                            child: Text(v, style: theme.textTheme.bodyMedium),
                          ),
                        ],
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A field as the import will store it; null when nothing is stored.
String? _draftValue(
  AppLocalizations l,
  String locale,
  CsvField f,
  CsvDraft draft,
) {
  final item = draft.item;
  final price = item.price;
  return switch (f) {
    CsvField.id => draft.id,
    CsvField.name => item.name,
    CsvField.category => draft.categoryName,
    CsvField.room => draft.roomName,
    CsvField.responsible => draft.memberName,
    CsvField.brand => item.brand,
    CsvField.model => item.model,
    CsvField.serial => item.serial,
    CsvField.barcode => item.barcode,
    CsvField.purchaseDate =>
      item.purchaseDate == null ? null : formatDate(item.purchaseDate!, locale),
    CsvField.price =>
      price == null ? null : formatPrice(price.minor, price.currency, locale),
    CsvField.currency => price?.currency,
    CsvField.retailer => item.retailer,
    CsvField.invoiceNo => item.invoiceNo,
    CsvField.warrantyMonths => switch (item.warranty) {
      WarrantyMonths(:final months) => l.unitMonths(months),
      _ => null,
    },
    CsvField.warrantyEnd => switch (item.warranty) {
      WarrantyUntil(:final end) => formatDate(end, locale),
      _ => null,
    },
    CsvField.status => null,
    CsvField.notes => item.notes,
  };
}

class _ErrorRows extends ConsumerWidget {
  const _ErrorRows({required this.rows});

  final List<CsvInvalidRow> rows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lines = [for (final r in rows) csvErrorRowText(l, r)];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [for (final line in lines) Text(line)],
            ),
          ),
          const SizedBox(height: Space.md),
          FilledButton(
            style: primaryActionStyle,
            onPressed: () => ref.read(textSharerProvider)(lines.join('\n')),
            child: Text(l.csvShareErrors),
          ),
        ],
      ),
    );
  }
}
