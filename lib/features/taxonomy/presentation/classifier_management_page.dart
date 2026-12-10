import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../domain/classifier.dart';
import '../providers.dart';
import 'classifier_dialogs.dart';
import 'classifier_display.dart';
import '../../../core/widgets/destructive.dart';

class ClassifierManagementPage extends StatelessWidget {
  const ClassifierManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.categoriesAndRooms),
          bottom: TabBar(
            tabs: [
              Tab(text: l.categoriesTab),
              Tab(text: l.roomsTab),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            ClassifierTab(kind: ClassifierKind.category),
            ClassifierTab(kind: ClassifierKind.room),
          ],
        ),
      ),
    );
  }
}

enum _Action { rename, toggleHidden, delete }

class ClassifierTab extends ConsumerWidget {
  const ClassifierTab({super.key, required this.kind});

  final ClassifierKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final items = ref.watch(classifiersProvider((kind, true)));
    return Scaffold(
      body: items.when(
        data: (list) => ListView(
          padding: withBottomInset(
            context,
            const EdgeInsets.only(bottom: Space.fabClearance),
          ),
          children: [
            for (final c in list)
              ListTile(
                leading: Icon(classifierIcon(c.iconKey)),
                title: Text(classifierDisplayName(l, c)),
                subtitle: c.isHidden ? Text(l.hiddenBadge) : null,
                onTap: () => _onAction(context, ref, c, _Action.rename),
                trailing: AppMenuButton<_Action>(
                  label: l.menuActionsFor(classifierDisplayName(l, c)),
                  onSelected: (a) => _onAction(context, ref, c, a),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: _Action.rename,
                      child: Text(l.actionRename),
                    ),
                    PopupMenuItem(
                      value: _Action.toggleHidden,
                      child: Text(c.isHidden ? l.actionUnhide : l.actionHide),
                    ),
                    if (!c.isSystem)
                      PopupMenuItem(
                        value: _Action.delete,
                        child: DestructiveMenuLabel(l.actionDelete),
                      ),
                  ],
                ),
              ),
          ],
        ),
        loading: () => const DelayedProgress(),
        error: (e, _) => ErrorState(
          onRetry: () => ref.invalidate(classifiersProvider((kind, true))),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: kind == ClassifierKind.category
            ? l.newCategoryTitle
            : l.newRoomTitle,
        onPressed: () => _create(context, ref),
        child: const Icon(AppIcons.plus),
      ),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final manage = ref.read(manageClassifierProvider(kind));
    await showDialog<bool>(
      context: context,
      builder: (_) => ClassifierNameDialog(
        title: kind == ClassifierKind.category
            ? l.newCategoryTitle
            : l.newRoomTitle,
        submit: (name) async => classifierErrorOf(
          l,
          await manage.create(name, (c) => classifierDisplayName(l, c)),
        ),
      ),
    );
  }

  Future<void> _onAction(
    BuildContext context,
    WidgetRef ref,
    Classifier c,
    _Action action,
  ) async {
    final l = AppLocalizations.of(context);
    final manage = ref.read(manageClassifierProvider(kind));
    final name = classifierDisplayName(l, c);
    final messenger = ScaffoldMessenger.of(context);
    void report(Result<void> result) {
      if (result is Err) {
        showAppSnackBar(messenger, l.errGeneric);
      }
    }

    switch (action) {
      case _Action.rename:
        await showDialog<bool>(
          context: context,
          builder: (_) => ClassifierNameDialog(
            title: l.renameTitle,
            initial: name,
            submit: (n) async => classifierErrorOf(
              l,
              await manage.rename(c.id, n, (x) => classifierDisplayName(l, x)),
            ),
          ),
        );
      case _Action.toggleHidden:
        report(await manage.setHidden(c.id, hidden: !c.isHidden));
      case _Action.delete:
        final count = await manage.countAffectedItems(c.id);
        if (!context.mounted) return;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (_) => DeleteClassifierDialog(name: name, count: count),
        );
        if (confirmed == true) report(await manage.delete(c.id));
    }
  }
}
