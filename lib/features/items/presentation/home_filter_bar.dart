import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../taxonomy/domain/classifier_choice.dart';
import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../../taxonomy/presentation/classifier_picker.dart';
import '../../taxonomy/providers.dart';
import '../../household/presentation/member_picker.dart';
import '../../household/providers.dart';
import '../application/home_query.dart';
import '../domain/item_health.dart';
import '../domain/item_query.dart';
import 'missing_info.dart';

const searchDebounce = Duration(milliseconds: 300);

class HomeSearchBar extends ConsumerStatefulWidget {
  const HomeSearchBar({super.key, this.focusNode});

  final FocusNode? focusNode;

  @override
  ConsumerState<HomeSearchBar> createState() => _HomeSearchBarState();
}

class _HomeSearchBarState extends ConsumerState<HomeSearchBar> {
  late final _text = TextEditingController(
    text: ref.read(homeFiltersProvider).text,
  );
  Timer? _debounce;

  @override
  void dispose() {
    if (_debounce?.isActive ?? false) {
      final filters = _filters;
      final text = _text.text;
      Future.microtask(() => filters.setText(text));
    }
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  HomeFiltersController get _filters => ref.read(homeFiltersProvider.notifier);

  void _typed(String value) {
    _debounce?.cancel();
    _debounce = Timer(searchDebounce, () => _filters.setText(value));
    setState(() {});
  }

  void _clearText() {
    _debounce?.cancel();
    _text.clear();
    _filters.setText('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    ref.listen(homeFiltersProvider.select((f) => f.clears), (_, _) {
      _debounce?.cancel();
      _text.clear();
    });

    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.lg,
        Space.sm,
        Space.lg,
        Space.sm,
      ),
      child: SearchBar(
        constraints: const BoxConstraints(minHeight: 52),
        elevation: const WidgetStatePropertyAll(1),
        backgroundColor: WidgetStatePropertyAll(
          theme.colorScheme.surfaceContainerLowest,
        ),
        side: WidgetStatePropertyAll(
          BorderSide(color: theme.colorScheme.outline),
        ),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        controller: _text,
        focusNode: widget.focusNode,
        hintText: l.homeSearchHint,
        leading: const Icon(AppIcons.magnifyingGlass),
        textInputAction: TextInputAction.search,
        onChanged: _typed,
        trailing: [
          if (_text.text.isNotEmpty)
            IconButton(
              tooltip: l.clearSearch,
              icon: const Icon(AppIcons.x),
              onPressed: _clearText,
            ),
        ],
      ),
    );
  }
}

class HomeFilterChips extends ConsumerWidget {
  const HomeFilterChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final filters = ref.watch(homeFiltersProvider);
    final controller = ref.read(homeFiltersProvider.notifier);
    return SingleChildScrollView(
      key: const PageStorageKey('home-chips'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: Space.lg),
      child: Row(
        // The overview tiles filter by status too, so the controls with no
        // other way in come first and stay on screen.
        children: [
          _ClassifierChip(
            kind: ClassifierKind.category,
            label: l.fieldCategory,
            filter: filters.category,
            onPicked: controller.setCategory,
          ),
          _ClassifierChip(
            kind: ClassifierKind.room,
            label: l.fieldRoom,
            filter: filters.room,
            onPicked: controller.setRoom,
          ),
          _ResponsibleChip(
            filter: filters.responsible,
            onPicked: controller.setResponsible,
          ),
          _MissingChip(
            missing: filters.missing,
            onPicked: controller.setMissing,
          ),
          _SortMenu(current: filters.sort, onSelected: controller.setSort),
          _StatusChip(
            label: l.overviewLegendActive,
            value: StatusFilter.active,
            current: filters.status,
          ),
          _StatusChip(
            label: l.statusExpiringSoon,
            value: StatusFilter.expiringSoon,
            current: filters.status,
          ),
          _StatusChip(
            label: l.statusExpired,
            value: StatusFilter.expired,
            current: filters.status,
          ),
        ],
      ),
    );
  }
}

/// A filter set from the overview can pick a chip scrolled off the row.
class _RevealWhenSelected extends StatefulWidget {
  const _RevealWhenSelected({required this.selected, required this.child});

  final bool selected;
  final Widget child;

  @override
  State<_RevealWhenSelected> createState() => _RevealWhenSelectedState();
}

class _RevealWhenSelectedState extends State<_RevealWhenSelected> {
  @override
  void didUpdateWidget(_RevealWhenSelected old) {
    super.didUpdateWidget(old);
    if (!widget.selected || old.selected) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final box = context.findRenderObject();
      if (!mounted || box == null) return;
      Scrollable.of(context, axis: Axis.horizontal).position.ensureVisible(
        box,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: motionDuration(context, Motion.base),
        curve: Motion.curve,
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _StatusChip extends ConsumerWidget {
  const _StatusChip({
    required this.label,
    required this.value,
    required this.current,
  });

  final String label;
  final StatusFilter value;
  final StatusFilter current;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _RevealWhenSelected(
    selected: current == value,
    child: Padding(
      padding: const EdgeInsetsDirectional.only(end: Space.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: current == value,
        // The checkmark takes its room at once: the scroll above measures the
        // chip in the frame it is chosen and would stop short of a growing one.
        chipAnimationStyle: ChipAnimationStyle(
          avatarDrawerAnimation: AnimationStyle.noAnimation,
        ),
        onSelected: (selected) {
          AppHaptics.select();
          ref
              .read(homeFiltersProvider.notifier)
              .setStatus(selected ? value : StatusFilter.all);
        },
      ),
    ),
  );
}

class _ClassifierChip extends ConsumerWidget {
  const _ClassifierChip({
    required this.kind,
    required this.label,
    required this.filter,
    required this.onPicked,
  });

  final ClassifierKind kind;
  final String label;
  final ClassifierChoice filter;
  final ValueChanged<ClassifierChoice> onPicked;

  String? _selectedName(AppLocalizations l, List<Classifier>? all) {
    if (!filter.narrows) return null;
    if (filter.id == null) return unassignedLabel(l, kind);
    final match = all?.where((c) => c.id == filter.id).firstOrNull;
    return match == null ? label : classifierDisplayName(l, match);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final all = ref.watch(classifiersProvider((kind, true))).value;
    return _DropdownChip(
      label: _selectedName(l, all) ?? label,
      selected: filter.narrows,
      onTap: () async {
        final pick = await showClassifierPicker(
          context,
          kind: kind,
          selected: filter,
          forFilter: true,
        );
        if (pick != null) onPicked(pick);
      },
    );
  }
}

class _ResponsibleChip extends ConsumerWidget {
  const _ResponsibleChip({required this.filter, required this.onPicked});

  final ClassifierChoice filter;
  final ValueChanged<ClassifierChoice> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final members = ref.watch(membersProvider).value ?? const [];
    if (members.isEmpty) return const SizedBox.shrink();
    final name = members.where((m) => m.id == filter.id).firstOrNull?.name;
    return _DropdownChip(
      label:
          name ??
          (filter == ClassifierChoice.unassigned
              ? l.noResponsible
              : l.fieldResponsible),
      // A name alone does not say which filter it is.
      semanticsLabel: name == null ? null : '${l.fieldResponsible}, $name',
      selected: filter.narrows,
      onTap: () async {
        final pick = await showMemberPicker(
          context,
          selected: filter,
          forFilter: true,
        );
        if (pick != null) onPicked(pick);
      },
    );
  }
}

class _MissingChip extends StatelessWidget {
  const _MissingChip({required this.missing, required this.onPicked});

  final MissingInfo? missing;
  final ValueChanged<MissingInfo?> onPicked;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final missing = this.missing;
    return _RevealWhenSelected(
      selected: missing != null,
      child: _DropdownChip(
        label: missing == null ? l.missingLabel : missingInfoLabel(l, missing),
        selected: missing != null,
        onTap: () async {
          final pick = await showMissingInfoPicker(context, selected: missing);
          if (pick != null) onPicked(pick.missing);
        },
      ),
    );
  }
}

class _DropdownChip extends StatelessWidget {
  const _DropdownChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.semanticsLabel,
  });

  final String label;
  final String? semanticsLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: Space.sm),
    child: FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, semanticsLabel: semanticsLabel),
          const SizedBox(width: Space.xs),
          const Icon(AppIcons.caretDown, size: 16),
        ],
      ),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
    ),
  );
}

class _SortMenu extends StatelessWidget {
  const _SortMenu({required this.current, required this.onSelected});

  final SortMode current;
  final ValueChanged<SortMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String name(SortMode m) => switch (m) {
      SortMode.expiry => l.sortExpiry,
      SortMode.name => l.sortName,
      SortMode.purchaseDate => l.sortPurchaseDate,
      SortMode.price => l.sortPrice,
    };
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: Space.sm),
      child: PopupMenuButton<SortMode>(
        tooltip: l.sortLabel,
        onSelected: onSelected,
        itemBuilder: (_) => [
          for (final m in SortMode.values)
            CheckedPopupMenuItem(
              value: m,
              checked: m == current,
              child: Text(name(m)),
            ),
        ],
        child: Chip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(name(current)),
              const SizedBox(width: Space.xs),
              const Icon(AppIcons.caretDown, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
