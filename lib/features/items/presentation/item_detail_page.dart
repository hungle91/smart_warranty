import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/confetti_burst.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/destructive.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../attachments/application/item_attachment_adder.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/providers.dart';
import '../../calendar/providers.dart';
import '../../entitlements/providers.dart';
import '../../claim/presentation/claim_text.dart';
import '../../maintenance/domain/maintenance_task.dart';
import '../../reminders/providers.dart';
import '../../service_history/domain/claim.dart';
import '../../service_history/providers.dart';
import '../../support_directory/domain/support_directory.dart';
import '../../support_directory/providers.dart';
import '../../household/providers.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../../taxonomy/providers.dart';
import '../../warranty/domain/warranty_status.dart';
import '../../warranty/presentation/warranty_meter.dart';
import '../../warranty/providers.dart';
import '../application/item_form_state.dart';
import '../domain/dates.dart';
import '../domain/item.dart';
import '../../scan/presentation/read_button.dart';
import '../../scan/presentation/read_flow.dart';
import '../providers.dart';
import 'item_add_file.dart';
import 'item_delete_flow.dart';
import 'coverage_text.dart';
import 'item_detail_widgets.dart';
import 'item_serial_row.dart';
import 'item_share_text.dart';

enum _MenuAction { duplicate, share, delete }

class ItemDetailPage extends ConsumerStatefulWidget {
  const ItemDetailPage({
    super.key,
    required this.itemId,
    this.initial,
    this.created = false,
  });

  final String itemId;

  /// The item as the list showed it, drawn until the stored one loads so the
  /// first frame already holds the Hero the list card flies into.
  final Item? initial;

  /// Set when the item was just saved, never when it is opened again.
  final bool created;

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
    final page = _page(context);
    if (!widget.created) return page;
    return Stack(
      fit: StackFit.expand,
      children: [
        page,
        const Positioned.fill(child: ConfettiBurst()),
      ],
    );
  }

  Widget _page(BuildContext context) {
    final l = AppLocalizations.of(context);
    final leaving = _leaving;
    if (leaving != null) return _content(context, leaving);
    final watched = watchedItemProvider(widget.itemId);
    final initial = widget.initial;
    return ref
        .watch(watched)
        .when(
          loading: () => initial != null && initial.id == widget.itemId
              ? _content(context, initial)
              : Scaffold(appBar: AppBar(), body: const DelayedProgress()),
          error: (_, _) => Scaffold(
            appBar: AppBar(),
            body: ErrorState(onRetry: () => ref.invalidate(watched)),
          ),
          data: (item) => item == null
              ? Scaffold(
                  appBar: AppBar(),
                  body: DeadEndState(message: l.loadErrNotFound),
                )
              : _content(context, item),
        );
  }

  Widget _content(BuildContext context, Item item) {
    _queueTitleCheck();
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final today = dateOnly(ref.watch(clockProvider)());
    final info = warrantyInfoOf(
      item.coverageEnd,
      today,
      expiringSoonDays: ref.watch(expiringSoonDaysProvider),
    );
    final listed = ref.watch(itemAttachmentsProvider(item.id)).value;
    final attachments = listed ?? const <Attachment>[];
    // Until the files are listed, the list's photo map (loaded under this
    // page) says whether there is a photo, so the Hero has its target.
    final photos = listed == null
        ? ref.watch(productPhotosProvider).value
        : null;
    final photo = listed == null
        ? (photos?[item.id])
        : productPhotoOf(attachments);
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
    final claims =
        ref.watch(itemClaimsProvider(item.id)).value ?? const <Claim>[];
    final openClaim = openClaimOf(claims);
    final serviceCount =
        claims.where((c) => !c.isOpen).length +
        (ref.watch(itemRepairsProvider(item.id)).value?.length ?? 0) +
        (ref.watch(itemMaintenanceProvider(item.id)).value?.length ?? 0);
    final planCount = ref.watch(maintenancePlansProvider(item.id));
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
    void edit([ItemField? focus]) => context.push(
      '/item/${item.id}/edit${focus == null ? '' : '?focus=${focus.name}'}',
    );
    const gap = SizedBox(height: Space.lg);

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
          AppMenuButton<_MenuAction>(
            label: l.menuActionsFor(item.name),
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
                child: DestructiveMenuLabel(l.actionDelete),
              ),
            ],
          ),
          const SizedBox(width: Space.xs),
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
            loading: listed == null && photos == null,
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
            popStatus: widget.created,
            onAddWarranty: () => edit(ItemField.purchaseDate),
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
                          showAppSnackBar(messenger, l.errGeneric);
                        }
                      },
                    ),
                  ),
              ],
            ),
          ],
          if (receipt != null) ...[
            const SizedBox(height: Space.sm),
            OutlinedButton.icon(
              onPressed: () => context.push('/item/${item.id}/same-receipt'),
              icon: const Icon(AppIcons.plus, size: 20),
              label: Text(l.sameReceiptTitle),
            ),
          ],
          gap,
          // Same groups, icons and order as the cards of the item form.
          DetailSection(
            title: l.sectionPurchase,
            icon: AppIcons.receipt,
            onAdd: () => edit(ItemField.price),
            rows: [
              for (final (label, value) in purchaseRows)
                DetailInfoRow(label: label, value: value),
            ],
          ),
          if (item.coverages.isNotEmpty) ...[
            gap,
            DetailSection(
              title: l.detailSectionCoverage,
              icon: AppIcons.shieldCheck,
              onAdd: () => edit(ItemField.coverages),
              rows: [
                for (final c in item.coverages)
                  DetailInfoRow.custom(
                    label: coverageTitle(l, c),
                    value: _CoverageValue(
                      range: coverageRangeText(l, c, locale),
                      state: coverageStateOf(l, c, today),
                    ),
                  ),
              ],
            ),
          ],
          gap,
          DetailSection(
            title: l.categoriesAndRooms,
            icon: AppIcons.tag,
            onAdd: () => edit(ItemField.category),
            rows: [
              if (category != null)
                DetailInfoRow(
                  label: l.fieldCategory,
                  value: classifierDisplayName(l, category),
                ),
              if (room != null)
                DetailInfoRow(
                  label: l.fieldRoom,
                  value: classifierDisplayName(l, room),
                ),
              if (member != null)
                DetailInfoRow(label: l.fieldResponsible, value: member.name),
            ],
          ),
          gap,
          DetailSection(
            title: l.sectionProduct,
            icon: AppIcons.barcode,
            onAdd: () => edit(ItemField.brand),
            rows: [
              if (_has(item.brand))
                DetailInfoRow(label: l.fieldBrand, value: item.brand!),
              if (_has(item.model))
                DetailInfoRow(label: l.fieldModel, value: item.model!),
              if (_has(item.serial)) SerialRow(serial: item.serial!),
              if (_has(item.barcode))
                DetailInfoRow(label: l.fieldBarcode, value: item.barcode!),
            ],
            action: _has(item.serial) && _has(item.model)
                ? null
                : ReadButton(
                    label: l.scanLabelAction,
                    icon: AppIcons.scan,
                    onPressed: (context, ref) async {
                      final values = await scanLabel(context, ref, item);
                      if (values == null || !context.mounted) return;
                      await storeReadValues(context, ref, item.id, values);
                    },
                  ),
          ),
          gap,
          FormCard(
            title: l.attachGridTitle(attachments.length),
            icon: AppIcons.camera,
            trailing: attachments.isEmpty && adding == 0
                ? null
                : AppIconButton(
                    label: l.attachSheetTitle,
                    icon: AppIcons.plus,
                    onPressed: () => _addFile(item),
                  ),
            children: [
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: Space.sm,
                crossAxisSpacing: Space.sm,
                children: [
                  for (final a in attachments)
                    AttachmentGridTile(attachment: a),
                  for (var i = 0; i < adding; i++) const AddingTile(),
                  if (attachments.isEmpty && adding == 0)
                    AddFileTile(onTap: () => _addFile(item)),
                ],
              ),
            ],
          ),
          gap,
          // Rows that open other screens.
          DetailInfoCard(
            padding: EdgeInsets.zero,
            rows: [
              ListTile(
                leading: const Icon(AppIcons.wrench),
                title: Text(
                  openClaim == null
                      ? l.claimTitle
                      : l.claimRow(claimStatusText(l, openClaim.status)),
                ),
                trailing: const Icon(AppIcons.caretRight),
                onTap: () => context.push('/item/${item.id}/claim'),
              ),
              ListTile(
                leading: const Icon(AppIcons.clock),
                title: Text(
                  serviceCount == 0
                      ? l.serviceTitle
                      : l.serviceRow(serviceCount),
                ),
                trailing: const Icon(AppIcons.caretRight),
                onTap: () => context.push('/item/${item.id}/service'),
              ),
              ListTile(
                leading: const Icon(AppIcons.calendarBlank),
                title: Text(
                  planCount == 0 ? l.maintTitle : l.maintRow(planCount),
                ),
                subtitle:
                    planCount == 0 &&
                        maintenanceTasksOf(item.categoryId).isNotEmpty
                    ? Text(l.maintSuggestRow)
                    : null,
                trailing: const Icon(AppIcons.caretRight),
                onTap: () => context.push('/item/${item.id}/maintenance'),
              ),
              ListTile(
                leading: const Icon(AppIcons.bell),
                title: Text(
                  item.remindersEnabled || item.coverageEnd == null
                      ? l.detailRemRow(
                          ref.watch(upcomingRemindersProvider(item.id)),
                        )
                      : l.detailRemOff,
                ),
                trailing: const Icon(AppIcons.caretRight),
                onTap: () => context.push('/item/${item.id}/reminders'),
              ),
              if (info.daysLeft case final left? when left >= 0)
                ListTile(
                  leading: const Icon(AppIcons.listChecks),
                  title: Text(l.checkupTitle),
                  trailing: const Icon(AppIcons.caretRight),
                  onTap: () => context.push('/item/${item.id}/checkup'),
                ),
              if (info.daysLeft case final left? when left >= 0)
                ListTile(
                  leading: const Icon(AppIcons.calendarPlus),
                  title: Text(l.calendarAdd),
                  onTap: () => _addToCalendar(item),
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
            gap,
            FormCard(
              title: l.fieldNotes,
              icon: AppIcons.fileText,
              children: [Text(item.notes!, style: theme.textTheme.bodyLarge)],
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
          showAppSnackBar(messenger, l.errGeneric);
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
            showAppSnackBar(messenger, l.itemDuplicated);
            router.pushReplacement('/item/${value.id}');
          case Err():
            showAppSnackBar(messenger, l.errGeneric);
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

  Future<void> _addToCalendar(Item item) async {
    final l = AppLocalizations.of(context);
    try {
      await ref.read(addToCalendarProvider)(
        item,
        title: l.calendarEventTitle(item.name),
        defaultOffsets: ref.read(reminderSettingsProvider).offsets,
      );
    } on Object {
      if (!mounted) return;
      showAppSnackBar(ScaffoldMessenger.of(context), l.errGeneric);
    }
  }

  Future<void> _addFile(Item item) =>
      addItemFile(context, ref, item.id, AttachmentKind.photo);

  Map<String, Classifier> _byId(AsyncValue<List<Classifier>> value) => {
    for (final c in value.value ?? const <Classifier>[]) c.id: c,
  };

  bool _has(String? s) => s != null && s.isNotEmpty;
}

class _CoverageValue extends StatelessWidget {
  const _CoverageValue({required this.range, required this.state});

  final String range;
  final ({String text, IconData icon}) state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = detailValueStyle(theme);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$range\n'),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: ExcludeSemantics(
              child: Icon(
                state.icon,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextSpan(text: ' ${state.text}'),
        ],
      ),
      style: style,
    );
  }
}
