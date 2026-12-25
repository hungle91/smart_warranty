// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => '首页';

  @override
  String get homeEmpty => '还没有物品';

  @override
  String get settingsTitle => '设置';

  @override
  String get categoriesAndRooms => '分类和房间';

  @override
  String get categoriesTab => '分类';

  @override
  String get roomsTab => '房间';

  @override
  String get unnamedItem => '未命名';

  @override
  String get uncategorized => '未分类';

  @override
  String get createNew => '新建';

  @override
  String get searchHint => '搜索';

  @override
  String get noResults => '没有匹配项';

  @override
  String get actionRename => '重命名';

  @override
  String get actionHide => '隐藏';

  @override
  String get actionUnhide => '显示';

  @override
  String get actionDelete => '删除';

  @override
  String get actionCancel => '取消';

  @override
  String get actionSave => '保存';

  @override
  String get hiddenBadge => '已隐藏';

  @override
  String get newCategoryTitle => '新建分类';

  @override
  String get newRoomTitle => '新建房间';

  @override
  String get renameTitle => '重命名';

  @override
  String get nameLabel => '名称';

  @override
  String get errNameRequired => '请输入名称';

  @override
  String get errNameTooLong => '名称不能超过 40 个字符';

  @override
  String get errNameDuplicate => '此名称已被使用';

  @override
  String get errGeneric => '出了点问题，请重试。';

  @override
  String deleteTitle(String name) {
    return '删除“$name”？';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品将移到“未分类”。',
      zero: '不影响任何物品。',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => '电视';

  @override
  String get catMobile => '手机';

  @override
  String get catLaptop => '电脑';

  @override
  String get catAirConditioner => '空调';

  @override
  String get catWashingMachine => '洗衣机';

  @override
  String get catRefrigerator => '冰箱';

  @override
  String get catWaterPurifier => '净水器';

  @override
  String get catVehicle => '车辆';

  @override
  String get catElectrical => '电气设备 / 逆变器';

  @override
  String get catFurniture => '家具';

  @override
  String get catTools => '工具';

  @override
  String get catJewelry => '珠宝首饰';

  @override
  String get catOther => '其他';

  @override
  String get roomLiving => '客厅';

  @override
  String get roomBedroom => '卧室';

  @override
  String get roomKitchen => '厨房';

  @override
  String get roomBathroom => '浴室';

  @override
  String get roomOffice => '书房';

  @override
  String get roomGarage => '车库';

  @override
  String get roomBalcony => '阳台';

  @override
  String get itemFormNewTitle => '添加物品';

  @override
  String get itemFormEditTitle => '编辑物品';

  @override
  String get closeTooltip => '关闭';

  @override
  String get fieldName => '物品名称';

  @override
  String get requiredMark => '必填';

  @override
  String get fieldCategory => '分类';

  @override
  String get fieldRoom => '房间';

  @override
  String get sectionPurchase => '购买信息';

  @override
  String get fieldPurchaseDate => '购买日期';

  @override
  String get fieldPrice => '价格';

  @override
  String get fieldCurrency => '货币';

  @override
  String get fieldRetailer => '购买渠道';

  @override
  String get sectionWarranty => '保修';

  @override
  String get modeMonths => '月数';

  @override
  String get modeUntil => '到期日期';

  @override
  String get fieldMonths => '月数';

  @override
  String get monthsSuffix => '个月';

  @override
  String get fieldExpiryDate => '保修到期日';

  @override
  String warrantyExpires(String date) {
    return '到期：$date';
  }

  @override
  String get sectionProduct => '产品信息';

  @override
  String get fieldBrand => '品牌';

  @override
  String get fieldModel => '型号';

  @override
  String get fieldSerial => '序列号';

  @override
  String get fieldBarcode => '条形码';

  @override
  String get fieldInvoiceNo => '发票号码';

  @override
  String get fieldNotes => '备注';

  @override
  String get clearDate => '清除日期';

  @override
  String get errItemNameTooLong => '名称不能超过 160 个字符';

  @override
  String get errPurchaseInFuture => '购买日期不能晚于今天';

  @override
  String get errNeedPurchaseDate => '需要购买日期才能计算到期日';

  @override
  String get errEndBeforePurchase => '到期日不能早于购买日期';

  @override
  String get errPriceNegative => '价格不能为负数';

  @override
  String get errPriceInvalid => '请输入有效的金额';

  @override
  String get errMonthsRange => '请输入 0 到 600 个月';

  @override
  String errFieldTooLong(int max) {
    return '内容太长（最多 $max 个字符）';
  }

  @override
  String get discardTitle => '放弃更改？';

  @override
  String get discardKeepEditing => '继续编辑';

  @override
  String get discardConfirm => '放弃';

  @override
  String get draftFoundTitle => '你有一份未保存的草稿';

  @override
  String get draftRestore => '恢复';

  @override
  String get saveErrNotFound => '此物品已不存在。';

  @override
  String get saveErrStale => '此物品已在其他地方被修改。请返回后重新打开。';

  @override
  String get saveErrCrypto => '无法保护或读取加密数据。';

  @override
  String get saveErrStorage => '存储空间不足。';

  @override
  String get loadErrCrypto => '无法读取加密数据。请从备份中恢复。';

  @override
  String get loadErrNotFound => '未找到该物品。';

  @override
  String get navReminders => '提醒';

  @override
  String get navReports => '报告';

  @override
  String get emptyHomeTitle => '从最贵重的物品开始吧';

  @override
  String get emptyHomeBody => '添加你的第一件物品，Smart Warranty 会跟踪它的保修，并在到期前提醒你。';

  @override
  String get emptyHomeAction => '添加物品';

  @override
  String get homeGreetingMorning => '早上好';

  @override
  String get homeGreetingNoon => '中午好';

  @override
  String get homeGreetingAfternoon => '下午好';

  @override
  String get homeGreetingEvening => '晚上好';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => '添加物品';

  @override
  String get quickAddScanReceipt => '扫描收据';

  @override
  String get quickAddScanReceiptHint => '自动填写名称、日期和价格';

  @override
  String get quickAddManual => '手动输入';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '本月还可免费扫描 $count 次',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => '本月的免费扫描次数已用完';

  @override
  String quickAddOcrBadge(int count) {
    return '剩 $count 次';
  }

  @override
  String get quickAddManualHint => '只需输入名称';

  @override
  String get quickAddPickPhoto => '照片';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr => '文件将作为附件，不会自动识别';

  @override
  String get receiptTip => '请在光线充足的地方，把收据放在深色表面上';

  @override
  String get cameraPrimerBody => '允许访问相机来拍摄收据吗？照片只保存在你的设备上。';

  @override
  String get cameraDeniedBody => '未获得相机权限。你仍然可以选择已有的照片。';

  @override
  String get cameraBlockedBody => '相机权限已关闭。请在系统设置中开启，或选择已有的照片。';

  @override
  String get cameraAllow => '允许';

  @override
  String get cameraChoosePhoto => '选择照片';

  @override
  String get openSettings => '打开设置';

  @override
  String get actionClose => '关闭';

  @override
  String get fabAddItem => '添加物品';

  @override
  String itemDeleted(String name) {
    return '已删除 $name';
  }

  @override
  String get actionUndo => '撤销';

  @override
  String get actionRestore => '恢复';

  @override
  String get recentlyDeletedTitle => '最近删除';

  @override
  String get recentlyDeletedEmpty => '没有已删除的内容';

  @override
  String get recentlyDeletedNote => '已删除的物品会保留 30 天，你可以随时恢复。';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还剩 $count 天',
    );
    return '删除于 $date · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return '已恢复 $name';
  }

  @override
  String restoreItemSemantics(String name) {
    return '恢复 $name';
  }

  @override
  String get actionEdit => '编辑';

  @override
  String menuActionsFor(String name) {
    return '$name的操作';
  }

  @override
  String get menuActions => '操作';

  @override
  String get statusActive => '保修中';

  @override
  String get statusExpiringSoon => '即将到期';

  @override
  String get statusExpired => '保修已过期';

  @override
  String get statusNone => '无保修信息';

  @override
  String get remainingLastDay => '今天是保修的最后一天';

  @override
  String get expiredYesterday => '昨天已过期';

  @override
  String get warrantyNoInfo => '暂无保修信息';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个月',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 年',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return '还剩 $text';
  }

  @override
  String expiredAgo(String text) {
    return '已过期 $text';
  }

  @override
  String get attachStripLabel => '附件';

  @override
  String get attachAddPhoto => '照片';

  @override
  String get attachAddReceipt => '收据';

  @override
  String get attachSheetTitle => '添加文件';

  @override
  String get attachKindHeading => '文件类型';

  @override
  String get kindPhoto => '照片';

  @override
  String get kindReceipt => '收据';

  @override
  String get kindWarrantyCard => '保修卡';

  @override
  String get kindManual => '说明书';

  @override
  String get kindServiceBill => '维修单';

  @override
  String get kindOther => '其他';

  @override
  String get attachSourceCamera => '拍照';

  @override
  String get attachSourceGallery => '选择照片';

  @override
  String get attachSourcePdf => '选择 PDF';

  @override
  String get attachRemove => '移除文件';

  @override
  String get attachProcessing => '正在处理文件';

  @override
  String get actionProcessing => '正在处理';

  @override
  String get attachErrStorageFull => '存储空间已满。请释放一些空间后重试。';

  @override
  String get attachErrTooLarge => '文件太大（最大 25 MB）。';

  @override
  String get attachErrUnsupported => '仅支持 JPEG、PNG、WebP 和 PDF 文件。';

  @override
  String get attachErrCorrupt => '无法读取此文件。';

  @override
  String get attachErrNotFound => '找不到文件。';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '物品已保存，但有 $count 个文件未能添加。',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => '复制';

  @override
  String get actionShareInfo => '分享信息';

  @override
  String savedNamed(String name) {
    return '已保存$name';
  }

  @override
  String get itemDuplicated => '已复制物品';

  @override
  String get openInvoice => '打开收据';

  @override
  String get addWarrantyInfo => '添加保修';

  @override
  String get detailSectionProduct => '产品';

  @override
  String get serialShow => '显示';

  @override
  String get serialHide => '隐藏';

  @override
  String get serialCopy => '复制';

  @override
  String get serialCopied => '已复制序列号';

  @override
  String itemCopyName(String name) {
    return '$name（副本）';
  }

  @override
  String attachGridTitle(int count) {
    return '照片和文档（$count）';
  }

  @override
  String get viewerActionShare => '分享';

  @override
  String get viewerActionChangeKind => '更改类型';

  @override
  String get viewerChangeKindTitle => '更改文件类型';

  @override
  String get viewerEncryptedNote => '文件在此设备上已加密。分享时会发送解密后的副本。';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return '第 $page 页';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return '第 $page/$total 页';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return '共 $total 页，第 $page 页';
  }

  @override
  String viewerPdfTruncated(int count) {
    return '仅显示前 $count 页';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind，$name，第 $index 个文件，共 $total 个';
  }

  @override
  String get homeSearchHint => '搜索物品、品牌、序列号…';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get filterAll => '全部';

  @override
  String get sortLabel => '排序';

  @override
  String get sortExpiry => '即将到期优先';

  @override
  String get sortName => '名称';

  @override
  String get sortPurchaseDate => '购买日期';

  @override
  String get sortPrice => '价格';

  @override
  String get noMatchesTitle => '未找到物品';

  @override
  String get clearFilters => '清除筛选';

  @override
  String get settingsExpiringTitle => '“即将到期”的天数阈值';

  @override
  String get settingsExpiringHint => '保修在此天数内到期的物品会被视为即将到期。';

  @override
  String get attentionTitle => '需要留意';

  @override
  String get overviewSubtitle => '你的所有保修,一处查看';

  @override
  String get ringCaption => '在保';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '有日期的物品中 $percent% 在保（$tracked 件中 $inWarranty 件）：$active 件时间充裕、$soon 件即将到期、$expired 件已过期';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return '有日期的 $tracked 件中 $inWarranty 件在保';
  }

  @override
  String get overviewLegendActive => '时间充裕';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status:$count,点按筛选';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => '已购物品总价值';

  @override
  String get reportsAddPrice => '添加购买价格即可查看总价值';

  @override
  String reportsActive(int count) {
    return '$count 件在保修中';
  }

  @override
  String get reportsTimelineTitle => '未来 12 个月到期的保修';

  @override
  String reportsTimelinePeak(String month, int count) {
    return '最多：$month，$count 件';
  }

  @override
  String get reportsTimelineNone => '未来 12 个月内没有保修到期';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics => '未来 12 个月保修到期情况的柱状图。下方表格列出了每个月的数据。';

  @override
  String get reportsTableToggle => '以表格查看';

  @override
  String get reportsTableMonth => '月份';

  @override
  String get reportsTableCount => '到期物品';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month：$count 件';
  }

  @override
  String get reportsBreakdownTitle => '按房间';

  @override
  String get benefitBreakdown => '按房间和分类的价值分布';

  @override
  String get reportsBreakdownByCategory => '按分类';

  @override
  String get reportsNoRoom => '无房间';

  @override
  String reportsBreakdownRest(int count) {
    return '其他 ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return '未计入其他货币的 $items';
  }

  @override
  String get reportsBreakdownLocked => '升级 Premium 查看每个房间的价值';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name：$amount，$items';
  }

  @override
  String get reportsExportPdf => '导出保险用 PDF 报告';

  @override
  String get reportPdfTitle => 'Warranty report for insurance';

  @override
  String reportPdfGenerated(String date) {
    return 'Generated on $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'Owner: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'Items: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'Under warranty: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'Total value: $amount';
  }

  @override
  String get reportPdfColumnItem => 'Item';

  @override
  String get reportPdfColumnBrandModel => 'Brand / model';

  @override
  String get reportPdfColumnSerial => 'Serial';

  @override
  String get reportPdfColumnPurchased => 'Purchased';

  @override
  String get reportPdfColumnPrice => 'Price';

  @override
  String get reportPdfColumnStatus => 'Warranty';

  @override
  String get reportPdfAppendix => 'Appendix: receipts';

  @override
  String reportPdfReceiptOf(String name) {
    return 'Receipt: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return '$count images could not be included in this report';
  }

  @override
  String get reportPdfFooter => 'Prices as recorded by the owner';

  @override
  String reportPdfPage(String page, String total) {
    return 'Page $page / $total';
  }

  @override
  String get reportExportTitle => '保险用 PDF 报告';

  @override
  String get reportScopeTitle => '包含内容';

  @override
  String get reportScopeStatus => '状态';

  @override
  String get reportScopePick => '选择…';

  @override
  String get reportOptPhotos => '包含物品照片';

  @override
  String get reportOptReceipts => '在附录中包含收据';

  @override
  String get reportOptMask => '隐藏序列号';

  @override
  String get reportOptMaskHint => '仅显示最后 4 个字符';

  @override
  String get reportOptOwner => '所有者姓名（选填）';

  @override
  String get reportPreviewTitle => '第 1 页预览';

  @override
  String get reportPreviewEmpty => '此范围内没有物品';

  @override
  String get reportPreviewFailed => '无法显示预览';

  @override
  String get reportExportAction => '导出并分享';

  @override
  String reportGenerating(int done, int total) {
    return '正在生成 PDF… $done/$total 件';
  }

  @override
  String get reportFontJapanese => '日语';

  @override
  String get reportFontKorean => '韩语';

  @override
  String get reportFontChineseSimplified => '简体中文';

  @override
  String get reportFontChineseTraditional => '繁体中文';

  @override
  String get reportFontNeededTitle => '要下载字体吗？';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return '此报告需要 $fonts 字体（$size）才能显示文字。字体只需下载一次，并保存在此设备上。';
  }

  @override
  String get reportFontDownload => '下载';

  @override
  String reportFontDownloading(int percent) {
    return '正在下载字体… $percent%';
  }

  @override
  String get reportFontFailedTitle => '未能下载字体';

  @override
  String get reportFontFailedBody => '你仍可立即导出，但部分字符可能显示为方框。';

  @override
  String get reportFontExportAnyway => '仍然导出';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return '导出时将下载 $fonts 字体（$size）。';
  }

  @override
  String reportSkippedSnack(int count) {
    return '有 $count 张图片未能包含在报告中';
  }

  @override
  String get reportExportFailed => '无法生成 PDF';

  @override
  String get notifChannelWarranty => '保修提醒';

  @override
  String get notifChannelMaintenance => '保养';

  @override
  String get notifChannelCustom => '自定义提醒';

  @override
  String get notifTitleLastDay => '今天是保修的最后一天';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '保修还剩 $days 天',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => '保修即将结束';

  @override
  String notifBodyLastDay(String item) {
    return '$item：请在今天检查';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item：请检查，如有需要请申请保修';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item：保修将于 $date 结束（还剩 $days 天）。要在此之前检查一下吗？';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count 项保修即将结束';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item：今天';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item：还剩 $days 天';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody => '有保修即将结束。请打开应用查看。';

  @override
  String get notifGroupHiddenBody => '请打开应用查看。';

  @override
  String get notifActionView => '查看';

  @override
  String get notifActionSnoozeSevenDays => '推迟 7 天';

  @override
  String get notifActionSnoozeToLastDay => '推迟到最后一天';

  @override
  String get notifActionDone => '完成';

  @override
  String get notifActionMute => '不再提醒';

  @override
  String remSegUpcoming(int count) {
    return '即将到来（$count）';
  }

  @override
  String remSegOverdue(int count) {
    return '已逾期（$count）';
  }

  @override
  String get remSegDone => '已完成';

  @override
  String get remGroupToday => '今天';

  @override
  String get remGroupThisWeek => '本周';

  @override
  String get remGroupThisMonth => '本月';

  @override
  String get remGroupLater => '更晚';

  @override
  String remNextDates(String dates) {
    return '之后的提醒：$dates';
  }

  @override
  String remExpiresOn(String date) {
    return '保修结束：$date';
  }

  @override
  String remNextAt(String date, String time) {
    return '下次提醒：$date $time';
  }

  @override
  String remLastAt(String date, String time) {
    return '已提醒：$date $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return '已标记为完成（$milestone）';
  }

  @override
  String get remActionDone => '完成';

  @override
  String get remDoneSnack => '已标记为完成';

  @override
  String get remSnoozedSevenDays => '已推迟 7 天';

  @override
  String get remSnoozedToLastDay => '已推迟到最后一天';

  @override
  String get remEmptyUpcoming => '暂无即将到来的提醒';

  @override
  String get remEmptyUpcomingBody => '保修提醒和自定义提醒会显示在这里。';

  @override
  String get remEmptyOverdue => '没有过期的提醒';

  @override
  String get remEmptyOverdueBody => '已过期但未完成的提醒会显示在这里。';

  @override
  String get remEmptyDone => '暂无已完成的提醒';

  @override
  String get remEmptyDoneBody => '你标记为完成的提醒会显示在这里。';

  @override
  String remBadgeLabel(int count) {
    return '有 $count 条提醒需要处理';
  }

  @override
  String get setRemSection => '提醒';

  @override
  String get setRemEnabled => '保修提醒';

  @override
  String get setRemOffsets => '默认提醒天数';

  @override
  String get setRemTime => '提醒时间';

  @override
  String remOffsetsValue(String days) {
    return '提前 $days 天';
  }

  @override
  String get remOffsetsSheetHint => '选择在保修结束前多久提醒你。';

  @override
  String get remOffsetOnDay => '最后一天';

  @override
  String get remOffsetsUseDefault => '使用默认值';

  @override
  String get remOffsetsNeedOne => '请至少选择一项';

  @override
  String get formRemSection => '提醒';

  @override
  String get formRemSwitch => '提醒我这项保修';

  @override
  String formRemOffsets(String value) {
    return '提前提醒：$value 天';
  }

  @override
  String detailRemRow(int count) {
    return '提醒（$count 条待办）';
  }

  @override
  String get detailRemOff => '保修提醒：已关闭';

  @override
  String get remBannerOff => '通知已关闭';

  @override
  String get remBannerEnable => '开启';

  @override
  String get primerTitle => '及时收到提醒';

  @override
  String get primerBody => 'Smart Warranty 可以在保修结束前通知你。提醒仅保存在此设备上。';

  @override
  String get primerBodyReminder => 'Smart Warranty 可以在提醒到期时通知你。提醒仅保存在此设备上。';

  @override
  String get primerAllow => '允许';

  @override
  String get primerLater => '暂不';

  @override
  String get notifHiddenCustomBody => '你有一条提醒。请打开应用查看。';

  @override
  String get remAdd => '添加提醒';

  @override
  String get remDeletedSnack => '已删除提醒';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '每 $days 天重复',
    );
    return '$_temp0';
  }

  @override
  String get remFormNewTitle => '新建提醒';

  @override
  String get remFormEditTitle => '编辑提醒';

  @override
  String get remFieldItem => '物品';

  @override
  String get remFieldTitle => '标题';

  @override
  String get remFieldDate => '日期';

  @override
  String get remFieldTime => '时间';

  @override
  String get remFieldRepeat => '重复';

  @override
  String get remRepeatNone => '不重复';

  @override
  String get remRepeatEveryN => '按天数';

  @override
  String get remRepeatDaysField => '提醒间隔天数';

  @override
  String get remErrItem => '请选择物品';

  @override
  String get remNoItemsTitle => '请先添加物品';

  @override
  String get remNoItemsBody => '提醒属于某个物品。请先添加物品，再设置提醒。';

  @override
  String get remErrTitle => '请输入标题';

  @override
  String get remErrTitleLong => '最多 80 个字符';

  @override
  String get remErrDate => '请选择日期';

  @override
  String get remErrPast => '请选择今天或之后的日期';

  @override
  String get remErrRepeat => '请输入 1 到 365 之间的数字';

  @override
  String get scanReviewTitle => '核对信息';

  @override
  String get scanDiscardTitle => '放弃扫描的信息？';

  @override
  String get scanReading => '正在识别收据…';

  @override
  String scanFoundCount(int count) {
    return '识别到 $count 项信息';
  }

  @override
  String get scanFromReceipt => '来自收据';

  @override
  String get scanTapToEnter => '—  （点按输入）';

  @override
  String scanReceiptSays(String value) {
    return '收据上写着：$value';
  }

  @override
  String get scanUseValue => '使用';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return '上次你为$name填写了$duration';
  }

  @override
  String get scanNothingRead => '无法识别收据上的文字。你仍可手动输入，照片已添加为附件。';

  @override
  String get scanRetake => '重拍';

  @override
  String get scanMoreDetails => '更多信息';

  @override
  String get scanZoomReceipt => '放大收据照片';

  @override
  String get quickAddScanCode => '扫描码';

  @override
  String get codeScanTitle => '扫描码';

  @override
  String get codeScanHint => '将相机对准条形码或二维码';

  @override
  String get codeManual => '手动输入码';

  @override
  String get codeManualLabel => '码';

  @override
  String get codeFlashTooltip => '闪光灯';

  @override
  String get codeCameraError => '无法启动相机。你仍可手动输入代码。';

  @override
  String codeMatchTitle(String name) {
    return '你已保存过 $name';
  }

  @override
  String get codeUseAsSerial => '用作序列号？';

  @override
  String codeUseAsSerialBody(String serial) {
    return '这个码看起来像序列号：$serial';
  }

  @override
  String get codeNotSerial => '否';

  @override
  String get codePrimerBody => '允许访问相机来扫描码吗？数据不会离开你的设备。';

  @override
  String get codeDeniedBody => '未获得相机权限，无法扫描码。';

  @override
  String get codeBlockedBody => '相机权限已关闭。请在系统设置中开启后再扫描码。';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => '全方位守护你的家庭物品';

  @override
  String get benefitItems => '物品数量不限';

  @override
  String get benefitPdf => '保险用 PDF 报告';

  @override
  String get benefitBackup => '包含照片和收据的备份';

  @override
  String get benefitAppLock => '应用锁';

  @override
  String get benefitOcr => '收据扫描不限次数';

  @override
  String get benefitAttachments => '每件物品的文件数量不限';

  @override
  String get benefitCsv => '导出 CSV';

  @override
  String get planYearly => '年度方案';

  @override
  String get planMonthly => '月度方案';

  @override
  String get planLifetime => '终身';

  @override
  String pricePerYear(String price) {
    return '$price/年';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/月';
  }

  @override
  String paywallSave(int percent) {
    return '省 $percent%';
  }

  @override
  String paywallTrialDays(int days) {
    return '$days 天免费试用';
  }

  @override
  String get paywallTrialGeneric => '免费试用';

  @override
  String paywallCtaTrialDays(int days) {
    return '免费试用 $days 天';
  }

  @override
  String get paywallCtaTrial => '免费试用';

  @override
  String get paywallCtaBuy => '购买';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return '$days 天试用结束后，将按 $price 自动续订，直到你取消。可随时在 Google Play 取消。';
  }

  @override
  String paywallTrialTerms(String price) {
    return '免费试用结束后，将按 $price 自动续订，直到你取消。可随时在 Google Play 取消。';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price。自动续订，直到你取消。可随时在 Google Play 取消。';
  }

  @override
  String get paywallLifetimeTerms => '一次性付款，不会自动续订。';

  @override
  String get paywallClose => '关闭';

  @override
  String get paywallRestore => '恢复购买';

  @override
  String get paywallTerms => '条款';

  @override
  String get paywallPrivacy => '隐私';

  @override
  String get paywallOfferingError => '无法加载方案。';

  @override
  String get paywallBuying => '正在处理你的购买';

  @override
  String get paywallPending => '你的购买正在处理中。完成后将自动开启 Premium。';

  @override
  String get paywallFailed => '购买未能完成。请稍后重试。';

  @override
  String get paywallWelcomeTitle => '欢迎使用 Premium';

  @override
  String get paywallContinue => '继续';

  @override
  String get restoreDone => '已恢复 Premium。';

  @override
  String get restoreNone => '未找到可恢复的购买记录。';

  @override
  String get restoreFailed => '恢复失败。你的数据没有被更改。';

  @override
  String get purchaseRestoreFailed => '无法恢复购买记录。请检查网络连接后重试。';

  @override
  String get restoreBackupAction => '恢复备份';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => '了解 Premium';

  @override
  String itemsLimitTitle(int limit) {
    return '你已用完 $limit/$limit 件免费物品额度';
  }

  @override
  String get itemsLimitBody => '升级到 Premium 即可添加任意数量的物品。现有物品保持不变。';

  @override
  String get settingsSecuritySection => '安全';

  @override
  String get lockSettingTitle => '应用锁';

  @override
  String get lockAutoLockTitle => '自动锁定时间';

  @override
  String get lockTimeoutImmediate => '立即';

  @override
  String get lockTimeout1m => '1 分钟';

  @override
  String get lockTimeout5m => '5 分钟';

  @override
  String get lockScreenTitle => 'Smart Warranty 已锁定';

  @override
  String get lockScreenBody => '使用指纹、面容或屏幕锁打开。内容不会显示在最近使用的应用界面中。';

  @override
  String get lockUnlock => '解锁';

  @override
  String get lockAuthReasonUnlock => '解锁 Smart Warranty';

  @override
  String get lockAuthReasonEnable => '请验证身份以开启应用锁';

  @override
  String get lockAuthReasonDisable => '请验证身份以关闭应用锁';

  @override
  String get lockEnableTitle => '开启应用锁';

  @override
  String get lockEnableBody => '开启应用锁后，通知中不会显示物品名称。应用锁只能阻止他人打开应用，不会增加额外的加密。';

  @override
  String get lockEnableConfirm => '开启';

  @override
  String get lockNoScreenLockTitle => '请先设置屏幕锁';

  @override
  String get lockNoScreenLockBody => '应用锁使用手机的屏幕锁。请先在系统设置中设置屏幕锁，然后重试。';

  @override
  String get lockOpenSecuritySettings => '打开安全设置';

  @override
  String get lockTurnedOffTitle => '应用锁已关闭';

  @override
  String get lockTurnedOffBody => '手机已没有屏幕锁，因此应用锁已关闭。请设置屏幕锁，然后在设置中重新开启应用锁。';

  @override
  String get settingsUpgradeShort => '升级';

  @override
  String get settingsManageShort => '管理';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '已使用 $used/$limit 件免费额度';
  }

  @override
  String get backupLastToday => '今天';

  @override
  String backupLastDaysAgo(int count) {
    return '$count 天前';
  }

  @override
  String get backupLastNever => '从未';

  @override
  String get settingsPremiumActive => 'Premium 已生效';

  @override
  String get settingsPremiumLifetime => '终身';

  @override
  String settingsPremiumUntil(String date) {
    return '有效期至 $date';
  }

  @override
  String get settingsAppearanceSection => '外观';

  @override
  String get settingsThemeTitle => '主题';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get settingsComfortTitle => '舒适视图';

  @override
  String get settingsComfortHint => '更大的文字和按钮，图标下方显示文字标签，卡片更简洁。';

  @override
  String get settingsDynamicColorTitle => '动态取色';

  @override
  String get settingsDynamicColorHint =>
      '使用系统强调色。需要 Android 12 或更高版本。保修状态的颜色保持不变。';

  @override
  String get comfortPreviewItemName => '洗衣机';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => '洗衣房';

  @override
  String get onboardingSkip => '跳过';

  @override
  String get onboardingContinue => '继续';

  @override
  String get onboardingStart => '开始使用';

  @override
  String get onboardingStep1Title => '所有收据，集中保管';

  @override
  String get onboardingStep1Body => '拍下收据和保修卡，2 秒就能再次找到';

  @override
  String get onboardingStep2Title => '不再错过保修期限';

  @override
  String get onboardingStep2Body => '在到期前 30 天、7 天以及到期当天提醒你';

  @override
  String get onboardingStep3Title => '数据只留在你的手机上';

  @override
  String get onboardingStep3Body => '无需账号。收据、序列号和备注都经过加密，只保存在这部手机上';

  @override
  String onboardingPageOf(int current, int total) {
    return '第 $current 步，共 $total 步';
  }

  @override
  String get quickSetupTitle => '快速设置';

  @override
  String get quickSetupSubtitle => '选择货币和显示样式。';

  @override
  String get quickSetupCurrencyHint => '用于新物品和总额。已根据你的语言选择。';

  @override
  String get onboardingStep1Note => '无需账号 · 数据只保存在你的手机上';

  @override
  String get onboardingStep2Note => '你可以随时在设置中更改提醒时间';

  @override
  String get onboardingStep3Note => '用指纹或面容锁定应用';

  @override
  String get quickSetupBadge => '最后一步';

  @override
  String get quickSetupNote => '你可以稍后在设置中更改';

  @override
  String get quickSetupPreview => '预览';

  @override
  String get settingsCurrencyTitle => '货币';

  @override
  String get currencyPickerTitle => '选择货币';

  @override
  String get currencySearchHint => '按货币代码搜索';

  @override
  String get settingsBackupSection => '备份与迁移';

  @override
  String get settingsOrganizeSection => '整理';

  @override
  String get settingsBackupSub => '将你的物品保存到文件';

  @override
  String get settingsRestoreSub => '从备份中找回物品';

  @override
  String get settingsImportSub => '从电子表格添加物品';

  @override
  String get settingsExportSub => '将物品列表保存为电子表格';

  @override
  String get backupTitle => '备份';

  @override
  String get restoreTitle => '恢复';

  @override
  String get backupStepContent => '内容';

  @override
  String get backupStepPassword => '密码';

  @override
  String get backupStepSave => '保存';

  @override
  String backupFreeWarning(int files) {
    return '此备份不包含 $files 张照片和收据。收据是申请保修时的凭证。Premium 可备份全部内容。';
  }

  @override
  String get backupThumbsOnly => '仅保留缩略图';

  @override
  String get backupTooLarge => '此备份超过 2 GB。仅保留缩略图可以让它变小。';

  @override
  String get backupTooLargeThumbs => '由于收据和文档保留原件，此备份仍超过 2 GB。';

  @override
  String get backupContinue => '继续';

  @override
  String get backupPasswordLabel => '密码';

  @override
  String get backupPasswordConfirm => '确认密码';

  @override
  String get backupPasswordShow => '显示密码';

  @override
  String get backupPasswordHide => '隐藏密码';

  @override
  String get backupPasswordHelp => '至少 8 个字符';

  @override
  String get backupPasswordTooShort => '请至少输入 8 个字符';

  @override
  String get backupPasswordMismatch => '两次输入的密码不一致';

  @override
  String get backupStrengthWeak => '弱';

  @override
  String get backupStrengthFair => '中';

  @override
  String get backupStrengthStrong => '强';

  @override
  String get backupPasswordWarning => 'Smart Warranty 无法找回此密码。请妥善保管。';

  @override
  String get backupPasswordSaved => '我已将密码保存在安全的地方';

  @override
  String get backupNotEstimated => '未估算';

  @override
  String get backupMissingLength => '请输入至少 8 个字符的密码。';

  @override
  String get backupMissingConfirm => '请再次输入相同的密码。';

  @override
  String get backupMissingTick => '保存好密码后，请勾选确认框。';

  @override
  String get backupSaving => '正在创建备份…';

  @override
  String backupProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String get backupPicking => '请选择文件的保存位置';

  @override
  String get backupNotSavedTitle => '尚未保存';

  @override
  String get backupNotSavedBody => '备份已准备好，但你还没有选择保存位置。';

  @override
  String get backupChooseLocation => '选择位置';

  @override
  String get backupLeave => '离开';

  @override
  String backupDoneTitle(int items) {
    return '已备份 $items 件物品';
  }

  @override
  String get backupDoneTip => '请将文件保存在这部手机以外的地方，例如 Google 云端硬盘或电脑。即使手机丢失，也能恢复。';

  @override
  String backupDoneSkippedFields(int count) {
    return '有 $count 个字段无法读取，已留空';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    return '有 $count 个文件无法读取，未包含在备份中';
  }

  @override
  String get backupDone => '完成';

  @override
  String get backupFailedStorage => '可用空间不足，无法备份。';

  @override
  String get backupFailedGeneric => '无法创建备份。';

  @override
  String get backupTryAgain => '重试';

  @override
  String get backupStopTitle => '停止备份？';

  @override
  String get backupStopBody => '未完成的文件将被删除。';

  @override
  String get backupStopConfirm => '停止';

  @override
  String get backupKeepGoing => '继续备份';

  @override
  String get backupContentHeading => '将备份哪些内容？';

  @override
  String get backupStatItems => '件物品';

  @override
  String get backupStatFiles => '照片和文档';

  @override
  String backupLastAt(String when) {
    return '上次备份：$when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return '文件更小，约 $size。收据保留原件。';
  }

  @override
  String get backupEncryptedNote => '备份文件将使用你在下一步设置的密码加密。';

  @override
  String get backupPasswordHeading => '为备份设置密码';

  @override
  String get backupBack => '返回';

  @override
  String get backupDoneBody => '照片和收据都在文件中，并已使用你的密码加密。';

  @override
  String get backupDoneBodyNoFiles => '此文件不含照片和收据，已使用你的密码加密。';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items 件物品 · $files 个文件 · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items 件物品 · $size';
  }

  @override
  String get restoreChoosePrompt => '请选择要恢复的备份文件（.swbackup）。';

  @override
  String get restoreChooseFile => '选择文件';

  @override
  String restorePasswordPrompt(String name) {
    return '请输入 $name 的密码';
  }

  @override
  String get restoreOpen => '打开';

  @override
  String get restoreWrongPassword => '密码错误';

  @override
  String get restoreErrCorrupted => '备份文件已损坏或不完整。这部手机上的数据没有被更改。';

  @override
  String get restoreErrNotBackup => '这不是 Smart Warranty 的备份文件。';

  @override
  String get restoreErrNewer => '此备份由更新版本的应用创建。请更新应用后重试。';

  @override
  String get restoreNoFiles => '此备份不含照片或收据。';

  @override
  String get restoreThumbsOnly => '此备份中的部分照片仅为缩略图。';

  @override
  String get restoreUpdateExisting => '如果备份更新，则更新我已有的物品';

  @override
  String get restoreAction => '恢复';

  @override
  String get restoring => '正在恢复…';

  @override
  String get restoreKeepOpenNote => '请在恢复完成前保持应用打开。';

  @override
  String restoreDoneTitle(int added) {
    return '已恢复 $added 件物品';
  }

  @override
  String restoreDoneSkipped(int count) {
    return '已跳过 $count 件已存在的物品';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '已更新 $count 件物品';
  }

  @override
  String restoreDoneFiles(int count) {
    return '有 $count 个文件无法恢复';
  }

  @override
  String restoreDamaged(int count) {
    return '有 $count 条损坏的记录无法恢复';
  }

  @override
  String get restoreFailedStorage => '可用空间不足，无法恢复。请先释放这部手机上的空间，然后重试。你的数据没有被更改。';

  @override
  String get restoreRetryNote => '上次恢复没有完成。你的数据没有被更改。输入密码即可重试。';

  @override
  String get restoreChooseOther => '选择其他文件';

  @override
  String get backupBannerTitle => '备份你的物品';

  @override
  String get backupBannerBody => '已经超过 30 天了。保存一份备份，即使手机丢失也不会丢掉收据。';

  @override
  String get backupBannerAction => '备份';

  @override
  String get backupBannerDismiss => '忽略';

  @override
  String get csvImportTitle => '导入 CSV';

  @override
  String get csvExportTitle => '导出 CSV';

  @override
  String get csvPickPrompt => '请选择 CSV 文件。系统会自动匹配列，你可以在下一步调整。';

  @override
  String get csvPickAction => '选择文件';

  @override
  String get csvErrTooLarge => '文件超过 5 MB。';

  @override
  String get csvErrUnreadable => '无法读取该文件。';

  @override
  String get csvErrEmpty => '文件中没有数据行。';

  @override
  String csvFileSummary(int rows, int columns) {
    return '$rows 行 · $columns 列';
  }

  @override
  String get csvAutoDetected => '已自动识别';

  @override
  String get csvMapTitle => '将列匹配到 Smart Warranty 字段';

  @override
  String get csvMapSkip => '跳过';

  @override
  String get csvMapUnrecognized => '无法识别';

  @override
  String get csvMapFileColumn => '文件中的列';

  @override
  String get csvMapNameRequired => '请将某一列匹配到“名称”后继续';

  @override
  String get csvPreviewTitle => '预览第一行';

  @override
  String csvPreviewRow(int row) {
    return '第 $row 行';
  }

  @override
  String csvImportRows(int count) {
    return '导入 $count 行';
  }

  @override
  String get csvImportFailed => '无法导入。没有添加任何内容。';

  @override
  String csvOverLimitTitle(int count) {
    return '另有 $count 件物品需要 Premium';
  }

  @override
  String get csvOverLimitBody => '免费方案最多可存放 25 件物品。升级后可添加其余物品。';

  @override
  String get csvViewErrors => '查看错误行';

  @override
  String get csvErrorsTitle => '有错误的行';

  @override
  String csvErrorRow(int row, String reasons) {
    return '第 $row 行：$reasons';
  }

  @override
  String get csvShareErrors => '分享';

  @override
  String get csvDone => '完成';

  @override
  String get csvRowDateInvalid => '日期无效';

  @override
  String get csvRowPriceUnreadable => '无法读取价格';

  @override
  String get csvRowMonthsUnreadable => '无法读取保修月数';

  @override
  String get csvRowCategoryTooLong => '分类名称太长';

  @override
  String get csvRowRoomTooLong => '房间名称太长';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => '名称';

  @override
  String get csvFieldCategory => '分类';

  @override
  String get csvFieldRoom => '房间';

  @override
  String get csvFieldBrand => '品牌';

  @override
  String get csvFieldModel => '型号';

  @override
  String get csvFieldSerial => '序列号';

  @override
  String get csvFieldBarcode => '条形码';

  @override
  String get csvFieldPurchaseDate => '购买日期';

  @override
  String get csvFieldPrice => '价格';

  @override
  String get csvFieldCurrency => '货币';

  @override
  String get csvFieldRetailer => '购买渠道';

  @override
  String get csvFieldInvoiceNo => '发票号码';

  @override
  String get csvFieldWarrantyMonths => '保修月数';

  @override
  String get csvFieldWarrantyEnd => '保修结束日期';

  @override
  String get csvFieldStatus => '状态';

  @override
  String get csvFieldNotes => '备注';

  @override
  String get csvExportDelimiter => '分隔符';

  @override
  String get csvDelimComma => '逗号 ( , )';

  @override
  String get csvDelimSemicolon => '分号 ( ; )';

  @override
  String get csvExportHint => '如果电子表格把所有内容都显示在一列，请改用分号。';

  @override
  String get csvExportAction => '导出';

  @override
  String get csvExportFailed => '无法导出文件。';

  @override
  String get settingsVersionTitle => '版本';

  @override
  String get diagnosticsTitle => '诊断';

  @override
  String get diagnosticsScheduled => '已排程的提醒';

  @override
  String get diagnosticsSchedulerError => '最近一次调度错误';

  @override
  String get diagnosticsAppError => '最近一次应用错误';

  @override
  String get diagnosticsNone => '无';

  @override
  String get diagnosticsDataSize => '数据大小';

  @override
  String get galleryTitle => '设计图库';

  @override
  String get galleryItemFridge => '冰箱';

  @override
  String get galleryItemWasher => '洗衣机';

  @override
  String get galleryItemMicrowave => '微波炉';

  @override
  String get galleryItemFan => '落地扇';

  @override
  String get galleryRoom => '厨房';

  @override
  String get galleryPaywallTitle => '最多 25 件物品';

  @override
  String get galleryPaywallBody => '升级后可添加任意数量。';

  @override
  String get galleryButtonSave => '保存';

  @override
  String get galleryButtonTonal => '淡色';

  @override
  String get galleryButtonCancel => '取消';

  @override
  String get galleryButtonText => '文本';

  @override
  String get galleryEmptyTitle => '还没有物品';

  @override
  String get galleryEmptyBody => '添加你的第一件物品，开始跟踪保修。';

  @override
  String get galleryEmptyAction => '添加物品';

  @override
  String get settingsSupportSection => '支持';

  @override
  String get feedbackTitle => '发送反馈';

  @override
  String get feedbackSubtitle => '通过电子邮件发送，并附上设备信息';

  @override
  String get feedbackPreviewTitle => '邮件预览';

  @override
  String get feedbackPreviewNote => '邮件只会包含这些信息，不会包含你的物品。';

  @override
  String feedbackDevice(String value) {
    return '设备：$value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android：$value';
  }

  @override
  String feedbackAppVersion(String value) {
    return '应用版本：$value';
  }

  @override
  String feedbackLocale(String value) {
    return '语言：$value';
  }

  @override
  String get feedbackSend => '发送';

  @override
  String get feedbackSubject => 'Smart Warranty 反馈';

  @override
  String feedbackNoMail(String email) {
    return '未找到邮件应用。已复制地址：$email';
  }

  @override
  String get rateTitle => '为应用评分';

  @override
  String get shareTitle => '推荐给朋友';

  @override
  String shareText(String url) {
    return '我用 Smart Warranty 管理保修，注重隐私，离线也能用：$url';
  }

  @override
  String get settingsLegalSection => '法律信息';

  @override
  String get privacyPolicyTitle => '隐私政策';

  @override
  String get termsTitle => '服务条款';

  @override
  String get licensesTitle => '开源许可';

  @override
  String get settingsDangerSection => '危险操作';

  @override
  String get wipeTitle => '删除所有数据';

  @override
  String get wipeSubtitle => '清除此设备上的所有物品、文件和设置';

  @override
  String get wipeDialogTitle => '删除所有数据？';

  @override
  String get wipeDialogBody =>
      '此设备上的所有物品、照片、文档、提醒和设置都将被清除，且无法恢复。你已导出的备份（.swbackup）和 CSV 文件会保留在你保存的位置。你的 Premium 方案属于你的 Google Play 账号，不受影响。';

  @override
  String get wipeConfirmWord => '删除';

  @override
  String wipeTypePrompt(String word) {
    return '输入“$word”以确认';
  }

  @override
  String get wipeConfirmButton => '全部删除';

  @override
  String get wipeRunning => '正在删除…';

  @override
  String get wipeFailed => '无法清除全部数据。请重试。';

  @override
  String get wipeRetry => '重试';

  @override
  String get actionRetry => '重试';

  @override
  String get actionGoBack => '返回';

  @override
  String get unreadableTitle => '加密密钥已丢失';

  @override
  String get unreadableBody => '序列号、发票号、备注和附件已无法读取。其他内容都可以保留。';

  @override
  String get unreadableAction => '重置密钥';

  @override
  String get keyResetDialogTitle => '要重置加密密钥吗？';

  @override
  String get keyResetDialogLost => '将删除：序列号、发票号、备注、附件和草稿。';

  @override
  String get keyResetDialogKept => '将保留：名称、品牌、型号、购买日期、价格、保修日期、提醒、分类和房间。';

  @override
  String get keyResetFailed => '无法重置密钥。请重试。';

  @override
  String get keyResetBannerTitle => '加密密钥已重置';

  @override
  String get keyResetBannerBody => '如果你有备份，请恢复备份以找回序列号、备注和附件。';

  @override
  String restoreDoneRepaired(int count) {
    return '$count 个物品已找回序列号、备注和文件';
  }

  @override
  String get dbUnavailableTitle => '无法打开你的数据';

  @override
  String get dbUnavailableBody => '你的数据仍在这部手机上，但应用无法打开。请重启应用后重试。';

  @override
  String get dbUnavailableAction => '重启应用';

  @override
  String get keystoreStuckBody =>
      '应用仍无法读取其加密密钥。请重启手机后重试。如果仍然无效，可以重置密钥：序列号、备注和附件将被删除，其他内容都会保留。';

  @override
  String get dbMigrationFailedBody =>
      '此次更新无法打开你的数据。你的数据仍安全地保存在这部手机上。修复版本发布后请再次更新应用。';

  @override
  String dbCorruptBody(String date) {
    return '你的数据文件已损坏。手机上仍有一份 $date 的副本，是在上次更新前创建的。';
  }

  @override
  String get dbSnapshotRestoreAction => '恢复之前的副本';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return '要恢复 $date 的副本吗？';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return '$date 之后添加的物品和文件将会丢失。之后应用会重新启动。';
  }

  @override
  String get dbSnapshotRestoreConfirm => '恢复并重新启动';

  @override
  String get dbCorruptNoCopyBody =>
      '你的数据文件已损坏，无法打开。文件仍保留在这部手机上。如果你有备份文件，可以从备份中恢复。';

  @override
  String get dbBackupRestoreAction => '从备份恢复';

  @override
  String get dbBackupRestoreTitle => '要从备份恢复吗？';

  @override
  String get dbBackupRestoreBody =>
      '损坏的数据会被单独保存，不会删除。应用将以空数据重新启动并打开恢复页面，只能找回备份中包含的内容。请准备好 .swbackup 文件及其密码。语言、外观和应用锁等设置需要重新设置。如果退出恢复页面，你将从空数据开始。';

  @override
  String get dbBackupRestoreConfirm => '继续并重新启动';

  @override
  String get settingsLanguageTitle => '语言';

  @override
  String get settingsLanguageSystem => '跟随系统';

  @override
  String get supportTitle => '品牌售后';

  @override
  String get supportCall => '拨打保修电话';

  @override
  String supportCallNumber(String phone) {
    return '拨打 $phone';
  }

  @override
  String get supportWebsite => '网站';

  @override
  String get supportEmailAction => '发送邮件';

  @override
  String supportVerifiedOn(String date) {
    return '核实于 $date';
  }

  @override
  String supportSource(String date) {
    return 'Smart Warranty 售后目录，更新于 $date';
  }

  @override
  String get supportStale => '无法获取新版本，正在显示已保存的数据。';

  @override
  String get supportNeedsBrand => '此物品还没有品牌。';

  @override
  String supportNoBrand(String brand) {
    return '暂无 $brand 的售后信息。';
  }

  @override
  String get supportNotPublished => '暂无该国家/地区的售后目录。';

  @override
  String get supportOffline => '无法加载售后目录。请检查网络后重试。';

  @override
  String get supportCountry => '国家/地区';

  @override
  String get supportCountryNeeded => '选择你所在的国家/地区以查看品牌售后。';

  @override
  String supportCountryChange(String country) {
    return '$country · 更改';
  }

  @override
  String get supportEditBrand => '编辑品牌';

  @override
  String get supportCountrySearch => '搜索国家/地区';

  @override
  String get supportChooseCountry => '选择国家/地区';

  @override
  String get restoreStepFile => '文件';

  @override
  String get restoreStepReview => '核对';

  @override
  String get restorePreviewNew => '新物品';

  @override
  String get restorePreviewExisting => '已有';

  @override
  String get restorePreviewMissing => '缺失或损坏的文件';

  @override
  String get restorePreviewKept => '保持不变';

  @override
  String get restorePreviewUpdated => '若备份更新则更新';

  @override
  String get csvResultToAdd => '待添加';

  @override
  String get csvDiscardTitle => '放弃未保存的数据？';

  @override
  String get csvResultAdded => '已添加';

  @override
  String get csvResultDuplicates => '重复';

  @override
  String get csvResultErrors => '错误';

  @override
  String get csvExporting => '正在导出…';

  @override
  String get paywallLoading => '正在加载套餐…';

  @override
  String get lockTimeoutNeedsLock => '开启应用锁后才能设置此时间';

  @override
  String get reportsEmptyTitle => '暂无报告数据';

  @override
  String get reportsEmptyBody => '添加物品及价格，即可查看总价值和保修到期时间。';

  @override
  String get csvPickHint => '名称列为必填。保存前会先显示预览。';

  @override
  String get wizardStepBasic => '基本信息';

  @override
  String get wizardNext => '下一步';

  @override
  String get wizardBasicHint => '有名称和保修期就可以保存。';

  @override
  String get wizardAttachHint => '有小票照片，申请保修更方便。';

  @override
  String get wizardOptionalHint => '选填，可以稍后再填。';

  @override
  String get detailSectionEmpty => '暂无信息';

  @override
  String get detailSectionAdd => '添加';

  @override
  String get codeOpenExisting => '打开已有物品';

  @override
  String get codeKeepCode => '仍使用此码';

  @override
  String get noWarrantyTitle => '尚未填写保修期限';

  @override
  String get noWarrantyBody => '应用不会就此物品提醒您。';

  @override
  String get noWarrantySave => '仍然保存';

  @override
  String get fieldResponsible => '负责人';

  @override
  String get noResponsible => '未指定负责人';

  @override
  String get householdTitle => '家庭成员';

  @override
  String get householdLocalNote => '仅保存在本机，不同步。';

  @override
  String get householdEmpty => '还没有成员';

  @override
  String get householdEmptyBody => '添加家庭成员，即可指定每件物品由谁负责。';

  @override
  String get householdAdd => '添加成员';

  @override
  String get newMemberTitle => '新建成员';

  @override
  String get editMemberTitle => '编辑成员';

  @override
  String get memberRoleLabel => '角色（选填）';

  @override
  String get errRoleTooLong => '角色最多 40 个字符';

  @override
  String get csvRowMemberTooLong => '负责人姓名过长';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品将不再有负责人。',
      zero: '没有物品受影响。',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => '添加延长保修';

  @override
  String get coverageAddReturn => '添加退货期限';

  @override
  String get coverageKindExtended => '延长保修';

  @override
  String get coverageKindReturn => '退货期限';

  @override
  String get coverageNameLabel => '名称（可选）';

  @override
  String get coverageStartLabel => '开始日期';

  @override
  String get coverageEndLabel => '结束日期';

  @override
  String get coverageReturnEndLabel => '退货截止日期';

  @override
  String get coverageProviderLabel => '提供方（可选）';

  @override
  String get coverageCostLabel => '费用（可选）';

  @override
  String coverageDaysChip(int count) {
    return '$count 天';
  }

  @override
  String coverageMonthsChip(int count) {
    return '$count 个月';
  }

  @override
  String coverageUntil(String date) {
    return '截至 $date';
  }

  @override
  String get coverageStateActive => '有效';

  @override
  String get coverageStateEnded => '已结束';

  @override
  String get coverageStateUpcoming => '未开始';

  @override
  String get errCoverageEndRequired => '请选择结束日期';

  @override
  String get errCoverageEndBeforeStart => '结束日期早于开始日期';

  @override
  String errTooManyCoverages(int max) {
    return '每件物品最多 $max 项保障';
  }

  @override
  String get errReturnWindowDuplicate => '此物品已有退货期限';

  @override
  String get detailSectionCoverage => '其他保障';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '还剩 $days 天可退货',
      zero: '今天是退货最后一天',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item 可在 $date 前退货。';
  }

  @override
  String get notifHiddenReturnBody => '有退货期限即将结束。请打开应用查看。';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => '共享的文件';

  @override
  String sharedCount(int count) {
    return '文件数：$count';
  }

  @override
  String sharedLeftOut(int count) {
    return '已跳过的文件：$count。';
  }

  @override
  String get sharedLimits => '每次最多 10 个图片或 PDF，每个不超过 25 MB。';

  @override
  String get sharedCreate => '新建物品';

  @override
  String get sharedAttach => '附加到已有物品';

  @override
  String get sharedPickItem => '选择物品';

  @override
  String get sharedAttachAction => '附加';

  @override
  String get sharedWaiting => '共享的文件正在等待，完成当前操作后会显示。';

  @override
  String sharedAttached(String name, int count) {
    return '已附加到“$name”的文件：$count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return '已附加文件：$saved/$total';
  }

  @override
  String get sweepTitle => '按房间添加';

  @override
  String get sweepHint => '在家里走一圈，逐件拍下物品';

  @override
  String get sweepPickRoom => '你在哪个房间？';

  @override
  String get sweepNext => '下一件';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已添加 $count 件物品',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品还没有保修。补充后可在到期前收到提醒。',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => '返回首页';

  @override
  String get sweepAnotherRoom => '添加其他房间';

  @override
  String get sameReceiptTitle => '添加同一收据的物品';

  @override
  String sameReceiptPriceOf(String name) {
    return '$name的价格';
  }

  @override
  String get sameReceiptPriceHint => '这可能是收据总额。请改为该物品单独的价格。';

  @override
  String get scanLabelAction => '扫描设备标签';

  @override
  String get readAgainAction => '重新读取';

  @override
  String get readSheetTitle => '识别到的信息';

  @override
  String get readCheckHint => '请将每个编码与原件核对：0 和 O、1 和 I 很容易混淆。';

  @override
  String readCurrentValue(String value) {
    return '已保存：$value';
  }

  @override
  String get readReceiptTotal => '收据总额';

  @override
  String get readApply => '应用';

  @override
  String get readNothing => '未能读取任何信息。清晰的近距离照片效果最好。';

  @override
  String get readNothingNew => '没有新内容：这些信息已保存。';

  @override
  String get missingLabel => '缺少';

  @override
  String get missingWarranty => '无保修';

  @override
  String get missingReceipt => '无收据';

  @override
  String get missingPhoto => '无照片';

  @override
  String get missingSerial => '无序列号';

  @override
  String healthScore(int percent) {
    return '资料完整度 $percent%';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品缺少保修',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品缺少收据',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品缺少照片',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => '本月摘要';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项保修将在未来 $days 天内结束',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品资料不完整',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => '已超过 30 天未备份';

  @override
  String get setDigest => '每月摘要';

  @override
  String get setDigestHint => '每月 1 日发送，没有内容时跳过';

  @override
  String get checkupTitle => '保修结束前检查';

  @override
  String get checkupOk => '正常';

  @override
  String get checkupProblem => '有问题';

  @override
  String get checkupAllGood => '一切正常';

  @override
  String get checkupHint => '回答所有项目后即可完成。';

  @override
  String get checkupClaim => '申请保修';

  @override
  String get checkupContactSeller => '请联系购买的商店，并带上您还保留的购买凭证。';

  @override
  String get checkupDisclaimer => '这些建议供您自行检查，不能代替专业技师或厂商的保修条款。请勿拆开设备。';

  @override
  String get checkupAllGoodSnack => '一切看起来正常';

  @override
  String get notifActionCheck => '检查';

  @override
  String get checkScreen => '屏幕没有坏点、线条或色斑';

  @override
  String get checkTvSpeakers => '扬声器声音清晰，没有杂音';

  @override
  String get checkTvPorts => 'HDMI 和 USB 接口能识别设备';

  @override
  String get checkTvWifi => 'Wi-Fi 连接稳定';

  @override
  String get checkTvRemote => '遥控器和按键正常';

  @override
  String get checkTouch => '屏幕各个角落触控灵敏';

  @override
  String get checkBattery => '电池没有掉电过快或鼓包';

  @override
  String get checkCharging => '充电稳定';

  @override
  String get checkSoundAndCamera => '扬声器、麦克风和摄像头正常';

  @override
  String get checkKeyboard => '键盘和触控板正常';

  @override
  String get checkLaptopPorts => '充电和所有接口正常';

  @override
  String get checkLaptopHeat => '风扇安静，没有过热';

  @override
  String get checkCooling => '制冷快速且均匀';

  @override
  String get checkDripping => '室内机不滴水';

  @override
  String get checkNoise => '没有异常噪音或振动';

  @override
  String get checkSmell => '没有异味';

  @override
  String get checkAcRemote => '遥控器和所有模式正常';

  @override
  String get checkWashCycle => '洗涤、漂洗和脱水能完整结束';

  @override
  String get checkWaterLeak => '没有漏水';

  @override
  String get checkDoorSeal => '门和密封条关闭严密';

  @override
  String get checkControls => '按键和控制面板正常';

  @override
  String get checkFridgeCold => '冷藏室和冷冻室温度够低';

  @override
  String get checkFrost => '没有异常积水或结霜';

  @override
  String get checkLightAndPanel => '照明和控制面板正常';

  @override
  String get checkLikeNew => '使用效果和新买时一样';

  @override
  String get checkDamage => '没有开裂、松动或变形';

  @override
  String get checkMovingParts => '按键、锁和活动部件正常';

  @override
  String get checkUnusualSigns => '没有异常噪音、气味或发热';

  @override
  String get checkAccessories => '随附配件仍可使用';

  @override
  String get claimTitle => '东西坏了？';

  @override
  String claimRow(String status) {
    return '保修申请：$status';
  }

  @override
  String get claimStatusDraft => '未提交';

  @override
  String get claimStatusSubmitted => '已提交';

  @override
  String get claimStatusResolved => '已完成';

  @override
  String get claimStatusRejected => '被拒绝';

  @override
  String get claimCoverTitle => '还在保修期内吗？';

  @override
  String get claimCoverOwn => '在自带保修范围内';

  @override
  String claimReturnOpen(String date) {
    return '$date前仍可退货';
  }

  @override
  String get claimPapersTitle => '资料';

  @override
  String get claimPaperHave => '已有';

  @override
  String get claimPaperMissing => '缺少';

  @override
  String get claimContactTitle => '联系方式';

  @override
  String claimContactSeller(String retailer) {
    return '购于$retailer';
  }

  @override
  String get claimFaultTitle => '故障描述';

  @override
  String get claimFaultHint => '描述故障以及何时出现';

  @override
  String claimFaultPhotos(int count, int max) {
    return '故障照片（$count/$max）';
  }

  @override
  String get claimAddPhoto => '添加照片';

  @override
  String get kindFaultPhoto => '故障照片';

  @override
  String get claimRecordTitle => '记录申请';

  @override
  String get claimFieldStatus => '状态';

  @override
  String get claimFieldDate => '提交日期';

  @override
  String get claimFieldReference => '工单号';

  @override
  String get claimFollowUp => '提醒我跟进';

  @override
  String get claimFollowUpDate => '提醒日期';

  @override
  String get claimFollowUpTitle => '跟进保修申请';

  @override
  String get claimMarkSent => '标记为已提交';

  @override
  String get claimSaved => '已保存';

  @override
  String get claimClosedSnack => '申请已关闭';

  @override
  String get claimDelete => '删除申请';

  @override
  String get claimDeleteConfirm => '要删除此申请及其故障照片吗？';

  @override
  String claimCheckFailed(String text) {
    return '有问题：$text';
  }

  @override
  String get claimPackTitle => '保修申请资料';

  @override
  String get claimPackAction => '导出资料';

  @override
  String get claimPackMainWarranty => '主保修';

  @override
  String get claimPackWarning => '此文件包含序列号、收据和故障照片。请仅分享给厂商或商店。';

  @override
  String get claimPackSave => '保存到设备';

  @override
  String get claimLookup => '在厂商网站查询保修';

  @override
  String get claimLookupHint => '序列号会自动复制';

  @override
  String get serviceTitle => '维修记录';

  @override
  String serviceRow(int count) {
    return '维修记录（$count）';
  }

  @override
  String get serviceEmptyTitle => '还没有维修记录';

  @override
  String get serviceEmptyBody => '记录一次维修，把日期、费用和单据与此物品保存在一起。';

  @override
  String get repairTitle => '维修';

  @override
  String get repairAdd => '添加维修';

  @override
  String get repairFieldDate => '维修日期';

  @override
  String get repairFieldDescription => '维修内容';

  @override
  String get repairDescriptionHint => '例如：更换了电源板';

  @override
  String get repairErrDescription => '请填写维修内容';

  @override
  String get repairMoreDetails => '添加详情';

  @override
  String get repairFieldProvider => '维修方';

  @override
  String get repairFieldCost => '费用';

  @override
  String get repairFieldWarrantyEnd => '维修保修至';

  @override
  String get repairErrWarrantyEnd => '不能早于维修日期';

  @override
  String repairWarrantyUntil(String date) {
    return '维修保修至 $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get repairAddBill => '添加单据';

  @override
  String get repairSaved => '维修已保存';

  @override
  String get repairDelete => '删除维修';

  @override
  String get repairDeleteConfirm => '删除这次维修及其单据？';

  @override
  String get claimRecordRepairTitle => '要记录这次维修吗？';

  @override
  String get claimRecordRepairBody => '把这次维修的日期、费用和单据与物品保存在一起。';

  @override
  String get claimRecordRepairSkip => '以后再说';

  @override
  String get notifRepairTitle => '维修保修即将到期';

  @override
  String get notifRepairTitleToday => '维修保修今天到期';

  @override
  String notifRepairBody(String item, String date) {
    return '$item：维修保修至 $date。';
  }

  @override
  String get repairRemindPro => '升级 Premium 获取提醒';

  @override
  String get benefitMaintenance => '无限保养计划';

  @override
  String get maintTitle => '保养';

  @override
  String maintRow(int count) {
    return '保养（$count）';
  }

  @override
  String get maintSuggestRow => '查看此物品需要的定期保养';

  @override
  String get maintSuggestHint => '建议 – 可以修改';

  @override
  String get maintAdd => '添加';

  @override
  String get maintAddOwn => '添加其他任务';

  @override
  String maintAdded(String title) {
    return '已添加$title';
  }

  @override
  String get maintEmptyTitle => '暂无保养计划';

  @override
  String get maintEmptyBody => '添加一项定期任务，例如清洁或检查。';

  @override
  String get maintRecordDate => '完成日期';

  @override
  String get maintRecordPlace => '保养方';

  @override
  String get maintRecordDelete => '删除保养记录';

  @override
  String get maintRecordDeleteConfirm => '删除这条保养记录？计划会保留。';

  @override
  String get taskAcFilter => '清洁空调滤网';

  @override
  String get taskAcService => '空调全面保养';

  @override
  String get taskWaterFilter => '更换净水滤芯';

  @override
  String get taskWaterTank => '清洁水箱';

  @override
  String get taskWasherDrum => '清洁洗衣机内筒';

  @override
  String get taskWasherFilter => '清洁排水过滤器';

  @override
  String get taskFridgeSeal => '清洁门封条';

  @override
  String get taskFridgeCoil => '清洁冷凝器';

  @override
  String get taskTyres => '检查轮胎';

  @override
  String get taskVehicleService => '车辆定期保养';

  @override
  String get taskLaptopVents => '清洁散热口';

  @override
  String get calendarAdd => '添加到日历';

  @override
  String calendarEventTitle(String item) {
    return '$item：保修到期';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item：$task';
  }

  @override
  String get notifAutoBackupTitle => '自动备份未在运行';

  @override
  String get notifAutoBackupBodyAction => '请打开应用，重新选择备份文件夹或输入备份密码。';

  @override
  String get notifAutoBackupBodyWaiting => '已有 3 天无法保存备份。请打开应用检查备份文件夹。';

  @override
  String get benefitAutoBackup => '自动备份，保留多个版本';

  @override
  String get autoBackupTitle => '自动备份';

  @override
  String get autoBackupRowOff => '自动将备份保存到你选择的文件夹';

  @override
  String get autoBackupRowPaused => '已暂停';

  @override
  String get autoBackupRowNotWorking => '未在运行';

  @override
  String get autoBackupIntro =>
      '当数据发生变化时，Smart Warranty 会每天或每周将一份加密备份保存到你选择的文件夹。没有你的密码，任何人都无法打开这些文件。';

  @override
  String get autoBackupPausedTitle => '重置加密密钥后已暂停';

  @override
  String get autoBackupPausedBody =>
      '文件夹中已有的备份仍保留着你的照片和收据。如有需要，请先恢复其中一份：新的备份会逐渐取代旧的备份。';

  @override
  String get autoBackupResume => '继续备份';

  @override
  String get autoBackupNoPremiumTitle => 'Premium 已结束，备份已暂停';

  @override
  String get autoBackupNoPremiumBody =>
      '你的文件夹、密码和已保存的备份都会保留。续订 Premium 后，自动备份会重新开始。';

  @override
  String get autoBackupFolderLostTitle => '无法访问备份文件夹';

  @override
  String get autoBackupFolderLostBody =>
      '应用已无权访问该文件夹，或文件夹已被删除。请重新选择文件夹。你的密码保持不变。';

  @override
  String get autoBackupKeyLostTitle => '请重新设置备份密码';

  @override
  String get autoBackupKeyLostBody => '这部手机已不再保存自动备份的密钥。请重新设置密码以继续。';

  @override
  String get autoBackupFailingBody => '已有数天无法保存备份。请检查文件夹是否仍然存在并有可用空间，然后立即备份。';

  @override
  String get autoBackupRetrying => '上一次备份未能保存。应用会自动重试。';

  @override
  String get autoBackupOnDeviceTitle => '备份就保存在这部手机上';

  @override
  String get autoBackupOnDeviceBody =>
      '如果手机丢失或损坏，备份也会一并丢失。请选择存储卡上的文件夹，或由其他应用同步到云端的文件夹，或者不时在别处另存一份备份。';

  @override
  String autoBackupVersions(int count) {
    return '文件夹中有 $count 份备份';
  }

  @override
  String get autoBackupNow => '立即备份';

  @override
  String get autoBackupRunning => '正在备份…';

  @override
  String get autoBackupSaved => '备份已保存';

  @override
  String get autoBackupUpToDate => '已是最新';

  @override
  String get autoBackupBusy => '另一项备份或恢复正在进行。请稍后重试。';

  @override
  String get autoBackupFailed => '备份未能保存';

  @override
  String get autoBackupOptions => '计划和内容';

  @override
  String get autoBackupFrequency => '频率';

  @override
  String get autoBackupDaily => '每天';

  @override
  String get autoBackupWeekly => '每周';

  @override
  String get autoBackupKeep => '保留的备份数量';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return '每份约 $size × $count 份';
  }

  @override
  String get autoBackupFolderSection => '文件夹和密码';

  @override
  String get autoBackupFolder => '文件夹';

  @override
  String get autoBackupChangeFolderTitle => '要更改文件夹吗？';

  @override
  String get autoBackupChangeFolderBody => '当前文件夹中的备份会留在原处。应用会在新文件夹中保存一份完整备份。';

  @override
  String get autoBackupChooseFolder => '选择文件夹';

  @override
  String get autoBackupCheckPassword => '检查密码';

  @override
  String get autoBackupCheckRight => '密码正确';

  @override
  String get autoBackupCheckWrong => '这不是备份密码';

  @override
  String get autoBackupChangePassword => '更改密码';

  @override
  String get autoBackupChangePasswordNote => '新密码用于从现在起创建的备份。文件夹中已有的备份仍用旧密码打开。';

  @override
  String get autoBackupPasswordChanged => '密码已更改';

  @override
  String get autoBackupOffTitle => '要关闭自动备份吗？';

  @override
  String get autoBackupOffBody => '已保存的备份会留在文件夹中。再次开启时，需要重新设置密码并选择文件夹。';

  @override
  String get autoBackupOffConfirm => '关闭';

  @override
  String get autoBackupFolderHeading => '选择备份的保存位置';

  @override
  String get autoBackupFolderHintOwn =>
      '请创建或选择一个专用文件夹，例如 Documents/SmartWarranty。';

  @override
  String get autoBackupFolderHintSafe =>
      '为了在手机丢失时仍然安全，请选择存储卡上的文件夹，或由其他应用同步到云端的文件夹。';

  @override
  String get backupBannerBodyOnDevice => '自动备份保存在这部手机上。请在别处再保存一份备份。';

  @override
  String get autoBackupNoticeBody => '在你查看之前，不会保存新的备份。';

  @override
  String get autoBackupInvite => '开启自动备份';

  @override
  String get diagnosticsAutoBackupError => '自动备份错误';

  @override
  String get ownershipTitle => '拥有成本';

  @override
  String get ownershipLocked => '升级 Premium 查看物品的真实花费';

  @override
  String get ownershipOpen => '查看详情';

  @override
  String get ownershipSpent => '总支出';

  @override
  String get ownershipPurchase => '购买';

  @override
  String ownershipPerYear(String amount) {
    return '每年 $amount';
  }

  @override
  String get ownershipByYear => '按年份支出';

  @override
  String get ownershipByCategory => '按分类支出';

  @override
  String get ownershipNoDate => '无日期';

  @override
  String ownershipCovered(String percent) {
    return '购买金额的 $percent 仍在保修期内';
  }

  @override
  String get ownershipItems => '按年均成本排列';

  @override
  String get ownershipEstimate => '当前估计价值';

  @override
  String get ownershipEstimateNote => '按所属分类的使用年限,将购买价平均递减得出的估计值,并非估价。';

  @override
  String ownershipUndated(String items) {
    return '$items没有购买日期,未估算';
  }

  @override
  String get ownershipLifetimes => '物品使用年限';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 年',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return '维修费用已达购买价的 $percent。请与新品价格比较。';
  }

  @override
  String get benefitOwnership => '拥有成本:维修、保养和价值';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => '首頁';

  @override
  String get homeEmpty => '尚無物品';

  @override
  String get settingsTitle => '設定';

  @override
  String get categoriesAndRooms => '分類與房間';

  @override
  String get categoriesTab => '分類';

  @override
  String get roomsTab => '房間';

  @override
  String get unnamedItem => '未命名';

  @override
  String get uncategorized => '未分類';

  @override
  String get createNew => '新增';

  @override
  String get searchHint => '搜尋';

  @override
  String get noResults => '沒有符合的結果';

  @override
  String get actionRename => '重新命名';

  @override
  String get actionHide => '隱藏';

  @override
  String get actionUnhide => '顯示';

  @override
  String get actionDelete => '刪除';

  @override
  String get actionCancel => '取消';

  @override
  String get actionSave => '儲存';

  @override
  String get hiddenBadge => '已隱藏';

  @override
  String get newCategoryTitle => '新增分類';

  @override
  String get newRoomTitle => '新增房間';

  @override
  String get renameTitle => '重新命名';

  @override
  String get nameLabel => '名稱';

  @override
  String get errNameRequired => '請輸入名稱';

  @override
  String get errNameTooLong => '名稱不可超過 40 個字元';

  @override
  String get errNameDuplicate => '此名稱已被使用';

  @override
  String get errGeneric => '發生錯誤，請再試一次。';

  @override
  String deleteTitle(String name) {
    return '要刪除「$name」嗎？';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品將移至「未分類」。',
      one: '1 件物品將移至「未分類」。',
      zero: '不會影響任何物品。',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => '電視';

  @override
  String get catMobile => '手機';

  @override
  String get catLaptop => '電腦';

  @override
  String get catAirConditioner => '冷氣機';

  @override
  String get catWashingMachine => '洗衣機';

  @override
  String get catRefrigerator => '冰箱';

  @override
  String get catWaterPurifier => '淨水器';

  @override
  String get catVehicle => '車輛';

  @override
  String get catElectrical => '電器／變頻器';

  @override
  String get catFurniture => '家具';

  @override
  String get catTools => '工具';

  @override
  String get catJewelry => '珠寶';

  @override
  String get catOther => '其他';

  @override
  String get roomLiving => '客廳';

  @override
  String get roomBedroom => '臥室';

  @override
  String get roomKitchen => '廚房';

  @override
  String get roomBathroom => '浴室';

  @override
  String get roomOffice => '家庭辦公室';

  @override
  String get roomGarage => '車庫';

  @override
  String get roomBalcony => '陽台';

  @override
  String get itemFormNewTitle => '新增物品';

  @override
  String get itemFormEditTitle => '編輯物品';

  @override
  String get closeTooltip => '關閉';

  @override
  String get fieldName => '物品名稱';

  @override
  String get requiredMark => '必填';

  @override
  String get fieldCategory => '分類';

  @override
  String get fieldRoom => '房間';

  @override
  String get sectionPurchase => '購買資訊';

  @override
  String get fieldPurchaseDate => '購買日期';

  @override
  String get fieldPrice => '價格';

  @override
  String get fieldCurrency => '幣別';

  @override
  String get fieldRetailer => '購買商家';

  @override
  String get sectionWarranty => '保固';

  @override
  String get modeMonths => '月數';

  @override
  String get modeUntil => '到期日';

  @override
  String get fieldMonths => '月數';

  @override
  String get monthsSuffix => '個月';

  @override
  String get fieldExpiryDate => '保固到期日';

  @override
  String warrantyExpires(String date) {
    return '到期日：$date';
  }

  @override
  String get sectionProduct => '產品詳細資料';

  @override
  String get fieldBrand => '品牌';

  @override
  String get fieldModel => '型號';

  @override
  String get fieldSerial => '序號';

  @override
  String get fieldBarcode => '條碼';

  @override
  String get fieldInvoiceNo => '發票號碼';

  @override
  String get fieldNotes => '備註';

  @override
  String get clearDate => '清除日期';

  @override
  String get errItemNameTooLong => '名稱不可超過 160 個字元';

  @override
  String get errPurchaseInFuture => '購買日期不可晚於今天';

  @override
  String get errNeedPurchaseDate => '需要購買日期才能計算到期日';

  @override
  String get errEndBeforePurchase => '到期日不可早於購買日期';

  @override
  String get errPriceNegative => '價格不可為負數';

  @override
  String get errPriceInvalid => '請輸入有效的金額';

  @override
  String get errMonthsRange => '請輸入 0 至 600 個月';

  @override
  String errFieldTooLong(int max) {
    return '內容過長（最多 $max 個字元）';
  }

  @override
  String get discardTitle => '要捨棄變更嗎？';

  @override
  String get discardKeepEditing => '繼續編輯';

  @override
  String get discardConfirm => '捨棄';

  @override
  String get draftFoundTitle => '您有一份尚未儲存的草稿';

  @override
  String get draftRestore => '還原';

  @override
  String get saveErrNotFound => '此物品已不存在。';

  @override
  String get saveErrStale => '此物品已在其他地方被修改。請返回後重新開啟。';

  @override
  String get saveErrCrypto => '無法保護或讀取加密資料。';

  @override
  String get saveErrStorage => '儲存空間不足。';

  @override
  String get loadErrCrypto => '無法讀取加密資料。請從備份還原。';

  @override
  String get loadErrNotFound => '找不到物品。';

  @override
  String get navReminders => '提醒';

  @override
  String get navReports => '報表';

  @override
  String get emptyHomeTitle => '從您最貴的物品開始';

  @override
  String get emptyHomeBody => '新增第一件物品，Smart Warranty 會追蹤保固並在到期前提醒您。';

  @override
  String get emptyHomeAction => '新增物品';

  @override
  String get homeGreetingMorning => '早安';

  @override
  String get homeGreetingNoon => '午安';

  @override
  String get homeGreetingAfternoon => '午安';

  @override
  String get homeGreetingEvening => '晚安';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => '新增物品';

  @override
  String get quickAddScanReceipt => '掃描收據';

  @override
  String get quickAddScanReceiptHint => '自動填入名稱、日期與價格';

  @override
  String get quickAddManual => '手動輸入';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '本月還有 $count 次免費掃描',
      one: '本月還有 1 次免費掃描',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => '本月已無免費掃描次數';

  @override
  String quickAddOcrBadge(int count) {
    return '剩 $count 次';
  }

  @override
  String get quickAddManualHint => '只需輸入名稱';

  @override
  String get quickAddPickPhoto => '相片';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr => '檔案將作為附件，不會自動辨識';

  @override
  String get receiptTip => '請將收據放在深色桌面上，並確保光線充足';

  @override
  String get cameraPrimerBody => '要允許存取相機以拍攝收據嗎？相片只會儲存在您的裝置上。';

  @override
  String get cameraDeniedBody => '尚未取得相機權限。您仍可選擇現有的相片。';

  @override
  String get cameraBlockedBody => '相機權限已關閉。請在系統設定中開啟，或選擇現有的相片。';

  @override
  String get cameraAllow => '允許';

  @override
  String get cameraChoosePhoto => '選擇相片';

  @override
  String get openSettings => '開啟設定';

  @override
  String get actionClose => '關閉';

  @override
  String get fabAddItem => '新增物品';

  @override
  String itemDeleted(String name) {
    return '已刪除 $name';
  }

  @override
  String get actionUndo => '復原';

  @override
  String get actionRestore => '還原';

  @override
  String get recentlyDeletedTitle => '最近刪除';

  @override
  String get recentlyDeletedEmpty => '沒有已刪除的項目';

  @override
  String get recentlyDeletedNote => '已刪除的物品會保留 30 天，您可以隨時還原。';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '剩 $count 天',
      one: '剩 1 天',
    );
    return '刪除於 $date · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return '已還原 $name';
  }

  @override
  String restoreItemSemantics(String name) {
    return '還原 $name';
  }

  @override
  String get actionEdit => '編輯';

  @override
  String menuActionsFor(String name) {
    return '$name的操作';
  }

  @override
  String get menuActions => '操作';

  @override
  String get statusActive => '保固中';

  @override
  String get statusExpiringSoon => '即將到期';

  @override
  String get statusExpired => '已過期';

  @override
  String get statusNone => '無保固資訊';

  @override
  String get remainingLastDay => '今天是保固最後一天';

  @override
  String get expiredYesterday => '昨天已過期';

  @override
  String get warrantyNoInfo => '尚無保固資訊';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
      one: '1 天',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個月',
      one: '1 個月',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 年',
      one: '1 年',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return '剩餘 $text';
  }

  @override
  String expiredAgo(String text) {
    return '已過期 $text';
  }

  @override
  String get attachStripLabel => '附件';

  @override
  String get attachAddPhoto => '相片';

  @override
  String get attachAddReceipt => '收據';

  @override
  String get attachSheetTitle => '新增檔案';

  @override
  String get attachKindHeading => '檔案類型';

  @override
  String get kindPhoto => '相片';

  @override
  String get kindReceipt => '收據';

  @override
  String get kindWarrantyCard => '保固卡';

  @override
  String get kindManual => '說明書';

  @override
  String get kindServiceBill => '維修單';

  @override
  String get kindOther => '其他';

  @override
  String get attachSourceCamera => '拍照';

  @override
  String get attachSourceGallery => '選擇相片';

  @override
  String get attachSourcePdf => '選擇 PDF';

  @override
  String get attachRemove => '移除檔案';

  @override
  String get attachProcessing => '正在處理檔案';

  @override
  String get actionProcessing => '處理中';

  @override
  String get attachErrStorageFull => '儲存空間已滿。請釋出一些空間後再試一次。';

  @override
  String get attachErrTooLarge => '此檔案過大（上限 25 MB）。';

  @override
  String get attachErrUnsupported => '僅支援 JPEG、PNG、WebP 與 PDF 檔案。';

  @override
  String get attachErrCorrupt => '無法讀取此檔案。';

  @override
  String get attachErrNotFound => '找不到檔案。';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '物品已儲存，但有 $count 個檔案無法附加。',
      one: '物品已儲存，但有 1 個檔案無法附加。',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => '複製';

  @override
  String get actionShareInfo => '分享資訊';

  @override
  String savedNamed(String name) {
    return '已儲存$name';
  }

  @override
  String get itemDuplicated => '已複製物品';

  @override
  String get openInvoice => '開啟收據';

  @override
  String get addWarrantyInfo => '新增保固';

  @override
  String get detailSectionProduct => '產品';

  @override
  String get serialShow => '顯示';

  @override
  String get serialHide => '隱藏';

  @override
  String get serialCopy => '複製';

  @override
  String get serialCopied => '已複製序號';

  @override
  String itemCopyName(String name) {
    return '$name（副本）';
  }

  @override
  String attachGridTitle(int count) {
    return '相片與文件（$count）';
  }

  @override
  String get viewerActionShare => '分享';

  @override
  String get viewerActionChangeKind => '變更類型';

  @override
  String get viewerChangeKindTitle => '變更檔案類型';

  @override
  String get viewerEncryptedNote => '檔案已在此裝置上加密。分享時會傳送解密後的副本。';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return '第 $page 頁';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return '第 $page/$total 頁';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return '第 $page 頁，共 $total 頁';
  }

  @override
  String viewerPdfTruncated(int count) {
    return '僅顯示前 $count 頁';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind，$name，第 $index 個檔案，共 $total 個';
  }

  @override
  String get homeSearchHint => '搜尋物品、品牌、序號…';

  @override
  String get clearSearch => '清除搜尋';

  @override
  String get filterAll => '全部';

  @override
  String get sortLabel => '排序';

  @override
  String get sortExpiry => '即將到期優先';

  @override
  String get sortName => '名稱';

  @override
  String get sortPurchaseDate => '購買日期';

  @override
  String get sortPrice => '價格';

  @override
  String get noMatchesTitle => '找不到物品';

  @override
  String get clearFilters => '清除篩選';

  @override
  String get settingsExpiringTitle => '「即將到期」的天數門檻';

  @override
  String get settingsExpiringHint => '保固在此天數內結束的物品會視為即將到期。';

  @override
  String get attentionTitle => '需要注意';

  @override
  String get overviewSubtitle => '你的所有保固,一處查看';

  @override
  String get ringCaption => '保固中';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '有日期的物品中 $percent% 在保固中（$tracked 件中 $inWarranty 件）：$active 件時間充裕、$soon 件即將到期、$expired 件已過期';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return '有日期的 $tracked 件中 $inWarranty 件在保固中';
  }

  @override
  String get overviewLegendActive => '時間充裕';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status:$count,點按篩選';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
      one: '1 天',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品',
      one: '1 件物品',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => '已購物品總價值';

  @override
  String get reportsAddPrice => '新增購買價格即可查看總價值';

  @override
  String reportsActive(int count) {
    return '$count 件保固中';
  }

  @override
  String get reportsTimelineTitle => '未來 12 個月到期的保固';

  @override
  String reportsTimelinePeak(String month, int count) {
    return '最多：$month，$count 件';
  }

  @override
  String get reportsTimelineNone => '未來 12 個月內沒有保固到期';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics => '未來 12 個月保固到期的長條圖。下方表格列出每個月份。';

  @override
  String get reportsTableToggle => '以表格檢視';

  @override
  String get reportsTableMonth => '月份';

  @override
  String get reportsTableCount => '到期物品數';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month：$count 件物品';
  }

  @override
  String get reportsBreakdownTitle => '依房間';

  @override
  String get benefitBreakdown => '依房間與分類的價值分布';

  @override
  String get reportsBreakdownByCategory => '依分類';

  @override
  String get reportsNoRoom => '無房間';

  @override
  String reportsBreakdownRest(int count) {
    return '其他 ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return '未計入其他貨幣的 $items';
  }

  @override
  String get reportsBreakdownLocked => '升級 Premium 查看每個房間的價值';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name：$amount，$items';
  }

  @override
  String get reportsExportPdf => '匯出保險用 PDF 報告';

  @override
  String get reportPdfTitle => '保險用保固報告';

  @override
  String reportPdfGenerated(String date) {
    return '產生日期：$date';
  }

  @override
  String reportPdfOwner(String name) {
    return '擁有者：$name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return '物品：$count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return '保固中：$count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return '總價值：$amount';
  }

  @override
  String get reportPdfColumnItem => '物品';

  @override
  String get reportPdfColumnBrandModel => '品牌／型號';

  @override
  String get reportPdfColumnSerial => '序號';

  @override
  String get reportPdfColumnPurchased => '購買日';

  @override
  String get reportPdfColumnPrice => '價格';

  @override
  String get reportPdfColumnStatus => '保固';

  @override
  String get reportPdfAppendix => '附錄：收據';

  @override
  String reportPdfReceiptOf(String name) {
    return '收據：$name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return '有 $count 張圖片無法納入此報告';
  }

  @override
  String get reportPdfFooter => '價格依擁有者所記錄';

  @override
  String reportPdfPage(String page, String total) {
    return '第 $page / $total 頁';
  }

  @override
  String get reportExportTitle => '保險用 PDF 報告';

  @override
  String get reportScopeTitle => '包含內容';

  @override
  String get reportScopeStatus => '狀態';

  @override
  String get reportScopePick => '選擇…';

  @override
  String get reportOptPhotos => '包含物品相片';

  @override
  String get reportOptReceipts => '在附錄中包含收據';

  @override
  String get reportOptMask => '隱藏序號';

  @override
  String get reportOptMaskHint => '僅顯示最後 4 個字元';

  @override
  String get reportOptOwner => '擁有者姓名（選填）';

  @override
  String get reportPreviewTitle => '第 1 頁預覽';

  @override
  String get reportPreviewEmpty => '此範圍內沒有物品';

  @override
  String get reportPreviewFailed => '無法顯示預覽';

  @override
  String get reportExportAction => '匯出並分享';

  @override
  String reportGenerating(int done, int total) {
    return '正在建立 PDF… $done/$total 件物品';
  }

  @override
  String get reportFontJapanese => '日文';

  @override
  String get reportFontKorean => '韓文';

  @override
  String get reportFontChineseSimplified => '簡體中文';

  @override
  String get reportFontChineseTraditional => '繁體中文';

  @override
  String get reportFontNeededTitle => '要下載字型嗎？';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return '此報告需要 $fonts 字型（$size）才能顯示文字。字型只需下載一次，並儲存在這部裝置上。';
  }

  @override
  String get reportFontDownload => '下載';

  @override
  String reportFontDownloading(int percent) {
    return '正在下載字型… $percent%';
  }

  @override
  String get reportFontFailedTitle => '無法下載字型';

  @override
  String get reportFontFailedBody => '你仍可立即匯出，但部分字元可能顯示為方框。';

  @override
  String get reportFontExportAnyway => '仍要匯出';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return '匯出時將下載 $fonts 字型（$size）。';
  }

  @override
  String reportSkippedSnack(int count) {
    return '有 $count 張圖片無法納入報告';
  }

  @override
  String get reportExportFailed => '無法建立 PDF';

  @override
  String get notifChannelWarranty => '保固提醒';

  @override
  String get notifChannelMaintenance => '保養';

  @override
  String get notifChannelCustom => '自訂提醒';

  @override
  String get notifTitleLastDay => '今天是保固最後一天';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '保固剩 $days 天',
      one: '保固剩 1 天',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => '保固即將到期';

  @override
  String notifBodyLastDay(String item) {
    return '$item：請在今天檢查';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item：請檢查，必要時申請保固';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item：保固將於 $date 到期（剩 $days 天）。要在那之前檢查一下嗎？';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count 件物品的保固即將到期';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item：今天';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item：剩 $days 天';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody => '有保固即將到期。開啟 App 查看。';

  @override
  String get notifGroupHiddenBody => '開啟 App 查看。';

  @override
  String get notifActionView => '查看';

  @override
  String get notifActionSnoozeSevenDays => '延後 7 天';

  @override
  String get notifActionSnoozeToLastDay => '延後到最後一天';

  @override
  String get notifActionDone => '完成';

  @override
  String get notifActionMute => '停止提醒';

  @override
  String remSegUpcoming(int count) {
    return '即將到來（$count）';
  }

  @override
  String remSegOverdue(int count) {
    return '已逾期（$count）';
  }

  @override
  String get remSegDone => '已完成';

  @override
  String get remGroupToday => '今天';

  @override
  String get remGroupThisWeek => '本週';

  @override
  String get remGroupThisMonth => '本月';

  @override
  String get remGroupLater => '之後';

  @override
  String remNextDates(String dates) {
    return '之後的提醒：$dates';
  }

  @override
  String remExpiresOn(String date) {
    return '保固到期：$date';
  }

  @override
  String remNextAt(String date, String time) {
    return '下次提醒：$date $time';
  }

  @override
  String remLastAt(String date, String time) {
    return '已提醒：$date $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return '已標記為完成（$milestone）';
  }

  @override
  String get remActionDone => '完成';

  @override
  String get remDoneSnack => '已標示為完成';

  @override
  String get remSnoozedSevenDays => '已延後 7 天';

  @override
  String get remSnoozedToLastDay => '已延後到最後一天';

  @override
  String get remEmptyUpcoming => '尚無即將到來的提醒';

  @override
  String get remEmptyUpcomingBody => '保固提醒和自訂提醒會顯示在這裡。';

  @override
  String get remEmptyOverdue => '沒有逾期的提醒';

  @override
  String get remEmptyOverdueBody => '已逾期但未完成的提醒會顯示在這裡。';

  @override
  String get remEmptyDone => '尚無已完成的提醒';

  @override
  String get remEmptyDoneBody => '你標記為完成的提醒會顯示在這裡。';

  @override
  String remBadgeLabel(int count) {
    return '$count 則提醒需要注意';
  }

  @override
  String get setRemSection => '提醒';

  @override
  String get setRemEnabled => '保固提醒';

  @override
  String get setRemOffsets => '預設提醒天數';

  @override
  String get setRemTime => '提醒時間';

  @override
  String remOffsetsValue(String days) {
    return '提前 $days 天';
  }

  @override
  String get remOffsetsSheetHint => '選擇要在保固結束前多久提醒。';

  @override
  String get remOffsetOnDay => '最後一天當天';

  @override
  String get remOffsetsUseDefault => '使用預設值';

  @override
  String get remOffsetsNeedOne => '請至少選擇一項';

  @override
  String get formRemSection => '提醒';

  @override
  String get formRemSwitch => '提醒我這項保固';

  @override
  String formRemOffsets(String value) {
    return '提前提醒：$value 天';
  }

  @override
  String detailRemRow(int count) {
    return '提醒（即將到來 $count 則）';
  }

  @override
  String get detailRemOff => '保固提醒：已關閉';

  @override
  String get remBannerOff => '通知已關閉';

  @override
  String get remBannerEnable => '開啟';

  @override
  String get primerTitle => '及時收到提醒';

  @override
  String get primerBody => 'Smart Warranty 可以在保固結束前通知您。提醒只會儲存在此裝置上。';

  @override
  String get primerBodyReminder => 'Smart Warranty 可以在提醒到期時通知您。提醒只會儲存在此裝置上。';

  @override
  String get primerAllow => '允許';

  @override
  String get primerLater => '暫時不要';

  @override
  String get notifHiddenCustomBody => '您有一則提醒。開啟 App 查看。';

  @override
  String get remAdd => '新增提醒';

  @override
  String get remDeletedSnack => '已刪除提醒';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
      one: '天',
    );
    return '每 $_temp0重複';
  }

  @override
  String get remFormNewTitle => '新增提醒';

  @override
  String get remFormEditTitle => '編輯提醒';

  @override
  String get remFieldItem => '物品';

  @override
  String get remFieldTitle => '標題';

  @override
  String get remFieldDate => '日期';

  @override
  String get remFieldTime => '時間';

  @override
  String get remFieldRepeat => '重複';

  @override
  String get remRepeatNone => '不重複';

  @override
  String get remRepeatEveryN => '依天數';

  @override
  String get remRepeatDaysField => '提醒間隔天數';

  @override
  String get remErrItem => '請選擇物品';

  @override
  String get remNoItemsTitle => '請先新增物品';

  @override
  String get remNoItemsBody => '提醒屬於某個物品。請先新增物品，再設定提醒。';

  @override
  String get remErrTitle => '請輸入標題';

  @override
  String get remErrTitleLong => '最多 80 個字元';

  @override
  String get remErrDate => '請選擇日期';

  @override
  String get remErrPast => '請選擇今天或之後的日期';

  @override
  String get remErrRepeat => '請輸入 1 至 365 的數字';

  @override
  String get scanReviewTitle => '檢查詳細資料';

  @override
  String get scanDiscardTitle => '要捨棄掃描的資訊嗎？';

  @override
  String get scanReading => '正在讀取收據…';

  @override
  String scanFoundCount(int count) {
    return '找到 $count 項資料';
  }

  @override
  String get scanFromReceipt => '來自收據';

  @override
  String get scanTapToEnter => '—  （點一下輸入）';

  @override
  String scanReceiptSays(String value) {
    return '收據上寫著：$value';
  }

  @override
  String get scanUseValue => '使用';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return '上次你為$name填寫了$duration';
  }

  @override
  String get scanNothingRead => '無法讀取收據上的任何文字。您仍可手動輸入，相片已附加。';

  @override
  String get scanRetake => '重拍';

  @override
  String get scanMoreDetails => '更多詳細資料';

  @override
  String get scanZoomReceipt => '放大收據相片';

  @override
  String get quickAddScanCode => '掃描條碼';

  @override
  String get codeScanTitle => '掃描條碼';

  @override
  String get codeScanHint => '將相機對準條碼或 QR 碼';

  @override
  String get codeManual => '手動輸入代碼';

  @override
  String get codeManualLabel => '代碼';

  @override
  String get codeFlashTooltip => '閃光燈';

  @override
  String get codeCameraError => '無法啟動相機。你仍可手動輸入代碼。';

  @override
  String codeMatchTitle(String name) {
    return '您已儲存過 $name';
  }

  @override
  String get codeUseAsSerial => '要用作序號嗎？';

  @override
  String codeUseAsSerialBody(String serial) {
    return '此代碼看起來像序號：$serial';
  }

  @override
  String get codeNotSerial => '不要';

  @override
  String get codePrimerBody => '要允許存取相機以掃描條碼嗎？任何資料都不會離開您的裝置。';

  @override
  String get codeDeniedBody => '尚未取得相機權限，因此無法掃描條碼。';

  @override
  String get codeBlockedBody => '相機權限已關閉。請在系統設定中開啟以掃描條碼。';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => '為您的家用物品提供全面保障';

  @override
  String get benefitItems => '不限數量的物品';

  @override
  String get benefitPdf => '保險用 PDF 報告';

  @override
  String get benefitBackup => '備份含相片與收據';

  @override
  String get benefitAppLock => 'App 鎖定';

  @override
  String get benefitOcr => '不限次數的收據掃描';

  @override
  String get benefitAttachments => '每件物品不限檔案數量';

  @override
  String get benefitCsv => 'CSV 匯出';

  @override
  String get planYearly => '年方案';

  @override
  String get planMonthly => '月方案';

  @override
  String get planLifetime => '終身';

  @override
  String pricePerYear(String price) {
    return '$price／年';
  }

  @override
  String pricePerMonth(String price) {
    return '$price／月';
  }

  @override
  String paywallSave(int percent) {
    return '省 $percent%';
  }

  @override
  String paywallTrialDays(int days) {
    return '$days 天免費試用';
  }

  @override
  String get paywallTrialGeneric => '免費試用';

  @override
  String paywallCtaTrialDays(int days) {
    return '免費試用 $days 天';
  }

  @override
  String get paywallCtaTrial => '免費試用';

  @override
  String get paywallCtaBuy => '購買';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return '$days 天試用結束後，將以 $price 自動續訂，直到你取消。可隨時在 Google Play 取消。';
  }

  @override
  String paywallTrialTerms(String price) {
    return '免費試用結束後，將以 $price 自動續訂，直到你取消。可隨時在 Google Play 取消。';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price。自動續訂，直到你取消。可隨時在 Google Play 取消。';
  }

  @override
  String get paywallLifetimeTerms => '一次付款，不會自動續訂。';

  @override
  String get paywallClose => '關閉';

  @override
  String get paywallRestore => '還原購買項目';

  @override
  String get paywallTerms => '服務條款';

  @override
  String get paywallPrivacy => '隱私權';

  @override
  String get paywallOfferingError => '無法載入方案。';

  @override
  String get paywallBuying => '正在處理您的購買';

  @override
  String get paywallPending => '您的購買處理中。完成後即會啟用 Premium。';

  @override
  String get paywallFailed => '購買未成功。請稍後再試。';

  @override
  String get paywallWelcomeTitle => '歡迎使用 Premium';

  @override
  String get paywallContinue => '繼續';

  @override
  String get restoreDone => '已還原 Premium。';

  @override
  String get restoreNone => '找不到可還原的購買項目。';

  @override
  String get restoreFailed => '還原失敗。您的資料未被變更。';

  @override
  String get purchaseRestoreFailed => '無法還原購買項目。請檢查網路連線後再試一次。';

  @override
  String get restoreBackupAction => '還原備份';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => '查看 Premium';

  @override
  String itemsLimitTitle(int limit) {
    return '您已使用 $limit/$limit 件免費物品額度';
  }

  @override
  String get itemsLimitBody => '升級 Premium 即可新增不限數量的物品。現有的物品不會受影響。';

  @override
  String get settingsSecuritySection => '安全性';

  @override
  String get lockSettingTitle => 'App 鎖定';

  @override
  String get lockAutoLockTitle => '鎖定時間';

  @override
  String get lockTimeoutImmediate => '立即';

  @override
  String get lockTimeout1m => '1 分鐘';

  @override
  String get lockTimeout5m => '5 分鐘';

  @override
  String get lockScreenTitle => 'Smart Warranty 已鎖定';

  @override
  String get lockScreenBody => '使用指紋、臉部或螢幕鎖定開啟。內容不會顯示在最近使用的應用程式畫面中。';

  @override
  String get lockUnlock => '解鎖';

  @override
  String get lockAuthReasonUnlock => '解鎖 Smart Warranty';

  @override
  String get lockAuthReasonEnable => '請確認以開啟 App 鎖定';

  @override
  String get lockAuthReasonDisable => '請確認以關閉 App 鎖定';

  @override
  String get lockEnableTitle => '開啟 App 鎖定';

  @override
  String get lockEnableBody =>
      'App 鎖定開啟時，通知不會顯示物品名稱。App 鎖定只能防止他人開啟 App，不會增加額外的加密。';

  @override
  String get lockEnableConfirm => '開啟';

  @override
  String get lockNoScreenLockTitle => '請先設定螢幕鎖定';

  @override
  String get lockNoScreenLockBody => 'App 鎖定會使用手機的螢幕鎖定。請先在系統設定中設定，再重試一次。';

  @override
  String get lockOpenSecuritySettings => '開啟安全性設定';

  @override
  String get lockTurnedOffTitle => 'App 鎖定已關閉';

  @override
  String get lockTurnedOffBody =>
      '手機已沒有螢幕鎖定，因此 App 鎖定已關閉。請設定螢幕鎖定，然後在設定中重新開啟 App 鎖定。';

  @override
  String get settingsUpgradeShort => '升級';

  @override
  String get settingsManageShort => '管理';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '已使用 $used/$limit 件免費額度';
  }

  @override
  String get backupLastToday => '今天';

  @override
  String backupLastDaysAgo(int count) {
    return '$count 天前';
  }

  @override
  String get backupLastNever => '從未';

  @override
  String get settingsPremiumActive => 'Premium 已啟用';

  @override
  String get settingsPremiumLifetime => '終身';

  @override
  String settingsPremiumUntil(String date) {
    return '有效期限至 $date';
  }

  @override
  String get settingsAppearanceSection => '外觀';

  @override
  String get settingsThemeTitle => '主題';

  @override
  String get themeSystem => '跟隨系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get settingsComfortTitle => '舒適檢視';

  @override
  String get settingsComfortHint => '更大的文字與按鈕、圖示下方加註標籤、更簡潔的卡片。';

  @override
  String get settingsDynamicColorTitle => '動態色彩';

  @override
  String get settingsDynamicColorHint =>
      '使用系統強調色。需要 Android 12 或更新版本。保固狀態的顏色維持不變。';

  @override
  String get comfortPreviewItemName => '洗衣機';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => '洗衣間';

  @override
  String get onboardingSkip => '略過';

  @override
  String get onboardingContinue => '繼續';

  @override
  String get onboardingStart => '開始使用';

  @override
  String get onboardingStep1Title => '所有收據，集中一處';

  @override
  String get onboardingStep1Body => '拍下收據與保固卡，2 秒內就能再次找到';

  @override
  String get onboardingStep2Title => '不再錯過保固期限';

  @override
  String get onboardingStep2Body => '到期前 30 天、7 天以及到期當天提醒您';

  @override
  String get onboardingStep3Title => '資料只留在您的手機';

  @override
  String get onboardingStep3Body => '無需帳號。收據、序號與備註皆已加密，且只會儲存在這支手機上';

  @override
  String onboardingPageOf(int current, int total) {
    return '第 $current 步，共 $total 步';
  }

  @override
  String get quickSetupTitle => '快速設定';

  @override
  String get quickSetupSubtitle => '選擇貨幣和顯示樣式。';

  @override
  String get quickSetupCurrencyHint => '用於新物品和總額。已依你的語言選擇。';

  @override
  String get onboardingStep1Note => '無需帳號 · 資料只儲存在你的手機上';

  @override
  String get onboardingStep2Note => '你可以隨時在設定中更改提醒時間';

  @override
  String get onboardingStep3Note => '用指紋或臉部鎖定應用程式';

  @override
  String get quickSetupBadge => '最後一步';

  @override
  String get quickSetupNote => '你可以稍後在設定中更改';

  @override
  String get quickSetupPreview => '預覽';

  @override
  String get settingsCurrencyTitle => '幣別';

  @override
  String get currencyPickerTitle => '選擇幣別';

  @override
  String get currencySearchHint => '依幣別代碼搜尋';

  @override
  String get settingsBackupSection => '備份與轉移';

  @override
  String get settingsOrganizeSection => '整理';

  @override
  String get settingsBackupSub => '將你的物品儲存到檔案';

  @override
  String get settingsRestoreSub => '從備份中找回物品';

  @override
  String get settingsImportSub => '從試算表新增物品';

  @override
  String get settingsExportSub => '將物品清單儲存為試算表';

  @override
  String get backupTitle => '備份';

  @override
  String get restoreTitle => '還原';

  @override
  String get backupStepContent => '內容';

  @override
  String get backupStepPassword => '密碼';

  @override
  String get backupStepSave => '儲存';

  @override
  String backupFreeWarning(int files) {
    return '此備份不會包含 $files 張相片與收據。收據是申請保固時的憑證。Premium 可備份所有內容。';
  }

  @override
  String get backupThumbsOnly => '僅保留縮圖';

  @override
  String get backupTooLarge => '此備份超過 2 GB。請只保留縮圖以縮小檔案。';

  @override
  String get backupTooLargeThumbs => '由於收據和文件保留原檔，此備份仍超過 2 GB。';

  @override
  String get backupContinue => '繼續';

  @override
  String get backupPasswordLabel => '密碼';

  @override
  String get backupPasswordConfirm => '確認密碼';

  @override
  String get backupPasswordShow => '顯示密碼';

  @override
  String get backupPasswordHide => '隱藏密碼';

  @override
  String get backupPasswordHelp => '至少 8 個字元';

  @override
  String get backupPasswordTooShort => '請至少使用 8 個字元';

  @override
  String get backupPasswordMismatch => '密碼不一致';

  @override
  String get backupStrengthWeak => '弱';

  @override
  String get backupStrengthFair => '普通';

  @override
  String get backupStrengthStrong => '強';

  @override
  String get backupPasswordWarning => 'Smart Warranty 無法找回此密碼。請妥善保管。';

  @override
  String get backupPasswordSaved => '我已將密碼存放在安全的地方';

  @override
  String get backupNotEstimated => '未估算';

  @override
  String get backupMissingLength => '請輸入至少 8 個字元的密碼。';

  @override
  String get backupMissingConfirm => '請再次輸入相同的密碼。';

  @override
  String get backupMissingTick => '保存好密碼後，請勾選確認方塊。';

  @override
  String get backupSaving => '正在建立備份…';

  @override
  String backupProgress(int done, int total) {
    return '$done／$total';
  }

  @override
  String get backupPicking => '請選擇檔案的儲存位置';

  @override
  String get backupNotSavedTitle => '尚未儲存';

  @override
  String get backupNotSavedBody => '備份已準備好，但您尚未選擇儲存位置。';

  @override
  String get backupChooseLocation => '選擇位置';

  @override
  String get backupLeave => '離開';

  @override
  String backupDoneTitle(int items) {
    return '已備份 $items 件物品';
  }

  @override
  String get backupDoneTip => '請將檔案存放在這支手機以外的地方，例如 Google 雲端硬碟或電腦。即使手機遺失，也能還原。';

  @override
  String backupDoneSkippedFields(int count) {
    return '有 $count 個欄位無法讀取，已留空';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    return '有 $count 個檔案無法讀取，未包含在備份中';
  }

  @override
  String get backupDone => '完成';

  @override
  String get backupFailedStorage => '可用空間不足，無法備份。';

  @override
  String get backupFailedGeneric => '無法建立備份。';

  @override
  String get backupTryAgain => '再試一次';

  @override
  String get backupStopTitle => '要停止備份嗎？';

  @override
  String get backupStopBody => '未完成的檔案將被刪除。';

  @override
  String get backupStopConfirm => '停止';

  @override
  String get backupKeepGoing => '繼續備份';

  @override
  String get backupContentHeading => '將備份哪些內容？';

  @override
  String get backupStatItems => '件物品';

  @override
  String get backupStatFiles => '相片與文件';

  @override
  String backupLastAt(String when) {
    return '上次備份：$when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return '檔案更小，約 $size。收據保留原檔。';
  }

  @override
  String get backupEncryptedNote => '備份檔案會使用您在下一步設定的密碼加密。';

  @override
  String get backupPasswordHeading => '為備份設定密碼';

  @override
  String get backupBack => '返回';

  @override
  String get backupDoneBody => '相片與收據都在檔案中，並已使用您的密碼加密。';

  @override
  String get backupDoneBodyNoFiles => '此檔案不含相片與收據，已使用您的密碼加密。';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items 件物品 · $files 個檔案 · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items 件物品 · $size';
  }

  @override
  String get restoreChoosePrompt => '請選擇要還原的備份檔案（.swbackup）。';

  @override
  String get restoreChooseFile => '選擇檔案';

  @override
  String restorePasswordPrompt(String name) {
    return '請輸入 $name 的密碼';
  }

  @override
  String get restoreOpen => '開啟';

  @override
  String get restoreWrongPassword => '密碼錯誤';

  @override
  String get restoreErrCorrupted => '備份檔案已損毀或不完整。這支手機上的資料未被變更。';

  @override
  String get restoreErrNotBackup => '這不是 Smart Warranty 的備份。';

  @override
  String get restoreErrNewer => '此備份由較新版本的 App 建立。請更新 App 後再試一次。';

  @override
  String get restoreNoFiles => '此備份不含相片或收據。';

  @override
  String get restoreThumbsOnly => '此備份中的部分照片僅為縮圖。';

  @override
  String get restoreUpdateExisting => '若備份較新，更新我已有的物品';

  @override
  String get restoreAction => '還原';

  @override
  String get restoring => '正在還原…';

  @override
  String get restoreKeepOpenNote => '請在還原完成前保持應用程式開啟。';

  @override
  String restoreDoneTitle(int added) {
    return '已還原 $added 件物品';
  }

  @override
  String restoreDoneSkipped(int count) {
    return '已略過 $count 件已存在的物品';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '已更新 $count 件物品';
  }

  @override
  String restoreDoneFiles(int count) {
    return '有 $count 個檔案無法還原';
  }

  @override
  String restoreDamaged(int count) {
    return '有 $count 筆損壞的記錄無法還原';
  }

  @override
  String get restoreFailedStorage => '可用空間不足，無法還原。請先釋出這支手機上的空間，然後重試。您的資料未被變更。';

  @override
  String get restoreRetryNote => '上次還原沒有完成。您的資料未被變更。輸入密碼即可重試。';

  @override
  String get restoreChooseOther => '選擇其他檔案';

  @override
  String get backupBannerTitle => '備份您的物品';

  @override
  String get backupBannerBody => '已超過 30 天。請儲存一份備份，以免手機遺失時連收據也一併消失。';

  @override
  String get backupBannerAction => '備份';

  @override
  String get backupBannerDismiss => '關閉';

  @override
  String get csvImportTitle => '匯入 CSV';

  @override
  String get csvExportTitle => '匯出 CSV';

  @override
  String get csvPickPrompt => '請選擇 CSV 檔案。系統會自動對應欄位，您可在下一步調整。';

  @override
  String get csvPickAction => '選擇檔案';

  @override
  String get csvErrTooLarge => '檔案超過 5 MB。';

  @override
  String get csvErrUnreadable => '無法讀取此檔案。';

  @override
  String get csvErrEmpty => '檔案中沒有資料列。';

  @override
  String csvFileSummary(int rows, int columns) {
    return '$rows 列 · $columns 欄';
  }

  @override
  String get csvAutoDetected => '已自動辨識';

  @override
  String get csvMapTitle => '將欄位對應到 Smart Warranty 的欄位';

  @override
  String get csvMapSkip => '略過';

  @override
  String get csvMapUnrecognized => '無法辨識';

  @override
  String get csvMapFileColumn => '檔案中的欄';

  @override
  String get csvMapNameRequired => '請將某一欄對應到「名稱」才能繼續';

  @override
  String get csvPreviewTitle => '預覽第一列';

  @override
  String csvPreviewRow(int row) {
    return '第 $row 列';
  }

  @override
  String csvImportRows(int count) {
    return '匯入 $count 列';
  }

  @override
  String get csvImportFailed => '無法匯入。未新增任何資料。';

  @override
  String csvOverLimitTitle(int count) {
    return '還有 $count 件物品需要 Premium';
  }

  @override
  String get csvOverLimitBody => '免費方案最多可存放 25 件物品。升級即可新增其餘物品。';

  @override
  String get csvViewErrors => '查看錯誤列';

  @override
  String get csvErrorsTitle => '有錯誤的列';

  @override
  String csvErrorRow(int row, String reasons) {
    return '第 $row 列：$reasons';
  }

  @override
  String get csvShareErrors => '分享';

  @override
  String get csvDone => '完成';

  @override
  String get csvRowDateInvalid => '日期無效';

  @override
  String get csvRowPriceUnreadable => '無法讀取價格';

  @override
  String get csvRowMonthsUnreadable => '無法讀取保固月數';

  @override
  String get csvRowCategoryTooLong => '分類名稱過長';

  @override
  String get csvRowRoomTooLong => '房間名稱過長';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => '名稱';

  @override
  String get csvFieldCategory => '分類';

  @override
  String get csvFieldRoom => '房間';

  @override
  String get csvFieldBrand => '品牌';

  @override
  String get csvFieldModel => '型號';

  @override
  String get csvFieldSerial => '序號';

  @override
  String get csvFieldBarcode => '條碼';

  @override
  String get csvFieldPurchaseDate => '購買日期';

  @override
  String get csvFieldPrice => '價格';

  @override
  String get csvFieldCurrency => '幣別';

  @override
  String get csvFieldRetailer => '購買商家';

  @override
  String get csvFieldInvoiceNo => '發票號碼';

  @override
  String get csvFieldWarrantyMonths => '保固月數';

  @override
  String get csvFieldWarrantyEnd => '保固到期';

  @override
  String get csvFieldStatus => '狀態';

  @override
  String get csvFieldNotes => '備註';

  @override
  String get csvExportDelimiter => '分隔符號';

  @override
  String get csvDelimComma => '逗號（,）';

  @override
  String get csvDelimSemicolon => '分號（;）';

  @override
  String get csvExportHint => '如果您的試算表把所有內容都開在同一欄，請改用分號。';

  @override
  String get csvExportAction => '匯出';

  @override
  String get csvExportFailed => '無法匯出檔案。';

  @override
  String get settingsVersionTitle => '版本';

  @override
  String get diagnosticsTitle => '診斷';

  @override
  String get diagnosticsScheduled => '已排程的提醒';

  @override
  String get diagnosticsSchedulerError => '最近一次排程錯誤';

  @override
  String get diagnosticsAppError => '最近一次 App 錯誤';

  @override
  String get diagnosticsNone => '無';

  @override
  String get diagnosticsDataSize => '資料大小';

  @override
  String get galleryTitle => '設計圖庫';

  @override
  String get galleryItemFridge => '冰箱';

  @override
  String get galleryItemWasher => '洗衣機';

  @override
  String get galleryItemMicrowave => '微波爐';

  @override
  String get galleryItemFan => '立扇';

  @override
  String get galleryRoom => '廚房';

  @override
  String get galleryPaywallTitle => '上限 25 件物品';

  @override
  String get galleryPaywallBody => '升級即可新增不限數量的物品。';

  @override
  String get galleryButtonSave => '儲存';

  @override
  String get galleryButtonTonal => '色調';

  @override
  String get galleryButtonCancel => '取消';

  @override
  String get galleryButtonText => '文字';

  @override
  String get galleryEmptyTitle => '尚無物品';

  @override
  String get galleryEmptyBody => '新增第一件物品以追蹤其保固。';

  @override
  String get galleryEmptyAction => '新增物品';

  @override
  String get settingsSupportSection => '支援';

  @override
  String get feedbackTitle => '傳送意見回饋';

  @override
  String get feedbackSubtitle => '附上您的裝置資訊寄電子郵件給我們';

  @override
  String get feedbackPreviewTitle => '電子郵件預覽';

  @override
  String get feedbackPreviewNote => '您的郵件只會包含這些資訊，絕不會包含您的物品。';

  @override
  String feedbackDevice(String value) {
    return '裝置：$value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android：$value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'App 版本：$value';
  }

  @override
  String feedbackLocale(String value) {
    return '語言：$value';
  }

  @override
  String get feedbackSend => '傳送';

  @override
  String get feedbackSubject => 'Smart Warranty 意見回饋';

  @override
  String feedbackNoMail(String email) {
    return '找不到電子郵件 App。已複製地址：$email';
  }

  @override
  String get rateTitle => '為 App 評分';

  @override
  String get shareTitle => '推薦給朋友';

  @override
  String shareText(String url) {
    return '我用 Smart Warranty 管理保固。它重視隱私，也能離線使用：$url';
  }

  @override
  String get settingsLegalSection => '法律資訊';

  @override
  String get privacyPolicyTitle => '隱私權政策';

  @override
  String get termsTitle => '服務條款';

  @override
  String get licensesTitle => '開放原始碼授權';

  @override
  String get settingsDangerSection => '危險區域';

  @override
  String get wipeTitle => '刪除所有資料';

  @override
  String get wipeSubtitle => '清除此裝置上的所有物品、檔案與設定';

  @override
  String get wipeDialogTitle => '要刪除所有資料嗎？';

  @override
  String get wipeDialogBody =>
      '此裝置上的所有物品、相片、文件、提醒與設定都會被清除，且無法復原。您已匯出的備份（.swbackup）與 CSV 檔案會保留在您儲存的位置。您的 Premium 方案屬於您的 Google Play 帳戶，不受影響。';

  @override
  String get wipeConfirmWord => '刪除';

  @override
  String wipeTypePrompt(String word) {
    return '請輸入「$word」以確認';
  }

  @override
  String get wipeConfirmButton => '全部刪除';

  @override
  String get wipeRunning => '正在刪除…';

  @override
  String get wipeFailed => '無法清除所有資料。請再試一次。';

  @override
  String get wipeRetry => '再試一次';

  @override
  String get actionRetry => '再試一次';

  @override
  String get actionGoBack => '返回';

  @override
  String get unreadableTitle => '加密金鑰已遺失';

  @override
  String get unreadableBody => '序號、發票號碼、備註和附件已無法讀取。其他內容都可以保留。';

  @override
  String get unreadableAction => '重設金鑰';

  @override
  String get keyResetDialogTitle => '要重設加密金鑰嗎？';

  @override
  String get keyResetDialogLost => '將刪除：序號、發票號碼、備註、附件和草稿。';

  @override
  String get keyResetDialogKept => '將保留：名稱、品牌、型號、購買日期、價格、保固日期、提醒、分類和房間。';

  @override
  String get keyResetFailed => '無法重設金鑰。請再試一次。';

  @override
  String get keyResetBannerTitle => '加密金鑰已重設';

  @override
  String get keyResetBannerBody => '如果你有備份，請還原備份以找回序號、備註和附件。';

  @override
  String restoreDoneRepaired(int count) {
    return '$count 個物品已找回序號、備註和檔案';
  }

  @override
  String get dbUnavailableTitle => '無法開啟你的資料';

  @override
  String get dbUnavailableBody => '你的資料仍在這支手機上，但應用程式無法開啟。請重新啟動應用程式後再試一次。';

  @override
  String get dbUnavailableAction => '重新啟動應用程式';

  @override
  String get keystoreStuckBody =>
      '應用程式仍無法讀取加密金鑰。請重新啟動手機後再試一次。如果仍然無效，可以重設金鑰：序號、備註和附件將被刪除，其他內容都會保留。';

  @override
  String get dbMigrationFailedBody =>
      '此次更新無法開啟你的資料。你的資料仍安全地保存在這支手機上。修正版本推出後請再次更新應用程式。';

  @override
  String dbCorruptBody(String date) {
    return '你的資料檔已損毀。手機上仍有一份 $date 的副本，是在上次更新前建立的。';
  }

  @override
  String get dbSnapshotRestoreAction => '還原先前的副本';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return '要還原 $date 的副本嗎？';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return '$date 之後新增的物品和檔案將會遺失。之後應用程式會重新啟動。';
  }

  @override
  String get dbSnapshotRestoreConfirm => '還原並重新啟動';

  @override
  String get dbCorruptNoCopyBody =>
      '你的資料檔案已損毀，無法開啟。檔案仍保留在這支手機上。如果你有備份檔案，可以從備份還原。';

  @override
  String get dbBackupRestoreAction => '從備份還原';

  @override
  String get dbBackupRestoreTitle => '要從備份還原嗎？';

  @override
  String get dbBackupRestoreBody =>
      '損毀的資料會另外保存，不會刪除。應用程式將以空白資料重新啟動並開啟還原頁面，只能找回備份中包含的內容。請準備好 .swbackup 檔案及其密碼。語言、外觀和應用程式鎖定等設定需要重新設定。如果離開還原頁面，你將從空白資料開始。';

  @override
  String get dbBackupRestoreConfirm => '繼續並重新啟動';

  @override
  String get settingsLanguageTitle => '語言';

  @override
  String get settingsLanguageSystem => '跟隨系統';

  @override
  String get supportTitle => '品牌售後服務';

  @override
  String get supportCall => '撥打保固電話';

  @override
  String supportCallNumber(String phone) {
    return '撥打 $phone';
  }

  @override
  String get supportWebsite => '網站';

  @override
  String get supportEmailAction => '傳送電子郵件';

  @override
  String supportVerifiedOn(String date) {
    return '已於 $date 核實';
  }

  @override
  String supportSource(String date) {
    return 'Smart Warranty 售後服務目錄，更新於 $date';
  }

  @override
  String get supportStale => '無法取得新版本，正在顯示已儲存的資料。';

  @override
  String get supportNeedsBrand => '此物品尚未填寫品牌。';

  @override
  String supportNoBrand(String brand) {
    return '尚無 $brand 的售後服務資訊。';
  }

  @override
  String get supportNotPublished => '尚無此國家/地區的售後服務目錄。';

  @override
  String get supportOffline => '無法載入售後服務目錄。請檢查網路連線後再試一次。';

  @override
  String get supportCountry => '國家/地區';

  @override
  String get supportCountryNeeded => '選擇你所在的國家/地區以查看品牌售後服務。';

  @override
  String supportCountryChange(String country) {
    return '$country · 變更';
  }

  @override
  String get supportEditBrand => '編輯品牌';

  @override
  String get supportCountrySearch => '搜尋國家/地區';

  @override
  String get supportChooseCountry => '選擇國家/地區';

  @override
  String get restoreStepFile => '檔案';

  @override
  String get restoreStepReview => '檢查';

  @override
  String get restorePreviewNew => '新物品';

  @override
  String get restorePreviewExisting => '已有';

  @override
  String get restorePreviewMissing => '遺失或損壞的檔案';

  @override
  String get restorePreviewKept => '維持不變';

  @override
  String get restorePreviewUpdated => '若備份較新則更新';

  @override
  String get csvResultToAdd => '待新增';

  @override
  String get csvDiscardTitle => '要捨棄未儲存的資料嗎？';

  @override
  String get csvResultAdded => '已新增';

  @override
  String get csvResultDuplicates => '重複';

  @override
  String get csvResultErrors => '錯誤';

  @override
  String get csvExporting => '匯出中…';

  @override
  String get paywallLoading => '方案載入中…';

  @override
  String get lockTimeoutNeedsLock => '開啟 App 鎖定後才能設定此時間';

  @override
  String get reportsEmptyTitle => '尚無報告資料';

  @override
  String get reportsEmptyBody => '新增物品與價格，即可查看總價值與保固到期時間。';

  @override
  String get csvPickHint => '名稱欄為必填。儲存前會先顯示預覽。';

  @override
  String get wizardStepBasic => '基本資料';

  @override
  String get wizardNext => '下一步';

  @override
  String get wizardBasicHint => '有名稱和保固期就可以儲存。';

  @override
  String get wizardAttachHint => '有收據照片，申請保固更方便。';

  @override
  String get wizardOptionalHint => '選填，可以稍後再填。';

  @override
  String get detailSectionEmpty => '尚無資訊';

  @override
  String get detailSectionAdd => '新增';

  @override
  String get codeOpenExisting => '開啟已有物品';

  @override
  String get codeKeepCode => '仍使用此代碼';

  @override
  String get noWarrantyTitle => '尚未填寫保固期限';

  @override
  String get noWarrantyBody => '應用程式不會就此物品提醒您。';

  @override
  String get noWarrantySave => '仍要儲存';

  @override
  String get fieldResponsible => '負責人';

  @override
  String get noResponsible => '未指定負責人';

  @override
  String get householdTitle => '家庭成員';

  @override
  String get householdLocalNote => '僅儲存在本機，不會同步。';

  @override
  String get householdEmpty => '還沒有成員';

  @override
  String get householdEmptyBody => '新增家庭成員，即可指定每件物品由誰負責。';

  @override
  String get householdAdd => '新增成員';

  @override
  String get newMemberTitle => '新增成員';

  @override
  String get editMemberTitle => '編輯成員';

  @override
  String get memberRoleLabel => '角色（選填）';

  @override
  String get errRoleTooLong => '角色最多 40 個字元';

  @override
  String get csvRowMemberTooLong => '負責人姓名過長';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品將不再有負責人。',
      zero: '沒有物品受影響。',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => '新增延長保固';

  @override
  String get coverageAddReturn => '新增退貨期限';

  @override
  String get coverageKindExtended => '延長保固';

  @override
  String get coverageKindReturn => '退貨期限';

  @override
  String get coverageNameLabel => '名稱（選填）';

  @override
  String get coverageStartLabel => '開始日期';

  @override
  String get coverageEndLabel => '結束日期';

  @override
  String get coverageReturnEndLabel => '退貨截止日期';

  @override
  String get coverageProviderLabel => '提供者（選填）';

  @override
  String get coverageCostLabel => '費用（選填）';

  @override
  String coverageDaysChip(int count) {
    return '$count 天';
  }

  @override
  String coverageMonthsChip(int count) {
    return '$count 個月';
  }

  @override
  String coverageUntil(String date) {
    return '至 $date';
  }

  @override
  String get coverageStateActive => '有效';

  @override
  String get coverageStateEnded => '已結束';

  @override
  String get coverageStateUpcoming => '尚未開始';

  @override
  String get errCoverageEndRequired => '請選擇結束日期';

  @override
  String get errCoverageEndBeforeStart => '結束日期早於開始日期';

  @override
  String errTooManyCoverages(int max) {
    return '每件物品最多 $max 項保障';
  }

  @override
  String get errReturnWindowDuplicate => '此物品已有退貨期限';

  @override
  String get detailSectionCoverage => '其他保障';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '還剩 $days 天可退貨',
      zero: '今天是退貨最後一天',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item 可在 $date 前退貨。';
  }

  @override
  String get notifHiddenReturnBody => '有退貨期限即將到期。開啟 App 查看。';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => '分享的檔案';

  @override
  String sharedCount(int count) {
    return '檔案數：$count';
  }

  @override
  String sharedLeftOut(int count) {
    return '已略過的檔案：$count。';
  }

  @override
  String get sharedLimits => '每次最多 10 個圖片或 PDF，每個不超過 25 MB。';

  @override
  String get sharedCreate => '新增物品';

  @override
  String get sharedAttach => '附加到現有物品';

  @override
  String get sharedPickItem => '選擇物品';

  @override
  String get sharedAttachAction => '附加';

  @override
  String get sharedWaiting => '分享的檔案正在等候，完成目前操作後會顯示。';

  @override
  String sharedAttached(String name, int count) {
    return '已附加到「$name」的檔案：$count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return '已附加檔案：$saved/$total';
  }

  @override
  String get sweepTitle => '依房間新增';

  @override
  String get sweepHint => '在家裡走一圈，逐件拍下物品';

  @override
  String get sweepPickRoom => '您在哪個房間？';

  @override
  String get sweepNext => '下一件';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已新增 $count 件物品',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品還沒有保固。補充後可在到期前收到提醒。',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => '返回首頁';

  @override
  String get sweepAnotherRoom => '新增其他房間';

  @override
  String get sameReceiptTitle => '新增同一收據的物品';

  @override
  String sameReceiptPriceOf(String name) {
    return '$name的價格';
  }

  @override
  String get sameReceiptPriceHint => '這可能是收據總額。請改為該物品單獨的價格。';

  @override
  String get scanLabelAction => '掃描裝置標籤';

  @override
  String get readAgainAction => '重新讀取';

  @override
  String get readSheetTitle => '辨識到的資訊';

  @override
  String get readCheckHint => '請將每個代碼與原件核對：0 和 O、1 和 I 很容易混淆。';

  @override
  String readCurrentValue(String value) {
    return '已儲存：$value';
  }

  @override
  String get readReceiptTotal => '收據總額';

  @override
  String get readApply => '套用';

  @override
  String get readNothing => '無法讀取任何資訊。清晰的近距離照片效果最好。';

  @override
  String get readNothingNew => '沒有新內容：這些資訊已儲存。';

  @override
  String get missingLabel => '缺少';

  @override
  String get missingWarranty => '無保固';

  @override
  String get missingReceipt => '無收據';

  @override
  String get missingPhoto => '無照片';

  @override
  String get missingSerial => '無序號';

  @override
  String healthScore(int percent) {
    return '資料完整度 $percent%';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品缺少保固',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品缺少收據',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品缺少照片',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => '本月摘要';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項保固將在未來 $days 天內到期',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件物品資料不完整',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => '已超過 30 天未備份';

  @override
  String get setDigest => '每月摘要';

  @override
  String get setDigestHint => '每月 1 日傳送，沒有內容時略過';

  @override
  String get checkupTitle => '保固到期前檢查';

  @override
  String get checkupOk => '正常';

  @override
  String get checkupProblem => '有問題';

  @override
  String get checkupAllGood => '一切正常';

  @override
  String get checkupHint => '回答所有項目後即可完成。';

  @override
  String get checkupClaim => '申請保固';

  @override
  String get checkupContactSeller => '請聯絡購買的商店，並帶上您還保留的購買憑證。';

  @override
  String get checkupDisclaimer => '這些建議供您自行檢查，不能取代專業技師或原廠的保固條款。請勿拆開裝置。';

  @override
  String get checkupAllGoodSnack => '一切看起來正常';

  @override
  String get notifActionCheck => '檢查';

  @override
  String get checkScreen => '螢幕沒有壞點、線條或色斑';

  @override
  String get checkTvSpeakers => '喇叭聲音清晰，沒有雜音';

  @override
  String get checkTvPorts => 'HDMI 和 USB 連接埠能辨識裝置';

  @override
  String get checkTvWifi => 'Wi-Fi 連線穩定';

  @override
  String get checkTvRemote => '遙控器和按鍵正常';

  @override
  String get checkTouch => '螢幕各個角落觸控靈敏';

  @override
  String get checkBattery => '電池沒有耗電過快或膨脹';

  @override
  String get checkCharging => '充電穩定';

  @override
  String get checkSoundAndCamera => '喇叭、麥克風和相機正常';

  @override
  String get checkKeyboard => '鍵盤和觸控板正常';

  @override
  String get checkLaptopPorts => '充電和所有連接埠正常';

  @override
  String get checkLaptopHeat => '風扇安靜，沒有過熱';

  @override
  String get checkCooling => '冷房快速且均勻';

  @override
  String get checkDripping => '室內機不滴水';

  @override
  String get checkNoise => '沒有異常噪音或震動';

  @override
  String get checkSmell => '沒有異味';

  @override
  String get checkAcRemote => '遙控器和所有模式正常';

  @override
  String get checkWashCycle => '洗滌、清洗和脫水能完整結束';

  @override
  String get checkWaterLeak => '沒有漏水';

  @override
  String get checkDoorSeal => '門和密封條關閉緊密';

  @override
  String get checkControls => '按鍵和控制面板正常';

  @override
  String get checkFridgeCold => '冷藏室和冷凍室溫度夠低';

  @override
  String get checkFrost => '沒有異常積水或結霜';

  @override
  String get checkLightAndPanel => '照明和控制面板正常';

  @override
  String get checkLikeNew => '使用起來和新買時一樣';

  @override
  String get checkDamage => '沒有裂開、鬆動或變形';

  @override
  String get checkMovingParts => '按鍵、鎖和活動零件正常';

  @override
  String get checkUnusualSigns => '沒有異常噪音、氣味或發熱';

  @override
  String get checkAccessories => '隨附配件仍可使用';

  @override
  String get claimTitle => '東西壞了？';

  @override
  String claimRow(String status) {
    return '保固申請：$status';
  }

  @override
  String get claimStatusDraft => '未送出';

  @override
  String get claimStatusSubmitted => '已送出';

  @override
  String get claimStatusResolved => '已完成';

  @override
  String get claimStatusRejected => '被拒絕';

  @override
  String get claimCoverTitle => '還在保固期內嗎？';

  @override
  String get claimCoverOwn => '在本身保固範圍內';

  @override
  String claimReturnOpen(String date) {
    return '$date前仍可退貨';
  }

  @override
  String get claimPapersTitle => '文件';

  @override
  String get claimPaperHave => '已有';

  @override
  String get claimPaperMissing => '缺少';

  @override
  String get claimContactTitle => '聯絡方式';

  @override
  String claimContactSeller(String retailer) {
    return '購於$retailer';
  }

  @override
  String get claimFaultTitle => '故障描述';

  @override
  String get claimFaultHint => '描述故障以及何時發生';

  @override
  String claimFaultPhotos(int count, int max) {
    return '故障照片（$count/$max）';
  }

  @override
  String get claimAddPhoto => '新增照片';

  @override
  String get kindFaultPhoto => '故障照片';

  @override
  String get claimRecordTitle => '記錄申請';

  @override
  String get claimFieldStatus => '狀態';

  @override
  String get claimFieldDate => '送出日期';

  @override
  String get claimFieldReference => '案件編號';

  @override
  String get claimFollowUp => '提醒我追蹤';

  @override
  String get claimFollowUpDate => '提醒日期';

  @override
  String get claimFollowUpTitle => '追蹤保固申請';

  @override
  String get claimMarkSent => '標記為已送出';

  @override
  String get claimSaved => '已儲存';

  @override
  String get claimClosedSnack => '申請已結案';

  @override
  String get claimDelete => '刪除申請';

  @override
  String get claimDeleteConfirm => '要刪除此申請及其故障照片嗎？';

  @override
  String claimCheckFailed(String text) {
    return '有問題：$text';
  }

  @override
  String get claimPackTitle => '保固申請資料';

  @override
  String get claimPackAction => '匯出資料';

  @override
  String get claimPackMainWarranty => '主保固';

  @override
  String get claimPackWarning => '此檔案包含序號、收據和故障照片。請僅分享給廠商或商店。';

  @override
  String get claimPackSave => '儲存到裝置';

  @override
  String get claimLookup => '在廠商網站查詢保固';

  @override
  String get claimLookupHint => '序號會自動複製';

  @override
  String get serviceTitle => '維修紀錄';

  @override
  String serviceRow(int count) {
    return '維修紀錄（$count）';
  }

  @override
  String get serviceEmptyTitle => '還沒有維修紀錄';

  @override
  String get serviceEmptyBody => '記錄一次維修，把日期、費用和單據與此物品保存在一起。';

  @override
  String get repairTitle => '維修';

  @override
  String get repairAdd => '新增維修';

  @override
  String get repairFieldDate => '維修日期';

  @override
  String get repairFieldDescription => '維修內容';

  @override
  String get repairDescriptionHint => '例如：更換了電源板';

  @override
  String get repairErrDescription => '請填寫維修內容';

  @override
  String get repairMoreDetails => '新增詳情';

  @override
  String get repairFieldProvider => '維修方';

  @override
  String get repairFieldCost => '費用';

  @override
  String get repairFieldWarrantyEnd => '維修保固至';

  @override
  String get repairErrWarrantyEnd => '不能早於維修日期';

  @override
  String repairWarrantyUntil(String date) {
    return '維修保固至 $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get repairAddBill => '新增單據';

  @override
  String get repairSaved => '維修已儲存';

  @override
  String get repairDelete => '刪除維修';

  @override
  String get repairDeleteConfirm => '刪除這次維修及其單據？';

  @override
  String get claimRecordRepairTitle => '要記錄這次維修嗎？';

  @override
  String get claimRecordRepairBody => '把這次維修的日期、費用和單據與物品保存在一起。';

  @override
  String get claimRecordRepairSkip => '以後再說';

  @override
  String get notifRepairTitle => '維修保固即將到期';

  @override
  String get notifRepairTitleToday => '維修保固今天到期';

  @override
  String notifRepairBody(String item, String date) {
    return '$item：維修保固至 $date。';
  }

  @override
  String get repairRemindPro => '升級 Premium 取得提醒';

  @override
  String get benefitMaintenance => '無限保養計畫';

  @override
  String get maintTitle => '保養';

  @override
  String maintRow(int count) {
    return '保養（$count）';
  }

  @override
  String get maintSuggestRow => '查看此物品需要的定期保養';

  @override
  String get maintSuggestHint => '建議 – 可以修改';

  @override
  String get maintAdd => '新增';

  @override
  String get maintAddOwn => '新增其他工作';

  @override
  String maintAdded(String title) {
    return '已新增$title';
  }

  @override
  String get maintEmptyTitle => '尚無保養計畫';

  @override
  String get maintEmptyBody => '新增一項定期工作，例如清潔或檢查。';

  @override
  String get maintRecordDate => '完成日期';

  @override
  String get maintRecordPlace => '保養者';

  @override
  String get maintRecordDelete => '刪除保養紀錄';

  @override
  String get maintRecordDeleteConfirm => '刪除這筆保養紀錄？計畫會保留。';

  @override
  String get taskAcFilter => '清潔冷氣濾網';

  @override
  String get taskAcService => '冷氣全面保養';

  @override
  String get taskWaterFilter => '更換淨水濾芯';

  @override
  String get taskWaterTank => '清潔水箱';

  @override
  String get taskWasherDrum => '清潔洗衣機內槽';

  @override
  String get taskWasherFilter => '清潔排水過濾器';

  @override
  String get taskFridgeSeal => '清潔門封條';

  @override
  String get taskFridgeCoil => '清潔冷凝器';

  @override
  String get taskTyres => '檢查輪胎';

  @override
  String get taskVehicleService => '車輛定期保養';

  @override
  String get taskLaptopVents => '清潔散熱孔';

  @override
  String get calendarAdd => '加入行事曆';

  @override
  String calendarEventTitle(String item) {
    return '$item：保固到期';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item：$task';
  }

  @override
  String get notifAutoBackupTitle => '自動備份未在執行';

  @override
  String get notifAutoBackupBodyAction => '請開啟應用程式，重新選擇備份資料夾或輸入備份密碼。';

  @override
  String get notifAutoBackupBodyWaiting => '已有 3 天無法儲存備份。請開啟應用程式檢查備份資料夾。';

  @override
  String get benefitAutoBackup => '自動備份，保留多個版本';

  @override
  String get autoBackupTitle => '自動備份';

  @override
  String get autoBackupRowOff => '自動將備份儲存到您選擇的資料夾';

  @override
  String get autoBackupRowPaused => '已暫停';

  @override
  String get autoBackupRowNotWorking => '未在執行';

  @override
  String get autoBackupIntro =>
      '當資料有變更時，Smart Warranty 會每天或每週將一份加密備份儲存到您選擇的資料夾。沒有您的密碼，任何人都無法開啟這些檔案。';

  @override
  String get autoBackupPausedTitle => '重設加密金鑰後已暫停';

  @override
  String get autoBackupPausedBody =>
      '資料夾中現有的備份仍保留著您的相片和收據。如有需要，請先還原其中一份：新的備份會逐漸取代舊的備份。';

  @override
  String get autoBackupResume => '繼續備份';

  @override
  String get autoBackupNoPremiumTitle => 'Premium 已結束，備份已暫停';

  @override
  String get autoBackupNoPremiumBody =>
      '您的資料夾、密碼和已儲存的備份都會保留。續訂 Premium 後，自動備份會重新開始。';

  @override
  String get autoBackupFolderLostTitle => '無法存取備份資料夾';

  @override
  String get autoBackupFolderLostBody =>
      '應用程式已無權存取該資料夾，或資料夾已被刪除。請重新選擇資料夾。您的密碼維持不變。';

  @override
  String get autoBackupKeyLostTitle => '請重新設定備份密碼';

  @override
  String get autoBackupKeyLostBody => '這支手機已不再保存自動備份的金鑰。請重新設定密碼以繼續。';

  @override
  String get autoBackupFailingBody => '已有數天無法儲存備份。請確認資料夾仍然存在且有可用空間，然後立即備份。';

  @override
  String get autoBackupRetrying => '上一次備份未能儲存。應用程式會自動重試。';

  @override
  String get autoBackupOnDeviceTitle => '備份就存放在這支手機上';

  @override
  String get autoBackupOnDeviceBody =>
      '如果手機遺失或損壞，備份也會一併消失。請選擇記憶卡上的資料夾，或由其他應用程式同步到雲端的資料夾，或者不時在別處另存一份備份。';

  @override
  String autoBackupVersions(int count) {
    return '資料夾中有 $count 份備份';
  }

  @override
  String get autoBackupNow => '立即備份';

  @override
  String get autoBackupRunning => '正在備份…';

  @override
  String get autoBackupSaved => '備份已儲存';

  @override
  String get autoBackupUpToDate => '已是最新';

  @override
  String get autoBackupBusy => '另一項備份或還原正在進行。請稍後再試。';

  @override
  String get autoBackupFailed => '備份未能儲存';

  @override
  String get autoBackupOptions => '排程與內容';

  @override
  String get autoBackupFrequency => '頻率';

  @override
  String get autoBackupDaily => '每天';

  @override
  String get autoBackupWeekly => '每週';

  @override
  String get autoBackupKeep => '保留的備份數量';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return '每份約 $size × $count 份';
  }

  @override
  String get autoBackupFolderSection => '資料夾與密碼';

  @override
  String get autoBackupFolder => '資料夾';

  @override
  String get autoBackupChangeFolderTitle => '要變更資料夾嗎？';

  @override
  String get autoBackupChangeFolderBody =>
      '目前資料夾中的備份會留在原處。應用程式會在新資料夾中儲存一份完整備份。';

  @override
  String get autoBackupChooseFolder => '選擇資料夾';

  @override
  String get autoBackupCheckPassword => '檢查密碼';

  @override
  String get autoBackupCheckRight => '密碼正確';

  @override
  String get autoBackupCheckWrong => '這不是備份密碼';

  @override
  String get autoBackupChangePassword => '變更密碼';

  @override
  String get autoBackupChangePasswordNote => '新密碼用於從現在起建立的備份。資料夾中現有的備份仍以舊密碼開啟。';

  @override
  String get autoBackupPasswordChanged => '密碼已變更';

  @override
  String get autoBackupOffTitle => '要關閉自動備份嗎？';

  @override
  String get autoBackupOffBody => '已儲存的備份會留在資料夾中。再次開啟時，需要重新設定密碼並選擇資料夾。';

  @override
  String get autoBackupOffConfirm => '關閉';

  @override
  String get autoBackupFolderHeading => '選擇備份的儲存位置';

  @override
  String get autoBackupFolderHintOwn =>
      '請建立或選擇一個專用資料夾，例如 Documents/SmartWarranty。';

  @override
  String get autoBackupFolderHintSafe =>
      '為了在手機遺失時仍然安全，請選擇記憶卡上的資料夾，或由其他應用程式同步到雲端的資料夾。';

  @override
  String get backupBannerBodyOnDevice => '自動備份存放在這支手機上。請在別處再儲存一份備份。';

  @override
  String get autoBackupNoticeBody => '在您查看之前，不會儲存新的備份。';

  @override
  String get autoBackupInvite => '開啟自動備份';

  @override
  String get diagnosticsAutoBackupError => '自動備份錯誤';

  @override
  String get ownershipTitle => '持有成本';

  @override
  String get ownershipLocked => '升級 Premium 查看物品的實際花費';

  @override
  String get ownershipOpen => '查看詳情';

  @override
  String get ownershipSpent => '總支出';

  @override
  String get ownershipPurchase => '購買';

  @override
  String ownershipPerYear(String amount) {
    return '每年 $amount';
  }

  @override
  String get ownershipByYear => '依年份支出';

  @override
  String get ownershipByCategory => '依分類支出';

  @override
  String get ownershipNoDate => '無日期';

  @override
  String ownershipCovered(String percent) {
    return '購買金額的 $percent 仍在保固期內';
  }

  @override
  String get ownershipItems => '依年均成本排列';

  @override
  String get ownershipEstimate => '目前估計價值';

  @override
  String get ownershipEstimateNote => '依所屬分類的使用年限,將購買價平均遞減得出的估計值,並非鑑價。';

  @override
  String ownershipUndated(String items) {
    return '$items沒有購買日期,未估算';
  }

  @override
  String get ownershipLifetimes => '物品使用年限';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 年',
      one: '1 年',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return '維修費用已達購買價的 $percent。請與新品價格比較。';
  }

  @override
  String get benefitOwnership => '持有成本:維修、保養和價值';
}
