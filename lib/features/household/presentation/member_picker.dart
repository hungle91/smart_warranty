import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../taxonomy/domain/classifier_choice.dart';
import '../../taxonomy/presentation/classifier_dialogs.dart';
import '../providers.dart';
import 'member_error_text.dart';

Future<ClassifierChoice?> showMemberPicker(
  BuildContext context, {
  String? selectedId,
}) => showAppSheet<ClassifierChoice>(
  context: context,
  isScrollControlled: true,
  title: AppLocalizations.of(context).fieldResponsible,
  builder: (_) => _MemberPickerSheet(selectedId: selectedId),
);

class _MemberPickerSheet extends ConsumerWidget {
  const _MemberPickerSheet({this.selectedId});

  final String? selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final members = ref.watch(membersProvider).value ?? const [];
    Widget option(String? id, String label) {
      final selected = selectedId == id;
      return ListTile(
        title: Text(label),
        selected: selected,
        trailing: selected ? const Icon(AppIcons.check) : null,
        onTap: () => Navigator.pop(
          context,
          id == null ? ClassifierChoice.unassigned : ClassifierChoice.only(id),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: [
              option(null, l.noResponsible),
              for (final m in members) option(m.id, m.name),
            ],
          ),
        ),
        ListTile(
          leading: const Icon(AppIcons.plus),
          title: Text(l.createNew),
          onTap: () => _create(context, ref),
        ),
      ],
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final manage = ref.read(manageMembersProvider);
    String? createdId;
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => ClassifierNameDialog(
        title: l.newMemberTitle,
        submit: (name) async {
          switch (await manage.create(name, null)) {
            case Ok(:final value):
              createdId = value.id;
              return null;
            case Err(:final failure):
              return memberErrorText(l, failure);
          }
        },
      ),
    );
    if (saved == true && createdId != null && context.mounted) {
      Navigator.pop(context, ClassifierChoice.only(createdId!));
    }
  }
}
