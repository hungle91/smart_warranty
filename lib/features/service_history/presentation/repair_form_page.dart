import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/default_currency.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/destructive.dart';
import '../../../core/widgets/discard_dialog.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/domain/attachment_picker.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../../attachments/providers.dart';
import '../../items/application/home_query.dart';
import '../../items/domain/dates.dart';
import '../../items/domain/item.dart';
import '../../items/domain/money.dart';
import '../../items/presentation/item_detail_widgets.dart';
import '../../items/providers.dart';
import '../../scan/presentation/capture_source.dart';
import '../../scan/providers.dart';
import '../../entitlements/providers.dart';
import '../../reports/domain/ownership.dart';
import '../../reports/presentation/repair_share_notice.dart';
import '../domain/repair.dart';
import '../providers.dart';

const _warrantyMonthChips = [1, 3, 6, 12];

/// Records one repair of an item: a day and a line of text, with the place,
/// the cost, the repair's own warranty and its bills as extras (design
/// section 6.17).
class RepairFormPage extends ConsumerStatefulWidget {
  const RepairFormPage({
    super.key,
    required this.itemId,
    this.repairId,
    this.date,
  });

  final String itemId;

  /// Null starts a new repair.
  final String? repairId;

  /// The day a new repair starts with; today when null.
  final DateTime? date;

  @override
  ConsumerState<RepairFormPage> createState() => _RepairFormPageState();
}

class _RepairFormPageState extends ConsumerState<RepairFormPage> {
  final _description = TextEditingController();
  final _provider = TextEditingController();
  final _cost = TextEditingController();
  final _descriptionKey = GlobalKey();
  final _descriptionFocus = FocusNode();
  late DateTime _date;
  DateTime? _warrantyEnd;
  String _currency = '';
  bool _details = false;
  bool _seeded = false;
  bool _touched = false;
  bool _submitted = false;
  bool _busy = false;
  int _addingBills = 0;

  /// The repair as stored. A new one is stored by Save, or by its first bill.
  Repair? _stored;

  String get _locale => Localizations.localeOf(context).languageCode;

  @override
  void dispose() {
    _description.dispose();
    _provider.dispose();
    _cost.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  void _seed(Item item, Repair? repair) {
    if (_seeded) return;
    _seeded = true;
    _stored = repair;
    final today = ref.read(todayProvider);
    final start = widget.date;
    _date =
        repair?.date ?? (start == null || start.isAfter(today) ? today : start);
    _description.text = repair?.description ?? '';
    _provider.text = repair?.provider ?? '';
    _warrantyEnd = repair?.warrantyEnd;
    final cost = repair?.cost;
    _currency =
        cost?.currency ??
        item.price?.currency ??
        ref.read(defaultCurrencyProvider);
    if (cost != null) {
      _cost.text = formatMinor(cost.minor, cost.currency, _locale);
    }
    _details = repair?.provider != null || cost != null || _warrantyEnd != null;
  }

  bool get _costInvalid =>
      _cost.text.trim().isNotEmpty &&
      (parseMinor(_cost.text, _currency, _locale) ?? -1) < 0;

  bool get _warrantyInvalid => _warrantyEnd?.isBefore(_date) ?? false;

  void _edited(VoidCallback change) => setState(() {
    change();
    _touched = true;
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final watched = ref.watch(watchedItemProvider(widget.itemId));
    final repairs = ref.watch(itemRepairsProvider(widget.itemId));
    final item = watched.value;
    final list = repairs.value;
    final Widget body;
    var ready = false;
    if (watched.hasError || repairs.hasError) {
      body = ErrorState(
        onRetry: () {
          ref.invalidate(watchedItemProvider(widget.itemId));
          ref.invalidate(itemRepairsProvider(widget.itemId));
        },
      );
    } else if (!watched.hasValue || list == null) {
      body = const DelayedProgress();
    } else {
      final id = widget.repairId;
      final repair = id == null
          ? null
          : list.where((r) => r.id == id).firstOrNull;
      // A repair deleted from this page is gone from the list before the
      // page is.
      if (item == null || (id != null && repair == null && !_seeded)) {
        body = DeadEndState(message: l.loadErrNotFound);
      } else {
        _seed(item, repair);
        ready = true;
        body = _form(l, item, list);
      }
    }
    final stored = _stored;
    return PopScope(
      canPop: !_touched,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (!await confirmDiscard(context, title: l.discardTitle)) return;
        if (!mounted) return;
        setState(() => _touched = false);
        _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          actions: [
            if (ready && stored != null)
              AppIconButton(
                label: l.repairDelete,
                icon: AppIcons.trash,
                onPressed: _busy ? null : () => _delete(stored),
              ),
            const SizedBox(width: Space.xs),
          ],
        ),
        body: body,
        bottomNavigationBar: ready
            ? PrimaryBar(
                docked: true,
                label: l.actionSave,
                saving: _busy,
                onPressed: _busy ? null : () => _save(),
              )
            : null,
      ),
    );
  }

  /// "Repair or replace?", counting the cost being typed.
  int? _repairWarning(Item item, List<Repair> repairs) {
    if (!ref.watch(ownershipAllowedProvider)) return null;
    final typed = parseMinor(_cost.text, _currency, _locale);
    if (typed == null || typed < 0) return null;
    return repairWarning(item.price, [
      for (final r in repairs)
        if (r.id != _stored?.id) ?r.cost,
      Money(typed, _currency),
    ]);
  }

  Widget _form(AppLocalizations l, Item item, List<Repair> repairs) {
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    const gap = SizedBox(height: Space.lg);
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        Semantics(
          header: true,
          child: Text(l.repairTitle, style: theme.textTheme.titleLarge),
        ),
        gap,
        FormCard(
          title: l.repairTitle,
          icon: AppIcons.wrench,
          children: [
            DateField(
              label: l.repairFieldDate,
              value: _date,
              locale: _locale,
              lastDate: today,
              clearTooltip: l.clearDate,
              onChanged: (d) => _edited(() => _date = d ?? today),
            ),
            LabeledField(
              key: _descriptionKey,
              label: l.repairFieldDescription,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _description,
                    focusNode: _descriptionFocus,
                    minLines: 1,
                    maxLines: 6,
                    maxLength: repairDescriptionMax,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: boxDecoration(context).copyWith(
                      hintText: l.repairDescriptionHint,
                      counterText: '',
                    ),
                    onChanged: (_) => _edited(() {}),
                  ),
                  if (_submitted && _description.text.trim().isEmpty) ...[
                    const SizedBox(height: Space.xs),
                    fieldError(context, l.repairErrDescription),
                  ],
                ],
              ),
            ),
            if (!_details)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => setState(() => _details = true),
                  icon: const Icon(AppIcons.plus),
                  label: Text(l.repairMoreDetails),
                ),
              ),
          ],
        ),
        if (_details) ...[
          gap,
          FormCard(
            title: l.repairMoreDetails,
            icon: AppIcons.fileText,
            children: [
              LabeledField(
                label: l.repairFieldProvider,
                child: TextField(
                  controller: _provider,
                  maxLength: repairProviderMax,
                  textCapitalization: TextCapitalization.words,
                  decoration: boxDecoration(context).copyWith(counterText: ''),
                  onChanged: (_) => _edited(() {}),
                ),
              ),
              MoneyField(
                controller: _cost,
                label: l.repairFieldCost,
                currency: _currency,
                error: _costInvalid
                    ? fieldError(context, l.errPriceInvalid)
                    : null,
                onChanged: (_) => _edited(() {}),
                onBlur: _blurCost,
                onCurrencyChanged: (c) {
                  _edited(() => _currency = c);
                  _blurCost();
                },
              ),
              if (_repairWarning(item, repairs) case final share?)
                RepairShareNotice(share),
              DateField(
                label: l.repairFieldWarrantyEnd,
                value: _warrantyEnd,
                locale: _locale,
                firstDate: _date,
                clearTooltip: l.clearDate,
                error: _warrantyInvalid
                    ? fieldError(context, l.repairErrWarrantyEnd)
                    : null,
                onChanged: (d) => _edited(() => _warrantyEnd = d),
              ),
              Wrap(
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [
                  for (final n in _warrantyMonthChips)
                    ChoiceChip(
                      label: Text(l.coverageMonthsChip(n)),
                      selected: _warrantyEnd == plusMonths(_date, n),
                      onSelected: (_) =>
                          _edited(() => _warrantyEnd = plusMonths(_date, n)),
                    ),
                ],
              ),
            ],
          ),
          gap,
          _billsCard(l),
        ],
      ],
    );
  }

  Widget _billsCard(AppLocalizations l) {
    final stored = _stored;
    final bills = stored == null
        ? const <Attachment>[]
        : ref.watch(eventAttachmentsProvider(stored.id)).value ??
              const <Attachment>[];
    return FormCard(
      title: l.kindServiceBill,
      icon: AppIcons.receipt,
      hint: l.repairBillsCount(bills.length, maxRepairBills),
      children: [
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: Space.sm,
          crossAxisSpacing: Space.sm,
          children: [
            for (final a in bills) AttachmentGridTile(attachment: a),
            for (var i = 0; i < _addingBills; i++) const AddingTile(),
            if (bills.length + _addingBills < maxRepairBills)
              AddFileTile(
                label: l.repairAddBill,
                onTap: () => _addBill(bills.length),
              ),
          ],
        ),
      ],
    );
  }

  void _blurCost() {
    final minor = parseMinor(_cost.text, _currency, _locale);
    if (minor == null || minor < 0) return;
    final text = formatMinor(minor, _currency, _locale);
    if (text != _cost.text) setState(() => _cost.text = text);
  }

  void _leave() {
    final router = GoRouter.of(context);
    router.canPop()
        ? router.pop()
        : router.go('/item/${widget.itemId}/service');
  }

  /// Stores the form. Returns the repair, or null with the reason on screen.
  /// [stay] keeps the page open, for a bill that needs a repair to belong to.
  Future<Repair?> _save({bool stay = false}) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _submitted = true);
    if (_description.text.trim().isEmpty) {
      await revealField(context, _descriptionKey, _descriptionFocus);
      return null;
    }
    if (_costInvalid || _warrantyInvalid) return null;
    final minor = parseMinor(_cost.text, _currency, _locale);
    setState(() => _busy = true);
    final Result<Repair> saved;
    try {
      saved = await ref
          .read(repairControllerProvider)
          .save(
            repair: _stored,
            itemId: widget.itemId,
            date: _date,
            description: _description.text,
            provider: _provider.text,
            cost: minor == null ? null : Money(minor, _currency),
            warrantyEnd: _warrantyEnd,
            today: ref.read(todayProvider),
          );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (saved is! Ok<Repair>) {
      showAppSnackBar(messenger, l.errGeneric);
      return null;
    }
    final repair = saved.value;
    if (!mounted) return repair;
    setState(() {
      _stored = repair;
      _touched = false;
    });
    if (!stay) {
      showAppSnackBar(messenger, l.repairSaved);
      _leave();
    }
    return repair;
  }

  Future<void> _delete(Repair repair) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.repairDeleteConfirm),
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
    if (await ref.read(repairControllerProvider).delete(repair) is Err) {
      showAppSnackBar(messenger, l.errGeneric);
      return;
    }
    if (!mounted) return;
    setState(() => _touched = false);
    _leave();
  }

  // shortcut: a camera photo is lost if Android kills the app while the
  // camera is open; reuse PendingCaptureStore here if users report it.
  Future<void> _addBill(int held) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // Free keeps one bill per repair.
    if (ref.read(entitlementProvider) == Entitlement.free &&
        held + _addingBills >= freeRepairBills &&
        !await openPaywall(context, BlockReason.attachmentsLimit)) {
      return;
    }
    if (!mounted) return;
    final chosen = await showAppSheet<PickSource>(
      context: context,
      title: l.repairAddBill,
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (icon, text, source) in [
            (AppIcons.camera, l.attachSourceCamera, PickSource.camera),
            (AppIcons.image, l.attachSourceGallery, PickSource.gallery),
            (AppIcons.filePdf, l.attachSourcePdf, PickSource.pdf),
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
    // The bill needs a repair to belong to.
    final owner = await _save(stay: true);
    if (owner == null || !mounted) return;
    final controller = ref.read(repairControllerProvider);
    final isPremium = ref.read(entitlementProvider) == Entitlement.premium;
    setState(() => _addingBills++);
    try {
      final picked = await ref.read(attachmentPickerProvider).pick(source);
      final input = switch (picked) {
        Ok(:final value) => value,
        Err(:final failure) => throw _BillFailure(failure),
      };
      if (input == null) return;
      final added = await controller.addBill(
        owner,
        bytes: input.bytes,
        fileName: input.name,
        source: input.source,
        isPremium: isPremium,
      );
      if (added case Err(:final failure)) throw _BillFailure(failure);
    } on _BillFailure catch (e) {
      showAppSnackBar(messenger, attachmentErrorText(l, e.failure));
    } finally {
      if (mounted) setState(() => _addingBills--);
    }
  }
}

class _BillFailure implements Exception {
  const _BillFailure(this.failure);

  final AppFailure failure;
}
