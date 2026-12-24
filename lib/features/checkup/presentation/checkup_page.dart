import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/shadows.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/app_segmented_button.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/providers.dart';
import '../../items/application/home_query.dart';
import '../../items/domain/dates.dart';
import '../../items/domain/item.dart';
import '../../items/providers.dart';
import '../../reminders/application/reminder_controller.dart';
import '../../reminders/providers.dart';
import '../../support_directory/domain/support_directory.dart';
import '../../support_directory/providers.dart';
import '../../warranty/domain/remaining_time.dart';
import '../../warranty/domain/warranty_status.dart';
import '../../warranty/presentation/remaining_text.dart';
import '../domain/checkup.dart';
import 'checkup_text.dart';

enum _Answer { ok, problem }

/// A short list to go through while repairs are still free (UI_UX_DESIGN
/// 8.22, design section 6.15). Answers live only as long as the page.
class CheckupPage extends ConsumerStatefulWidget {
  const CheckupPage({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<CheckupPage> createState() => _CheckupPageState();
}

class _CheckupPageState extends ConsumerState<CheckupPage> {
  final _answers = <CheckupPoint, _Answer>{};
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final watched = ref.watch(watchedItemProvider(widget.itemId));
    final item = watched.value;
    // Kept loaded, so finishing does not wait for the first read.
    ref.watch(scheduledRemindersProvider);
    return Scaffold(
      // The title is too long for the bar in most languages.
      appBar: AppBar(),
      body: watched.hasError
          ? ErrorState(
              onRetry: () => ref.invalidate(watchedItemProvider(widget.itemId)),
            )
          : !watched.hasValue
          ? const DelayedProgress()
          : item == null
          ? DeadEndState(message: l.loadErrNotFound)
          : _list(l, item),
      bottomNavigationBar: item == null ? null : _bar(l, item),
    );
  }

  Widget _list(AppLocalizations l, Item item) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        Semantics(
          header: true,
          child: Text(l.checkupTitle, style: theme.textTheme.titleLarge),
        ),
        const SizedBox(height: Space.xs),
        Text(item.name, style: theme.textTheme.bodyLarge),
        Text(
          remainingText(
            l,
            remainingTimeOf(
              warrantyInfoOf(item.coverageEnd, ref.watch(todayProvider)),
            ),
          ),
          style: muted,
        ),
        const SizedBox(height: Space.lg),
        for (final point in checkupPointsOf(item.categoryId)) ...[
          _PointCard(
            text: checkupPointText(l, point),
            answer: _answers[point],
            onChanged: (a) => setState(() => _answers[point] = a),
          ),
          const SizedBox(height: Space.md),
        ],
        Text(l.checkupDisclaimer, style: muted),
      ],
    );
  }

  Widget _bar(AppLocalizations l, Item item) {
    final answers = [
      for (final p in checkupPointsOf(item.categoryId)) _answers[p],
    ];
    if (answers.contains(_Answer.problem)) {
      return PrimaryBar(
        docked: true,
        label: l.checkupClaim,
        saving: false,
        onPressed: () => showAppSheet<void>(
          context: context,
          isScrollControlled: true,
          title: l.checkupClaim,
          builder: (_) => _ClaimHelp(item: item),
        ),
      );
    }
    final complete = !answers.contains(null);
    return PrimaryBar(
      docked: true,
      label: l.checkupAllGood,
      saving: _saving,
      onPressed: complete ? () => _finish(l) : null,
      above: [if (!complete) Text(l.checkupHint, textAlign: TextAlign.center)],
    );
  }

  Future<void> _finish(AppLocalizations l) async {
    final messenger = ScaffoldMessenger.of(context);
    final view = View.of(context);
    final direction = Directionality.of(context);
    final router = GoRouter.of(context);
    final controller = ref.read(reminderControllerProvider);
    setState(() => _saving = true);
    ReminderUndo? undo;
    try {
      final due = dueWarrantyReminder(
        await ref.read(scheduledRemindersProvider.future),
        itemId: widget.itemId,
        today: toEpochDay(ref.read(clockProvider)()),
      );
      if (due != null) undo = await controller.markDone(due);
    } on Object {
      if (mounted) setState(() => _saving = false);
      showAppSnackBar(messenger, l.errGeneric);
      return;
    }
    if (!mounted) return;
    final done = undo;
    final message = done == null ? l.checkupAllGoodSnack : l.remDoneSnack;
    showAppSnackBar(
      messenger,
      message,
      action: done == null
          ? null
          : SnackBarAction(
              label: l.actionUndo,
              onPressed: () => controller.undo(done),
            ),
    );
    SemanticsService.sendAnnouncement(
      view,
      done == null ? message : '$message. ${l.actionUndo}',
      direction,
    );
    router.canPop() ? router.pop() : router.go('/item/${widget.itemId}');
  }
}

class _PointCard extends StatelessWidget {
  const _PointCard({
    required this.text,
    required this.answer,
    required this.onChanged,
  });

  final String text;
  final _Answer? answer;
  final ValueChanged<_Answer> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(Radii.lg),
        boxShadow: Shadows.e1Of(context),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        // One group, so a screen reader names the question with its answers.
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: text,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(
                child: Text(text, style: theme.textTheme.bodyLarge),
              ),
              const SizedBox(height: Space.md),
              AppSegmentedButton<_Answer>(
                segments: [
                  ButtonSegment(
                    value: _Answer.ok,
                    icon: const Icon(AppIcons.checkCircle),
                    label: Text(l.checkupOk),
                  ),
                  ButtonSegment(
                    value: _Answer.problem,
                    icon: const Icon(AppIcons.warning),
                    label: Text(l.checkupProblem),
                  ),
                ],
                selected: answer,
                onChanged: onChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the app can already offer for a claim. The Claim Assistant (#279)
/// takes this place.
class _ClaimHelp extends ConsumerWidget {
  const _ClaimHelp({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final receipt = ref
        .watch(itemAttachmentsProvider(item.id))
        .value
        ?.where((a) => a.kind == AttachmentKind.receipt)
        .firstOrNull;
    final brand = item.brand?.trim() ?? '';
    final support = ref.watch(supportEnabledProvider) && brand.isNotEmpty;
    final hotline = support
        ? ref
              .watch(cachedSupportContactProvider(brand))
              .value
              ?.phones
              .firstOrNull
        : null;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    void open(String location) {
      Navigator.of(context).pop();
      router.push(location);
    }

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (receipt == null && !support)
            Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Text(l.checkupContactSeller),
            ),
          if (receipt != null)
            ListTile(
              leading: const Icon(AppIcons.receipt),
              title: Text(l.openInvoice),
              onTap: () => open('/attachment/${receipt.id}'),
            ),
          if (hotline != null)
            ListTile(
              leading: const Icon(AppIcons.phone),
              title: Text(l.supportCallNumber(hotline)),
              onTap: () async {
                Navigator.of(context).pop();
                if (!await ref.read(urlLauncherProvider)(telUri(hotline))) {
                  showAppSnackBar(messenger, l.errGeneric);
                }
              },
            ),
          if (support)
            ListTile(
              leading: const Icon(AppIcons.headset),
              title: Text(l.supportTitle),
              onTap: () => open('/item/${item.id}/support'),
            ),
        ],
      ),
    );
  }
}
