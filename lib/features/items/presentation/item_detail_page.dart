import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../attachments/application/attachment_gate.dart';
import '../../attachments/application/item_attachment_adder.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../../attachments/presentation/attachment_strip.dart';
import '../../attachments/providers.dart';
import '../../entitlements/providers.dart';
import '../../reminders/providers.dart';
import '../../support_directory/domain/support_directory.dart';
import '../../support_directory/providers.dart';
import '../../household/providers.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../../taxonomy/providers.dart';
import '../../warranty/domain/warranty_status.dart';
import '../../warranty/presentation/warranty_meter.dart';
import '../../warranty/providers.dart';
import '../domain/dates.dart';
import '../domain/item.dart';
import '../../scan/presentation/capture_source.dart';
import '../../scan/providers.dart';
import '../providers.dart';
import 'item_delete_flow.dart';
import 'item_detail_widgets.dart';
import 'item_serial_row.dart';
import 'item_share_text.dart';

enum _MenuAction { duplicate, share, delete }

class ItemDetailPage extends ConsumerStatefulWidget {
  const ItemDetailPage({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends ConsumerState<ItemDetailPage> {
  Item? _leaving;
  final _titleKey = GlobalKey();
  final _scroll = ScrollController();
  bool _titleHidden = false;
  double? _titleEndOffset;
  bool _checkQueued = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_queueTitleCheck);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Measured after layout, on scroll and on every rebuild (an edited name or
  /// text scale moves the title): during a scroll the title may be stale or
  /// already dropped by the list, so its bottom edge is kept as a scroll offset.
  void _queueTitleCheck() {
    if (_checkQueued) return;
    _checkQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkQueued = false;
      if (!mounted || !_scroll.hasClients) return;
      final title = _titleKey.currentContext?.findRenderObject();
      if (title is RenderBox && title.attached) {
        _titleEndOffset =
            RenderAbstractViewport.of(title)
                .getOffsetToReveal(title, 0)
                .offset +
            title.size.height;
      }
      final bottom = _titleEndOffset;
      final hidden = bottom == null || _scroll.offset >= bottom;
      if (hidden != _titleHidden) setState(() => _titleHidden = hidden);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final leaving = _leaving;
    if (leaving != null) return _content(context, leaving);
    final items = ref.watch(itemsProvider);
    return items.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorState(onRetry: () => ref.invalidate(itemsProvider)),
      ),
      data: (list) {
        final item =
            list.where((i) => i.id == widget.itemId).firstOrNull ?? _fetched();
        return item == null
            ? Scaffold(
                appBar: AppBar(),
                body: DeadEndState(message: l.loadErrNotFound),
              )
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
    _queueTitleCheck();
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final today = dateOnly(ref.watch(clockProvider)());
    final info = warrantyInfoOf(
      item.warrantyEnd,
      today,
      expiringSoonDays: ref.watch(expiringSoonDaysProvider),
    );
    final listed = ref.watch(itemAttachmentsProvider(item.id)).value;
    final attachments = listed ?? const <Attachment>[];
    final photo = productPhotoOf(attachments);
    final receipt = attachments
        .where((a) => a.kind == AttachmentKind.receipt)
        .firstOrNull;
    final category = _byId(
      ref.watch(classifiersProvider((ClassifierKind.category, true))),
    )[item.categoryId];
    final room = _byId(
      ref.watch(classifiersProvider((ClassifierKind.room, true))),
    )[item.roomId];
    final member = ref
        .watch(membersProvider)
        .value
        ?.where((m) => m.id == item.responsibleMemberId)
        .firstOrNull;
    final theme = Theme.of(context);
    final adding = ref.watch(itemAttachmentAdderProvider(item.id));
    final showSupport = ref.watch(supportEnabledProvider) && _has(item.brand);
    final hotline = showSupport
        ? ref
              .watch(cachedSupportContactProvider(item.brand!))
              .value
              ?.phones
              .firstOrNull
        : null;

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
    final infoRows = [
      for (final (label, value) in purchaseRows)
        DetailInfoRow(label: label, value: value),
      if (_has(item.serial)) SerialRow(serial: item.serial!),
      if (_has(item.barcode))
        DetailInfoRow(label: l.fieldBarcode, value: item.barcode!),
      if (member != null)
        DetailInfoRow(label: l.fieldResponsible, value: member.name),
    ];

    return Scaffold(
      appBar: AppBar(
        title: _titleHidden
            ? Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis)
            : null,
        actions: [
          AppIconButton(
            label: l.actionEdit,
            icon: AppIcons.pencilSimple,
            onPressed: () => context.push('/item/${item.id}/edit'),
          ),
          PopupMenuButton<_MenuAction>(
            tooltip: l.menuActionsFor(item.name),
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
        controller: _scroll,
        padding: const EdgeInsets.all(Space.lg),
        children: [
          DetailHero(
            itemId: item.id,
            photo: photo,
            categoryIconKey: category?.iconKey,
            onAddPhoto: () => _addFile(item),
            loading: listed == null,
          ),
          const SizedBox(height: Space.lg),
          Text(item.name, key: _titleKey, style: theme.textTheme.titleLarge),
          if (subtitle.isNotEmpty)
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: Space.lg),
          WarrantyMeter(
            info: info,
            purchaseDate: item.purchaseDate,
            locale: locale,
            onAddWarranty: () => context.push('/item/${item.id}/edit'),
          ),
          if (receipt != null || hotline != null) ...[
            const SizedBox(height: Space.lg),
            Row(
              children: [
                if (receipt != null)
                  Expanded(
                    child: DetailQuickAction(
                      icon: AppIcons.receipt,
                      label: l.openInvoice,
                      onPressed: () =>
                          context.push('/attachment/${receipt.id}'),
                    ),
                  ),
                if (receipt != null && hotline != null)
                  const SizedBox(width: Space.md),
                if (hotline != null)
                  Expanded(
                    child: DetailQuickAction(
                      icon: AppIcons.phone,
                      label: l.supportCall,
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        if (!await ref.read(urlLauncherProvider)(
                          telUri(hotline),
                        )) {
                          messenger.showSnackBar(
                            SnackBar(content: Text(l.errGeneric)),
                          );
                        }
                      },
                    ),
                  ),
              ],
            ),
          ],
          if (infoRows.isNotEmpty) ...[
            const SizedBox(height: Space.lg),
            DetailInfoCard(rows: infoRows),
          ],
          DetailSectionTitle(
            l.attachGridTitle(attachments.length),
            trailing: attachments.isEmpty && adding == 0
                ? null
                : AppIconButton(
                    label: l.attachSheetTitle,
                    icon: AppIcons.plus,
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
              for (final a in attachments) AttachmentGridTile(attachment: a),
              for (var i = 0; i < adding; i++) const AddingTile(),
              if (attachments.isEmpty && adding == 0)
                AddFileTile(onTap: () => _addFile(item)),
            ],
          ),
          const SizedBox(height: Space.xl),
          // Rows that open other screens; "Repair history" joins here in v1.1.
          DetailInfoCard(
            padding: EdgeInsets.zero,
            rows: [
              ListTile(
                leading: const Icon(AppIcons.bell),
                title: Text(
                  item.remindersEnabled || item.warrantyEnd == null
                      ? l.detailRemRow(
                          ref.watch(upcomingRemindersProvider(item.id)),
                        )
                      : l.detailRemOff,
                ),
                trailing: AppIconButton(
                  label: l.remAdd,
                  icon: AppIcons.plus,
                  onPressed: () =>
                      context.push('/reminder/new?item=${item.id}'),
                ),
                onTap: () => context.push('/item/${item.id}/reminders'),
              ),
              if (showSupport)
                ListTile(
                  leading: const Icon(AppIcons.headset),
                  title: Text(l.supportTitle),
                  trailing: const Icon(AppIcons.caretRight),
                  onTap: () => context.push('/item/${item.id}/support'),
                ),
            ],
          ),
          if (_has(item.notes)) ...[
            DetailSectionTitle(l.fieldNotes),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(Space.lg),
                child: Text(item.notes!, style: theme.textTheme.bodyLarge),
              ),
            ),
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
        final GateResult gate;
        try {
          gate = await ref.read(featureGateProvider)(const AddItem());
        } on Object {
          messenger.showSnackBar(SnackBar(content: Text(l.errGeneric)));
          return;
        }
        if (!mounted) return;
        if (gate is Blocked && !await openPaywall(context, gate.reason)) return;
        if (!mounted) return;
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
        setState(() => _leaving = item);
        final deleted = await deleteItemWithUndo(
          context,
          item,
          delete: ref.read(deleteItemProvider),
          restore: ref.read(restoreItemProvider),
        );
        if (!mounted) return;
        if (!deleted) {
          setState(() => _leaving = null);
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
    final saved =
        ref.read(itemAttachmentsProvider(item.id)).value ??
        const <Attachment>[];
    final gate = checkAttach(ref.read(entitlementProvider), [
      for (final a in saved) a.kind,
      for (var i = 0; i < ref.read(itemAttachmentAdderProvider(item.id)); i++)
        AttachmentKind.photo,
    ], choice.$1);
    if (gate is Blocked && !await openPaywall(context, gate.reason)) return;
    if (!mounted) return;
    final source = await resolveAttachmentSource(
      context,
      ref.read(cameraPermissionGateProvider),
      choice.$2,
    );
    if (source == null || !mounted) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final failure = await ref
        .read(itemAttachmentAdderProvider(item.id).notifier)
        .add(source, choice.$1);
    if (failure != null) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text(attachmentErrorText(l, failure))),
        );
    }
  }

  Map<String, Classifier> _byId(AsyncValue<List<Classifier>> value) => {
    for (final c in value.value ?? const <Classifier>[]) c.id: c,
  };

  bool _has(String? s) => s != null && s.isNotEmpty;
}
