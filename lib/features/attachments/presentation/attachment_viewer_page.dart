import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/viewer_colors.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../../core/widgets/undo_delete.dart';
import '../../scan/presentation/read_button.dart';
import '../../scan/presentation/read_flow.dart';
import '../application/attachment_share_controller.dart';
import '../domain/attachment.dart';
import '../providers.dart';
import 'attachment_labels.dart';
import 'attachment_pages.dart';
import '../../../core/widgets/app_sheet.dart';

const _kinds = [
  AttachmentKind.photo,
  AttachmentKind.receipt,
  AttachmentKind.warrantyCard,
  AttachmentKind.manual,
];

class AttachmentViewerPage extends ConsumerWidget {
  const AttachmentViewerPage({super.key, required this.attachmentId});

  final String attachmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final found = ref.watch(attachmentByIdProvider(attachmentId));
    return found.when(
      loading: () => const _Frame(child: CircularProgressIndicator()),
      error: (_, _) => _Frame(
        child: ErrorState(
          onRetry: () => ref.invalidate(attachmentByIdProvider(attachmentId)),
        ),
      ),
      data: (result) => switch (result) {
        Ok(:final value) => _Viewer(initial: value),
        Err() => _Frame(child: DeadEndState(message: l.attachErrNotFound)),
      },
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ViewerColors.background,
    appBar: AppBar(
      backgroundColor: ViewerColors.background,
      foregroundColor: ViewerColors.text,
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    // The viewer stays dark in a light app theme (design-tokens.md 1.5).
    body: Theme(
      data: buildTheme(
        Brightness.dark,
        comfort: isComfort(context),
        reduceMotion: reduceMotion(context),
      ),
      child: Center(
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: ViewerColors.text),
          child: child,
        ),
      ),
    ),
  );
}

class _Viewer extends ConsumerStatefulWidget {
  const _Viewer({required this.initial});

  final Attachment initial;

  @override
  ConsumerState<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends ConsumerState<_Viewer> {
  PageController? _controller;
  late String _currentId = widget.initial.id;
  var _index = 0;
  var _zoomed = false;
  var _closing = false;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _close() {
    if (!mounted || _closing) return;
    _closing = true;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  /// Keeps the page on the file being viewed when the list changes, and moves
  /// to the neighbour when that file is deleted.
  void _sync(List<Attachment> list) {
    if (list.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _close());
      return;
    }
    final at = list.indexWhere((a) => a.id == _currentId);
    final target = at >= 0 ? at : _index.clamp(0, list.length - 1);
    final controller = _controller;
    if (controller == null) {
      if (at < 0 && _currentId == widget.initial.id) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _close());
        return;
      }
      _controller = PageController(initialPage: target);
      _index = target;
      _currentId = list[target].id;
      return;
    }
    if (list[target].id != _currentId) _zoomed = false;
    _index = target;
    _currentId = list[target].id;
    if (controller.hasClients && controller.page?.round() != target) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && controller.hasClients) controller.jumpToPage(target);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    ref.watch(attachmentShareProvider);
    // A claim's fault photos page among themselves, not among the item's.
    final eventId = widget.initial.serviceEventId;
    final siblings = eventId == null
        ? itemAttachmentsProvider(widget.initial.itemId)
        : eventAttachmentsProvider(eventId);
    final list = ref.watch(siblings);
    return list.when(
      loading: () => const _Frame(child: CircularProgressIndicator()),
      error: (_, _) =>
          _Frame(child: ErrorState(onRetry: () => ref.invalidate(siblings))),
      data: (attachments) {
        _sync(attachments);
        final controller = _controller;
        if (controller == null || attachments.isEmpty) {
          return const _Frame(child: SizedBox.shrink());
        }
        final current = attachments[_index];
        return Scaffold(
          backgroundColor: ViewerColors.background,
          appBar: AppBar(
            backgroundColor: ViewerColors.background,
            foregroundColor: ViewerColors.text,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            // AppBar caps title text at 1.34x; the two lines grow with it.
            toolbarHeight: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.34)
                .scale(kToolbarHeight),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachmentKindLabel(l, current.kind),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  l.viewerCounter(
                    _index + 1,
                    attachments.length,
                    current.fileName,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: ViewerColors.mutedText),
                ),
              ],
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: controller,
                  physics: _zoomed
                      ? const NeverScrollableScrollPhysics()
                      : null,
                  itemCount: attachments.length,
                  onPageChanged: (i) => setState(() {
                    _index = i;
                    _currentId = attachments[i].id;
                    _zoomed = false;
                  }),
                  itemBuilder: (context, i) => AttachmentPage(
                    key: ValueKey(attachments[i].id),
                    attachment: attachments[i],
                    index: i,
                    total: attachments.length,
                    onZoomChanged: (z) {
                      if (i == _index && z != _zoomed) {
                        setState(() => _zoomed = z);
                      }
                    },
                  ),
                ),
              ),
              ColoredBox(
                color: ViewerColors.bar,
                child: Column(
                  children: [
                    _Actions(attachment: current),
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        Space.lg,
                        0,
                        Space.lg,
                        Space.md,
                      ),
                      child: SafeArea(
                        top: false,
                        child: Text(
                          l.viewerEncryptedNote,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: ViewerColors.mutedText),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({required this.attachment});

  final Attachment attachment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final readable =
        ref.watch(attachmentContentProvider(attachment.id)).value is Ok;
    final style = TextButton.styleFrom(
      foregroundColor: ViewerColors.text,
      disabledForegroundColor: ViewerColors.text.withValues(alpha: 0.38),
    );
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        spacing: Space.sm,
        children: [
          TextButton.icon(
            style: style,
            onPressed: readable ? () => _share(context, ref) : null,
            icon: const Icon(AppIcons.shareNetwork),
            label: Text(l.viewerActionShare),
          ),
          if (attachment.kind == AttachmentKind.receipt ||
              attachment.kind == AttachmentKind.warrantyCard)
            ReadButton(
              style: style,
              label: l.readAgainAction,
              icon: AppIcons.scan,
              onPressed: readable
                  ? (context, ref) => rereadAttachment(context, ref, attachment)
                  : null,
            ),
          if (attachment.kind != AttachmentKind.faultPhoto)
            TextButton.icon(
              style: style,
              onPressed: () => _changeKind(context, ref),
              icon: const Icon(AppIcons.tag),
              label: Text(l.viewerActionChangeKind),
            ),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: ViewerColors.danger),
            onPressed: () => _delete(context, ref),
            icon: const Icon(AppIcons.trash),
            label: Text(l.actionDelete),
          ),
        ],
      ),
    );
  }

  Future<void> _share(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final failure = await ref.read(attachmentShareProvider).share(attachment);
    if (failure != null) {
      showAppSnackBar(messenger, attachmentErrorText(l, failure));
    }
  }

  Future<void> _changeKind(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final change = ref.read(changeAttachmentKindProvider);
    final kind = await showAppSheet<AttachmentKind>(
      context: context,
      title: l.viewerChangeKindTitle,
      builder: (sheet) => ListView(
        shrinkWrap: true,
        children: [
          for (final k in _kinds)
            ListTile(
              title: Text(attachmentKindLabel(l, k)),
              selected: k == attachment.kind,
              trailing: k == attachment.kind
                  ? const Icon(AppIcons.check)
                  : null,
              onTap: () => Navigator.pop(sheet, k),
            ),
        ],
      ),
    );
    if (kind == null || kind == attachment.kind) return;
    var result = await change(attachment.id, kind);
    if (result case Err(failure: BlockedFailure(:final reason))) {
      if (!context.mounted || !await openPaywall(context, reason)) return;
      result = await change(attachment.id, kind);
    }
    if (result is Err) {
      showAppSnackBar(messenger, l.errGeneric);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) {
    final delete = ref.read(deleteAttachmentProvider);
    final restore = ref.read(restoreAttachmentProvider);
    return deleteWithUndo(
      context,
      name: attachment.fileName,
      delete: () => delete(attachment.id),
      restore: () => restore(attachment.id),
    );
  }
}
