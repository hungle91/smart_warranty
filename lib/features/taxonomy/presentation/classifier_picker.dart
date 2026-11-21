import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/phosphor_icons.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/utils/result.dart';
import '../domain/classifier.dart';
import '../providers.dart';
import 'classifier_dialogs.dart';
import 'classifier_display.dart';

/// [id] null means "uncategorized"; a dismissed sheet returns null instead.
class ClassifierPick {
  const ClassifierPick(this.id);

  final String? id;
}

Future<ClassifierPick?> showClassifierPicker(
  BuildContext context, {
  required ClassifierKind kind,
  String? selectedId,
}) => showModalBottomSheet<ClassifierPick>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => ClassifierPickerSheet(kind: kind, selectedId: selectedId),
);

class ClassifierPickerSheet extends ConsumerStatefulWidget {
  const ClassifierPickerSheet({super.key, required this.kind, this.selectedId});

  final ClassifierKind kind;
  final String? selectedId;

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
                if (q.isEmpty)
                  ListTile(
                    title: Text(l.uncategorized),
                    selected: widget.selectedId == null,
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
