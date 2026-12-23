import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/navigator_changes.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/providers.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../attachments/application/item_attachment_adder.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/domain/attachment_picker.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../../entitlements/providers.dart';
import '../../items/domain/item.dart';
import '../../lock/providers.dart';
import '../../onboarding/providers.dart';
import '../../scan/providers.dart';
import '../application/shared_batch.dart';
import '../providers.dart';
import 'shared_files_sheets.dart';

final _log = Logger('SharedFiles');

/// Asks about files shared from other apps, one share at a time, once the user
/// is on a screen where nothing is half done. Until then the files wait.
class SharedFilesListener extends ConsumerStatefulWidget {
  const SharedFilesListener({
    super.key,
    required this.router,
    required this.child,
  });

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<SharedFilesListener> createState() =>
      _SharedFilesListenerState();
}

class _SharedFilesListenerState extends ConsumerState<SharedFilesListener>
    with WidgetsBindingObserver {
  /// Leaving one of these loses nothing the user typed.
  static const _calmRoutes = {
    '/',
    '/reminders',
    '/reports',
    '/settings',
    '/item/:id',
  };

  late final NavigatorChanges _changes = ref.read(navigatorChangesProvider);
  final _announced = <String>{};
  var _running = false;
  var _again = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _changes.addListener(_check);
    widget.router.routerDelegate.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void didUpdateWidget(SharedFilesListener old) {
    super.didUpdateWidget(old);
    if (old.router == widget.router) return;
    old.router.routerDelegate.removeListener(_check);
    widget.router.routerDelegate.addListener(_check);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _changes.removeListener(_check);
    widget.router.routerDelegate.removeListener(_check);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(lockControllerProvider.select((s) => s.locked), (_, locked) {
      if (!locked) _check();
    });
    ref.listen(onboardingDoneProvider, (_, _) => _check());
    return widget.child;
  }

  BuildContext? get _navigatorContext =>
      widget.router.routerDelegate.navigatorKey.currentContext;

  /// The files stay where they are while the app cannot save or show anything.
  bool get _hidden =>
      ref.read(lockControllerProvider).locked ||
      !ref.read(onboardingDoneProvider) ||
      ref.read(openFailureProvider) != null;

  bool get _busy =>
      _changes.hasOpenDialog ||
      !_calmRoutes.contains(widget.router.state.fullPath);

  Future<void> _check() async {
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      do {
        _again = false;
        await _next();
      } while (_again && mounted);
    } on Object catch (e) {
      // The files stay in place for the next resume. Only the type is logged:
      // a file error names the shared file.
      _log.warning('shared files check failed: ${e.runtimeType}');
    } finally {
      _running = false;
    }
  }

  Future<void> _next() async {
    final drop = ref.read(sharedDropProvider);
    final batch = (await drop.pending()).firstOrNull;
    if (batch == null) return;
    // A sheet opened while the router swaps pages goes away with the old one.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || _hidden) return;
    final context = _navigatorContext;
    if (context == null || !context.mounted) return;
    if (_busy) {
      if (_announced.add(batch.id)) {
        _say(context, AppLocalizations.of(context).sharedWaiting);
      }
      return;
    }
    if (batch.files.isEmpty) {
      await drop.discard(batch);
      if (context.mounted) {
        _say(context, leftOutText(AppLocalizations.of(context), batch.leftOut));
      }
    } else {
      while (context.mounted && await _ask(context, drop, batch)) {}
    }
    _again = true;
  }

  /// True when the question should be asked again.
  Future<bool> _ask(
    BuildContext context,
    SharedDrop drop,
    SharedBatch batch,
  ) async {
    final page = widget.router.routerDelegate.currentConfiguration;
    final choice = await showSharedFilesSheet(context, batch);
    if (!context.mounted) return false;
    switch (choice) {
      case null:
        // A page that goes away (a tapped notification) takes the sheet with
        // it; only the user closing it means the files are not wanted. The same
        // page opened again has the same URI but not the same configuration.
        if (widget.router.routerDelegate.currentConfiguration == page) {
          await drop.discard(batch);
        }
        return false;
      case SharedChoice.create:
        final claimed = await drop.claim(batch);
        if (context.mounted) await _create(context, claimed);
        return false;
      case SharedChoice.attach:
        final item = await showItemPicker(context);
        if (item == null || !context.mounted) return true;
        final kind = await showSharedKindSheet(context, item);
        if (kind == null) return true;
        final claimed = await drop.claim(batch);
        if (context.mounted) await _attach(context, drop, claimed, item, kind);
        return false;
    }
  }

  Future<void> _create(BuildContext context, SharedBatch? batch) async {
    final first = await batch?.files.first.take();
    // The form shows the upgrade card at the item limit; the review does not.
    final review =
        await _allowed(const AddItem()) && await _allowed(const ScanReceipt());
    if (!context.mounted) return;
    if (batch == null || first == null) {
      _say(context, AppLocalizations.of(context).attachErrNotFound);
      return;
    }
    ref
        .read(scanHandoffProvider.notifier)
        .put(first, more: _readers(batch.files.skip(1)));
    // Not awaited: push completes when that page closes.
    unawaited(
      widget.router.push(
        review ? '/item/scan-review' : '/item/new?source=scan',
      ),
    );
  }

  /// Fails open, as Quick Add does: a broken counter must not stop a scan.
  Future<bool> _allowed(Feature feature) async {
    try {
      return await ref.read(featureGateProvider)(feature) is Allowed;
    } on Object {
      return true;
    }
  }

  Future<void> _attach(
    BuildContext context,
    SharedDrop drop,
    SharedBatch? batch,
    Item item,
    AttachmentKind kind,
  ) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (batch == null) {
      showAppSnackBar(messenger, l.attachErrNotFound);
      return;
    }
    final path = '/item/${item.id}';
    // Keeps the count alive until the item page watches it.
    final inFlight = ref.listenManual(
      itemAttachmentAdderProvider(item.id),
      (_, _) {},
    );
    final adding = ref
        .read(itemAttachmentAdderProvider(item.id).notifier)
        .addAll(_readers(batch.files), kind);
    // The page shows a placeholder for each file on its way.
    if (widget.router.state.uri.path != path) {
      unawaited(widget.router.push(path, extra: item));
    }
    final (:saved, :failure) = await adding.whenComplete(inFlight.close);
    // Files past the Free limit were never read.
    await drop.discard(batch);
    final total = batch.files.length;
    final bar = showSavedSnackBar(
      messenger,
      [
        if (saved == total)
          l.sharedAttached(item.name, saved)
        else
          l.sharedAttachedSome(saved, total),
        if (failure != null && failure is! BlockedFailure)
          attachmentErrorText(l, failure),
      ],
      action: failure is BlockedFailure && context.mounted
          ? SnackBarAction(
              label: l.paywallCardAction,
              onPressed: () => openPaywall(context, failure.reason),
            )
          : null,
    );
    // The question about the next share would cover what went wrong.
    if (failure != null) await bar.closed;
  }

  List<InputReader> _readers(Iterable<SharedFile> files) => [
    for (final f in files) f.take,
  ];

  void _say(BuildContext context, String text) =>
      showAppSnackBar(ScaffoldMessenger.of(context), text);
}
