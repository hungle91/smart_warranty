import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/presentation/attachment_strip.dart';
import '../../items/domain/item.dart';
import '../../items/providers.dart';
import '../application/shared_batch.dart';
import '../providers.dart';

enum SharedChoice { create, attach }

/// Asks what to do with files shared from another app; null when closed.
Future<SharedChoice?> showSharedFilesSheet(
  BuildContext context,
  SharedBatch batch,
) => showAppSheet<SharedChoice>(
  context: context,
  isScrollControlled: true,
  title: AppLocalizations.of(context).sharedTitle,
  builder: (_) => _SharedFilesSheet(batch: batch),
);

/// How many files were not taken, and what is accepted.
String leftOutText(AppLocalizations l, int count) =>
    [l.sharedLeftOut(count), l.sharedLimits, l.attachErrUnsupported].join('\n');

class _SharedFilesSheet extends ConsumerWidget {
  const _SharedFilesSheet({required this.batch});

  final SharedBatch batch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final hasItems = ref.watch(itemsProvider).value?.isNotEmpty ?? false;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            child: Text(
              batch.files.length == 1
                  ? batch.files.single.name
                  : l.sharedCount(batch.files.length),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodyLarge,
            ),
          ),
          if (batch.leftOut > 0)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                Space.lg,
                Space.sm,
                Space.lg,
                0,
              ),
              child: Text(leftOutText(l, batch.leftOut)),
            ),
          const SizedBox(height: Space.sm),
          ListTile(
            leading: const Icon(AppIcons.plus),
            title: Text(l.sharedCreate),
            onTap: () => Navigator.pop(context, SharedChoice.create),
          ),
          if (hasItems)
            ListTile(
              leading: const Icon(AppIcons.paperclip),
              title: Text(l.sharedAttach),
              onTap: () => Navigator.pop(context, SharedChoice.attach),
            ),
        ],
      ),
    );
  }
}

Future<Item?> showItemPicker(BuildContext context) => showAppSheet<Item>(
  context: context,
  isScrollControlled: true,
  title: AppLocalizations.of(context).sharedPickItem,
  builder: (_) => const _ItemPicker(),
);

class _ItemPicker extends ConsumerStatefulWidget {
  const _ItemPicker();

  @override
  ConsumerState<_ItemPicker> createState() => _ItemPickerState();
}

class _ItemPickerState extends ConsumerState<_ItemPicker> {
  var _text = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = ref.watch(itemSearchProvider(_text)).value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.lg,
            vertical: Space.sm,
          ),
          child: TextField(
            decoration: InputDecoration(
              hintText: l.homeSearchHint,
              prefixIcon: const Icon(AppIcons.magnifyingGlass),
            ),
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _text = value),
          ),
        ),
        Expanded(
          child: items == null
              ? const DelayedProgress()
              : items.isEmpty
              ? Center(child: Text(l.noMatchesTitle))
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final item = items[i];
                    final detail = [
                      for (final s in [item.brand, item.model])
                        if (s != null && s.isNotEmpty) s,
                    ].join(' · ');
                    return ListTile(
                      title: Text(item.name),
                      subtitle: detail.isEmpty ? null : Text(detail),
                      onTap: () => Navigator.pop(context, item),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// The type every file of the share gets; null when closed.
Future<AttachmentKind?> showSharedKindSheet(BuildContext context, Item item) =>
    showAppSheet<AttachmentKind>(
      context: context,
      isScrollControlled: true,
      title: item.name,
      builder: (_) => const _KindSheet(),
    );

class _KindSheet extends StatefulWidget {
  const _KindSheet();

  @override
  State<_KindSheet> createState() => _KindSheetState();
}

class _KindSheetState extends State<_KindSheet> {
  var _kind = AttachmentKind.receipt;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AttachmentKindChips(
          selected: _kind,
          onSelected: (k) => setState(() => _kind = k),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: FilledButton(
            onPressed: () => Navigator.pop(context, _kind),
            child: Text(AppLocalizations.of(context).sharedAttachAction),
          ),
        ),
      ],
    ),
  );
}
