import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/locale_resolver.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/pro_badge.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../entitlements/providers.dart';
import '../../items/domain/item_query.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../../taxonomy/providers.dart';
import '../application/report_export_controller.dart';
import '../application/report_strings.dart';
import '../domain/cjk_fonts.dart';
import '../../backup/presentation/backup_widgets.dart' show formatSize;
import '../../../core/widgets/form_widgets.dart';

class ReportExportPage extends ConsumerStatefulWidget {
  const ReportExportPage({super.key});

  @override
  ConsumerState<ReportExportPage> createState() => _ReportExportPageState();
}

class _ReportExportPageState extends ConsumerState<ReportExportPage> {
  late final TextEditingController _owner;
  var _started = false;
  var _exporting = false;

  ReportExportController get _controller =>
      ref.read(reportExportProvider.notifier);

  @override
  void initState() {
    super.initState();
    _owner = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final app = Localizations.localeOf(context);
    final pdf = pdfLocale(app);
    final strings = reportStringsOf(lookupAppLocalizations(pdf));
    final ReportLabels? cjk = labelFontOf(app.toString()) == null
        ? null
        : (
            strings: reportStringsOf(lookupAppLocalizations(app)),
            locale: app.toString(),
          );
    Future.microtask(() => _controller.init(strings, pdf.toString(), cjk: cjk));
  }

  @override
  void dispose() {
    _owner.dispose();
    super.dispose();
  }

  Future<void> _export() async {
    if (_exporting) return;
    _exporting = true;
    try {
      await _runExport();
    } finally {
      _exporting = false;
    }
  }

  Future<void> _runExport() async {
    final l = AppLocalizations.of(context);
    final gate = await ref.read(featureGateProvider)(const PdfReport());
    if (!mounted) return;
    if (gate is Blocked && !await openPaywall(context, gate.reason)) return;
    if (!mounted || !await _ensureFonts() || !mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _ProgressDialog(),
    );
    final result = await _controller.export();
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    switch (result) {
      case ExportReady ready:
        await _controller.share(ready);
        if (mounted && ready.skippedImages > 0) {
          showAppSnackBar(
            ScaffoldMessenger.of(context),
            l.reportSkippedSnack(ready.skippedImages),
          );
        }
      case ExportFailed(:final failure):
        showAppSnackBar(
          ScaffoldMessenger.of(context),
          failure is StorageFullFailure
              ? l.attachErrStorageFull
              : l.reportExportFailed,
          action: SnackBarAction(
            label: l.actionRetry,
            onPressed: () {
              if (mounted) _export();
            },
          ),
        );
      case ExportCancelled():
        break;
    }
  }

  /// Fetches the CJK fonts the report lacks, after asking. False when the
  /// user gave up on the export.
  Future<bool> _ensureFonts() async {
    final missing = await _controller.fontsToDownload();
    if (missing.isEmpty || !mounted) return true;
    final l = AppLocalizations.of(context);
    if (_controller.canDownloadFonts) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(l.reportFontNeededTitle),
          content: Text(
            l.reportFontNeededBody(
              _fontNames(l, missing),
              _fontsSize(missing, l.localeName),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(l.actionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(l.reportFontDownload),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return false;
      final download = _controller.downloadFonts(missing);
      final result = await showDialog<Result<void>>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _FontDownloadDialog(download),
      );
      if (result == null || !mounted) return false;
      if (result is Ok) return true;
      if (result case Err(failure: StorageFullFailure())) {
        showAppSnackBar(ScaffoldMessenger.of(context), l.attachErrStorageFull);
        return false;
      }
    }
    final anyway = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.reportFontFailedTitle),
        content: Text(l.reportFontFailedBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l.reportFontExportAnyway),
          ),
        ],
      ),
    );
    return anyway ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(reportExportProvider);
    ref.listen(reportExportProvider.select((s) => s.ownerName), (_, name) {
      if (_owner.text != name) _owner.text = name;
    });
    final isFree = ref.watch(entitlementProvider) == Entitlement.free;
    return Scaffold(
      appBar: AppBar(title: Text(l.reportExportTitle)),
      body: ListView(
        padding: const EdgeInsets.all(Space.lg),
        children: [
          Semantics(
            header: true,
            child: Text(
              l.reportScopeTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: Space.sm),
          _ScopePicker(state: s),
          const SizedBox(height: Space.md),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.reportOptPhotos),
            value: s.includePhotos,
            onChanged: _controller.setIncludePhotos,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.reportOptReceipts),
            value: s.includeReceipts,
            onChanged: _controller.setIncludeReceipts,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.reportOptMask),
            subtitle: Text(l.reportOptMaskHint),
            value: s.maskSerial,
            onChanged: _controller.setMaskSerial,
          ),
          const SizedBox(height: Space.sm),
          LabeledField(
            label: l.reportOptOwner,
            child: TextField(
              controller: _owner,
              maxLength: reportOwnerNameMaxLength,
              decoration: boxDecoration(context),
              onChanged: _controller.setOwnerName,
            ),
          ),
          const SizedBox(height: Space.md),
          Semantics(
            header: true,
            child: Text(
              l.reportPreviewTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: Space.sm),
          _Preview(
            state: s,
            onRetry: ref.read(reportExportProvider.notifier).retryPreview,
          ),
          if (s.missingFonts.isNotEmpty && _controller.canDownloadFonts) ...[
            const SizedBox(height: Space.sm),
            Text(
              l.reportFontPreviewNote(
                _fontNames(l, s.missingFonts),
                _fontsSize(s.missingFonts, l.localeName),
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: FilledButton.icon(
            style: primaryActionStyle,
            onPressed: s.itemCount == 0 || s.progress != null ? null : _export,
            icon: isFree ? const ProBadge() : null,
            iconAlignment: IconAlignment.end,
            label: Text(l.reportExportAction),
          ),
        ),
      ),
    );
  }
}

class _ScopePicker extends ConsumerWidget {
  const _ScopePicker({required this.state});

  final ReportExportState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final controller = ref.read(reportExportProvider.notifier);
    final labels = {
      ScopeKind.all: l.filterAll,
      ScopeKind.room: l.fieldRoom,
      ScopeKind.category: l.fieldCategory,
      ScopeKind.status: l.reportScopeStatus,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: Space.sm,
          children: [
            for (final kind in ScopeKind.values)
              ChoiceChip(
                label: Text(labels[kind]!),
                selected: state.scopeKind == kind,
                onSelected: (_) => controller.setScopeKind(kind),
              ),
          ],
        ),
        if (state.scopeKind == ScopeKind.room ||
            state.scopeKind == ScopeKind.category)
          _ClassifierDropdown(
            kind: state.scopeKind == ScopeKind.room
                ? ClassifierKind.room
                : ClassifierKind.category,
            selected: state.scopeId,
            onChanged: controller.setScopeId,
          ),
        if (state.scopeKind == ScopeKind.status)
          Padding(
            padding: const EdgeInsets.only(top: Space.sm),
            child: LabeledField(
              label: l.reportScopeStatus,
              mergeSemantics: false,
              child: DropdownButtonFormField<StatusFilter>(
                initialValue: state.status,
                items: [
                  DropdownMenuItem(
                    value: StatusFilter.active,
                    child: Text(l.overviewLegendActive),
                  ),
                  DropdownMenuItem(
                    value: StatusFilter.expiringSoon,
                    child: Text(l.statusExpiringSoon),
                  ),
                  DropdownMenuItem(
                    value: StatusFilter.expired,
                    child: Text(l.statusExpired),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) controller.setStatus(v);
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _ClassifierDropdown extends ConsumerWidget {
  const _ClassifierDropdown({
    required this.kind,
    required this.selected,
    required this.onChanged,
  });

  final ClassifierKind kind;
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final all = ref.watch(classifiersProvider((kind, true))).value ?? const [];
    return Padding(
      padding: const EdgeInsets.only(top: Space.sm),
      child: LabeledField(
        label: kind == ClassifierKind.room ? l.fieldRoom : l.fieldCategory,
        mergeSemantics: false,
        child: DropdownButtonFormField<String>(
          key: ValueKey(kind),
          initialValue: all.any((c) => c.id == selected) ? selected : null,
          hint: Text(l.reportScopePick),
          isExpanded: true,
          items: [
            for (final c in all)
              DropdownMenuItem(
                value: c.id,
                child: Text(classifierDisplayName(l, c)),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.state, required this.onRetry});

  final ReportExportState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget body;
    if (state.itemCount == 0 && !state.previewLoading) {
      body = Center(child: Text(l.reportPreviewEmpty));
    } else if (state.preview != null) {
      body = Stack(
        fit: StackFit.expand,
        children: [
          AnimatedOpacity(
            opacity: state.previewLoading ? 0.4 : 1,
            duration: motionDuration(context, Motion.base),
            child: AnimatedSwitcher(
              duration: motionDuration(context, Motion.base),
              child: Image.memory(
                state.preview!,
                key: ObjectKey(state.preview),
                fit: BoxFit.contain,
                gaplessPlayback: true,
              ),
            ),
          ),
          if (state.previewLoading)
            const Center(child: CircularProgressIndicator()),
        ],
      );
    } else if (state.previewFailed) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.reportPreviewFailed, textAlign: TextAlign.center),
              const SizedBox(height: Space.md),
              FilledButton.tonal(
                onPressed: onRetry,
                child: Text(l.actionRetry),
              ),
            ],
          ),
        ),
      );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }
    return Semantics(
      label: l.reportPreviewTitle,
      child: Card(
        margin: EdgeInsets.zero,
        color: theme.colorScheme.surfaceContainer,
        child: AspectRatio(aspectRatio: 210 / 297, child: body),
      ),
    );
  }
}

String _fontNames(AppLocalizations l, List<FontPack> packs) => packs
    .map(
      (p) => switch (p) {
        FontPack.jp => l.reportFontJapanese,
        FontPack.kr => l.reportFontKorean,
        FontPack.sc => l.reportFontChineseSimplified,
        FontPack.tc => l.reportFontChineseTraditional,
      },
    )
    .join(', ');

String _fontsSize(List<FontPack> packs, String locale) =>
    formatSize(fontBytes(packs), locale);

/// Closes with the download's result, or null when the user cancels it.
class _FontDownloadDialog extends ConsumerStatefulWidget {
  const _FontDownloadDialog(this.download);

  final Future<Result<void>> download;

  @override
  ConsumerState<_FontDownloadDialog> createState() =>
      _FontDownloadDialogState();
}

class _FontDownloadDialogState extends ConsumerState<_FontDownloadDialog> {
  @override
  void initState() {
    super.initState();
    widget.download.then((result) {
      if (mounted) Navigator.of(context).pop(result);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final progress = ref.watch(reportExportProvider).fontProgress ?? 0;
    return PopScope(
      onPopInvokedWithResult: (_, _) =>
          ref.read(reportExportProvider.notifier).cancelFontDownload(),
      child: AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.reportFontDownloading((progress * 100).floor())),
            const SizedBox(height: Space.md),
            LinearProgressIndicator(value: progress),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.actionCancel),
          ),
        ],
      ),
    );
  }
}

class _ProgressDialog extends ConsumerWidget {
  const _ProgressDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final progress = ref.watch(reportExportProvider).progress;
    final total = progress?.total ?? 0;
    final done = progress?.done ?? 0;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(reportExportProvider.notifier).cancelExport();
      },
      child: AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.reportGenerating(done, total)),
            const SizedBox(height: Space.md),
            LinearProgressIndicator(value: total == 0 ? null : done / total),
          ],
        ),
        actions: [
          TextButton(
            onPressed: ref.read(reportExportProvider.notifier).cancelExport,
            child: Text(l.actionCancel),
          ),
        ],
      ),
    );
  }
}
