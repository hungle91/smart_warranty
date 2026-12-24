import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/locale_resolver.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/providers.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../entitlements/providers.dart';
import '../../items/domain/item.dart';
import '../../items/providers.dart';
import '../../reports/application/font_download.dart';
import '../../reports/application/report_export_controller.dart'
    show reportOwnerNameKey;
import '../../reports/domain/cjk_fonts.dart';
import '../../reports/presentation/report_font_flow.dart';
import '../../service_history/providers.dart';
import '../application/claim_pack_exporter.dart';
import '../application/claim_pack_strings.dart';
import '../domain/claim_pack.dart';
import '../providers.dart';

enum _Stage { loading, ready, failed, notFound }

/// The claim file before it leaves the app: page 1, what is inside, and a
/// warning, then Share or Save (design section 6.16). Pro only.
class ClaimPackPage extends ConsumerStatefulWidget {
  const ClaimPackPage({super.key, required this.itemId, required this.claimId});

  final String itemId;
  final String claimId;

  @override
  ConsumerState<ClaimPackPage> createState() => _ClaimPackPageState();
}

class _ClaimPackPageState extends ConsumerState<ClaimPackPage> {
  var _stage = _Stage.loading;
  ClaimPack? _pack;
  var _started = false;
  var _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    Future.microtask(_start);
  }

  void _leave() {
    if (!mounted) return;
    final router = GoRouter.of(context);
    router.canPop() ? router.pop() : router.go('/item/${widget.itemId}');
  }

  Future<void> _start() async {
    if (!mounted) return;
    setState(() => _stage = _Stage.loading);
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final app = Localizations.localeOf(context);
    final Result<ClaimPack> built;
    try {
      // Reached by a link, the page still stops Free at the paywall.
      final gate = await ref.read(featureGateProvider)(const PdfReport());
      if (!mounted) return;
      if (gate is Blocked && !await openPaywall(context, gate.reason)) {
        return _leave();
      }
      final found = await ref.read(itemRepositoryProvider).get(widget.itemId);
      final claim = await ref
          .read(claimRepositoryProvider)
          .find(widget.claimId);
      if (!mounted) return;
      if (found is! Ok<Item> ||
          found.value.deletedAt != null ||
          claim == null ||
          claim.itemId != widget.itemId) {
        return setState(() => _stage = _Stage.notFound);
      }
      final item = found.value;
      String? owner;
      try {
        owner = await ref.read(settingsStoreProvider).read(reportOwnerNameKey);
      } on Object {
        // The file just has no owner line.
      }

      // Labels of a CJK language are used once its font is on the device;
      // hi and ar always get English labels (see `pdfLocale`).
      final pdf = pdfLocale(app);
      final cjkLabels = labelFontOf('$app') != null;
      final fonts = ref.read(fontDownloadProvider.notifier);
      final wanted = cjkFontsFor(
        claimPackTexts(item, claim, owner),
        cjkLabels ? '$app' : '$pdf',
      );
      var plan = await fonts.split(wanted);
      if (!mounted) return;
      if (plan.missing.isNotEmpty) {
        if (!await ensureReportFonts(context, ref, plan.missing)) {
          return _leave();
        }
        plan = await fonts.split(wanted);
      }
      final ownLabels = cjkLabels && plan.have.contains(labelFontOf('$app'));
      final labels = ownLabels ? app : pdf;
      built = await ref
          .read(claimPackExporterProvider)
          .build(
            item,
            claim,
            ClaimPackOptions(
              today: ref.read(clockProvider)(),
              locale: '$labels',
              ownerName: owner,
              cjkFonts: plan.have,
            ),
            claimPackStringsOf(lookupAppLocalizations(labels)),
          );
    } on Object {
      if (mounted) setState(() => _stage = _Stage.failed);
      return;
    }
    if (!mounted) return;
    switch (built) {
      case Ok(:final value):
        setState(() {
          _pack = value;
          _stage = _Stage.ready;
        });
        if (value.skippedImages > 0) {
          showAppSnackBar(messenger, l.reportSkippedSnack(value.skippedImages));
        }
      case Err():
        setState(() => _stage = _Stage.failed);
    }
  }

  Future<void> _send(
    Future<Result<Object?>> Function(ClaimPack pack) send,
  ) async {
    final pack = _pack;
    if (pack == null || _busy) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final Result<Object?> result;
    try {
      result = await send(pack);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    switch (result) {
      case Ok(value: true):
        showAppSnackBar(messenger, l.claimSaved);
      case Ok():
        break;
      case Err(failure: StorageFullFailure()):
        showAppSnackBar(messenger, l.attachErrStorageFull);
      case Err():
        showAppSnackBar(messenger, l.reportExportFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pack = _pack;
    final exporter = ref.read(claimPackExporterProvider);
    final ready = _stage == _Stage.ready && pack != null;
    return Scaffold(
      appBar: AppBar(title: Text(l.claimPackTitle)),
      body: _stage == _Stage.notFound
          ? DeadEndState(message: l.loadErrNotFound)
          : ListView(
              padding: const EdgeInsets.all(Space.lg),
              children: [
                _Preview(stage: _stage, png: pack?.preview, onRetry: _start),
                const SizedBox(height: Space.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ExcludeSemantics(child: Icon(AppIcons.warning)),
                    const SizedBox(width: Space.md),
                    Expanded(child: Text(l.claimPackWarning)),
                  ],
                ),
                if (ready) ...[
                  const SizedBox(height: Space.md),
                  for (final (label, have) in [
                    (l.fieldSerial, pack.hasSerial),
                    (l.kindReceipt, pack.receipts > 0),
                    (l.kindWarrantyCard, pack.warrantyCards > 0),
                    (l.kindFaultPhoto, pack.faultPhotos > 0),
                  ])
                    _Included(label: label, have: have),
                ],
              ],
            ),
      bottomNavigationBar: _stage == _Stage.notFound
          ? null
          : PrimaryBar(
              docked: true,
              even: true,
              label: l.viewerActionShare,
              saving: _busy,
              onPressed: ready ? () => _send(exporter.shareFile) : null,
              secondaryLabel: l.claimPackSave,
              secondaryIcon: AppIcons.downloadSimple,
              onSecondary: ready && !_busy
                  ? () => _send(exporter.saveFile)
                  : null,
            ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({
    required this.stage,
    required this.png,
    required this.onRetry,
  });

  final _Stage stage;
  final Uint8List? png;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final png = this.png;
    final Widget body = switch (stage) {
      _Stage.loading => const Center(child: CircularProgressIndicator()),
      _Stage.ready when png != null => Image.memory(png, fit: BoxFit.contain),
      _ => Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                stage == _Stage.ready
                    ? l.reportPreviewFailed
                    : l.reportExportFailed,
                textAlign: TextAlign.center,
              ),
              if (stage != _Stage.ready) ...[
                const SizedBox(height: Space.md),
                FilledButton.tonal(
                  onPressed: onRetry,
                  child: Text(l.actionRetry),
                ),
              ],
            ],
          ),
        ),
      ),
    };
    return Semantics(
      label: l.reportPreviewTitle,
      child: Card(
        margin: EdgeInsets.zero,
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: AspectRatio(aspectRatio: 210 / 297, child: body),
      ),
    );
  }
}

/// Icon and words, never color alone, say whether it is in the file.
class _Included extends StatelessWidget {
  const _Included({required this.label, required this.have});

  final String label;
  final bool have;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(
        have ? AppIcons.checkCircle : AppIcons.minusCircle,
        color: have ? scheme.primary : scheme.onSurfaceVariant,
      ),
      title: Text(label),
      trailing: Text(have ? l.claimPaperHave : l.claimPaperMissing),
    );
  }
}
