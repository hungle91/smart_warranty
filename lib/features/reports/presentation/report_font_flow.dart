import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../backup/presentation/backup_widgets.dart' show formatSize;
import '../application/font_download.dart';
import '../domain/cjk_fonts.dart';

String reportFontNames(AppLocalizations l, List<FontPack> packs) => packs
    .map(
      (p) => switch (p) {
        FontPack.jp => l.reportFontJapanese,
        FontPack.kr => l.reportFontKorean,
        FontPack.sc => l.reportFontChineseSimplified,
        FontPack.tc => l.reportFontChineseTraditional,
      },
    )
    .join(', ');

String reportFontsSize(List<FontPack> packs, String locale) =>
    formatSize(fontBytes(packs), locale);

/// Fetches the CJK fonts a PDF lacks, after asking. [download] defaults to
/// the shared downloader. False when the user gave up on the export; true
/// also when they chose to go on without the fonts.
Future<bool> ensureReportFonts(
  BuildContext context,
  WidgetRef ref,
  List<FontPack> missing, {
  Future<Result<void>> Function(List<FontPack> packs)? download,
}) async {
  if (missing.isEmpty) return true;
  final l = AppLocalizations.of(context);
  final fonts = ref.read(fontDownloadProvider.notifier);
  if (fonts.canDownload) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.reportFontNeededTitle),
        content: Text(
          l.reportFontNeededBody(
            reportFontNames(l, missing),
            reportFontsSize(missing, l.localeName),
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
    if (confirmed != true || !context.mounted) return false;
    final running = (download ?? fonts.download)(missing);
    final result = await showDialog<Result<void>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _FontDownloadDialog(running),
    );
    if (result == null || !context.mounted) return false;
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
    final progress = ref.watch(fontDownloadProvider) ?? 0;
    return PopScope(
      onPopInvokedWithResult: (_, _) =>
          ref.read(fontDownloadProvider.notifier).cancel(),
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
