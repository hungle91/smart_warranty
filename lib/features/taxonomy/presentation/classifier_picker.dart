import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/phosphor_icons.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/utils/result.dart';
import '../domain/classifier.dart';
import '../providers.dart';
import 'classifier_dialogs.dart';
import 'classifier_display.dart';

/// [id] null means "uncategorized"; [any] (filter sheets only) means no
/// filter. A dismissed sheet returns null instead.
class ClassifierPick {
  const ClassifierPick(this.id, {this.any = false});

  static const everything = ClassifierPick(null, any: true);

  final String? id;
  final bool any;
}

Future<ClassifierPick?> showClassifierPicker(
  BuildContext context, {
  required ClassifierKind kind,
  String? selectedId,
  bool forFilter = false,
  bool anySelected = false,
}) => showModalBottomSheet<ClassifierPick>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => ClassifierPickerSheet(
    kind: kind,
    selectedId: selectedId,
    forFilter: forFilter,
    anySelected: anySelected,
  ),
);

class ClassifierPickerSheet extends ConsumerStatefulWidget {
  const ClassifierPickerSheet({
    super.key,
    required this.kind,
    this.selectedId,
    this.forFilter = false,
    this.anySelected = false,
  });

  final ClassifierKind kind;
  final String? selectedId;

  /// Filter use: no "create" row, and an "All" row on top.
  final bool forFilter;
  final bool anySelected;

  @override
  ConsumerState<ClassifierPickerSheet> createState() => _PickerState();
}

class _PickerState extends ConsumerState<ClassifierPickerSheet> {
  var _query = '';

  Future<void> _create() async {
    final l = AppLocalizations.of(context);
    final manage = ref.read(manageClassifierProvider(widget.kind));
    String? createdId;
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => ClassifierNameDialog(
        title: widget.kind == ClassifierKind.category
            ? l.newCategoryTitle
            : l.newRoomTitle,
        submit: (name) async {
          final r = await manage.create(
            name,
            (c) => classifierDisplayName(l, c),
          );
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
    if (saved == true && createdId != null && mounted) {
      Navigator.pop(context, ClassifierPick(createdId));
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
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: l.searchHint,
                prefixIcon: const Icon(AppIcons.magnifyingGlass),
              ),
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
                    selected: widget.anySelected,
                    onTap: () =>
                        Navigator.pop(context, ClassifierPick.everything),
                  ),
                if (q.isEmpty)
                  ListTile(
                    title: Text(l.uncategorized),
                    selected: !widget.anySelected && widget.selectedId == null,
                    onTap: () =>
                        Navigator.pop(context, const ClassifierPick(null)),
                  ),
                for (final c in list)
                  ListTile(
                    leading: Icon(classifierIcon(c.iconKey)),
                    title: Text(classifierDisplayName(l, c)),
                    selected: c.id == widget.selectedId,
                    onTap: () => Navigator.pop(context, ClassifierPick(c.id)),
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
      ),
    );
  }
}
