import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/clipboard/sensitive_clipboard.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/destructive.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/pro_badge.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/domain/attachment_picker.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../../attachments/providers.dart';
import '../../entitlements/providers.dart';
import '../../items/application/home_query.dart';
import '../../items/domain/coverage.dart';
import '../../items/domain/item.dart';
import '../../items/presentation/coverage_text.dart';
import '../../items/presentation/item_add_file.dart';
import '../../items/presentation/item_detail_widgets.dart';
import '../../items/providers.dart';
import '../../reminders/providers.dart';
import '../../scan/presentation/capture_source.dart';
import '../../scan/providers.dart';
import '../../service_history/domain/claim.dart';
import '../../service_history/providers.dart';
import '../../support_directory/domain/support_directory.dart';
import '../../support_directory/providers.dart';
import '../../warranty/domain/remaining_time.dart';
import '../../warranty/domain/warranty_status.dart';
import '../../warranty/presentation/remaining_text.dart';
import '../application/claim_controller.dart';
import '../domain/claim_cover.dart';
import '../providers.dart';
import 'claim_text.dart';

/// What to do when an item breaks: is it covered, are the papers there, who
/// to contact, and a record of the claim (design section 6.16).
class ClaimPage extends ConsumerStatefulWidget {
  const ClaimPage({
    super.key,
    required this.itemId,
    this.claimId,
    this.prefill,
  });

  final String itemId;

  /// A claim to show, usually a closed one. Null shows the item's open claim,
  /// or an empty one to start.
  final String? claimId;

  /// Fault text to start a new claim with, from the check-up.
  final String? prefill;

  @override
  ConsumerState<ClaimPage> createState() => _ClaimPageState();
}

class _ClaimPageState extends ConsumerState<ClaimPage> {
  final _description = TextEditingController();
  final _reference = TextEditingController();
  DateTime? _date;
  DateTime? _remindOn;
  bool _remind = true;
  bool _seeded = false;
  bool _touched = false;
  bool _busy = false;
  int _addingPhotos = 0;

  /// The fault text as stored, to tell an edit from what is saved.
  String _stored = '';

  @override
  void dispose() {
    _description.dispose();
    _reference.dispose();
    super.dispose();
  }

  Claim? _shown(List<Claim> claims) => widget.claimId == null
      ? openClaimOf(claims)
      : claims.where((c) => c.id == widget.claimId).firstOrNull;

  void _seed(Claim? claim) {
    if (_seeded) return;
    _seeded = true;
    _stored = claim?.description ?? '';
    _description.text = claim?.description ?? widget.prefill ?? '';
    _reference.text = claim?.reference ?? '';
    final today = ref.read(todayProvider);
    _date = claim?.status == ClaimStatus.submitted ? claim!.date : today;
    _remindOn = today.add(const Duration(days: claimFollowUpDays));
  }

  bool get _unsaved => _description.text.trim() != _stored;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final watched = ref.watch(watchedItemProvider(widget.itemId));
    final claims = ref.watch(itemClaimsProvider(widget.itemId));
    final item = watched.value;
    final list = claims.value;
    final Widget body;
    Claim? claim;
    if (watched.hasError || claims.hasError) {
      body = ErrorState(
        onRetry: () {
          ref.invalidate(watchedItemProvider(widget.itemId));
          ref.invalidate(itemClaimsProvider(widget.itemId));
        },
      );
    } else if (!watched.hasValue || list == null) {
      body = const DelayedProgress();
    } else {
      claim = _shown(list);
      if (item == null || (widget.claimId != null && claim == null)) {
        body = DeadEndState(message: l.loadErrNotFound);
      } else {
        _seed(claim);
        body = _list(l, item, claim);
      }
    }
    final shown = claim;
    return PopScope(
      // Typed text is saved on the way out, never thrown away.
      canPop: !(_touched && _unsaved),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final router = GoRouter.of(context);
        if (await _saveDescription(shown) == null || !mounted) return;
        router.canPop() ? router.pop() : router.go('/item/${widget.itemId}');
      },
      child: Scaffold(
        appBar: AppBar(
          actions: [
            if (shown != null)
              AppIconButton(
                label: l.claimDelete,
                icon: AppIcons.trash,
                onPressed: () => _delete(shown),
              ),
            const SizedBox(width: Space.xs),
          ],
        ),
        body: body,
      ),
    );
  }

  Widget _list(AppLocalizations l, Item item, Claim? claim) {
    final theme = Theme.of(context);
    const gap = SizedBox(height: Space.lg);
    final open = claim == null || claim.isOpen;
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        Semantics(
          header: true,
          child: Text(l.claimTitle, style: theme.textTheme.titleLarge),
        ),
        const SizedBox(height: Space.xs),
        Text(item.name, style: theme.textTheme.bodyLarge),
        gap,
        _CoverCard(item: item),
        gap,
        _PapersCard(item: item),
        gap,
        _ContactCard(item: item, beforeLeaving: () => _saveDescription(claim)),
        gap,
        _faultCard(l, claim, open),
        if (claim != null) ...[
          gap,
          open ? _recordCard(l, claim) : _ClosedCard(claim: claim),
          gap,
          OutlinedButton.icon(
            style: primaryActionStyle,
            onPressed: _busy ? null : () => _exportPack(claim),
            icon: ref.watch(entitlementProvider) == Entitlement.free
                ? const ProBadge()
                : const Icon(AppIcons.filePdf, size: 20),
            iconAlignment: IconAlignment.end,
            label: Text(l.claimPackAction),
          ),
        ],
      ],
    );
  }

  /// The claim file is a Pro feature, like the insurance PDF.
  Future<void> _exportPack(Claim claim) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final saved = await _saveDescription(claim);
    if (saved == null || !mounted) return;
    final GateResult gate;
    try {
      gate = await ref.read(featureGateProvider)(const PdfReport());
    } on Object {
      showAppSnackBar(messenger, l.errGeneric);
      return;
    }
    if (!mounted) return;
    if (gate is Blocked && !await openPaywall(context, gate.reason)) return;
    if (!mounted) return;
    router.push('/item/${widget.itemId}/claim-pack/${saved.id}');
  }

  Widget _faultCard(AppLocalizations l, Claim? claim, bool open) {
    final theme = Theme.of(context);
    final photos = claim == null
        ? const <Attachment>[]
        : ref.watch(eventAttachmentsProvider(claim.id)).value ??
              const <Attachment>[];
    final canAdd = open && photos.length + _addingPhotos < maxFaultPhotos;
    return FormCard(
      title: l.claimFaultTitle,
      icon: AppIcons.warning,
      children: [
        if (open)
          TextField(
            controller: _description,
            minLines: 3,
            maxLines: 8,
            maxLength: claimDescriptionMax,
            textCapitalization: TextCapitalization.sentences,
            decoration: boxDecoration(context)
                .copyWith(hintText: l.claimFaultHint, counterText: ''),
            onChanged: (_) => setState(() => _touched = true),
          )
        else if (claim!.description.isNotEmpty)
          Text(claim.description, style: theme.textTheme.bodyLarge),
        if (open || photos.isNotEmpty)
          Text(
            l.claimFaultPhotos(photos.length, maxFaultPhotos),
            style: theme.textTheme.labelLarge,
          ),
        if (photos.isNotEmpty || _addingPhotos > 0 || canAdd)
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: Space.sm,
            crossAxisSpacing: Space.sm,
            children: [
              for (final a in photos) AttachmentGridTile(attachment: a),
              for (var i = 0; i < _addingPhotos; i++) const AddingTile(),
              if (canAdd)
                AddFileTile(
                  label: l.claimAddPhoto,
                  onTap: () => _addPhoto(claim),
                ),
            ],
          ),
        if (open)
          FilledButton.tonal(
            onPressed: _busy || !_unsaved
                ? null
                : () => _saveDescription(claim),
            child: Text(l.actionSave),
          ),
      ],
    );
  }

  Widget _recordCard(AppLocalizations l, Claim claim) {
    final locale = Localizations.localeOf(context).languageCode;
    final today = ref.watch(todayProvider);
    final draft = claim.status == ClaimStatus.draft;
    final offersReminder = claim.followUpReminderId == null;
    return FormCard(
      title: l.claimRecordTitle,
      icon: AppIcons.listChecks,
      hint: claimStatusText(l, claim.status),
      children: [
        DateField(
          label: l.claimFieldDate,
          value: _date,
          locale: locale,
          lastDate: today,
          clearTooltip: l.clearDate,
          onChanged: (d) => setState(() => _date = d ?? today),
        ),
        LabeledField(
          label: l.claimFieldReference,
          child: TextField(
            controller: _reference,
            maxLength: claimReferenceMax,
            decoration: boxDecoration(context).copyWith(counterText: ''),
          ),
        ),
        if (offersReminder) ...[
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.claimFollowUp),
            value: _remind,
            onChanged: (v) => setState(() => _remind = v),
          ),
          if (_remind)
            DateField(
              label: l.claimFollowUpDate,
              value: _remindOn,
              locale: locale,
              firstDate: today,
              clearTooltip: l.clearDate,
              onChanged: (d) => setState(
                () => _remindOn =
                    d ?? today.add(const Duration(days: claimFollowUpDays)),
              ),
            ),
        ],
        FilledButton(
          onPressed: _busy ? null : () => _submit(claim),
          child: Text(draft ? l.claimMarkSent : l.actionSave),
        ),
        if (!draft)
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () => _close(claim, ClaimStatus.resolved),
                  child: Text(l.claimStatusResolved),
                ),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () => _close(claim, ClaimStatus.rejected),
                  child: Text(l.claimStatusRejected),
                ),
              ),
            ],
          ),
      ],
    );
  }

  /// Stores the fault text, starting the draft when there is none. Returns
  /// the claim, or null when there is none: nothing was typed, or it could
  /// not be saved. [always] starts the draft even without text.
  Future<Claim?> _saveDescription(Claim? claim, {bool always = false}) async {
    if (claim != null && (!claim.isOpen || !_unsaved)) return claim;
    if (claim == null && !always && _description.text.trim().isEmpty) {
      return null;
    }
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final text = _description.text;
    setState(() => _busy = true);
    final Result<Claim> saved;
    try {
      saved = await ref
          .read(claimControllerProvider)
          .saveDescription(
            claim: claim,
            itemId: widget.itemId,
            description: text,
          );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (saved is! Ok<Claim>) {
      showAppSnackBar(messenger, l.errGeneric);
      return null;
    }
    final stored = saved.value;
    if (mounted) setState(() => _stored = stored.description);
    return stored;
  }

  Future<void> _submit(Claim claim) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final today = ref.read(todayProvider);
    final remindOn = _remindOn;
    final current = await _saveDescription(claim);
    if (current == null || !mounted) return;
    setState(() => _busy = true);
    final Result<Claim> sent;
    try {
      sent = await ref
          .read(claimControllerProvider)
          .submit(
            current,
            date: _date ?? today,
            reference: _reference.text,
            followUp: _remind && remindOn != null
                ? FollowUp(
                    title: l.claimFollowUpTitle,
                    day: remindOn,
                    timeOfDay: ref.read(reminderSettingsProvider).timeOfDay,
                  )
                : null,
          );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    showAppSnackBar(messenger, sent is Ok<Claim> ? l.claimSaved : l.errGeneric);
  }

  Future<void> _close(Claim claim, ClaimStatus outcome) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final controller = ref.read(claimControllerProvider);
    setState(() => _busy = true);
    final Result<ClaimUndo> closed;
    try {
      closed = await controller.close(claim, outcome);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (closed is! Ok<ClaimUndo>) {
      showAppSnackBar(messenger, l.errGeneric);
      return;
    }
    final undo = closed.value;
    showAppSnackBar(
      messenger,
      l.claimClosedSnack,
      action: SnackBarAction(
        label: l.actionUndo,
        onPressed: () => controller.undoClose(undo),
      ),
    );
    if (!mounted) return;
    setState(() => _touched = false);
    // A claim that was honoured usually ended in a repair worth keeping.
    final record =
        outcome == ClaimStatus.resolved &&
        await showDialog<bool>(
              context: context,
              builder: (dialog) => AlertDialog(
                title: Text(l.claimRecordRepairTitle),
                content: Text(l.claimRecordRepairBody),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialog, false),
                    child: Text(l.claimRecordRepairSkip),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(dialog, true),
                    child: Text(l.repairAdd),
                  ),
                ],
              ),
            ) ==
            true;
    if (!mounted) return;
    if (record) {
      router.pushReplacement('/item/${widget.itemId}/service/repair');
    } else {
      router.canPop() ? router.pop() : router.go('/item/${widget.itemId}');
    }
  }

  Future<void> _delete(Claim claim) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.claimDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l.actionCancel),
          ),
          FilledButton(
            style: destructiveButtonStyle(Theme.of(dialog).colorScheme),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    if (await ref.read(claimControllerProvider).delete(claim) is Err) {
      showAppSnackBar(messenger, l.errGeneric);
      return;
    }
    if (!mounted) return;
    setState(() => _touched = false);
    router.canPop() ? router.pop() : router.go('/item/${widget.itemId}');
  }

  // shortcut: a camera photo is lost if Android kills the app while the
  // camera is open; reuse PendingCaptureStore here if users report it.
  Future<void> _addPhoto(Claim? claim) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final chosen = await showAppSheet<PickSource>(
      context: context,
      title: l.claimAddPhoto,
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (icon, text, source) in [
            (AppIcons.camera, l.attachSourceCamera, PickSource.camera),
            (AppIcons.image, l.attachSourceGallery, PickSource.gallery),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(text),
              onTap: () => Navigator.pop(sheet, source),
            ),
        ],
      ),
    );
    if (chosen == null || !mounted) return;
    final source = await resolveAttachmentSource(
      context,
      ref.read(cameraPermissionGateProvider),
      chosen,
    );
    if (source == null || !mounted) return;
    final controller = ref.read(claimControllerProvider);
    setState(() => _addingPhotos++);
    try {
      final picked = await ref.read(attachmentPickerProvider).pick(source);
      final input = switch (picked) {
        Ok(:final value) => value,
        Err(:final failure) => throw _PhotoFailure(failure),
      };
      if (input == null || !mounted) return;
      // The photo needs a claim to belong to.
      final owner = await _saveDescription(claim, always: true);
      if (owner == null) return;
      final added = await controller.addPhoto(
        owner,
        bytes: input.bytes,
        fileName: input.name,
        source: input.source,
      );
      if (added case Err(:final failure)) throw _PhotoFailure(failure);
    } on _PhotoFailure catch (e) {
      showAppSnackBar(messenger, attachmentErrorText(l, e.failure));
    } finally {
      if (mounted) setState(() => _addingPhotos--);
    }
  }
}

class _PhotoFailure implements Exception {
  const _PhotoFailure(this.failure);

  final AppFailure failure;
}

class _CoverCard extends ConsumerWidget {
  const _CoverCard({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final today = ref.watch(todayProvider);
    final extended = activeCoverageOf(
      item,
      CoverageKind.extendedWarranty,
      today,
    );
    final layer = ownWarrantyCovers(item, today)
        ? l.claimCoverOwn
        : extended == null
        ? null
        : coverageTitle(l, extended);
    final returnWindow = activeCoverageOf(
      item,
      CoverageKind.returnWindow,
      today,
    );
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return FormCard(
      title: l.claimCoverTitle,
      icon: layer == null ? AppIcons.shieldSlash : AppIcons.shieldCheck,
      children: [
        Text(
          remainingText(
            l,
            remainingTimeOf(warrantyInfoOf(item.coverageEnd, today)),
          ),
          style: theme.textTheme.bodyLarge,
        ),
        if (layer != null) Text(layer, style: muted),
        if (returnWindow != null)
          Text(
            l.claimReturnOpen(formatDate(returnWindow.end, locale)),
            style: muted,
          ),
      ],
    );
  }
}

class _PapersCard extends ConsumerWidget {
  const _PapersCard({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final files =
        ref.watch(itemAttachmentsProvider(item.id)).value ??
        const <Attachment>[];
    Attachment? first(AttachmentKind kind) =>
        files.where((a) => a.kind == kind).firstOrNull;
    Widget file(AttachmentKind kind) {
      final found = first(kind);
      return _PaperRow(
        label: attachmentKindLabel(l, kind),
        have: found != null,
        onTap: found == null
            ? () => addItemFile(context, ref, item.id, kind)
            : () => context.push('/attachment/${found.id}'),
      );
    }

    final hasSerial = item.serial?.isNotEmpty ?? false;
    return FormCard(
      title: l.claimPapersTitle,
      icon: AppIcons.fileText,
      children: [
        file(AttachmentKind.receipt),
        file(AttachmentKind.warrantyCard),
        _PaperRow(
          label: l.fieldSerial,
          have: hasSerial,
          onTap: hasSerial
              ? null
              : () => context.push('/item/${item.id}/edit?focus=serial'),
        ),
      ],
    );
  }
}

/// Icon and words, never color alone, say whether the paper is there.
class _PaperRow extends StatelessWidget {
  const _PaperRow({required this.label, required this.have, this.onTap});

  final String label;
  final bool have;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        have ? AppIcons.checkCircle : AppIcons.warningCircle,
        color: have ? scheme.primary : scheme.error,
      ),
      title: Text(label),
      subtitle: Text(have ? l.claimPaperHave : l.claimPaperMissing),
      trailing: onTap == null
          ? null
          : Icon(have ? AppIcons.caretRight : AppIcons.plus),
      onTap: onTap,
    );
  }
}

class _ContactCard extends ConsumerWidget {
  const _ContactCard({required this.item, required this.beforeLeaving});

  final Item item;

  /// Saves what was typed: a call can end with the app closed.
  final Future<void> Function() beforeLeaving;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final brand = item.brand?.trim() ?? '';
    final support = ref.watch(supportEnabledProvider) && brand.isNotEmpty;
    final contact = support
        ? ref.watch(cachedSupportContactProvider(brand)).value
        : null;
    final hotline = contact?.phones.firstOrNull;
    final email = contact?.email;
    final lookup = contact?.warrantyCheckUrl;
    final serial = item.serial?.trim() ?? '';
    final retailer = item.retailer?.trim() ?? '';
    final messenger = ScaffoldMessenger.of(context);
    Future<void> launch(Uri uri) async {
      await beforeLeaving();
      if (!await ref.read(urlLauncherProvider)(uri)) {
        showAppSnackBar(messenger, l.errGeneric);
      }
    }

    return FormCard(
      title: l.claimContactTitle,
      icon: AppIcons.phone,
      children: [
        if (hotline != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(AppIcons.phone),
            title: Text(l.supportCallNumber(hotline)),
            onTap: () => launch(telUri(hotline)),
          ),
        if (email != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(AppIcons.envelopeSimple),
            title: Text(l.supportEmailAction),
            subtitle: Text(email),
            onTap: () => launch(Uri(scheme: 'mailto', path: email)),
          ),
        if (lookup != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(AppIcons.magnifyingGlass),
            title: Text(l.claimLookup),
            subtitle: serial.isEmpty ? null : Text(l.claimLookupHint),
            trailing: const Icon(AppIcons.arrowSquareOut),
            // The maker's page asks for the serial first.
            onTap: () async {
              if (serial.isNotEmpty) await copySensitive(serial);
              await launch(lookup);
            },
          ),
        if (support)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(AppIcons.headset),
            title: Text(l.supportTitle),
            trailing: const Icon(AppIcons.caretRight),
            onTap: () => context.push('/item/${item.id}/support'),
          ),
        if (hotline == null && email == null) ...[
          if (retailer.isNotEmpty) Text(l.claimContactSeller(retailer)),
          Text(l.checkupContactSeller),
        ],
      ],
    );
  }
}

class _ClosedCard extends StatelessWidget {
  const _ClosedCard({required this.claim});

  final Claim claim;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final reference = claim.reference;
    return FormCard(
      title: l.claimRecordTitle,
      icon: AppIcons.listChecks,
      children: [
        DetailInfoRow(
          label: l.claimFieldStatus,
          value: claimStatusText(l, claim.status),
        ),
        DetailInfoRow(
          label: l.claimFieldDate,
          value: formatDate(claim.date, locale),
        ),
        if (reference != null)
          DetailInfoRow(label: l.claimFieldReference, value: reference),
      ],
    );
  }
}
