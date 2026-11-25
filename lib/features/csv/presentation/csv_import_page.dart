import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../items/providers.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../application/csv_import_controller.dart';
import '../domain/csv_fields.dart';
import '../domain/csv_row_parser.dart';
import 'csv_labels.dart';

class CsvImportPage extends ConsumerWidget {
  const CsvImportPage({super.key});

  Future<void> _import(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ref
        .read(csvImportProvider.notifier)
        .run(
          (c) => classifierDisplayName(l, c),
          onFull: () => openPaywall(context, BlockReason.itemsLimit),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(csvImportProvider);
    return PopScope(
      canPop: !state.busy,
      child: Scaffold(
        appBar: AppBar(title: Text(l.csvImportTitle)),
        body: ListView(
          padding: const EdgeInsets.all(Space.lg),
          children: switch (state.stage) {
            CsvImportStage.pick => _pick(context, ref, state),
            CsvImportStage.map => _map(context, ref, state),
            CsvImportStage.result => _result(context, state),
          },
        ),
        bottomNavigationBar: state.stage == CsvImportStage.map
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(Space.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.busy)
                        const Padding(
                          padding: EdgeInsets.only(bottom: Space.sm),
                          child: LinearProgressIndicator(),
                        ),
                      if (!state.nameMatched)
                        Padding(
                          padding: const EdgeInsets.only(bottom: Space.sm),
                          child: Text(l.csvMapNameRequired),
                        ),
                      if (state.failed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: Space.sm),
                          child: Text(
                            l.csvImportFailed,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      FilledButton(
                        onPressed: state.nameMatched && !state.busy
                            ? () => _import(context, ref)
                            : null,
                        child: Text(l.csvImportAction),
                      ),
                    ],
                  ),
                ),
              )
            : null,
      ),
    );
  }

  List<Widget> _pick(BuildContext context, WidgetRef ref, CsvImportState s) {
    final l = AppLocalizations.of(context);
    return [
      Text(l.csvPickPrompt),
      if (s.fileError != null)
        Padding(
          padding: const EdgeInsets.only(top: Space.md),
          child: Text(
            csvFileErrorText(l, s.fileError!),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      const SizedBox(height: Space.xl),
      FilledButton(
        onPressed: ref.read(csvImportProvider.notifier).pickFile,
        child: Text(l.csvPickAction),
      ),
    ];
  }

  List<Widget> _map(BuildContext context, WidgetRef ref, CsvImportState s) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final analysis = s.analysis!;
    final controller = ref.read(csvImportProvider.notifier);
    final sample = analysis.rows.firstOrNull;
    return [
      Text(
        l.csvFileSummary(
          s.fileName ?? '',
          analysis.rows.length,
          analysis.headers.length,
        ),
        style: theme.textTheme.bodySmall,
      ),
      const SizedBox(height: Space.md),
      Text(l.csvMapTitle, style: theme.textTheme.titleMedium),
      const SizedBox(height: Space.sm),
      for (final (i, header) in analysis.headers.indexed)
        _ColumnRow(
          index: i,
          header: header,
          sample: sample != null && i < sample.length ? sample[i] : '',
          field: s.assignments[i],
          flagged: s.isUnrecognised(i),
          onChanged: (f) => controller.assign(i, f),
        ),
      const SizedBox(height: Space.lg),
      Text(l.csvPreviewTitle, style: theme.textTheme.titleMedium),
      const SizedBox(height: Space.sm),
      for (final row in analysis.rows.take(3))
        Card(
          margin: const EdgeInsets.only(bottom: Space.sm),
          child: Padding(
            padding: const EdgeInsets.all(Space.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final e in s.assignments.entries)
                  if (e.key < row.length && row[e.key].trim().isNotEmpty)
                    Text('${csvFieldLabel(l, e.value)}: ${row[e.key]}'),
              ],
            ),
          ),
        ),
    ];
  }

  List<Widget> _result(BuildContext context, CsvImportState s) {
    final l = AppLocalizations.of(context);
    final r = s.result!;
    return [
      Text(
        l.csvResultSummary(r.imported, r.duplicates, r.invalid.length),
        style: Theme.of(context).textTheme.titleLarge,
      ),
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
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => _ErrorRows(rows: r.invalid),
            ),
            child: Text(l.csvViewErrors),
          ),
        ),
      ],
      const SizedBox(height: Space.xl),
      FilledButton(onPressed: () => context.pop(), child: Text(l.csvDone)),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(header, style: theme.textTheme.titleSmall),
                if (sample.isNotEmpty)
                  Text(
                    l.csvMapSample(sample),
                    style: theme.textTheme.bodySmall,
                  ),
                if (flagged)
                  Text(
                    l.csvMapUnrecognized,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
          DropdownButton<CsvField?>(
            key: Key('csv-col-$index'),
            value: field,
            items: [
              DropdownMenuItem(value: null, child: Text(l.csvMapSkip)),
              for (final f in csvMappableFields)
                DropdownMenuItem(value: f, child: Text(csvFieldLabel(l, f))),
            ],
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _ErrorRows extends ConsumerWidget {
  const _ErrorRows({required this.rows});

  final List<CsvInvalidRow> rows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lines = [for (final r in rows) csvErrorRowText(l, r)];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.csvErrorsTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: Space.sm),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [for (final line in lines) Text(line)],
              ),
            ),
            const SizedBox(height: Space.md),
            FilledButton(
              onPressed: () => ref.read(textSharerProvider)(lines.join('\n')),
              child: Text(l.csvShareErrors),
            ),
          ],
        ),
      ),
    );
  }
}
