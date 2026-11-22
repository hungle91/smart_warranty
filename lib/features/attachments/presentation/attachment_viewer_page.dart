import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/utils/result.dart';
import '../providers.dart';
import 'attachment_labels.dart';

/// Stand-in until the full-screen viewer (slice 5) replaces it.
class AttachmentViewerPage extends ConsumerWidget {
  const AttachmentViewerPage({super.key, required this.attachmentId});

  final String attachmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final found = ref.watch(attachmentByIdProvider(attachmentId));
    return Scaffold(
      appBar: AppBar(title: Text(l.attachStripLabel)),
      body: found.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l.errGeneric)),
        data: (result) => switch (result) {
          Ok(:final value) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  attachmentKindLabel(l, value.kind),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(value.fileName),
              ],
            ),
          ),
          Err() => Center(child: Text(l.loadErrNotFound)),
        },
      ),
    );
  }
}
