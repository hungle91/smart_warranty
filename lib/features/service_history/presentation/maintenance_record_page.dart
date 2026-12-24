import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/default_currency.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/destructive.dart';
import '../../../core/widgets/discard_dialog.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../items/application/home_query.dart';
import '../../items/domain/item.dart';
import '../../items/domain/money.dart';
import '../../items/providers.dart';
import '../domain/maintenance_record.dart';
import '../providers.dart';

/// The day, cost, place and note of one finished maintenance. The day does not
/// move the plan: its next date is edited on the plan (design section 6.18).
class MaintenanceRecordPage extends ConsumerStatefulWidget {
  const MaintenanceRecordPage({
    super.key,
    required this.itemId,
    required this.recordId,
  });

  final String itemId;
  final String recordId;

  @override
  ConsumerState<MaintenanceRecordPage> createState() =>
      _MaintenanceRecordPageState();
}

class _MaintenanceRecordPageState extends ConsumerState<MaintenanceRecordPage> {
  final _provider = TextEditingController();
  final _cost = TextEditingController();
  final _note = TextEditingController();
  late DateTime _date;
  String _currency = '';
  bool _touched = false;
  bool _busy = false;

  /// The record as it was opened.
  MaintenanceRecord? _record;

  String get _locale => Localizations.localeOf(context).languageCode;

  @override
  void dispose() {
    _provider.dispose();
    _cost.dispose();
    _note.dispose();
    super.dispose();
  }

  void _seed(Item item, MaintenanceRecord record) {
    if (_record != null) return;
    _record = record;
    _date = record.date;
    _provider.text = record.provider ?? '';
    _note.text = record.note ?? '';
    final cost = record.cost;
    _currency =
        cost?.currency ??
        item.price?.currency ??
        ref.read(defaultCurrencyProvider);
    if (cost != null) {
      _cost.text = formatMinor(cost.minor, cost.currency, _locale);
    }
  }

  bool get _costInvalid =>
      _cost.text.trim().isNotEmpty &&
      (parseMinor(_cost.text, _currency, _locale) ?? -1) < 0;

  void _edited(VoidCallback change) => setState(() {
    change();
    _touched = true;
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final watched = ref.watch(watchedItemProvider(widget.itemId));
    final records = ref.watch(itemMaintenanceProvider(widget.itemId));
    final item = watched.value;
    final list = records.value;
    final Widget body;
    var ready = false;
    if (watched.hasError || records.hasError) {
      body = ErrorState(
        onRetry: () {
          ref.invalidate(watchedItemProvider(widget.itemId));
          ref.invalidate(itemMaintenanceProvider(widget.itemId));
        },
      );
    } else if (!watched.hasValue || list == null) {
      body = const DelayedProgress();
    } else {
      // A record deleted from this page is gone from the list before the page
      // is.
      final record =
          _record ?? list.where((r) => r.id == widget.recordId).firstOrNull;
      if (item == null || record == null) {
        body = DeadEndState(message: l.loadErrNotFound);
      } else {
        _seed(item, record);
        ready = true;
        body = _form(l, record);
      }
    }
    return PopScope(
      canPop: !_touched,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (!await confirmDiscard(context, title: l.discardTitle)) return;
        if (mounted) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          actions: [
            if (ready)
              AppIconButton(
                label: l.maintRecordDelete,
                icon: AppIcons.trash,
                onPressed: _busy ? null : _delete,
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
                onPressed: _busy ? null : _save,
              )
            : null,
      ),
    );
  }

  Widget _form(AppLocalizations l, MaintenanceRecord record) {
    final today = ref.watch(todayProvider);
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        Semantics(
          header: true,
          child: Text(
            _title(l, record),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: Space.lg),
        FormCard(
          title: l.maintTitle,
          icon: AppIcons.calendarBlank,
          children: [
            DateField(
              label: l.maintRecordDate,
              value: _date,
              locale: _locale,
              lastDate: today,
              clearTooltip: l.clearDate,
              onChanged: (d) => _edited(() => _date = d ?? today),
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
            LabeledField(
              label: l.maintRecordPlace,
              child: TextField(
                controller: _provider,
                maxLength: maintenanceProviderMax,
                textCapitalization: TextCapitalization.words,
                decoration: boxDecoration(context).copyWith(counterText: ''),
                onChanged: (_) => _edited(() {}),
              ),
            ),
            LabeledField(
              label: l.fieldNotes,
              child: TextField(
                controller: _note,
                minLines: 1,
                maxLines: 6,
                maxLength: maintenanceNoteMax,
                textCapitalization: TextCapitalization.sentences,
                decoration: boxDecoration(context).copyWith(counterText: ''),
                onChanged: (_) => _edited(() {}),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _title(AppLocalizations l, MaintenanceRecord record) =>
      record.title.isEmpty ? l.maintTitle : record.title;

  void _blurCost() {
    final minor = parseMinor(_cost.text, _currency, _locale);
    if (minor == null || minor < 0) return;
    final text = formatMinor(minor, _currency, _locale);
    if (text != _cost.text) setState(() => _cost.text = text);
  }

  void _leave() {
    setState(() => _touched = false);
    final router = GoRouter.of(context);
    router.canPop()
        ? router.pop()
        : router.go('/item/${widget.itemId}/service');
  }

  Future<void> _save() async {
    if (_costInvalid) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final minor = parseMinor(_cost.text, _currency, _locale);
    final edited = _record!.copyWith(
      date: _date,
      provider: _provider.text,
      note: _note.text,
      cost: minor == null ? null : Money(minor, _currency),
    );
    final valid = validateMaintenanceRecord(
      edited,
      today: ref.read(todayProvider),
    ).isEmpty;
    final saved =
        valid &&
        await _run(() => ref.read(maintenanceRepositoryProvider).save(edited));
    showAppSnackBar(
      messenger,
      saved ? l.savedNamed(_title(l, edited)) : l.errGeneric,
    );
    if (saved && mounted) _leave();
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.maintRecordDeleteConfirm),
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
    final id = widget.recordId;
    if (await _run(
      () => ref.read(maintenanceRepositoryProvider).softDelete(id),
    )) {
      if (mounted) _leave();
    } else {
      showAppSnackBar(messenger, l.errGeneric);
    }
  }

  Future<bool> _run(Future<Result<void>> Function() write) async {
    setState(() => _busy = true);
    try {
      return await write() is Ok;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
