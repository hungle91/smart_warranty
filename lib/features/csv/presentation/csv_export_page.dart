import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../entitlements/providers.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../domain/csv_exporter.dart';
import '../providers.dart';

/// Free goes to the paywall first; the page opens only for Premium.
Future<void> openCsvExport(BuildContext context, WidgetRef ref) async {
  final gate = await ref.read(featureGateProvider)(const CsvExport());
  if (!context.mounted) return;
  if (gate is Blocked && !await openPaywall(context, gate.reason)) return;
  if (!context.mounted) return;
  await context.push('/settings/csv-export');
}

class CsvExportPage extends ConsumerStatefulWidget {
  const CsvExportPage({super.key});

  @override
  ConsumerState<CsvExportPage> createState() => _CsvExportPageState();
}

class _CsvExportPageState extends ConsumerState<CsvExportPage> {
  String? _delimiter;
  var _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context).toString();
    _delimiter ??= defaultCsvDelimiter(locale);
  }

  Future<void> _export() async {
    final l = AppLocalizations.of(context);
    final gate = await ref.read(featureGateProvider)(const CsvExport());
    if (!mounted) return;
    if (gate is Blocked && !await openPaywall(context, gate.reason)) return;
    if (!mounted) return;
    setState(() => _busy = true);
    final result = await ref
        .read(csvExportServiceProvider)
        .exportAndShare(
          delimiter: _delimiter!,
          displayName: (c) => classifierDisplayName(l, c),
        );
    if (!mounted) return;
    setState(() => _busy = false);
    if (result is Err) {
      showAppSnackBar(ScaffoldMessenger.of(context), l.csvExportFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.csvExportTitle)),
      body: ListView(
        padding: withBottomInset(context, const EdgeInsets.all(Space.lg)),
        children: [
          Text(l.csvExportDelimiter, style: theme.textTheme.titleSmall),
          const SizedBox(height: Space.sm),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: ',', label: Text(l.csvDelimComma)),
              ButtonSegment(value: ';', label: Text(l.csvDelimSemicolon)),
            ],
            selected: {_delimiter!},
            onSelectionChanged: (s) => setState(() => _delimiter = s.first),
          ),
          const SizedBox(height: Space.sm),
          Text(l.csvExportHint, style: theme.textTheme.bodySmall),
          const SizedBox(height: Space.xl),
          FilledButton.icon(
            style: primaryActionStyle,
            onPressed: _busy ? null : _export,
            icon: _busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
            label: Text(_busy ? l.csvExporting : l.csvExportAction),
          ),
        ],
      ),
    );
  }
}
