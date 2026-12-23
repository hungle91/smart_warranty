import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/utils/result.dart';
import '../domain/classifier.dart';
import '../domain/classifier_choice.dart';
import '../providers.dart';
import 'classifier_dialogs.dart';
import 'classifier_display.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/form_widgets.dart';

Future<ClassifierChoice?> showClassifierPicker(
  BuildContext context, {
  required ClassifierKind kind,
  ClassifierChoice selected = ClassifierChoice.unassigned,
  bool forFilter = false,
}) => showAppSheet<ClassifierChoice>(
  context: context,
  isScrollControlled: true,
  title: kind == ClassifierKind.category
      ? AppLocalizations.of(context).fieldCategory
      : AppLocalizations.of(context).fieldRoom,
  builder: (_) => ClassifierPickerSheet(
    kind: kind,
    selected: selected,
    forFilter: forFilter,
  ),
);

/// Asks for a name and returns the id of the new category or room, or null when
/// the user backed out.
Future<String?> createClassifier(
  BuildContext context,
  WidgetRef ref,
  ClassifierKind kind,
) async {
  final l = AppLocalizations.of(context);
  final manage = ref.read(manageClassifierProvider(kind));
  String? createdId;
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => ClassifierNameDialog(
      title: kind == ClassifierKind.category
          ? l.newCategoryTitle
          : l.newRoomTitle,
      submit: (name) async {
        final r = await manage.create(name, (c) => classifierDisplayName(l, c));
        return switch (r) {
          Ok(:final value) => () {
            createdId = value.id;
            return null;
          }(),
          Err(:final failure) => classifierErrorText(l, failure),
        };
      },
    ),
  );
  return saved == true ? createdId : null;
}

class ClassifierPickerSheet extends ConsumerStatefulWidget {
  const ClassifierPickerSheet({
    super.key,
    required this.kind,
    this.selected = ClassifierChoice.unassigned,
    this.forFilter = false,
  });

  final ClassifierKind kind;
  final ClassifierChoice selected;
  final bool forFilter;

  @override
  ConsumerState<ClassifierPickerSheet> createState() => _PickerState();
}

class _PickerState extends ConsumerState<ClassifierPickerSheet> {
  var _query = '';

  Future<void> _create() async {
    final id = await createClassifier(context, ref, widget.kind);
    if (id != null && mounted) {
      Navigator.pop(context, ClassifierChoice.only(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = ref.watch(classifiersProvider((widget.kind, false)));
    final q = _query.trim().toLowerCase();
    final list = (items.value ?? const <Classifier>[])
        .where((c) => classifierDisplayName(l, c).toLowerCase().contains(q))
        .toList();
    Widget? check(ClassifierChoice choice) =>
        widget.selected == choice ? const Icon(AppIcons.check) : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: TextField(
            decoration: searchDecoration(context, l.searchHint),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: [
              if (q.isEmpty && widget.forFilter)
                ListTile(
                  title: Text(l.filterAll),
                  selected: widget.selected == ClassifierChoice.any,
                  trailing: check(ClassifierChoice.any),
                  onTap: () => Navigator.pop(context, ClassifierChoice.any),
                ),
              if (q.isEmpty)
                ListTile(
                  title: Text(unassignedLabel(l, widget.kind)),
                  selected: widget.selected == ClassifierChoice.unassigned,
                  trailing: check(ClassifierChoice.unassigned),
                  onTap: () =>
                      Navigator.pop(context, ClassifierChoice.unassigned),
                ),
              for (final c in list)
                ListTile(
                  leading: Icon(classifierIcon(c.iconKey)),
                  title: Text(classifierDisplayName(l, c)),
                  selected: widget.selected == ClassifierChoice.only(c.id),
                  trailing: check(ClassifierChoice.only(c.id)),
                  onTap: () =>
                      Navigator.pop(context, ClassifierChoice.only(c.id)),
                ),
              if (q.isNotEmpty && list.isEmpty)
                ListTile(title: Text(l.noResults)),
            ],
          ),
        ),
        if (!widget.forFilter)
          ListTile(
            leading: const Icon(AppIcons.plus),
            title: Text(l.createNew),
            onTap: _create,
          ),
      ],
    );
  }
}
