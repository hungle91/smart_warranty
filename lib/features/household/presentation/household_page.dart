import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../domain/household_member.dart';
import '../providers.dart';
import 'member_dialog.dart';
import 'member_error_text.dart';
import '../../../core/widgets/destructive.dart';

enum _Action { edit, delete }

class HouseholdPage extends ConsumerWidget {
  const HouseholdPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final members = ref.watch(membersProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.householdTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Text(l.householdLocalNote),
          ),
          Expanded(
            child: members.when(
              data: (list) => list.isEmpty
                  ? EmptyState(
                      icon: AppIcons.usersThree,
                      title: l.householdEmpty,
                      description: l.householdEmptyBody,
                      action: FilledButton(
                        onPressed: () => _edit(context, ref, null),
                        child: Text(l.householdAdd),
                      ),
                    )
                  : ListView(
                      padding: withBottomInset(
                        context,
                        const EdgeInsets.only(bottom: Space.fabClearance),
                      ),
                      children: [for (final m in list) _tile(context, ref, m)],
                    ),
              loading: () => const DelayedProgress(),
              error: (_, _) =>
                  ErrorState(onRetry: () => ref.invalidate(membersProvider)),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: l.newMemberTitle,
        onPressed: () => _edit(context, ref, null),
        child: const Icon(AppIcons.plus),
      ),
    );
  }

  Widget _tile(BuildContext context, WidgetRef ref, HouseholdMember m) {
    final l = AppLocalizations.of(context);
    return ListTile(
      title: Text(m.name),
      subtitle: m.role == null ? null : Text(m.role!),
      trailing: AppMenuButton<_Action>(
        label: l.menuActionsFor(m.name),
        onSelected: (a) => switch (a) {
          _Action.edit => _edit(context, ref, m),
          _Action.delete => _delete(context, ref, m),
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: _Action.edit, child: Text(l.actionEdit)),
          PopupMenuItem(
            value: _Action.delete,
            child: DestructiveMenuLabel(l.actionDelete),
          ),
        ],
      ),
    );
  }

  /// Adds a member when [member] is null.
  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    HouseholdMember? member,
  ) {
    final l = AppLocalizations.of(context);
    final manage = ref.read(manageMembersProvider);
    return showDialog<void>(
      context: context,
      builder: (_) => MemberDialog(
        title: member == null ? l.newMemberTitle : l.editMemberTitle,
        initial: member,
        submit: (name, role) async {
          final result = member == null
              ? await manage.create(name, role)
              : await manage.update(member.id, name, role);
          return switch (result) {
            Ok() => null,
            Err(:final failure) => memberErrorText(l, failure),
          };
        },
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    HouseholdMember m,
  ) async {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final messenger = ScaffoldMessenger.of(context);
    final manage = ref.read(manageMembersProvider);
    final count = await manage.countAffectedItems(m.id);
    if (!context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteTitle(m.name)),
        content: Text(l.memberDeleteBody(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.actionCancel),
          ),
          FilledButton(
            style: destructiveButtonStyle(scheme),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed == true && await manage.delete(m.id) is Err) {
      showAppSnackBar(messenger, l.errGeneric);
    }
  }
}
