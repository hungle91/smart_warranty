import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../../attachments/presentation/attachment_strip.dart';
import '../../attachments/providers.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/domain/default_classifiers.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../../taxonomy/providers.dart';
import '../../warranty/domain/warranty_status.dart';
import '../../warranty/presentation/warranty_meter.dart';
import '../../warranty/providers.dart';
import '../domain/dates.dart';
import '../domain/item.dart';
import '../domain/serial_mask.dart';
import '../providers.dart';
import 'item_delete_flow.dart';
import 'item_share_text.dart';

enum _MenuAction { duplicate, share, delete }

class ItemDetailPage extends ConsumerStatefulWidget {
  const ItemDetailPage({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends ConsumerState<ItemDetailPage> {
  var _leaving = false;
  var _adding = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_leaving) return const Scaffold(body: SizedBox.shrink());
    final items = ref.watch(itemsProvider);
    return items.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => _Message(text: l.errGeneric),
      data: (list) {
        final item =
            list.where((i) => i.id == widget.itemId).firstOrNull ?? _fetched();
        return item == null
            ? _Message(text: l.loadErrNotFound)
            : _content(context, item);
      },
    );
  }

  /// A freshly saved item (Duplicate) can reach this page before the list
  /// stream has emitted it.
  Item? _fetched() {
    final result = ref.watch(itemProvider(widget.itemId)).value;
    return result is Ok<Item> && result.value.deletedAt == null
        ? result.value
        : null;
  }

  Widget _content(BuildContext context, Item item) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final today = dateOnly(ref.watch(clockProvider)());
    final info = warrantyInfoOf(
      item.warrantyEnd,
      today,
      expiringSoonDays: ref.watch(expiringSoonDaysProvider),
    );
    final attachments =
        ref.watch(itemAttachmentsProvider(item.id)).value ??
        const <Attachment>[];
    final photo = attachments
        .where((a) => a.kind == AttachmentKind.photo && !a.isPdf)
        .firstOrNull;
    final receipt = attachments
        .where((a) => a.kind == AttachmentKind.receipt)
        .firstOrNull;
    final category = _byId(
      ref.watch(classifiersProvider((ClassifierKind.category, true))),
    )[item.categoryId];
    final room = _byId(
      ref.watch(classifiersProvider((ClassifierKind.room, true))),
    )[item.roomId];
    final theme = Theme.of(context);

    final subtitle = [
      for (final s in [
        item.brand,
        item.model,
        room == null ? null : classifierDisplayName(l, room),
      ])
        if (s != null && s.isNotEmpty) s,
    ].join(' · ');
    final purchaseRows = [
      if (item.purchaseDate != null)
        (l.fieldPurchaseDate, formatDate(item.purchaseDate!, locale)),
      if (item.price != null)
        (
          l.fieldPrice,
          formatPrice(item.price!.minor, item.price!.currency, locale),
        ),
      if (_has(item.retailer)) (l.fieldRetailer, item.retailer!),
      if (_has(item.invoiceNo)) (l.fieldInvoiceNo, item.invoiceNo!),
    ];

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: l.actionEdit,
            icon: const Icon(AppIcons.pencilSimple),
            onPressed: () => context.push('/item/${item.id}/edit'),
          ),
          PopupMenuButton<_MenuAction>(
            tooltip: l.itemMenuTooltip,
            icon: const Icon(AppIcons.dotsThreeVertical),
            onSelected: (a) => _onMenu(a, item, locale, today),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _MenuAction.duplicate,
                child: Text(l.actionDuplicate),
              ),
              PopupMenuItem(
                value: _MenuAction.share,
                child: Text(l.actionShareInfo),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: _MenuAction.delete,
                child: Text(
                  l.actionDelete,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Space.lg),
        children: [
          _Hero(photo: photo, categoryIconKey: category?.iconKey),
          const SizedBox(height: Space.lg),
          Text(item.name, style: theme.textTheme.titleLarge),
          if (subtitle.isNotEmpty)
            Text(subtitle, style: theme.textTheme.bodyMedium),
          const SizedBox(height: Space.lg),
          WarrantyMeter(
            info: info,
            purchaseDate: item.purchaseDate,
            locale: locale,
            onAddWarranty: () => context.push('/item/${item.id}/edit'),
          ),
          if (receipt != null) ...[
            const SizedBox(height: Space.md),
            FilledButton.tonalIcon(
              onPressed: () => context.push('/attachment/${receipt.id}'),
              icon: const Icon(AppIcons.receipt),
              label: Text(l.openInvoice),
            ),
          ],
          if (purchaseRows.isNotEmpty) ...[
            _SectionTitle(l.sectionPurchase),
            for (final (label, value) in purchaseRows)
              _InfoRow(label: label, value: value),
          ],
          if (_has(item.serial) || _has(item.barcode)) ...[
            _SectionTitle(l.detailSectionProduct),
            if (_has(item.serial)) _SerialRow(serial: item.serial!),
            if (_has(item.barcode))
              _InfoRow(label: l.fieldBarcode, value: item.barcode!),
          ],
          _SectionTitle(
            l.attachGridTitle(attachments.length),
            trailing: IconButton(
              tooltip: l.attachSheetTitle,
              icon: const Icon(AppIcons.plus),
              onPressed: () => _addFile(item),
            ),
          ),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: Space.sm,
            crossAxisSpacing: Space.sm,
            children: [
              for (final a in attachments) _GridTile(attachment: a),
              for (var i = 0; i < _adding; i++) const _AddingTile(),
            ],
          ),
          if (_has(item.notes)) ...[
            _SectionTitle(l.fieldNotes),
            Text(item.notes!, style: theme.textTheme.bodyLarge),
          ],
        ],
      ),
    );
  }

  Future<void> _onMenu(
    _MenuAction action,
    Item item,
    String locale,
    DateTime today,
  ) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    switch (action) {
      case _MenuAction.share:
        await ref.read(textSharerProvider)(
          itemShareText(
            l,
            item,
            locale: locale,
            today: today,
            expiringSoonDays: ref.read(expiringSoonDaysProvider),
          ),
        );
      case _MenuAction.duplicate:
        final router = GoRouter.of(context);
        final result = await ref.read(duplicateItemProvider)(
          item,
          l.itemCopyName(item.name),
        );
        switch (result) {
          case Ok(:final value):
            messenger
              ..clearSnackBars()
              ..showSnackBar(SnackBar(content: Text(l.itemDuplicated)));
            router.pushReplacement('/item/${value.id}');
          case Err():
            messenger.showSnackBar(SnackBar(content: Text(l.errGeneric)));
        }
      case _MenuAction.delete:
        final router = GoRouter.of(context);
        setState(() => _leaving = true);
        final deleted = await deleteItemWithUndo(
          context,
          item,
          delete: ref.read(deleteItemProvider),
          restore: ref.read(restoreItemProvider),
        );
        if (!mounted) return;
        if (!deleted) {
          setState(() => _leaving = false);
          return;
        }
        if (router.canPop()) {
          router.pop();
        } else {
          router.go('/');
        }
    }
  }

  Future<void> _addFile(Item item) async {
    final choice = await showAddAttachmentSheet(context, AttachmentKind.photo);
    if (choice == null || !mounted) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    void fail(AppFailure f) => messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(attachmentErrorText(l, f))));

    setState(() => _adding++);
    try {
      final picked = await ref.read(attachmentPickerProvider).pick(choice.$2);
      switch (picked) {
        case Err(:final failure):
          fail(failure);
        case Ok(value: null):
          break;
        case Ok(:final value?):
          final added = await ref.read(addAttachmentProvider)(
            itemId: item.id,
            bytes: value.bytes,
            fileName: value.name,
            kind: choice.$1,
            source: value.source,
          );
          if (added case Err(:final failure)) fail(failure);
      }
    } finally {
      if (mounted) setState(() => _adding--);
    }
  }

  Map<String, Classifier> _byId(AsyncValue<List<Classifier>> value) => {
    for (final c in value.value ?? const <Classifier>[]) c.id: c,
  };

  bool _has(String? s) => s != null && s.isNotEmpty;
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(child: Text(text)),
  );
}

class _Hero extends ConsumerWidget {
  const _Hero({required this.photo, required this.categoryIconKey});

  final Attachment? photo;
  final String? categoryIconKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final a = photo;
    final image = a == null ? null : ref.watch(attachmentImageProvider(a.id));
    final bytes = image?.value;
    final showIcon = a == null || (image != null && !image.isLoading);
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.lg),
        child: bytes != null
            ? Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true)
            : ColoredBox(
                color: showIcon
                    ? theme.colorScheme.secondaryContainer
                    : theme.colorScheme.surfaceContainerHighest,
                child: showIcon
                    ? Center(
                        child: Icon(
                          classifierIcon(
                            categoryIconKey ?? customCategoryIconKey,
                          ),
                          size: 56,
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                      )
                    : null,
              ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.xl, bottom: Space.sm),
    child: Row(
      children: [
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.titleMedium),
        ),
        ?trailing,
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: theme.textTheme.bodyMedium),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _SerialRow extends StatefulWidget {
  const _SerialRow({required this.serial});

  final String serial;

  @override
  State<_SerialRow> createState() => _SerialRowState();
}

class _SerialRowState extends State<_SerialRow> {
  var _shown = false;

  Future<void> _copy() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: widget.serial));
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l.serialCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${l.fieldSerial}  ',
                  style: theme.textTheme.bodyMedium,
                ),
                TextSpan(
                  text: _shown ? widget.serial : maskSerial(widget.serial),
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
        TextButton(
          onPressed: () => setState(() => _shown = !_shown),
          child: Text(_shown ? l.serialHide : l.serialShow),
        ),
        TextButton(onPressed: _copy, child: Text(l.serialCopy)),
      ],
    );
  }
}

class _GridTile extends StatelessWidget {
  const _GridTile({required this.attachment});

  final Attachment attachment;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final label = attachmentKindLabel(l, attachment.kind);
    return Semantics(
      button: true,
      label: '$label, ${attachment.fileName}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.md),
        onTap: () => context.push('/attachment/${attachment.id}'),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(Radii.md),
              child: ExistingAttachmentThumb(attachment: attachment),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withValues(alpha: 0.85),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(Radii.md),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.xs,
                    vertical: 2,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddingTile extends StatelessWidget {
  const _AddingTile();

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).attachProcessing,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    ),
  );
}
