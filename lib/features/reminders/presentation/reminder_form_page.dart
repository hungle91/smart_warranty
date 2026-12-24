import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/app_segmented_button.dart';
import '../../../core/widgets/discard_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../items/domain/dates.dart';
import '../../items/providers.dart';
import '../../scan/presentation/quick_add_sheet.dart';
import '../domain/custom_reminder.dart';
import '../domain/reminder.dart';
import '../providers.dart';
import 'next_reminder_text.dart';
import 'notification_primer.dart';

final _log = Logger('ReminderFormPage');

/// What a save would write; Back asks only when it differs from the start.
typedef _Values = ({
  String? itemId,
  String title,
  int? day,
  int time,
  int repeat,
});

/// Form fields in screen order, so a failed save focuses the first in error.
enum _Field { item, title, date, repeat }

_Field _fieldOf(CustomReminderError e) => switch (e) {
  CustomReminderError.itemRequired => _Field.item,
  CustomReminderError.titleRequired ||
  CustomReminderError.titleTooLong => _Field.title,
  CustomReminderError.dateRequired ||
  CustomReminderError.dateInPast => _Field.date,
  CustomReminderError.repeatOutOfRange => _Field.repeat,
};

/// Creates a custom reminder or a maintenance plan, or edits the one in
/// [reminderId]. A plan always repeats and stays with its item.
class ReminderFormPage extends ConsumerStatefulWidget {
  const ReminderFormPage({
    super.key,
    this.reminderId,
    this.itemId,
    this.maintenance = false,
  });

  final String? reminderId;

  /// Item to pick when creating, for example the one being viewed.
  final String? itemId;

  /// Creates a maintenance plan. An existing reminder keeps its own type.
  final bool maintenance;

  @override
  ConsumerState<ReminderFormPage> createState() => _ReminderFormPageState();
}

class _ReminderFormPageState extends ConsumerState<ReminderFormPage> {
  final _title = TextEditingController();
  final _repeatDays = TextEditingController();
  Reminder? _base;
  bool _loading = false;
  String? _itemId;
  DateTime? _date;
  late int _timeOfDay;
  late bool _repeats = widget.maintenance;
  late bool _maintenance = widget.maintenance;
  bool _submitted = false;
  bool _saving = false;
  _Values? _initial;
  final _keys = {for (final f in _Field.values) f: GlobalKey()};
  final _focus = {for (final f in _Field.values) f: FocusNode()};

  bool get _isNew => widget.reminderId == null;

  _Values get _values => (
    itemId: _itemId,
    title: _title.text.trim(),
    day: _date == null ? null : toEpochDay(_date!),
    time: _timeOfDay,
    repeat: _repeatValue,
  );

  bool get _canLeave =>
      _loading || _saving || _initial == null || _values == _initial;

  @override
  void initState() {
    super.initState();
    _itemId = widget.itemId;
    _timeOfDay = ref.read(reminderSettingsProvider).timeOfDay;
    final id = widget.reminderId;
    if (id != null) {
      _loading = true;
      _load(id);
    } else {
      _initial = _values;
    }
  }

  Future<void> _load(String id) async {
    final found = await ref.read(reminderStoreProvider).find(id);
    if (!mounted) return;
    if (found == null) {
      Navigator.of(context).pop();
      return;
    }
    final r = found.reminder;
    setState(() {
      _base = r;
      _itemId = r.itemId;
      _title.text = r.title;
      _date = fromEpochDay(r.dueDate);
      _timeOfDay = r.timeOfDay;
      _maintenance = r.type == ReminderType.maintenance;
      _repeats = _maintenance || r.repeatDays > 0;
      _repeatDays.text = r.repeatDays > 0 ? '${r.repeatDays}' : '';
      _initial = _values;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _repeatDays.dispose();
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  int get _repeatValue => _repeats ? int.tryParse(_repeatDays.text) ?? 0 : 0;

  Set<CustomReminderError> _errors() {
    final today = toEpochDay(ref.read(clockProvider)());
    final errors = validateCustomReminder(
      itemId: _itemId,
      title: _title.text,
      dueDay: _date == null ? null : toEpochDay(_date!),
      repeatDays: _repeatValue,
      today: today,
      isNew: _isNew,
    ).toSet();
    if (_repeats && _repeatValue < 1) {
      errors.add(CustomReminderError.repeatOutOfRange);
    }
    return errors;
  }

  String _message(AppLocalizations l, CustomReminderError e) => switch (e) {
    CustomReminderError.itemRequired => l.remErrItem,
    CustomReminderError.titleRequired => l.remErrTitle,
    CustomReminderError.titleTooLong => l.remErrTitleLong,
    CustomReminderError.dateRequired => l.remErrDate,
    CustomReminderError.dateInPast => l.remErrPast,
    CustomReminderError.repeatOutOfRange => l.remErrRepeat,
  };

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _submitted = true);
    final errors = _errors();
    if (errors.isNotEmpty) {
      _revealFirst(errors);
      return;
    }
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    final itemId = _itemId!;
    final dueDay = toEpochDay(_date!);
    final Reminder? saved;
    try {
      saved = await ref
          .read(reminderControllerProvider)
          .saveCustom(
            base: _base,
            type: _maintenance ? ReminderType.maintenance : ReminderType.custom,
            itemId: itemId,
            title: _title.text,
            dueDay: dueDay,
            timeOfDay: _timeOfDay,
            repeatDays: _repeatValue,
          );
    } on Object catch (e, st) {
      _log.warning('custom reminder save failed', e, st);
      if (mounted) setState(() => _saving = false);
      showAppSnackBar(messenger, l.errGeneric);
      return;
    }
    // Deleted meanwhile, e.g. from a notification: nothing left to edit.
    if (saved == null) {
      showAppSnackBar(messenger, l.errGeneric);
    } else {
      if (_base == null && mounted) await maybeShowReminderPrimer(context, ref);
      final done = [saved];
      final next = mounted
          ? await nextReminderText(context, ref, () async => done)
          : null;
      showSavedSnackBar(messenger, [l.savedNamed(saved.title), next]);
    }
    if (mounted) navigator.pop();
  }

  void _revealFirst(Set<CustomReminderError> errors) {
    final first = errors.reduce(
      (a, b) => _fieldOf(a).index <= _fieldOf(b).index ? a : b,
    );
    final field = _fieldOf(first);
    SemanticsService.sendAnnouncement(
      View.of(context),
      _message(AppLocalizations.of(context), first),
      Directionality.of(context),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) revealField(context, _keys[field]!, _focus[field]);
    });
  }

  Future<void> _confirmLeave() async {
    final title = AppLocalizations.of(context).discardTitle;
    if (await confirmDiscard(context, title: title) && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _timeOfDay ~/ 60, minute: _timeOfDay % 60),
    );
    if (picked != null) {
      setState(() => _timeOfDay = picked.hour * 60 + picked.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final errors = _submitted ? _errors() : const <CustomReminderError>{};

    String? errorOf(Set<CustomReminderError> kinds) {
      for (final e in kinds) {
        if (errors.contains(e)) return _message(l, e);
      }
      return null;
    }

    final loadedItems = ref.watch(itemsProvider).value;
    final items = loadedItems ?? const [];
    final noItems = _isNew && loadedItems != null && loadedItems.isEmpty;
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: _timeOfDay ~/ 60, minute: _timeOfDay % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final dateError = errorOf({
      CustomReminderError.dateRequired,
      CustomReminderError.dateInPast,
    });

    return PopScope(
      canPop: _canLeave,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            !_isNew
                ? l.remFormEditTitle
                : _maintenance
                ? l.maintAddOwn
                : l.remFormNewTitle,
          ),
        ),
        body: _loading
            ? const DelayedProgress()
            : noItems
            ? EmptyState(
                icon: AppIcons.bell,
                title: l.remNoItemsTitle,
                description: l.remNoItemsBody,
                action: FilledButton(
                  onPressed: () => showQuickAdd(context),
                  child: Text(l.emptyHomeAction),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(Space.lg),
                children: [
                  LabeledField(
                    label: l.remFieldItem,
                    mergeSemantics: false,
                    child: DropdownMenu<String>(
                      key: _keys[_Field.item],
                      focusNode: _focus[_Field.item],
                      enabled: !_maintenance,
                      expandedInsets: EdgeInsets.zero,
                      initialSelection: _itemId,
                      errorText: errorOf({CustomReminderError.itemRequired}),
                      dropdownMenuEntries: [
                        for (final i in items)
                          DropdownMenuEntry(value: i.id, label: i.name),
                      ],
                      onSelected: (id) => setState(() => _itemId = id),
                    ),
                  ),
                  const SizedBox(height: Space.lg),
                  LabeledField(
                    label: l.remFieldTitle,
                    child: TextField(
                      key: _keys[_Field.title],
                      focusNode: _focus[_Field.title],
                      controller: _title,
                      maxLength: customTitleMax,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: boxDecoration(context).copyWith(
                        errorText: errorOf({
                          CustomReminderError.titleRequired,
                          CustomReminderError.titleTooLong,
                        }),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: Space.md),
                  DateField(
                    key: _keys[_Field.date],
                    focusNode: _focus[_Field.date],
                    label: l.remFieldDate,
                    value: _date,
                    // An old reminder must still open on its own date.
                    firstDate: _isNew
                        ? DateUtils.dateOnly(ref.read(clockProvider)())
                        : null,
                    locale: locale,
                    clearTooltip: l.clearDate,
                    error: dateError == null
                        ? null
                        : Text(
                            dateError,
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                    onChanged: (d) => setState(() => _date = d),
                  ),
                  const SizedBox(height: Space.md),
                  LabeledField(
                    label: l.remFieldTime,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(Radii.md),
                      onTap: _pickTime,
                      child: InputDecorator(
                        decoration: boxDecoration(
                          context,
                          suffixIcon: const Icon(AppIcons.clock),
                        ),
                        child: Text(
                          time,
                          style: const TextStyle(
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Space.md),
                  if (!_maintenance) ...[
                    LabeledField(
                      label: l.remFieldRepeat,
                      mergeSemantics: false,
                      child: AppSegmentedButton<bool>(
                        segments: [
                          ButtonSegment(
                            value: false,
                            label: Text(l.remRepeatNone),
                          ),
                          ButtonSegment(
                            value: true,
                            label: Text(l.remRepeatEveryN),
                          ),
                        ],
                        selected: _repeats,
                        onChanged: (v) => setState(() => _repeats = v),
                      ),
                    ),
                    if (_repeats) const SizedBox(height: Space.md),
                  ],
                  if (_repeats) ...[
                    LabeledField(
                      label: l.remRepeatDaysField,
                      child: TextField(
                        key: _keys[_Field.repeat],
                        focusNode: _focus[_Field.repeat],
                        controller: _repeatDays,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        decoration: boxDecoration(context).copyWith(
                          errorText: errorOf({
                            CustomReminderError.repeatOutOfRange,
                          }),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                  const SizedBox(height: Space.xl),
                  FilledButton(
                    style: primaryActionStyle,
                    onPressed: _saving ? null : _save,
                    child: Text(l.actionSave),
                  ),
                ],
              ),
      ),
    );
  }
}
