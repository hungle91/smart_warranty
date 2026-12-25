// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'ホーム';

  @override
  String get homeEmpty => 'アイテムはまだありません';

  @override
  String get settingsTitle => '設定';

  @override
  String get categoriesAndRooms => 'カテゴリと部屋';

  @override
  String get categoriesTab => 'カテゴリ';

  @override
  String get roomsTab => '部屋';

  @override
  String get unnamedItem => '名称未設定';

  @override
  String get uncategorized => '未分類';

  @override
  String get createNew => '新規作成';

  @override
  String get searchHint => '検索';

  @override
  String get noResults => '一致する結果がありません';

  @override
  String get actionRename => '名前を変更';

  @override
  String get actionHide => '非表示';

  @override
  String get actionUnhide => '表示';

  @override
  String get actionDelete => '削除';

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get actionSave => '保存';

  @override
  String get hiddenBadge => '非表示';

  @override
  String get newCategoryTitle => '新しいカテゴリ';

  @override
  String get newRoomTitle => '新しい部屋';

  @override
  String get renameTitle => '名前を変更';

  @override
  String get nameLabel => '名前';

  @override
  String get errNameRequired => '名前を入力してください';

  @override
  String get errNameTooLong => '名前は40文字以内で入力してください';

  @override
  String get errNameDuplicate => 'この名前はすでに使われています';

  @override
  String get errGeneric => '問題が発生しました。もう一度お試しください。';

  @override
  String deleteTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアイテムが「未分類」に移動します。',
      zero: '影響を受けるアイテムはありません。',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'テレビ';

  @override
  String get catMobile => 'スマートフォン';

  @override
  String get catLaptop => 'パソコン';

  @override
  String get catAirConditioner => 'エアコン';

  @override
  String get catWashingMachine => '洗濯機';

  @override
  String get catRefrigerator => '冷蔵庫';

  @override
  String get catWaterPurifier => '浄水器';

  @override
  String get catVehicle => '乗り物';

  @override
  String get catElectrical => '電気設備・インバーター';

  @override
  String get catFurniture => '家具';

  @override
  String get catTools => '工具';

  @override
  String get catJewelry => 'ジュエリー';

  @override
  String get catOther => 'その他';

  @override
  String get roomLiving => 'リビング';

  @override
  String get roomBedroom => '寝室';

  @override
  String get roomKitchen => 'キッチン';

  @override
  String get roomBathroom => '浴室';

  @override
  String get roomOffice => '書斎';

  @override
  String get roomGarage => 'ガレージ';

  @override
  String get roomBalcony => 'ベランダ';

  @override
  String get itemFormNewTitle => 'アイテムを追加';

  @override
  String get itemFormEditTitle => 'アイテムを編集';

  @override
  String get closeTooltip => '閉じる';

  @override
  String get fieldName => 'アイテム名';

  @override
  String get requiredMark => '必須';

  @override
  String get fieldCategory => 'カテゴリ';

  @override
  String get fieldRoom => '部屋';

  @override
  String get sectionPurchase => '購入情報';

  @override
  String get fieldPurchaseDate => '購入日';

  @override
  String get fieldPrice => '価格';

  @override
  String get fieldCurrency => '通貨';

  @override
  String get fieldRetailer => '購入店';

  @override
  String get sectionWarranty => '保証';

  @override
  String get modeMonths => '月数';

  @override
  String get modeUntil => '期限日';

  @override
  String get fieldMonths => '月数';

  @override
  String get monthsSuffix => 'か月';

  @override
  String get fieldExpiryDate => '保証期限日';

  @override
  String warrantyExpires(String date) {
    return '期限：$date';
  }

  @override
  String get sectionProduct => '製品情報';

  @override
  String get fieldBrand => 'ブランド';

  @override
  String get fieldModel => '型番';

  @override
  String get fieldSerial => 'シリアル番号';

  @override
  String get fieldBarcode => 'バーコード';

  @override
  String get fieldInvoiceNo => '伝票番号';

  @override
  String get fieldNotes => 'メモ';

  @override
  String get clearDate => '日付をクリア';

  @override
  String get errItemNameTooLong => '名前は160文字以内で入力してください';

  @override
  String get errPurchaseInFuture => '購入日に未来の日付は指定できません';

  @override
  String get errNeedPurchaseDate => '期限を計算するには購入日が必要です';

  @override
  String get errEndBeforePurchase => '期限を購入日より前にすることはできません';

  @override
  String get errPriceNegative => '価格にマイナスは指定できません';

  @override
  String get errPriceInvalid => '正しい金額を入力してください';

  @override
  String get errMonthsRange => '0〜600か月で入力してください';

  @override
  String errFieldTooLong(int max) {
    return '長すぎます（最大$max文字）';
  }

  @override
  String get discardTitle => '変更を破棄しますか？';

  @override
  String get discardKeepEditing => '編集を続ける';

  @override
  String get discardConfirm => '破棄';

  @override
  String get draftFoundTitle => '保存されていない下書きがあります';

  @override
  String get draftRestore => '復元';

  @override
  String get saveErrNotFound => 'このアイテムは存在しません。';

  @override
  String get saveErrStale => 'このアイテムは別の場所で変更されました。戻ってもう一度開いてください。';

  @override
  String get saveErrCrypto => '暗号化データの保護または読み取りができませんでした。';

  @override
  String get saveErrStorage => 'ストレージの空き容量が足りません。';

  @override
  String get loadErrCrypto => '暗号化データを読み取れません。バックアップから復元してください。';

  @override
  String get loadErrNotFound => 'アイテムが見つかりません。';

  @override
  String get navReminders => 'リマインダー';

  @override
  String get navReports => 'レポート';

  @override
  String get emptyHomeTitle => 'いちばん高価なアイテムから始めましょう';

  @override
  String get emptyHomeBody =>
      '最初のアイテムを追加すると、Smart Warranty が保証を管理し、期限前にお知らせします。';

  @override
  String get emptyHomeAction => 'アイテムを追加';

  @override
  String get homeGreetingMorning => 'おはようございます';

  @override
  String get homeGreetingNoon => 'こんにちは';

  @override
  String get homeGreetingAfternoon => 'こんにちは';

  @override
  String get homeGreetingEvening => 'こんばんは';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'アイテムを追加';

  @override
  String get quickAddScanReceipt => 'レシートをスキャン';

  @override
  String get quickAddScanReceiptHint => '名前・日付・価格を自動入力します';

  @override
  String get quickAddManual => '手動で入力';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今月はあと$count回無料でスキャンできます',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => '今月の無料スキャンは残っていません';

  @override
  String quickAddOcrBadge(int count) {
    return '残り$count回';
  }

  @override
  String get quickAddManualHint => '名前を入力するだけ';

  @override
  String get quickAddPickPhoto => '写真';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr => 'ファイルは添付のみで、自動では読み取りません';

  @override
  String get receiptTip => '明るい場所で、暗い色の面にレシートを置いてください';

  @override
  String get cameraPrimerBody =>
      'レシートを撮影するためにカメラへのアクセスを許可しますか？写真はこの端末にのみ保存されます。';

  @override
  String get cameraDeniedBody => 'カメラへのアクセスが許可されませんでした。既存の写真を選択することはできます。';

  @override
  String get cameraBlockedBody =>
      'カメラへのアクセスがオフになっています。システムの設定でオンにするか、既存の写真を選択してください。';

  @override
  String get cameraAllow => '許可';

  @override
  String get cameraChoosePhoto => '写真を選択';

  @override
  String get openSettings => '設定を開く';

  @override
  String get actionClose => '閉じる';

  @override
  String get fabAddItem => 'アイテムを追加';

  @override
  String itemDeleted(String name) {
    return '$nameを削除しました';
  }

  @override
  String get actionUndo => '元に戻す';

  @override
  String get actionRestore => '復元';

  @override
  String get recentlyDeletedTitle => '最近削除した項目';

  @override
  String get recentlyDeletedEmpty => '削除した項目はありません';

  @override
  String get recentlyDeletedNote => '削除したアイテムは30日間保管され、復元できます。';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '残り$count日',
    );
    return '$dateに削除 · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return '$nameを復元しました';
  }

  @override
  String restoreItemSemantics(String name) {
    return '$nameを復元';
  }

  @override
  String get actionEdit => '編集';

  @override
  String menuActionsFor(String name) {
    return '$nameの操作';
  }

  @override
  String get menuActions => '操作';

  @override
  String get statusActive => '保証期間内';

  @override
  String get statusExpiringSoon => 'まもなく期限';

  @override
  String get statusExpired => '保証期限切れ';

  @override
  String get statusNone => '保証情報なし';

  @override
  String get remainingLastDay => '今日が保証の最終日です';

  @override
  String get expiredYesterday => '昨日期限が切れました';

  @override
  String get warrantyNoInfo => '保証情報はまだありません';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countか月',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count年',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return '残り$text';
  }

  @override
  String expiredAgo(String text) {
    return '$text前に期限切れ';
  }

  @override
  String get attachStripLabel => '添付ファイル';

  @override
  String get attachAddPhoto => '写真';

  @override
  String get attachAddReceipt => 'レシート';

  @override
  String get attachSheetTitle => 'ファイルを追加';

  @override
  String get attachKindHeading => 'ファイルの種類';

  @override
  String get kindPhoto => '写真';

  @override
  String get kindReceipt => 'レシート';

  @override
  String get kindWarrantyCard => '保証書';

  @override
  String get kindManual => '取扱説明書';

  @override
  String get kindServiceBill => '修理明細書';

  @override
  String get kindOther => 'その他';

  @override
  String get attachSourceCamera => '写真を撮る';

  @override
  String get attachSourceGallery => '写真を選択';

  @override
  String get attachSourcePdf => 'PDF を選択';

  @override
  String get attachRemove => 'ファイルを削除';

  @override
  String get attachProcessing => 'ファイルを処理しています';

  @override
  String get actionProcessing => '処理しています';

  @override
  String get attachErrStorageFull => 'ストレージがいっぱいです。空き容量を作ってからもう一度お試しください。';

  @override
  String get attachErrTooLarge => 'ファイルが大きすぎます（最大25 MB）。';

  @override
  String get attachErrUnsupported => '対応しているのは JPEG、PNG、WebP、PDF のみです。';

  @override
  String get attachErrCorrupt => 'このファイルを読み取れませんでした。';

  @override
  String get attachErrNotFound => 'ファイルが見つかりません。';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'アイテムを保存しましたが、$count件のファイルを添付できませんでした。',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => '複製';

  @override
  String get actionShareInfo => '情報を共有';

  @override
  String savedNamed(String name) {
    return '$nameを保存しました';
  }

  @override
  String get itemDuplicated => 'アイテムを複製しました';

  @override
  String get openInvoice => 'レシートを開く';

  @override
  String get addWarrantyInfo => '保証を追加';

  @override
  String get detailSectionProduct => '製品';

  @override
  String get serialShow => '表示';

  @override
  String get serialHide => '非表示';

  @override
  String get serialCopy => 'コピー';

  @override
  String get serialCopied => 'シリアル番号をコピーしました';

  @override
  String itemCopyName(String name) {
    return '$name（コピー）';
  }

  @override
  String attachGridTitle(int count) {
    return '写真と書類（$count）';
  }

  @override
  String get viewerActionShare => '共有';

  @override
  String get viewerActionChangeKind => '種類を変更';

  @override
  String get viewerChangeKindTitle => 'ファイルの種類を変更';

  @override
  String get viewerEncryptedNote => 'ファイルはこの端末で暗号化されています。共有すると、復号したコピーが送信されます。';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return '$pageページ';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return '$page/$totalページ';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return '全$totalページ中$pageページ';
  }

  @override
  String viewerPdfTruncated(int count) {
    return '最初の$countページのみ表示しています';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind、$name、$total件中$index件目のファイル';
  }

  @override
  String get homeSearchHint => 'アイテム、ブランド、シリアル番号を検索…';

  @override
  String get clearSearch => '検索をクリア';

  @override
  String get filterAll => 'すべて';

  @override
  String get sortLabel => '並べ替え';

  @override
  String get sortExpiry => '期限が近い順';

  @override
  String get sortName => '名前';

  @override
  String get sortPurchaseDate => '購入日';

  @override
  String get sortPrice => '価格';

  @override
  String get noMatchesTitle => 'アイテムが見つかりません';

  @override
  String get clearFilters => 'フィルタをクリア';

  @override
  String get settingsExpiringTitle => '「まもなく期限」のしきい値';

  @override
  String get settingsExpiringHint => '保証の期限まで指定した日数以内のアイテムを「まもなく期限」として扱います。';

  @override
  String get attentionTitle => '要確認';

  @override
  String get overviewSubtitle => 'すべての保証をひとつの場所で';

  @override
  String get ringCaption => '保証期間内';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '期限のある品目の $percent% が保証期間内（$tracked 件中 $inWarranty 件）: 余裕あり $active 件、まもなく終了 $soon 件、終了 $expired 件';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return '期限のある $tracked 件中 $inWarranty 件が保証期間内';
  }

  @override
  String get overviewLegendActive => '余裕あり';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count 件、タップで絞り込み';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => '購入品の合計金額';

  @override
  String get reportsAddPrice => '購入価格を追加すると合計金額が表示されます';

  @override
  String reportsActive(int count) {
    return '保証期間内 $count件';
  }

  @override
  String get reportsTimelineTitle => '今後12か月で保証が終わる品';

  @override
  String reportsTimelinePeak(String month, int count) {
    return '最多: $month、$count点';
  }

  @override
  String get reportsTimelineNone => '今後12か月で保証が終わる品はありません';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics => '今後12か月間の保証期限の棒グラフです。各月の内訳は下の表に表示されます。';

  @override
  String get reportsTableToggle => '表で表示';

  @override
  String get reportsTableMonth => '月';

  @override
  String get reportsTableCount => '期限を迎えるアイテム';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month：$count件';
  }

  @override
  String get reportsBreakdownTitle => '部屋別';

  @override
  String get benefitBreakdown => '部屋別・カテゴリ別の金額内訳';

  @override
  String get reportsBreakdownByCategory => 'カテゴリ別';

  @override
  String get reportsNoRoom => '部屋なし';

  @override
  String reportsBreakdownRest(int count) {
    return 'その他 ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return '他の通貨の$itemsは含まれません';
  }

  @override
  String get reportsBreakdownLocked => 'Premium で部屋ごとの金額を確認';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount、$items';
  }

  @override
  String get reportsExportPdf => '保険用 PDF レポートを書き出す';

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
  String get reportExportTitle => '保険用 PDF レポート';

  @override
  String get reportScopeTitle => '含める内容';

  @override
  String get reportScopeStatus => '状態';

  @override
  String get reportScopePick => '選択…';

  @override
  String get reportOptPhotos => 'アイテムの写真を含める';

  @override
  String get reportOptReceipts => '付録にレシートを含める';

  @override
  String get reportOptMask => 'シリアル番号を伏せる';

  @override
  String get reportOptMaskHint => '末尾4文字のみ表示します';

  @override
  String get reportOptOwner => '所有者名（任意）';

  @override
  String get reportPreviewTitle => '1ページ目のプレビュー';

  @override
  String get reportPreviewEmpty => 'この範囲にアイテムはありません';

  @override
  String get reportPreviewFailed => 'プレビューを表示できませんでした';

  @override
  String get reportExportAction => '書き出して共有';

  @override
  String reportGenerating(int done, int total) {
    return 'PDF を作成中… $done/$total件';
  }

  @override
  String get reportFontJapanese => '日本語';

  @override
  String get reportFontKorean => '韓国語';

  @override
  String get reportFontChineseSimplified => '簡体字中国語';

  @override
  String get reportFontChineseTraditional => '繁体字中国語';

  @override
  String get reportFontNeededTitle => 'フォントをダウンロードしますか？';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'このレポートの文字を表示するには $fonts フォント（$size）が必要です。ダウンロードは一度だけで、この端末に保存されます。';
  }

  @override
  String get reportFontDownload => 'ダウンロード';

  @override
  String reportFontDownloading(int percent) {
    return 'フォントをダウンロード中… $percent%';
  }

  @override
  String get reportFontFailedTitle => 'フォントをダウンロードできませんでした';

  @override
  String get reportFontFailedBody => 'このまま書き出せますが、一部の文字が四角で表示される場合があります。';

  @override
  String get reportFontExportAnyway => 'このまま書き出す';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return '$fonts フォント（$size）は書き出し時にダウンロードされます。';
  }

  @override
  String reportSkippedSnack(int count) {
    return '$count枚の画像をレポートに含められませんでした';
  }

  @override
  String get reportExportFailed => 'PDF を作成できませんでした';

  @override
  String get notifChannelWarranty => '保証のリマインダー';

  @override
  String get notifChannelMaintenance => 'メンテナンス';

  @override
  String get notifChannelCustom => 'カスタムリマインダー';

  @override
  String get notifTitleLastDay => '今日が保証の最終日です';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '保証の残りは$days日です',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'まもなく保証が終了します';

  @override
  String notifBodyLastDay(String item) {
    return '$item：今日のうちに点検してください';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item：状態を確認し、必要なら保証を申請してください';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item：保証は$dateに終了します（残り$days日）。その前に点検しませんか？';
  }

  @override
  String notifGroupTitle(int count) {
    return 'まもなく終了する保証が$count件あります';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item：今日';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item：残り$days日';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody => 'まもなく終了する保証があります。アプリを開いて確認してください。';

  @override
  String get notifGroupHiddenBody => 'アプリを開いて確認してください。';

  @override
  String get notifActionView => '確認';

  @override
  String get notifActionSnoozeSevenDays => '7日間スヌーズ';

  @override
  String get notifActionSnoozeToLastDay => '最終日までスヌーズ';

  @override
  String get notifActionDone => '完了';

  @override
  String get notifActionMute => '通知を停止';

  @override
  String remSegUpcoming(int count) {
    return '予定（$count）';
  }

  @override
  String remSegOverdue(int count) {
    return '期限超過（$count）';
  }

  @override
  String get remSegDone => '完了';

  @override
  String get remGroupToday => '今日';

  @override
  String get remGroupThisWeek => '今週';

  @override
  String get remGroupThisMonth => '今月';

  @override
  String get remGroupLater => 'それ以降';

  @override
  String remNextDates(String dates) {
    return '以降のリマインダー: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return '$dateに終了';
  }

  @override
  String remNextAt(String date, String time) {
    return '次のリマインダー: $date $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'リマインド済み: $date $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return '完了にしました（$milestone）';
  }

  @override
  String get remActionDone => '完了';

  @override
  String get remDoneSnack => '完了にしました';

  @override
  String get remSnoozedSevenDays => '7日間スヌーズしました';

  @override
  String get remSnoozedToLastDay => '最終日までスヌーズしました';

  @override
  String get remEmptyUpcoming => '今後のリマインダーはありません';

  @override
  String get remEmptyUpcomingBody => '保証とカスタムのリマインダーがここに表示されます。';

  @override
  String get remEmptyOverdue => '期限切れのリマインダーはありません';

  @override
  String get remEmptyOverdueBody => '期日を過ぎて未完了のリマインダーがここに表示されます。';

  @override
  String get remEmptyDone => '完了したリマインダーはありません';

  @override
  String get remEmptyDoneBody => '完了にしたリマインダーがここに表示されます。';

  @override
  String remBadgeLabel(int count) {
    return '確認が必要なリマインダーが$count件あります';
  }

  @override
  String get setRemSection => 'リマインダー';

  @override
  String get setRemEnabled => '保証のリマインダー';

  @override
  String get setRemOffsets => 'デフォルトの通知日';

  @override
  String get setRemTime => '通知時刻';

  @override
  String remOffsetsValue(String days) {
    return '$days日前';
  }

  @override
  String get remOffsetsSheetHint => '保証が終了する何日前に通知するかを選んでください。';

  @override
  String get remOffsetOnDay => '最終日';

  @override
  String get remOffsetsUseDefault => 'デフォルトを使用';

  @override
  String get remOffsetsNeedOne => '1つ以上選んでください';

  @override
  String get formRemSection => 'リマインダー';

  @override
  String get formRemSwitch => 'この保証をリマインドする';

  @override
  String formRemOffsets(String value) {
    return '通知タイミング：$value日前';
  }

  @override
  String detailRemRow(int count) {
    return 'リマインダー（予定$count件）';
  }

  @override
  String get detailRemOff => '保証のリマインダー：オフ';

  @override
  String get remBannerOff => '通知がオフです';

  @override
  String get remBannerEnable => 'オンにする';

  @override
  String get primerTitle => '期限前にお知らせします';

  @override
  String get primerBody =>
      'Smart Warranty は保証の終了前に通知できます。リマインダーはこの端末内にのみ保存されます。';

  @override
  String get primerBodyReminder =>
      'Smart Warranty はリマインダーの期日に通知できます。リマインダーはこの端末内にのみ保存されます。';

  @override
  String get primerAllow => '許可';

  @override
  String get primerLater => '今はしない';

  @override
  String get notifHiddenCustomBody => 'リマインダーがあります。アプリを開いて確認してください。';

  @override
  String get remAdd => 'リマインダーを追加';

  @override
  String get remDeletedSnack => 'リマインダーを削除しました';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日ごとに繰り返し',
    );
    return '$_temp0';
  }

  @override
  String get remFormNewTitle => '新しいリマインダー';

  @override
  String get remFormEditTitle => 'リマインダーを編集';

  @override
  String get remFieldItem => 'アイテム';

  @override
  String get remFieldTitle => 'タイトル';

  @override
  String get remFieldDate => '日付';

  @override
  String get remFieldTime => '時刻';

  @override
  String get remFieldRepeat => '繰り返し';

  @override
  String get remRepeatNone => '繰り返さない';

  @override
  String get remRepeatEveryN => '日数指定';

  @override
  String get remRepeatDaysField => 'リマインダーの間隔（日）';

  @override
  String get remErrItem => 'アイテムを選んでください';

  @override
  String get remNoItemsTitle => '先にアイテムを追加してください';

  @override
  String get remNoItemsBody => 'リマインダーはアイテムに紐づきます。アイテムを追加してから設定してください。';

  @override
  String get remErrTitle => 'タイトルを入力してください';

  @override
  String get remErrTitleLong => '80文字以内で入力してください';

  @override
  String get remErrDate => '日付を選んでください';

  @override
  String get remErrPast => '今日以降の日付を選んでください';

  @override
  String get remErrRepeat => '1〜365の数字を入力してください';

  @override
  String get scanReviewTitle => '内容を確認';

  @override
  String get scanDiscardTitle => '読み取った内容を破棄しますか？';

  @override
  String get scanReading => 'レシートを読み取っています…';

  @override
  String scanFoundCount(int count) {
    return '$count件の情報が見つかりました';
  }

  @override
  String get scanFromReceipt => 'レシートから';

  @override
  String get scanTapToEnter => '—  （タップして入力）';

  @override
  String scanReceiptSays(String value) {
    return 'レシートの内容：$value';
  }

  @override
  String get scanUseValue => '使用';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return '前回は$nameに$durationを入力しました';
  }

  @override
  String get scanNothingRead => 'レシートの文字を読み取れませんでした。手動で入力できます。写真は添付されています。';

  @override
  String get scanRetake => '撮り直す';

  @override
  String get scanMoreDetails => '詳細を表示';

  @override
  String get scanZoomReceipt => 'レシートの写真を拡大';

  @override
  String get quickAddScanCode => 'コードをスキャン';

  @override
  String get codeScanTitle => 'コードをスキャン';

  @override
  String get codeScanHint => 'カメラをバーコードまたは QR コードに向けてください';

  @override
  String get codeManual => 'コードを手動で入力';

  @override
  String get codeManualLabel => 'コード';

  @override
  String get codeFlashTooltip => 'フラッシュ';

  @override
  String get codeCameraError => 'カメラを起動できませんでした。コードは手入力できます。';

  @override
  String codeMatchTitle(String name) {
    return '$nameはすでに保存されています';
  }

  @override
  String get codeUseAsSerial => 'シリアル番号として使用しますか？';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'このコードはシリアル番号のようです：$serial';
  }

  @override
  String get codeNotSerial => 'いいえ';

  @override
  String get codePrimerBody =>
      'コードをスキャンするためにカメラへのアクセスを許可しますか？データが端末の外に出ることはありません。';

  @override
  String get codeDeniedBody => 'カメラへのアクセスが許可されなかったため、コードをスキャンできません。';

  @override
  String get codeBlockedBody =>
      'カメラへのアクセスがオフになっています。コードをスキャンするには、システムの設定でオンにしてください。';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => 'ご家庭の大切なものをしっかり守ります';

  @override
  String get benefitItems => 'アイテム数無制限';

  @override
  String get benefitPdf => '保険用の PDF レポート';

  @override
  String get benefitBackup => '写真とレシートを含むバックアップ';

  @override
  String get benefitAppLock => 'アプリロック';

  @override
  String get benefitOcr => 'レシートのスキャンが無制限';

  @override
  String get benefitAttachments => 'アイテムごとのファイル数無制限';

  @override
  String get benefitCsv => 'CSV の書き出し';

  @override
  String get planYearly => '年額プラン';

  @override
  String get planMonthly => '月額プラン';

  @override
  String get planLifetime => '買い切り';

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
    return '$percent%お得';
  }

  @override
  String paywallTrialDays(int days) {
    return '$days日間の無料トライアル';
  }

  @override
  String get paywallTrialGeneric => '無料トライアル';

  @override
  String paywallCtaTrialDays(int days) {
    return '$days日間無料で試す';
  }

  @override
  String get paywallCtaTrial => '無料で試す';

  @override
  String get paywallCtaBuy => '購入';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return '$days日間のトライアル後、解約するまで$priceで自動更新されます。Google Play でいつでも解約できます。';
  }

  @override
  String paywallTrialTerms(String price) {
    return '無料トライアル終了後、解約するまで$priceで自動更新されます。Google Play でいつでも解約できます。';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price。解約するまで自動更新されます。Google Play でいつでも解約できます。';
  }

  @override
  String get paywallLifetimeTerms => '1回限りのお支払いで、自動更新はありません。';

  @override
  String get paywallClose => '閉じる';

  @override
  String get paywallRestore => '購入を復元';

  @override
  String get paywallTerms => '利用規約';

  @override
  String get paywallPrivacy => 'プライバシー';

  @override
  String get paywallOfferingError => 'プランを読み込めませんでした。';

  @override
  String get paywallBuying => '購入を処理しています';

  @override
  String get paywallPending => '購入は保留中です。完了すると Premium が有効になります。';

  @override
  String get paywallFailed => '購入を完了できませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get paywallWelcomeTitle => 'Premium へようこそ';

  @override
  String get paywallContinue => '続ける';

  @override
  String get restoreDone => 'Premium を復元しました。';

  @override
  String get restoreNone => '復元できる購入が見つかりません。';

  @override
  String get restoreFailed => '復元に失敗しました。データは変更されていません。';

  @override
  String get purchaseRestoreFailed => '購入を復元できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get restoreBackupAction => 'バックアップを復元';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Premium を見る';

  @override
  String itemsLimitTitle(int limit) {
    return '無料枠のアイテム$limit/$limit件を使い切りました';
  }

  @override
  String get itemsLimitBody =>
      'Premium にすると、アイテムを好きなだけ追加できます。登録済みのアイテムはそのまま残ります。';

  @override
  String get settingsSecuritySection => 'セキュリティ';

  @override
  String get lockSettingTitle => 'アプリロック';

  @override
  String get lockAutoLockTitle => 'ロックまでの時間';

  @override
  String get lockTimeoutImmediate => 'すぐに';

  @override
  String get lockTimeout1m => '1分';

  @override
  String get lockTimeout5m => '5分';

  @override
  String get lockScreenTitle => 'Smart Warranty はロックされています';

  @override
  String get lockScreenBody => '指紋、顔、または画面ロックで開きます。最近使ったアプリの画面では内容が隠されます。';

  @override
  String get lockUnlock => 'ロック解除';

  @override
  String get lockAuthReasonUnlock => 'Smart Warranty のロックを解除';

  @override
  String get lockAuthReasonEnable => 'アプリロックをオンにするには認証してください';

  @override
  String get lockAuthReasonDisable => 'アプリロックをオフにするには認証してください';

  @override
  String get lockEnableTitle => 'アプリロックをオンにする';

  @override
  String get lockEnableBody =>
      'アプリロックがオンの間、通知にアイテム名は表示されません。アプリロックは他の人がアプリを開くのを防ぐだけで、追加の暗号化は行いません。';

  @override
  String get lockEnableConfirm => 'オンにする';

  @override
  String get lockNoScreenLockTitle => '先に画面ロックを設定してください';

  @override
  String get lockNoScreenLockBody =>
      'アプリロックはお使いのスマートフォンの画面ロックを使用します。システムの設定で画面ロックを設定してから、もう一度お試しください。';

  @override
  String get lockOpenSecuritySettings => 'セキュリティ設定を開く';

  @override
  String get lockTurnedOffTitle => 'アプリロックをオフにしました';

  @override
  String get lockTurnedOffBody =>
      '画面ロックが設定されていないため、アプリロックをオフにしました。画面ロックを設定してから、設定でアプリロックをもう一度オンにしてください。';

  @override
  String get settingsUpgradeShort => 'アップグレード';

  @override
  String get settingsManageShort => '管理';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '無料枠 $used/$limit 点使用中';
  }

  @override
  String get backupLastToday => '今日';

  @override
  String backupLastDaysAgo(int count) {
    return '$count日前';
  }

  @override
  String get backupLastNever => '未実施';

  @override
  String get settingsPremiumActive => 'Premium は有効です';

  @override
  String get settingsPremiumLifetime => '買い切り';

  @override
  String settingsPremiumUntil(String date) {
    return '$dateまで有効';
  }

  @override
  String get settingsAppearanceSection => '外観';

  @override
  String get settingsThemeTitle => 'テーマ';

  @override
  String get themeSystem => 'システム設定に合わせる';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get settingsComfortTitle => 'かんたん表示';

  @override
  String get settingsComfortHint => '文字とボタンを大きくし、アイコンの下にラベルを表示して、カードをシンプルにします。';

  @override
  String get settingsDynamicColorTitle => 'ダイナミックカラー';

  @override
  String get settingsDynamicColorHint =>
      'システムのアクセントカラーを使用します。Android 12 以降が必要です。保証状態の色は変わりません。';

  @override
  String get comfortPreviewItemName => '洗濯機';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => '洗面所';

  @override
  String get onboardingSkip => 'スキップ';

  @override
  String get onboardingContinue => '続ける';

  @override
  String get onboardingStart => 'はじめる';

  @override
  String get onboardingStep1Title => 'レシートをひとつにまとめて保管';

  @override
  String get onboardingStep1Body => 'レシートや保証書を撮影すれば、2秒で見つかります';

  @override
  String get onboardingStep2Title => '保証の期限を見逃しません';

  @override
  String get onboardingStep2Body => '期限の30日前と7日前、そして期限日にお知らせします';

  @override
  String get onboardingStep3Title => 'データはスマートフォンの中だけ';

  @override
  String get onboardingStep3Body =>
      'アカウントは不要です。レシート、シリアル番号、メモは暗号化され、このスマートフォンにのみ保存されます';

  @override
  String onboardingPageOf(int current, int total) {
    return 'ステップ $current/$total';
  }

  @override
  String get quickSetupTitle => 'かんたん設定';

  @override
  String get quickSetupSubtitle => '通貨と表示スタイルを選んでください。';

  @override
  String get quickSetupCurrencyHint => '新しいアイテムと合計に使われます。言語に合わせて選択済みです。';

  @override
  String get onboardingStep1Note => 'アカウント不要 · データはお使いのスマホに保存されます';

  @override
  String get onboardingStep2Note => '通知のタイミングは設定でいつでも変更できます';

  @override
  String get onboardingStep3Note => '指紋または顔でアプリをロック';

  @override
  String get quickSetupBadge => '最後のステップ';

  @override
  String get quickSetupNote => 'あとで設定から変更できます';

  @override
  String get quickSetupPreview => 'プレビュー';

  @override
  String get settingsCurrencyTitle => '通貨';

  @override
  String get currencyPickerTitle => '通貨を選択';

  @override
  String get currencySearchHint => '通貨コードで検索';

  @override
  String get settingsBackupSection => 'バックアップと移行';

  @override
  String get settingsOrganizeSection => '整理';

  @override
  String get settingsBackupSub => 'アイテムをファイルに保存します';

  @override
  String get settingsRestoreSub => 'バックアップからアイテムを戻します';

  @override
  String get settingsImportSub => 'スプレッドシートからアイテムを追加します';

  @override
  String get settingsExportSub => 'アイテム一覧をスプレッドシートとして保存します';

  @override
  String get backupTitle => 'バックアップ';

  @override
  String get restoreTitle => '復元';

  @override
  String get backupStepContent => '内容';

  @override
  String get backupStepPassword => 'パスワード';

  @override
  String get backupStepSave => '保存';

  @override
  String backupFreeWarning(int files) {
    return 'このバックアップには、写真とレシート$files件は含まれません。レシートは保証を申請するときの証明になります。Premium ならすべてバックアップできます。';
  }

  @override
  String get backupThumbsOnly => 'サムネイルのみ保存する';

  @override
  String get backupTooLarge => 'このバックアップは2 GBを超えています。サムネイルのみ保存すると小さくなります。';

  @override
  String get backupTooLargeThumbs =>
      'レシートと書類は元のまま保存されるため、このバックアップはまだ 2 GB を超えています。';

  @override
  String get backupContinue => '続ける';

  @override
  String get backupPasswordLabel => 'パスワード';

  @override
  String get backupPasswordConfirm => 'パスワードの確認';

  @override
  String get backupPasswordShow => 'パスワードを表示';

  @override
  String get backupPasswordHide => 'パスワードを非表示';

  @override
  String get backupPasswordHelp => '8文字以上';

  @override
  String get backupPasswordTooShort => '8文字以上で入力してください';

  @override
  String get backupPasswordMismatch => 'パスワードが一致しません';

  @override
  String get backupStrengthWeak => '弱い';

  @override
  String get backupStrengthFair => '普通';

  @override
  String get backupStrengthStrong => '強い';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty ではこのパスワードを復旧できません。安全な場所に保管してください。';

  @override
  String get backupPasswordSaved => 'パスワードを安全な場所に保管しました';

  @override
  String get backupNotEstimated => '未計算';

  @override
  String get backupMissingLength => '8文字以上のパスワードを入力してください。';

  @override
  String get backupMissingConfirm => '同じパスワードをもう一度入力してください。';

  @override
  String get backupMissingTick => 'パスワードを保管したらチェックを入れてください。';

  @override
  String get backupSaving => 'バックアップを作成しています…';

  @override
  String backupProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String get backupPicking => 'ファイルの保存先を選んでください';

  @override
  String get backupNotSavedTitle => 'まだ保存されていません';

  @override
  String get backupNotSavedBody => 'バックアップの準備はできていますが、保存先が選ばれていません。';

  @override
  String get backupChooseLocation => '保存先を選ぶ';

  @override
  String get backupLeave => '終了する';

  @override
  String backupDoneTitle(int items) {
    return '$items件をバックアップしました';
  }

  @override
  String get backupDoneTip =>
      'ファイルはこのスマホ以外の場所（Google Drive やパソコンなど）にも保存してください。スマホをなくしても復元できます。';

  @override
  String backupDoneSkippedFields(int count) {
    return '$count件の項目を読み取れなかったため空欄にしました';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    return '$count件のファイルを読み取れなかったため、バックアップに含まれていません';
  }

  @override
  String get backupDone => '完了';

  @override
  String get backupFailedStorage => 'バックアップに必要な空き容量が足りません。';

  @override
  String get backupFailedGeneric => 'バックアップを作成できませんでした。';

  @override
  String get backupTryAgain => 'もう一度試す';

  @override
  String get backupStopTitle => 'バックアップを中止しますか？';

  @override
  String get backupStopBody => '未完成のファイルは削除されます。';

  @override
  String get backupStopConfirm => '中止';

  @override
  String get backupKeepGoing => '続ける';

  @override
  String get backupContentHeading => 'バックアップする内容';

  @override
  String get backupStatItems => '件';

  @override
  String get backupStatFiles => '写真・書類';

  @override
  String backupLastAt(String when) {
    return '前回のバックアップ：$when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'ファイルが小さくなります（約 $size）。レシートは元のまま保存されます。';
  }

  @override
  String get backupEncryptedNote => 'バックアップファイルは、次のステップで設定するパスワードで暗号化されます。';

  @override
  String get backupPasswordHeading => 'バックアップのパスワードを設定';

  @override
  String get backupBack => '戻る';

  @override
  String get backupDoneBody => '写真とレシートはファイルに含まれ、パスワードで暗号化されています。';

  @override
  String get backupDoneBodyNoFiles => 'このファイルには写真とレシートは含まれません。パスワードで暗号化されています。';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items件 · $filesファイル · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items件 · $size';
  }

  @override
  String get restoreChoosePrompt => '復元するバックアップファイル（.swbackup）を選んでください。';

  @override
  String get restoreChooseFile => 'ファイルを選択';

  @override
  String restorePasswordPrompt(String name) {
    return '$nameのパスワードを入力してください';
  }

  @override
  String get restoreOpen => '開く';

  @override
  String get restoreWrongPassword => 'パスワードが違います';

  @override
  String get restoreErrCorrupted =>
      'バックアップファイルが破損しているか、不完全です。このスマートフォンのデータは変更されていません。';

  @override
  String get restoreErrNotBackup => 'Smart Warranty のバックアップではありません。';

  @override
  String get restoreErrNewer =>
      'このバックアップは新しいバージョンのアプリで作成されました。アプリを更新してからもう一度お試しください。';

  @override
  String get restoreNoFiles => 'このバックアップには写真やレシートが含まれていません。';

  @override
  String get restoreThumbsOnly => 'このバックアップの一部の写真はサムネイルのみです。';

  @override
  String get restoreUpdateExisting => 'バックアップの方が新しい場合、登録済みのアイテムを更新する';

  @override
  String get restoreAction => '復元';

  @override
  String get restoring => '復元しています…';

  @override
  String get restoreKeepOpenNote => '復元が完了するまでアプリを開いたままにしてください。';

  @override
  String restoreDoneTitle(int added) {
    return '$added件を復元しました';
  }

  @override
  String restoreDoneSkipped(int count) {
    return '登録済みの$count件をスキップしました';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '$count件を更新しました';
  }

  @override
  String restoreDoneFiles(int count) {
    return '$count件のファイルを復元できませんでした';
  }

  @override
  String restoreDamaged(int count) {
    return '破損した$count件のレコードは復元できません';
  }

  @override
  String get restoreFailedStorage =>
      '復元に必要な空き容量が足りません。このスマートフォンの空き容量を増やしてから、もう一度お試しください。データは変更されていません。';

  @override
  String get restoreRetryNote =>
      '前回の復元は完了しませんでした。データは変更されていません。もう一度試すにはパスワードを入力してください。';

  @override
  String get restoreChooseOther => '別のファイルを選択';

  @override
  String get backupBannerTitle => 'アイテムをバックアップしましょう';

  @override
  String get backupBannerBody =>
      '30日以上経過しました。スマートフォンを紛失してもレシートを失わないよう、バックアップを保存してください。';

  @override
  String get backupBannerAction => 'バックアップ';

  @override
  String get backupBannerDismiss => '閉じる';

  @override
  String get csvImportTitle => 'CSV を読み込む';

  @override
  String get csvExportTitle => 'CSV を書き出す';

  @override
  String get csvPickPrompt => 'CSV ファイルを選んでください。列は自動で対応付けられ、次の画面で調整できます。';

  @override
  String get csvPickAction => 'ファイルを選択';

  @override
  String get csvErrTooLarge => 'ファイルが5 MBを超えています。';

  @override
  String get csvErrUnreadable => 'ファイルを読み取れませんでした。';

  @override
  String get csvErrEmpty => 'ファイルにデータ行がありません。';

  @override
  String csvFileSummary(int rows, int columns) {
    return '$rows行 · $columns列';
  }

  @override
  String get csvAutoDetected => '自動認識済み';

  @override
  String get csvMapTitle => '列を Smart Warranty の項目に対応付ける';

  @override
  String get csvMapSkip => 'スキップ';

  @override
  String get csvMapUnrecognized => '認識できません';

  @override
  String get csvMapFileColumn => 'ファイルの列';

  @override
  String get csvMapNameRequired => '続けるには「名前」に列を対応付けてください';

  @override
  String get csvPreviewTitle => '最初の行のプレビュー';

  @override
  String csvPreviewRow(int row) {
    return '$row行目';
  }

  @override
  String csvImportRows(int count) {
    return '$count行を読み込む';
  }

  @override
  String get csvImportFailed => '読み込めませんでした。何も追加されていません。';

  @override
  String csvOverLimitTitle(int count) {
    return 'あと$count件の追加には Premium が必要です';
  }

  @override
  String get csvOverLimitBody => '無料プランで登録できるのは25件です。残りを追加するにはアップグレードしてください。';

  @override
  String get csvViewErrors => 'エラー行を表示';

  @override
  String get csvErrorsTitle => 'エラーのある行';

  @override
  String csvErrorRow(int row, String reasons) {
    return '$row行目：$reasons';
  }

  @override
  String get csvShareErrors => '共有';

  @override
  String get csvDone => '完了';

  @override
  String get csvRowDateInvalid => '日付が正しくありません';

  @override
  String get csvRowPriceUnreadable => '価格を読み取れません';

  @override
  String get csvRowMonthsUnreadable => '保証月数を読み取れません';

  @override
  String get csvRowCategoryTooLong => 'カテゴリ名が長すぎます';

  @override
  String get csvRowRoomTooLong => '部屋の名前が長すぎます';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => '名前';

  @override
  String get csvFieldCategory => 'カテゴリ';

  @override
  String get csvFieldRoom => '部屋';

  @override
  String get csvFieldBrand => 'ブランド';

  @override
  String get csvFieldModel => '型番';

  @override
  String get csvFieldSerial => 'シリアル番号';

  @override
  String get csvFieldBarcode => 'バーコード';

  @override
  String get csvFieldPurchaseDate => '購入日';

  @override
  String get csvFieldPrice => '価格';

  @override
  String get csvFieldCurrency => '通貨';

  @override
  String get csvFieldRetailer => '購入店';

  @override
  String get csvFieldInvoiceNo => '伝票番号';

  @override
  String get csvFieldWarrantyMonths => '保証月数';

  @override
  String get csvFieldWarrantyEnd => '保証終了日';

  @override
  String get csvFieldStatus => '状態';

  @override
  String get csvFieldNotes => 'メモ';

  @override
  String get csvExportDelimiter => '区切り文字';

  @override
  String get csvDelimComma => 'カンマ ( , )';

  @override
  String get csvDelimSemicolon => 'セミコロン ( ; )';

  @override
  String get csvExportHint => 'スプレッドシートで全部が1列に表示される場合は、セミコロンを使ってください。';

  @override
  String get csvExportAction => '書き出す';

  @override
  String get csvExportFailed => 'ファイルを書き出せませんでした。';

  @override
  String get settingsVersionTitle => 'バージョン';

  @override
  String get diagnosticsTitle => '診断';

  @override
  String get diagnosticsScheduled => '予約済みのリマインダー';

  @override
  String get diagnosticsSchedulerError => '最後のスケジューラーエラー';

  @override
  String get diagnosticsAppError => '最後のアプリエラー';

  @override
  String get diagnosticsNone => 'なし';

  @override
  String get diagnosticsDataSize => 'データサイズ';

  @override
  String get galleryTitle => 'デザインギャラリー';

  @override
  String get galleryItemFridge => '冷蔵庫';

  @override
  String get galleryItemWasher => '洗濯機';

  @override
  String get galleryItemMicrowave => '電子レンジ';

  @override
  String get galleryItemFan => '扇風機';

  @override
  String get galleryRoom => 'キッチン';

  @override
  String get galleryPaywallTitle => 'アイテムは25件まで';

  @override
  String get galleryPaywallBody => 'アップグレードすると、好きなだけ追加できます。';

  @override
  String get galleryButtonSave => '保存';

  @override
  String get galleryButtonTonal => 'トーナル';

  @override
  String get galleryButtonCancel => 'キャンセル';

  @override
  String get galleryButtonText => 'テキスト';

  @override
  String get galleryEmptyTitle => 'アイテムはまだありません';

  @override
  String get galleryEmptyBody => '最初のアイテムを追加して、保証を管理しましょう。';

  @override
  String get galleryEmptyAction => 'アイテムを追加';

  @override
  String get settingsSupportSection => 'サポート';

  @override
  String get feedbackTitle => 'フィードバックを送る';

  @override
  String get feedbackSubtitle => '端末情報を添えてメールを送ります';

  @override
  String get feedbackPreviewTitle => 'メールのプレビュー';

  @override
  String get feedbackPreviewNote => 'メールにはこの情報のみが含まれます。アイテムの情報は含まれません。';

  @override
  String feedbackDevice(String value) {
    return '端末：$value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android：$value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'アプリのバージョン：$value';
  }

  @override
  String feedbackLocale(String value) {
    return '言語：$value';
  }

  @override
  String get feedbackSend => '送信';

  @override
  String get feedbackSubject => 'Smart Warranty へのフィードバック';

  @override
  String feedbackNoMail(String email) {
    return 'メールアプリが見つかりません。アドレスをコピーしました：$email';
  }

  @override
  String get rateTitle => 'アプリを評価';

  @override
  String get shareTitle => '友だちに教える';

  @override
  String shareText(String url) {
    return '保証は Smart Warranty で管理しています。プライバシーが守られ、オフラインでも使えます：$url';
  }

  @override
  String get settingsLegalSection => '法的情報';

  @override
  String get privacyPolicyTitle => 'プライバシーポリシー';

  @override
  String get termsTitle => '利用規約';

  @override
  String get licensesTitle => 'オープンソースライセンス';

  @override
  String get settingsDangerSection => '危険な操作';

  @override
  String get wipeTitle => 'すべてのデータを削除';

  @override
  String get wipeSubtitle => 'この端末のアイテム、ファイル、設定をすべて消去します';

  @override
  String get wipeDialogTitle => 'すべてのデータを削除しますか？';

  @override
  String get wipeDialogBody =>
      'この端末のアイテム、写真、書類、リマインダー、設定がすべて消去され、元に戻せません。書き出し済みのバックアップ（.swbackup）と CSV ファイルは、保存した場所に残ります。Premium プランは Google Play アカウントに紐づいているため、影響を受けません。';

  @override
  String get wipeConfirmWord => '削除';

  @override
  String wipeTypePrompt(String word) {
    return '確認のため「$word」と入力してください';
  }

  @override
  String get wipeConfirmButton => 'すべて削除';

  @override
  String get wipeRunning => '削除しています…';

  @override
  String get wipeFailed => 'すべてを消去できませんでした。もう一度お試しください。';

  @override
  String get wipeRetry => 'もう一度試す';

  @override
  String get actionRetry => 'もう一度試す';

  @override
  String get actionGoBack => '戻る';

  @override
  String get unreadableTitle => '暗号化キーが失われました';

  @override
  String get unreadableBody =>
      'シリアル番号、請求書番号、メモ、添付ファイルは読み取れなくなりました。それ以外のデータは残せます。';

  @override
  String get unreadableAction => 'キーをリセット';

  @override
  String get keyResetDialogTitle => '暗号化キーをリセットしますか？';

  @override
  String get keyResetDialogLost => '削除されるもの: シリアル番号、請求書番号、メモ、添付ファイル、下書き。';

  @override
  String get keyResetDialogKept =>
      '残るもの: 名前、ブランド、モデル、購入日、価格、保証期限、リマインダー、カテゴリ、部屋。';

  @override
  String get keyResetFailed => 'キーをリセットできませんでした。もう一度お試しください。';

  @override
  String get keyResetBannerTitle => '暗号化キーをリセットしました';

  @override
  String get keyResetBannerBody => 'バックアップがある場合は、復元するとシリアル番号、メモ、添付ファイルを取り戻せます。';

  @override
  String restoreDoneRepaired(int count) {
    return '$count 件のアイテムのシリアル番号、メモ、ファイルが戻りました';
  }

  @override
  String get dbUnavailableTitle => 'データを開けません';

  @override
  String get dbUnavailableBody =>
      'データはこのスマートフォンに残っていますが、アプリで開けませんでした。アプリを再起動してもう一度お試しください。';

  @override
  String get dbUnavailableAction => 'アプリを再起動';

  @override
  String get keystoreStuckBody =>
      'アプリはまだ暗号化キーを読み取れません。スマートフォンを再起動してもう一度お試しください。それでも解決しない場合は、キーをリセットできます。シリアル番号、メモ、添付ファイルは削除され、それ以外はすべて保持されます。';

  @override
  String get dbMigrationFailedBody =>
      'このアップデートではデータを開けませんでした。データはこの端末に安全に残っています。修正版が出たらアプリを再度アップデートしてください。';

  @override
  String dbCorruptBody(String date) {
    return 'データファイルが破損しています。前回のアップデート前に作成された $date のコピーがこの端末に残っています。';
  }

  @override
  String get dbSnapshotRestoreAction => '以前のコピーを復元';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return '$date のコピーを復元しますか？';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return '$date 以降に追加したアイテムとファイルは失われます。その後アプリが再起動します。';
  }

  @override
  String get dbSnapshotRestoreConfirm => '復元して再起動';

  @override
  String get dbCorruptNoCopyBody =>
      'データファイルが破損していて開けません。ファイルはこのスマートフォンに残っています。バックアップファイルがあれば、そこから復元できます。';

  @override
  String get dbBackupRestoreAction => 'バックアップから復元';

  @override
  String get dbBackupRestoreTitle => 'バックアップから復元しますか？';

  @override
  String get dbBackupRestoreBody =>
      '破損したデータは削除されず、別に保管されます。アプリは空のデータで再起動し、復元画面を開きます。復元できるのはバックアップに含まれる内容だけです。.swbackup ファイルとそのパスワードを用意してください。言語、外観、アプリロックなどの設定はもう一度行う必要があります。復元画面を閉じると、空のデータで始まります。';

  @override
  String get dbBackupRestoreConfirm => '続行して再起動';

  @override
  String get settingsLanguageTitle => '言語';

  @override
  String get settingsLanguageSystem => 'システムのデフォルト';

  @override
  String get supportTitle => 'メーカーサポート';

  @override
  String get supportCall => '保証窓口に電話';

  @override
  String supportCallNumber(String phone) {
    return '$phone に電話';
  }

  @override
  String get supportWebsite => 'ウェブサイト';

  @override
  String get supportEmailAction => 'メールを送信';

  @override
  String supportVerifiedOn(String date) {
    return '$date に確認済み';
  }

  @override
  String supportSource(String date) {
    return 'Smart Warranty サポート窓口一覧（$date 更新）';
  }

  @override
  String get supportStale => '新しい版を取得できませんでした。保存済みのデータを表示しています。';

  @override
  String get supportNeedsBrand => 'このアイテムにはブランドがありません。';

  @override
  String supportNoBrand(String brand) {
    return '$brand のサポート情報はまだありません。';
  }

  @override
  String get supportNotPublished => 'この国のサポート窓口一覧はまだありません。';

  @override
  String get supportOffline => 'サポート窓口一覧を読み込めませんでした。接続を確認して再試行してください。';

  @override
  String get supportCountry => '国';

  @override
  String get supportCountryNeeded => 'メーカーサポートを表示するには国を選択してください。';

  @override
  String supportCountryChange(String country) {
    return '$country · 変更';
  }

  @override
  String get supportEditBrand => 'ブランドを編集';

  @override
  String get supportCountrySearch => '国を検索';

  @override
  String get supportChooseCountry => '国を選択';

  @override
  String get restoreStepFile => 'ファイル';

  @override
  String get restoreStepReview => '確認';

  @override
  String get restorePreviewNew => '新しいアイテム';

  @override
  String get restorePreviewExisting => '登録済み';

  @override
  String get restorePreviewMissing => '不足または破損したファイル';

  @override
  String get restorePreviewKept => 'そのまま残します';

  @override
  String get restorePreviewUpdated => 'バックアップの方が新しい場合は更新します';

  @override
  String get csvResultToAdd => '追加予定';

  @override
  String get csvDiscardTitle => '未保存のデータを破棄しますか？';

  @override
  String get csvResultAdded => '追加';

  @override
  String get csvResultDuplicates => '重複';

  @override
  String get csvResultErrors => 'エラー';

  @override
  String get csvExporting => '書き出し中…';

  @override
  String get paywallLoading => 'プランを読み込み中…';

  @override
  String get lockTimeoutNeedsLock => 'この時間を設定するにはアプリロックをオンにしてください';

  @override
  String get reportsEmptyTitle => 'レポートのデータがまだありません';

  @override
  String get reportsEmptyBody => 'アイテムと価格を追加すると、合計金額と保証の終了時期を確認できます。';

  @override
  String get csvPickHint => '名前の列は必須です。保存する前にプレビューを確認できます。';

  @override
  String get wizardStepBasic => '基本情報';

  @override
  String get wizardNext => '次へ';

  @override
  String get wizardBasicHint => '名前と保証期間だけで保存できます。';

  @override
  String get wizardAttachHint => 'レシートの写真があると保証の申請が簡単です。';

  @override
  String get wizardOptionalHint => '任意です。あとで入力できます。';

  @override
  String get detailSectionEmpty => 'まだ情報がありません';

  @override
  String get detailSectionAdd => '追加';

  @override
  String get codeOpenExisting => '登録済みの持ち物を開く';

  @override
  String get codeKeepCode => 'このコードをそのまま使う';

  @override
  String get noWarrantyTitle => '保証期間が未入力です';

  @override
  String get noWarrantyBody => 'この持ち物のリマインダーは届きません。';

  @override
  String get noWarrantySave => 'このまま保存';

  @override
  String get fieldResponsible => '担当者';

  @override
  String get noResponsible => '担当者なし';

  @override
  String get householdTitle => '家族のメンバー';

  @override
  String get householdLocalNote => 'この端末にのみ保存され、同期されません。';

  @override
  String get householdEmpty => 'メンバーはまだいません';

  @override
  String get householdEmptyBody => '世帯の人を追加すると、アイテムごとの担当者を設定できます。';

  @override
  String get householdAdd => 'メンバーを追加';

  @override
  String get newMemberTitle => '新しいメンバー';

  @override
  String get editMemberTitle => 'メンバーを編集';

  @override
  String get memberRoleLabel => '役割（任意）';

  @override
  String get errRoleTooLong => '役割は40文字以内にしてください';

  @override
  String get csvRowMemberTooLong => '担当者の名前が長すぎます';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアイテムの担当者が解除されます。',
      zero: '影響を受けるアイテムはありません。',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => '延長保証を追加';

  @override
  String get coverageAddReturn => '返品期限を追加';

  @override
  String get coverageKindExtended => '延長保証';

  @override
  String get coverageKindReturn => '返品期限';

  @override
  String get coverageNameLabel => '名前（任意）';

  @override
  String get coverageStartLabel => '開始日';

  @override
  String get coverageEndLabel => '終了日';

  @override
  String get coverageReturnEndLabel => '返品期限日';

  @override
  String get coverageProviderLabel => '提供元（任意）';

  @override
  String get coverageCostLabel => '費用（任意）';

  @override
  String coverageDaysChip(int count) {
    return '$count日';
  }

  @override
  String coverageMonthsChip(int count) {
    return '$countか月';
  }

  @override
  String coverageUntil(String date) {
    return '$dateまで';
  }

  @override
  String get coverageStateActive => '有効';

  @override
  String get coverageStateEnded => '終了';

  @override
  String get coverageStateUpcoming => '開始前';

  @override
  String get errCoverageEndRequired => '終了日を選択してください';

  @override
  String get errCoverageEndBeforeStart => '終了日が開始日より前です';

  @override
  String errTooManyCoverages(int max) {
    return '1つのアイテムにつき最大$max件まで';
  }

  @override
  String get errReturnWindowDuplicate => 'このアイテムにはすでに返品期限があります';

  @override
  String get detailSectionCoverage => 'その他の保証';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '返品期限まであと$days日',
      zero: '今日が返品期限です',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$itemは$dateまで返品できます。';
  }

  @override
  String get notifHiddenReturnBody => 'まもなく終了する返品期限があります。アプリを開いて確認してください。';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => '共有されたファイル';

  @override
  String sharedCount(int count) {
    return 'ファイル数：$count';
  }

  @override
  String sharedLeftOut(int count) {
    return '除外されたファイル：$count。';
  }

  @override
  String get sharedLimits => '1回の共有につき画像またはPDFを10件まで、各25 MBまでです。';

  @override
  String get sharedCreate => '新しいアイテムを作成';

  @override
  String get sharedAttach => '既存のアイテムに添付';

  @override
  String get sharedPickItem => 'アイテムを選択';

  @override
  String get sharedAttachAction => '添付';

  @override
  String get sharedWaiting => '共有されたファイルが待機中です。ここでの操作が終わると表示されます。';

  @override
  String sharedAttached(String name, int count) {
    return '「$name」に添付したファイル：$count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return '添付したファイル：$saved/$total';
  }

  @override
  String get sweepTitle => '部屋ごとに追加';

  @override
  String get sweepHint => '家の中を回って、アイテムを1つずつ撮影';

  @override
  String get sweepPickRoom => '今いる部屋はどこですか？';

  @override
  String get sweepNext => '次のアイテム';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアイテムを追加しました',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアイテムに保証がありません。期限前に通知を受け取るには追加してください。',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => 'ホームへ';

  @override
  String get sweepAnotherRoom => '別の部屋を追加';

  @override
  String get sameReceiptTitle => '同じレシートのアイテムを追加';

  @override
  String sameReceiptPriceOf(String name) {
    return '$nameの価格';
  }

  @override
  String get sameReceiptPriceHint => 'レシートの合計金額の可能性があります。このアイテムだけの価格に変更してください。';

  @override
  String get scanLabelAction => '本体ラベルをスキャン';

  @override
  String get readAgainAction => 'もう一度読み取る';

  @override
  String get readSheetTitle => '読み取った情報';

  @override
  String get readCheckHint => 'コードを現物と見比べてください。0とO、1とIは間違えやすい文字です。';

  @override
  String readCurrentValue(String value) {
    return '保存済み: $value';
  }

  @override
  String get readReceiptTotal => 'レシートの合計';

  @override
  String get readApply => '適用';

  @override
  String get readNothing => '情報を読み取れませんでした。近くからはっきり撮った写真が最適です。';

  @override
  String get readNothingNew => '新しい情報はありません。すべて保存済みです。';

  @override
  String get missingLabel => '不足';

  @override
  String get missingWarranty => '保証なし';

  @override
  String get missingReceipt => 'レシートなし';

  @override
  String get missingPhoto => '写真なし';

  @override
  String get missingSerial => 'シリアル番号なし';

  @override
  String healthScore(int percent) {
    return '記録の完成度 $percent%';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '保証のないアイテム $count件',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'レシートのないアイテム $count件',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '写真のないアイテム $count件',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => '今月のまとめ';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今後$days日以内に終了する保証 $count件',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '情報が不足しているアイテム $count件',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => '30日以上バックアップしていません';

  @override
  String get setDigest => '月次まとめ';

  @override
  String get setDigestHint => '毎月1日。お知らせがない月は送りません';

  @override
  String get checkupTitle => '保証が切れる前の点検';

  @override
  String get checkupOk => '問題なし';

  @override
  String get checkupProblem => '問題あり';

  @override
  String get checkupAllGood => 'すべて問題なし';

  @override
  String get checkupHint => 'すべての項目に答えると完了できます。';

  @override
  String get checkupClaim => '保証を申請する';

  @override
  String get checkupContactSeller => '購入した店に連絡し、手元にある購入時の書類をお持ちください。';

  @override
  String get checkupDisclaimer =>
      'これはご自身で点検するための目安です。専門の技術者やメーカーの保証条件に代わるものではありません。機器を分解しないでください。';

  @override
  String get checkupAllGoodSnack => 'すべて良好です';

  @override
  String get notifActionCheck => '点検する';

  @override
  String get checkScreen => '画面にドット抜け、線、シミがない';

  @override
  String get checkTvSpeakers => 'スピーカーの音がはっきりしていて、雑音がない';

  @override
  String get checkTvPorts => 'HDMIとUSBの端子が機器を認識する';

  @override
  String get checkTvWifi => 'Wi-Fiの接続が安定している';

  @override
  String get checkTvRemote => 'リモコンとボタンが使える';

  @override
  String get checkTouch => '画面のどの隅でもタッチが反応する';

  @override
  String get checkBattery => 'バッテリーの減りが早くなく、膨らんでもいない';

  @override
  String get checkCharging => '充電が安定している';

  @override
  String get checkSoundAndCamera => 'スピーカー、マイク、カメラが使える';

  @override
  String get checkKeyboard => 'キーボードとタッチパッドが使える';

  @override
  String get checkLaptopPorts => '充電とすべての端子が使える';

  @override
  String get checkLaptopHeat => 'ファンが静かで、熱くなりすぎない';

  @override
  String get checkCooling => '早く均一に冷える';

  @override
  String get checkDripping => '室内機から水が垂れない';

  @override
  String get checkNoise => '異常な音や振動がない';

  @override
  String get checkSmell => '異臭がない';

  @override
  String get checkAcRemote => 'リモコンとすべての運転モードが使える';

  @override
  String get checkWashCycle => '洗い、すすぎ、脱水が最後まで終わる';

  @override
  String get checkWaterLeak => '水漏れがない';

  @override
  String get checkDoorSeal => '扉とパッキンがしっかり閉まる';

  @override
  String get checkControls => 'ボタンと操作パネルが使える';

  @override
  String get checkFridgeCold => '冷蔵室と冷凍室が十分に冷えている';

  @override
  String get checkFrost => '異常な水たまりや霜がない';

  @override
  String get checkLightAndPanel => '照明と操作パネルが使える';

  @override
  String get checkLikeNew => '新品のときと同じように使える';

  @override
  String get checkDamage => 'ひび、ゆるみ、変形がない';

  @override
  String get checkMovingParts => 'ボタン、鍵、可動部が正常に動く';

  @override
  String get checkUnusualSigns => '異常な音、におい、熱がない';

  @override
  String get checkAccessories => '付属品がまだ使える';

  @override
  String get claimTitle => '故障しましたか？';

  @override
  String claimRow(String status) {
    return '保証申請：$status';
  }

  @override
  String get claimStatusDraft => '未送信';

  @override
  String get claimStatusSubmitted => '送信済み';

  @override
  String get claimStatusResolved => '完了';

  @override
  String get claimStatusRejected => '却下';

  @override
  String get claimCoverTitle => 'まだ保証期間内ですか？';

  @override
  String get claimCoverOwn => '本体の保証の対象です';

  @override
  String claimReturnOpen(String date) {
    return '$dateまで返品できます';
  }

  @override
  String get claimPapersTitle => '書類';

  @override
  String get claimPaperHave => 'あり';

  @override
  String get claimPaperMissing => 'なし';

  @override
  String get claimContactTitle => '連絡先';

  @override
  String claimContactSeller(String retailer) {
    return '購入先：$retailer';
  }

  @override
  String get claimFaultTitle => '不具合の内容';

  @override
  String get claimFaultHint => '不具合の内容と発生する状況を入力してください';

  @override
  String claimFaultPhotos(int count, int max) {
    return '不具合の写真（$count/$max）';
  }

  @override
  String get claimAddPhoto => '写真を追加';

  @override
  String get kindFaultPhoto => '不具合の写真';

  @override
  String get claimRecordTitle => '申請を記録';

  @override
  String get claimFieldStatus => '状態';

  @override
  String get claimFieldDate => '送信日';

  @override
  String get claimFieldReference => '受付番号';

  @override
  String get claimFollowUp => 'フォローアップを通知する';

  @override
  String get claimFollowUpDate => '通知日';

  @override
  String get claimFollowUpTitle => '保証申請の状況を確認する';

  @override
  String get claimMarkSent => '送信済みにする';

  @override
  String get claimSaved => '保存しました';

  @override
  String get claimClosedSnack => '申請を完了しました';

  @override
  String get claimDelete => '申請を削除';

  @override
  String get claimDeleteConfirm => 'この申請と不具合の写真を削除しますか？';

  @override
  String claimCheckFailed(String text) {
    return '問題あり：$text';
  }

  @override
  String get claimPackTitle => '保証申請書類';

  @override
  String get claimPackAction => '書類を書き出す';

  @override
  String get claimPackMainWarranty => '本体保証';

  @override
  String get claimPackWarning =>
      'このファイルにはシリアル番号、レシート、不具合の写真が含まれます。メーカーまたは販売店にのみ共有してください。';

  @override
  String get claimPackSave => '端末に保存';

  @override
  String get claimLookup => 'メーカーのサイトで保証を確認';

  @override
  String get claimLookupHint => 'シリアル番号を自動でコピーします';

  @override
  String get serviceTitle => '修理・サービス履歴';

  @override
  String serviceRow(int count) {
    return '修理・サービス履歴（$count）';
  }

  @override
  String get serviceEmptyTitle => '修理の記録はまだありません';

  @override
  String get serviceEmptyBody => '修理を記録すると、日付・費用・請求書をこのアイテムと一緒に保管できます。';

  @override
  String get repairTitle => '修理';

  @override
  String get repairAdd => '修理を追加';

  @override
  String get repairFieldDate => '修理日';

  @override
  String get repairFieldDescription => '修理内容';

  @override
  String get repairDescriptionHint => '例：電源基板を交換';

  @override
  String get repairErrDescription => '修理内容を入力してください';

  @override
  String get repairMoreDetails => '詳細を追加';

  @override
  String get repairFieldProvider => '修理した店';

  @override
  String get repairFieldCost => '費用';

  @override
  String get repairFieldWarrantyEnd => '修理保証の期限';

  @override
  String get repairErrWarrantyEnd => '修理日以降の日付にしてください';

  @override
  String repairWarrantyUntil(String date) {
    return '修理保証：$dateまで';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get repairAddBill => '請求書を追加';

  @override
  String get repairSaved => '修理を保存しました';

  @override
  String get repairDelete => '修理を削除';

  @override
  String get repairDeleteConfirm => 'この修理と請求書を削除しますか？';

  @override
  String get claimRecordRepairTitle => '修理を記録しますか？';

  @override
  String get claimRecordRepairBody => 'この修理の日付・費用・請求書をアイテムと一緒に保管します。';

  @override
  String get claimRecordRepairSkip => 'あとで';

  @override
  String get notifRepairTitle => '修理保証がまもなく終了します';

  @override
  String get notifRepairTitleToday => '修理保証は本日終了します';

  @override
  String notifRepairBody(String item, String date) {
    return '$item：修理の保証は$dateまでです。';
  }

  @override
  String get repairRemindPro => 'Premium でリマインダーを受け取る';

  @override
  String get benefitMaintenance => 'メンテナンス計画が無制限';

  @override
  String get maintTitle => 'メンテナンス';

  @override
  String maintRow(int count) {
    return 'メンテナンス（$count）';
  }

  @override
  String get maintSuggestRow => '定期的に必要な作業を見る';

  @override
  String get maintSuggestHint => '提案 – 変更できます';

  @override
  String get maintAdd => '追加';

  @override
  String get maintAddOwn => '別の作業を追加';

  @override
  String maintAdded(String title) {
    return '$titleを追加しました';
  }

  @override
  String get maintEmptyTitle => 'メンテナンスの予定はありません';

  @override
  String get maintEmptyBody => '掃除や点検など、繰り返す作業を追加してください。';

  @override
  String get maintRecordDate => '実施日';

  @override
  String get maintRecordPlace => '実施者';

  @override
  String get maintRecordDelete => 'メンテナンス記録を削除';

  @override
  String get maintRecordDeleteConfirm => 'このメンテナンス記録を削除しますか？計画は残ります。';

  @override
  String get taskAcFilter => 'エアコンのフィルター掃除';

  @override
  String get taskAcService => 'エアコンの総合点検';

  @override
  String get taskWaterFilter => '浄水フィルターの交換';

  @override
  String get taskWaterTank => '水タンクの掃除';

  @override
  String get taskWasherDrum => '洗濯槽の掃除';

  @override
  String get taskWasherFilter => '排水フィルターの掃除';

  @override
  String get taskFridgeSeal => 'ドアパッキンの掃除';

  @override
  String get taskFridgeCoil => 'コンデンサーの掃除';

  @override
  String get taskTyres => 'タイヤの点検';

  @override
  String get taskVehicleService => '車の定期点検';

  @override
  String get taskLaptopVents => '通気口の掃除';

  @override
  String get calendarAdd => 'カレンダーに追加';

  @override
  String calendarEventTitle(String item) {
    return '$item：保証終了';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item：$task';
  }

  @override
  String get notifAutoBackupTitle => '自動バックアップが動作していません';

  @override
  String get notifAutoBackupBodyAction =>
      'アプリを開いて、バックアップ先のフォルダを選び直すか、バックアップのパスワードを入力してください。';

  @override
  String get notifAutoBackupBodyWaiting =>
      '3 日間バックアップを保存できていません。アプリを開いて、バックアップ先のフォルダを確認してください。';

  @override
  String get benefitAutoBackup => '自動バックアップ（複数のバージョンを保存）';

  @override
  String get autoBackupTitle => '自動バックアップ';

  @override
  String get autoBackupRowOff => '選んだフォルダにバックアップを自動で保存します';

  @override
  String get autoBackupRowPaused => '一時停止中';

  @override
  String get autoBackupRowNotWorking => '動作していません';

  @override
  String get autoBackupIntro =>
      'Smart Warranty は、データに変更があったときに、毎日または毎週、選んだフォルダに暗号化したバックアップを保存します。パスワードがなければ、誰もファイルを開けません。';

  @override
  String get autoBackupPausedTitle => '暗号化キーのリセット後、一時停止しています';

  @override
  String get autoBackupPausedBody =>
      'フォルダにすでにあるバックアップには、写真とレシートが残っています。必要な場合は先に復元してください。新しいバックアップは古いものを置き換えていきます。';

  @override
  String get autoBackupResume => 'バックアップを再開';

  @override
  String get autoBackupNoPremiumTitle => 'Premium が終了したため一時停止しています';

  @override
  String get autoBackupNoPremiumBody =>
      'フォルダ、パスワード、保存済みのバックアップはそのまま残ります。Premium を更新すると、自動バックアップが再開します。';

  @override
  String get autoBackupFolderLostTitle => 'バックアップ先のフォルダにアクセスできません';

  @override
  String get autoBackupFolderLostBody =>
      'アプリがフォルダにアクセスできなくなったか、フォルダが削除されました。フォルダを選び直してください。パスワードは変わりません。';

  @override
  String get autoBackupKeyLostTitle => 'バックアップのパスワードを設定し直してください';

  @override
  String get autoBackupKeyLostBody =>
      'このスマホには、自動バックアップのキーが残っていません。続けるには、パスワードを設定し直してください。';

  @override
  String get autoBackupFailingBody =>
      '数日間、バックアップを保存できていません。フォルダが残っていて空き容量があるか確認してから、今すぐバックアップしてください。';

  @override
  String get autoBackupRetrying => '前回のバックアップを保存できませんでした。アプリが自動で再試行します。';

  @override
  String get autoBackupOnDeviceTitle => 'バックアップはこのスマホ本体にあります';

  @override
  String get autoBackupOnDeviceBody =>
      'スマホを紛失したり故障したりすると、バックアップも失われます。SDカード上のフォルダか、別のアプリがクラウドに同期するフォルダを選ぶか、ときどき別の場所にもバックアップを保存してください。';

  @override
  String autoBackupVersions(int count) {
    return 'フォルダ内のバックアップ：$count件';
  }

  @override
  String get autoBackupNow => '今すぐバックアップ';

  @override
  String get autoBackupRunning => 'バックアップ中…';

  @override
  String get autoBackupSaved => 'バックアップを保存しました';

  @override
  String get autoBackupUpToDate => 'すでに最新です';

  @override
  String get autoBackupBusy => '別のバックアップまたは復元を実行中です。しばらくしてからもう一度お試しください。';

  @override
  String get autoBackupFailed => 'バックアップを保存できませんでした';

  @override
  String get autoBackupOptions => 'スケジュールと内容';

  @override
  String get autoBackupFrequency => '頻度';

  @override
  String get autoBackupDaily => '毎日';

  @override
  String get autoBackupWeekly => '毎週';

  @override
  String get autoBackupKeep => '保存するバックアップの数';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return '1件あたり約 $size × $count件';
  }

  @override
  String get autoBackupFolderSection => 'フォルダとパスワード';

  @override
  String get autoBackupFolder => 'フォルダ';

  @override
  String get autoBackupChangeFolderTitle => 'フォルダを変更しますか？';

  @override
  String get autoBackupChangeFolderBody =>
      '現在のフォルダにあるバックアップはそのまま残ります。新しいフォルダには完全なバックアップを保存します。';

  @override
  String get autoBackupChooseFolder => 'フォルダを選ぶ';

  @override
  String get autoBackupCheckPassword => 'パスワードを確認';

  @override
  String get autoBackupCheckRight => 'パスワードは正しいです';

  @override
  String get autoBackupCheckWrong => 'バックアップのパスワードではありません';

  @override
  String get autoBackupChangePassword => 'パスワードを変更';

  @override
  String get autoBackupChangePasswordNote =>
      '新しいパスワードは、これから作成するバックアップに使われます。すでにフォルダにあるバックアップは、これまでのパスワードで開きます。';

  @override
  String get autoBackupPasswordChanged => 'パスワードを変更しました';

  @override
  String get autoBackupOffTitle => '自動バックアップをオフにしますか？';

  @override
  String get autoBackupOffBody =>
      '保存済みのバックアップはフォルダに残ります。もう一度オンにするには、パスワードの設定とフォルダの選択が再度必要です。';

  @override
  String get autoBackupOffConfirm => 'オフにする';

  @override
  String get autoBackupFolderHeading => 'バックアップの保存先を選んでください';

  @override
  String get autoBackupFolderHintOwn =>
      '専用のフォルダを作成するか選んでください（例：Documents/SmartWarranty）。';

  @override
  String get autoBackupFolderHintSafe =>
      'スマホを紛失しても安全なように、SDカード上のフォルダか、別のアプリがクラウドに同期するフォルダを選んでください。';

  @override
  String get backupBannerBodyOnDevice =>
      '自動バックアップはこのスマホに保存されています。別の場所にもバックアップを保存してください。';

  @override
  String get autoBackupNoticeBody => '確認するまで、新しいバックアップは保存されません。';

  @override
  String get autoBackupInvite => '自動バックアップをオンにする';

  @override
  String get diagnosticsAutoBackupError => '自動バックアップのエラー';

  @override
  String get ownershipTitle => '所有コスト';

  @override
  String get ownershipLocked => 'Premium で持ち物の本当のコストを確認';

  @override
  String get ownershipOpen => '詳細を見る';

  @override
  String get ownershipSpent => '支出の合計';

  @override
  String get ownershipPurchase => '購入';

  @override
  String ownershipPerYear(String amount) {
    return '年あたり $amount';
  }

  @override
  String get ownershipByYear => '年別の支出';

  @override
  String get ownershipByCategory => 'カテゴリ別の支出';

  @override
  String get ownershipNoDate => '日付なし';

  @override
  String ownershipCovered(String percent) {
    return '購入金額の $percent が保証期間内です';
  }

  @override
  String get ownershipItems => '年あたりのコスト順';

  @override
  String get ownershipEstimate => '現在の推定価値';

  @override
  String get ownershipEstimateNote =>
      'カテゴリの耐用年数にわたって購入価格を均等に減らした推定値です。査定額ではありません。';

  @override
  String ownershipUndated(String items) {
    return '購入日のない$itemsは推定していません';
  }

  @override
  String get ownershipLifetimes => '耐用年数';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count年',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return '修理費が購入価格の $percent になりました。新品の価格と比べてみてください。';
  }

  @override
  String get benefitOwnership => '所有コスト:修理・メンテナンス・価値';
}
