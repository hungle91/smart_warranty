import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/error_state.dart';
import '../domain/item.dart';
import '../providers.dart';

/// Reads an item with its encrypted fields and builds the page around it, or
/// a page that says why it cannot be opened.
class LoadedItem extends ConsumerWidget {
  const LoadedItem({super.key, required this.itemId, required this.builder});

  final String itemId;
  final Widget Function(Item item) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    void retry() => ref.invalidate(itemProvider(itemId));
    return ref
        .watch(itemProvider(itemId))
        .when(
          loading: () =>
              Scaffold(appBar: AppBar(), body: const DelayedProgress()),
          error: (_, _) => _LoadError(child: ErrorState(onRetry: retry)),
          data: (result) => switch (result) {
            Ok(:final value) => builder(value),
            Err(:final failure) => _LoadError(
              child: switch (failure) {
                CryptoFailure() => DeadEndState(message: l.loadErrCrypto),
                NotFoundFailure() => DeadEndState(message: l.loadErrNotFound),
                _ => ErrorState(onRetry: retry),
              },
            ),
          },
        );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(), body: child);
}
