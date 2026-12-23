import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/discard_dialog.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/notice_card.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../attachments/application/attachment_strip_controller.dart';
import '../../attachments/domain/attachment_picker.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../../scan/presentation/capture_source.dart';
import '../../scan/providers.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/domain/classifier_choice.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../../taxonomy/presentation/classifier_picker.dart';
import '../../taxonomy/providers.dart';
import '../application/home_query.dart';
import '../application/room_sweep_controller.dart';
import '../domain/item.dart';
import '../providers.dart';
import 'item_error_text.dart';

/// Room by room: a photo, a category or a name, then the next item (#274).
class RoomSweepPage extends ConsumerStatefulWidget {
  const RoomSweepPage({super.key});

  @override
  ConsumerState<RoomSweepPage> createState() => _RoomSweepPageState();
}

class _RoomSweepPageState extends ConsumerState<RoomSweepPage> {
  final _name = TextEditingController();
  final _nameKey = GlobalKey();
  final _nameFocus = FocusNode();
  final _photoFocus = FocusNode();
  final _scroll = ScrollController();
  var _picking = false;

  RoomSweepController get _ctrl => ref.read(roomSweepProvider.notifier);

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    _photoFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    if (_picking) return;
    _picking = true;
    try {
      final source = await resolveAttachmentSource(
        context,
        ref.read(cameraPermissionGateProvider),
        PickSource.camera,
      );
      if (source == null || !mounted) return;
      final failure = await _ctrl.takePhoto(source);
      if (failure == null || !mounted) return;
      showAppSnackBar(
        ScaffoldMessenger.of(context),
        attachmentErrorText(AppLocalizations.of(context), failure),
      );
    } finally {
      _picking = false;
    }
  }

  /// True when the item is saved.
  Future<bool> _save() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final outcome = await _ctrl.save();
    if (!mounted) return false;
    switch (outcome) {
      case SweepSaved(:final item, :final failedPhotos):
        if (failedPhotos == 0) AppHaptics.success();
        showSavedSnackBar(messenger, [
          l.savedNamed(item.name),
          if (failedPhotos > 0) l.attachPartialFail(failedPhotos),
        ]);
        return true;
      case SweepInvalid(:final error):
        SemanticsService.sendAnnouncement(
          View.of(context),
          itemErrorText(l, error),
          Directionality.of(context),
        );
        await revealField(context, _nameKey, _nameFocus);
      case SweepFailed(:final failure):
        showAppSnackBar(messenger, saveFailureText(l, failure));
      case SweepBusy():
        break;
    }
    return false;
  }

  Future<void> _next() async {
    if (!await _save() || !mounted) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _photoFocus.requestFocus();
  }

  Future<void> _finish() async {
    final view = ref.read(roomSweepProvider);
    final entered = view.gate is! Blocked && _hasInput(view);
    if (entered && !await _save()) return;
    if (!mounted) return;
    if (ref.read(roomSweepProvider).savedIds.isEmpty) {
      Navigator.of(context).pop();
    } else {
      FocusManager.instance.primaryFocus?.unfocus();
      _ctrl.show(SweepStage.done);
    }
  }

  bool _hasInput(RoomSweepState view) {
    final strip = ref.read(attachmentStripProvider(roomSweepStripKey));
    return !view.blank || strip.hasChanges || strip.busy;
  }

  Future<void> _onBack() async {
    final view = ref.read(roomSweepProvider);
    if (view.saving) return;
    if (view.stage == SweepStage.room && view.savedIds.isNotEmpty) {
      _ctrl.show(SweepStage.done);
      return;
    }
    final title = AppLocalizations.of(context).discardTitle;
    if (await confirmDiscard(context, title: title) && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _changeRoom(String? current) async {
    final pick = await showClassifierPicker(
      context,
      kind: ClassifierKind.room,
      selected: current == null
          ? ClassifierChoice.unassigned
          : ClassifierChoice.only(current),
    );
    if (pick != null && mounted) _ctrl.pickRoom(pick.id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final view = ref.watch(roomSweepProvider);
    final strip = ref.watch(attachmentStripProvider(roomSweepStripKey));
    ref.listen(roomSweepProvider.select((s) => s.name), (_, name) {
      if (_name.text != name) _name.text = name;
    });
    final gate = view.gate;
    final blocked = gate is Blocked && view.stage != SweepStage.done;
    final started = view.savedIds.isNotEmpty;
    final busy = view.saving || strip.busy;

    final Widget body;
    Widget? bar;
    if (gate == null) {
      body = const DelayedProgress();
    } else if (blocked) {
      body = ListView(
        padding: const EdgeInsets.all(Space.lg),
        children: [
          PaywallCard(
            reason: gate.reason,
            title: l.itemsLimitTitle(FreeLimits.items),
            body: l.itemsLimitBody,
          ),
        ],
      );
      if (started) {
        bar = PrimaryBar(
          docked: true,
          label: l.csvDone,
          saving: false,
          onPressed: _finish,
        );
      }
    } else {
      switch (view.stage) {
        case SweepStage.room:
          body = _RoomStep(onPicked: _ctrl.pickRoom);
        case SweepStage.item:
          body = SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.lg,
              children: [
                _Progress(added: view.savedIds.length),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _RoomChip(
                    roomId: view.roomId,
                    onPressed: () => _changeRoom(view.roomId),
                  ),
                ),
                _PhotoBox(
                  strip: strip,
                  focusNode: _photoFocus,
                  onTake: busy ? null : _takePhoto,
                  onRemove: busy ? null : _ctrl.removePhoto,
                ),
                _CategoryChips(
                  selected: view.categoryId,
                  onPicked: view.saving ? null : _ctrl.pickCategory,
                ),
                LabeledField(
                  label: l.fieldName,
                  large: true,
                  requiredHint: l.requiredMark,
                  child: KeyedSubtree(
                    key: _nameKey,
                    child: TextField(
                      controller: _name,
                      focusNode: _nameFocus,
                      // Saving clears the field for the next item.
                      readOnly: view.saving,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      decoration: boxDecoration(
                        context,
                        large: true,
                        error: switch (view.nameError) {
                          null => null,
                          final e => fieldError(context, itemErrorText(l, e)),
                        },
                      ),
                      onChanged: _ctrl.setName,
                    ),
                  ),
                ),
              ],
            ),
          );
          bar = PrimaryBar(
            docked: true,
            label: l.sweepNext,
            saving: busy,
            onPressed: _next,
            secondaryLabel: l.csvDone,
            onSecondary: busy ? null : _finish,
          );
        case SweepStage.done:
          body = _Summary(ids: view.savedIds);
          bar = PrimaryBar(
            docked: true,
            label: l.sweepHome,
            saving: false,
            onPressed: () => context.go('/'),
            secondaryLabel: l.sweepAnotherRoom,
            onSecondary: () => _ctrl.show(SweepStage.room),
            even: true,
          );
      }
    }

    final backToSummary = view.stage == SweepStage.room && started;
    return PopScope(
      canPop: !view.saving && !backToSummary && !_hasInput(view),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        appBar: AppBar(
          leadingWidth: isComfort(context) ? 80 : null,
          leading: AppIconButton(
            label: l.closeTooltip,
            icon: AppIcons.x,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(l.sweepTitle),
        ),
        body: body,
        bottomNavigationBar: bar,
      ),
    );
  }
}

class _RoomStep extends ConsumerWidget {
  const _RoomStep({required this.onPicked});

  final ValueChanged<String?> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final rooms =
        ref.watch(classifiersProvider((ClassifierKind.room, false))).value ??
        const <Classifier>[];
    return ListView(
      padding: withBottomInset(
        context,
        const EdgeInsets.symmetric(vertical: Space.lg),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: Semantics(
            header: true,
            child: Text(
              l.sweepPickRoom,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        const SizedBox(height: Space.sm),
        for (final room in rooms)
          ListTile(
            leading: Icon(classifierIcon(room.iconKey)),
            title: Text(classifierDisplayName(l, room)),
            onTap: () => onPicked(room.id),
          ),
        ListTile(
          leading: const Icon(AppIcons.minusCircle),
          title: Text(unassignedLabel(l, ClassifierKind.room)),
          onTap: () => onPicked(null),
        ),
        ListTile(
          leading: const Icon(AppIcons.plus),
          title: Text(l.createNew),
          onTap: () async {
            final id = await createClassifier(
              context,
              ref,
              ClassifierKind.room,
            );
            if (id != null && context.mounted) onPicked(id);
          },
        ),
      ],
    );
  }
}

/// Free: how much of the item limit is used. Premium: what was added so far.
class _Progress extends ConsumerWidget {
  const _Progress({required this.added});

  final int added;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    if (ref.watch(entitlementProvider) == Entitlement.premium) {
      return Text(l.sweepAdded(added), style: style);
    }
    final used = ref.watch(summaryProvider).value?.total ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.xs,
      children: [
        Text(l.settingsFreeUsage(used, FreeLimits.items), style: style),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: (used / FreeLimits.items).clamp(0, 1).toDouble(),
            minHeight: 6,
            borderRadius: BorderRadius.circular(Radii.full),
          ),
        ),
      ],
    );
  }
}

class _RoomChip extends ConsumerWidget {
  const _RoomChip({required this.roomId, required this.onPressed});

  final String? roomId;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final room =
        (ref.watch(classifiersProvider((ClassifierKind.room, true))).value ??
                const <Classifier>[])
            .where((c) => c.id == roomId)
            .firstOrNull;
    final name = room == null
        ? unassignedLabel(l, ClassifierKind.room)
        : classifierDisplayName(l, room);
    return Semantics(
      label: l.fieldRoom,
      child: ActionChip(
        avatar: Icon(
          room == null ? AppIcons.house : classifierIcon(room.iconKey),
        ),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.xs,
          children: [
            Flexible(child: Text(name)),
            const Icon(AppIcons.caretDown, size: 16),
          ],
        ),
        onPressed: onPressed,
      ),
    );
  }
}

class _PhotoBox extends StatelessWidget {
  const _PhotoBox({
    required this.strip,
    required this.focusNode,
    required this.onTake,
    required this.onRemove,
  });

  final AttachmentStripState strip;
  final FocusNode focusNode;
  final VoidCallback? onTake;
  final ValueChanged<String>? onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final photo = strip.staged.lastOrNull;
    final bytes = photo?.thumbnail;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.lg),
      side: BorderSide(color: scheme.outline),
    );
    final Widget content;
    if (strip.busy) {
      content = Center(
        child: CircularProgressIndicator(semanticsLabel: l.attachProcessing),
      );
    } else if (bytes != null) {
      content = Image.memory(bytes, fit: BoxFit.contain, gaplessPlayback: true);
    } else {
      content = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            photo == null ? AppIcons.camera : AppIcons.image,
            size: 32,
            color: scheme.primary,
          ),
          const SizedBox(height: Space.sm),
          Text(
            l.attachSourceCamera,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: bytes == null ? null : l.attachSourceCamera,
          child: Material(
            color: scheme.surfaceContainerLowest,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              focusNode: focusNode,
              onTap: onTake,
              child: SizedBox(height: 180, child: content),
            ),
          ),
        ),
        if (photo != null)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: onRemove == null ? null : () => onRemove!(photo.id),
              icon: const Icon(AppIcons.trash),
              label: Text(l.attachRemove),
            ),
          ),
      ],
    );
  }
}

class _CategoryChips extends ConsumerWidget {
  const _CategoryChips({required this.selected, required this.onPicked});

  final String? selected;
  final void Function(String? id, String? displayName)? onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final categories =
        ref
            .watch(classifiersProvider((ClassifierKind.category, false)))
            .value ??
        const <Classifier>[];
    return LabeledField(
      label: l.fieldCategory,
      large: true,
      mergeSemantics: false,
      child: Wrap(
        spacing: Space.sm,
        runSpacing: Space.sm,
        children: [
          for (final c in categories)
            ChoiceChip(
              avatar: Icon(classifierIcon(c.iconKey)),
              showCheckmark: false,
              label: Text(classifierDisplayName(l, c)),
              selected: c.id == selected,
              onSelected: onPicked == null
                  ? null
                  : (on) {
                      AppHaptics.select();
                      on
                          ? onPicked!(c.id, classifierDisplayName(l, c))
                          : onPicked!(null, null);
                    },
            ),
        ],
      ),
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({required this.ids});

  final List<String> ids;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final live = ref.watch(itemsProvider).value;
    if (live == null) return const DelayedProgress();
    final byId = {for (final i in live) i.id: i};
    final items = [for (final id in ids) ?byId[id]];
    final missing = items.where((i) => i.coverageEnd == null).length;
    final categories = {
      for (final c
          in ref
                  .watch(classifiersProvider((ClassifierKind.category, true)))
                  .value ??
              const <Classifier>[])
        c.id: c.iconKey,
    };
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            l.sweepAdded(items.length),
            style: theme.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: Space.md),
        if (missing > 0) ...[
          NoticeCard(icon: AppIcons.shield, body: l.sweepMissing(missing)),
          const SizedBox(height: Space.md),
        ],
        for (final item in items)
          _AddedItem(item: item, iconKey: categories[item.categoryId]),
      ],
    );
  }
}

class _AddedItem extends StatelessWidget {
  const _AddedItem({required this.item, required this.iconKey});

  final Item item;
  final String? iconKey;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: Space.xs),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(classifierIcon(iconKey ?? ''), color: scheme.primary),
        title: Text(item.name),
        subtitle: item.coverageEnd == null
            ? Text(l.addWarrantyInfo, style: TextStyle(color: scheme.primary))
            : null,
        trailing: Icon(
          item.coverageEnd == null ? AppIcons.caretRight : AppIcons.checkCircle,
        ),
        onTap: () => context.push('/item/${item.id}/edit?focus=warrantyMonths'),
      ),
    );
  }
}
