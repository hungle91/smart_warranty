// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => '홈';

  @override
  String get homeEmpty => '아직 물품이 없어요';

  @override
  String get settingsTitle => '설정';

  @override
  String get categoriesAndRooms => '카테고리 및 방';

  @override
  String get categoriesTab => '카테고리';

  @override
  String get roomsTab => '방';

  @override
  String get unnamedItem => '이름 없음';

  @override
  String get uncategorized => '미분류';

  @override
  String get createNew => '새로 만들기';

  @override
  String get searchHint => '검색';

  @override
  String get noResults => '일치하는 결과가 없어요';

  @override
  String get actionRename => '이름 변경';

  @override
  String get actionHide => '숨기기';

  @override
  String get actionUnhide => '표시';

  @override
  String get actionDelete => '삭제';

  @override
  String get actionCancel => '취소';

  @override
  String get actionSave => '저장';

  @override
  String get hiddenBadge => '숨김';

  @override
  String get newCategoryTitle => '새 카테고리';

  @override
  String get newRoomTitle => '새 방';

  @override
  String get renameTitle => '이름 변경';

  @override
  String get nameLabel => '이름';

  @override
  String get errNameRequired => '이름을 입력해 주세요';

  @override
  String get errNameTooLong => '이름은 40자 이하로 입력해 주세요';

  @override
  String get errNameDuplicate => '이미 사용 중인 이름이에요';

  @override
  String get errGeneric => '문제가 생겼어요. 다시 시도해 주세요.';

  @override
  String deleteTitle(String name) {
    return '\"$name\"을(를) 삭제할까요?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '물품 $count개가 미분류로 이동해요.',
      zero: '영향을 받는 물품이 없어요.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'TV';

  @override
  String get catMobile => '휴대폰';

  @override
  String get catLaptop => '컴퓨터';

  @override
  String get catAirConditioner => '에어컨';

  @override
  String get catWashingMachine => '세탁기';

  @override
  String get catRefrigerator => '냉장고';

  @override
  String get catWaterPurifier => '정수기';

  @override
  String get catVehicle => '차량';

  @override
  String get catElectrical => '전기 설비 / 인버터';

  @override
  String get catFurniture => '가구';

  @override
  String get catTools => '공구';

  @override
  String get catJewelry => '보석류';

  @override
  String get catOther => '기타';

  @override
  String get roomLiving => '거실';

  @override
  String get roomBedroom => '침실';

  @override
  String get roomKitchen => '주방';

  @override
  String get roomBathroom => '욕실';

  @override
  String get roomOffice => '서재';

  @override
  String get roomGarage => '차고';

  @override
  String get roomBalcony => '발코니';

  @override
  String get itemFormNewTitle => '물품 추가';

  @override
  String get itemFormEditTitle => '물품 수정';

  @override
  String get closeTooltip => '닫기';

  @override
  String get fieldName => '물품 이름';

  @override
  String get requiredMark => '필수';

  @override
  String get fieldCategory => '카테고리';

  @override
  String get fieldRoom => '방';

  @override
  String get sectionPurchase => '구매 정보';

  @override
  String get fieldPurchaseDate => '구매일';

  @override
  String get fieldPrice => '가격';

  @override
  String get fieldCurrency => '통화';

  @override
  String get fieldRetailer => '구매처';

  @override
  String get sectionWarranty => '보증';

  @override
  String get modeMonths => '개월 수';

  @override
  String get modeUntil => '만료일';

  @override
  String get fieldMonths => '개월 수';

  @override
  String get monthsSuffix => '개월';

  @override
  String get fieldExpiryDate => '보증 만료일';

  @override
  String warrantyExpires(String date) {
    return '만료: $date';
  }

  @override
  String get sectionProduct => '제품 정보';

  @override
  String get fieldBrand => '브랜드';

  @override
  String get fieldModel => '모델';

  @override
  String get fieldSerial => '일련번호';

  @override
  String get fieldBarcode => '바코드';

  @override
  String get fieldInvoiceNo => '영수증 번호';

  @override
  String get fieldNotes => '메모';

  @override
  String get clearDate => '날짜 지우기';

  @override
  String get errItemNameTooLong => '이름은 160자 이하로 입력해 주세요';

  @override
  String get errPurchaseInFuture => '구매일은 미래 날짜로 지정할 수 없어요';

  @override
  String get errNeedPurchaseDate => '만료일을 계산하려면 구매일이 필요해요';

  @override
  String get errEndBeforePurchase => '만료일은 구매일보다 앞설 수 없어요';

  @override
  String get errPriceNegative => '가격은 음수일 수 없어요';

  @override
  String get errPriceInvalid => '올바른 금액을 입력해 주세요';

  @override
  String get errMonthsRange => '0~600개월 사이로 입력해 주세요';

  @override
  String errFieldTooLong(int max) {
    return '너무 길어요(최대 $max자)';
  }

  @override
  String get discardTitle => '변경 사항을 버릴까요?';

  @override
  String get discardKeepEditing => '계속 수정';

  @override
  String get discardConfirm => '버리기';

  @override
  String get draftFoundTitle => '저장하지 않은 임시 저장본이 있어요';

  @override
  String get draftRestore => '복원';

  @override
  String get saveErrNotFound => '이 물품은 더 이상 존재하지 않아요.';

  @override
  String get saveErrStale => '이 물품이 다른 곳에서 변경되었어요. 뒤로 가서 다시 열어 주세요.';

  @override
  String get saveErrCrypto => '암호화된 데이터를 보호하거나 읽을 수 없어요.';

  @override
  String get saveErrStorage => '저장 공간이 부족해요.';

  @override
  String get loadErrCrypto => '암호화된 데이터를 읽을 수 없어요. 백업에서 복원해 주세요.';

  @override
  String get loadErrNotFound => '물품을 찾을 수 없어요.';

  @override
  String get navReminders => '알림 일정';

  @override
  String get navReports => '리포트';

  @override
  String get emptyHomeTitle => '가장 비싼 물품부터 시작해 보세요';

  @override
  String get emptyHomeBody =>
      '첫 물품을 추가하면 Smart Warranty가 보증을 관리하고 만료 전에 알려 드려요.';

  @override
  String get emptyHomeAction => '물품 추가';

  @override
  String get homeGreetingMorning => '좋은 아침이에요';

  @override
  String get homeGreetingNoon => '좋은 점심이에요';

  @override
  String get homeGreetingAfternoon => '좋은 오후예요';

  @override
  String get homeGreetingEvening => '좋은 저녁이에요';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => '물품 추가';

  @override
  String get quickAddScanReceipt => '영수증 스캔';

  @override
  String get quickAddScanReceiptHint => '이름, 날짜, 가격을 자동으로 입력해요';

  @override
  String get quickAddManual => '직접 입력';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이번 달 무료 스캔 $count회 남음',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => '이번 달 무료 스캔을 모두 사용했어요';

  @override
  String quickAddOcrBadge(int count) {
    return '$count회 남음';
  }

  @override
  String get quickAddManualHint => '이름만 입력하세요';

  @override
  String get quickAddPickPhoto => '사진';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr => '파일은 첨부만 되며 자동으로 읽지 않습니다';

  @override
  String get receiptTip => '밝은 곳에서 어두운 바닥 위에 영수증을 놓아 주세요';

  @override
  String get cameraPrimerBody => '영수증을 촬영하도록 카메라 접근을 허용할까요? 사진은 이 기기에만 저장돼요.';

  @override
  String get cameraDeniedBody => '카메라 접근이 허용되지 않았어요. 기존 사진은 선택할 수 있어요.';

  @override
  String get cameraBlockedBody =>
      '카메라 접근이 꺼져 있어요. 시스템 설정에서 켜거나 기존 사진을 선택해 주세요.';

  @override
  String get cameraAllow => '허용';

  @override
  String get cameraChoosePhoto => '사진 선택';

  @override
  String get openSettings => '설정 열기';

  @override
  String get actionClose => '닫기';

  @override
  String get fabAddItem => '물품 추가';

  @override
  String itemDeleted(String name) {
    return '$name을(를) 삭제했어요';
  }

  @override
  String get actionUndo => '실행 취소';

  @override
  String get actionRestore => '복원';

  @override
  String get recentlyDeletedTitle => '최근 삭제한 항목';

  @override
  String get recentlyDeletedEmpty => '삭제한 항목이 없어요';

  @override
  String get recentlyDeletedNote => '삭제한 물품은 30일 동안 보관되어 복원할 수 있어요.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 남음',
    );
    return '$date 삭제 · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return '$name을(를) 복원했어요';
  }

  @override
  String restoreItemSemantics(String name) {
    return '$name 복원';
  }

  @override
  String get actionEdit => '수정';

  @override
  String menuActionsFor(String name) {
    return '$name 작업';
  }

  @override
  String get menuActions => '작업';

  @override
  String get statusActive => '보증 중';

  @override
  String get statusExpiringSoon => '곧 만료';

  @override
  String get statusExpired => '보증 만료';

  @override
  String get statusNone => '보증 정보 없음';

  @override
  String get remainingLastDay => '오늘이 보증 마지막 날이에요';

  @override
  String get expiredYesterday => '어제 만료되었어요';

  @override
  String get warrantyNoInfo => '아직 보증 정보가 없어요';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개월',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count년',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return '$text 남음';
  }

  @override
  String expiredAgo(String text) {
    return '$text 전에 만료됨';
  }

  @override
  String get attachStripLabel => '첨부 파일';

  @override
  String get attachAddPhoto => '사진';

  @override
  String get attachAddReceipt => '영수증';

  @override
  String get attachSheetTitle => '파일 추가';

  @override
  String get attachKindHeading => '파일 종류';

  @override
  String get kindPhoto => '사진';

  @override
  String get kindReceipt => '영수증';

  @override
  String get kindWarrantyCard => '보증서';

  @override
  String get kindManual => '사용 설명서';

  @override
  String get kindServiceBill => '수리 내역서';

  @override
  String get kindOther => '기타';

  @override
  String get attachSourceCamera => '사진 촬영';

  @override
  String get attachSourceGallery => '사진 선택';

  @override
  String get attachSourcePdf => 'PDF 선택';

  @override
  String get attachRemove => '파일 삭제';

  @override
  String get attachProcessing => '파일을 처리하고 있어요';

  @override
  String get actionProcessing => '처리 중';

  @override
  String get attachErrStorageFull => '저장 공간이 가득 찼어요. 공간을 확보한 뒤 다시 시도해 주세요.';

  @override
  String get attachErrTooLarge => '파일이 너무 커요(최대 25MB).';

  @override
  String get attachErrUnsupported => 'JPEG, PNG, WebP, PDF 파일만 지원해요.';

  @override
  String get attachErrCorrupt => '이 파일을 읽을 수 없어요.';

  @override
  String get attachErrNotFound => '파일을 찾을 수 없습니다.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '물품은 저장했지만 파일 $count개를 첨부하지 못했어요.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => '복제';

  @override
  String get actionShareInfo => '정보 공유';

  @override
  String savedNamed(String name) {
    return '$name 저장됨';
  }

  @override
  String get itemDuplicated => '물품을 복제했어요';

  @override
  String get openInvoice => '영수증 열기';

  @override
  String get addWarrantyInfo => '보증 추가';

  @override
  String get detailSectionProduct => '제품';

  @override
  String get serialShow => '표시';

  @override
  String get serialHide => '숨기기';

  @override
  String get serialCopy => '복사';

  @override
  String get serialCopied => '일련번호를 복사했어요';

  @override
  String itemCopyName(String name) {
    return '$name (사본)';
  }

  @override
  String attachGridTitle(int count) {
    return '사진 및 문서 ($count)';
  }

  @override
  String get viewerActionShare => '공유';

  @override
  String get viewerActionChangeKind => '종류 변경';

  @override
  String get viewerChangeKindTitle => '파일 종류 변경';

  @override
  String get viewerEncryptedNote => '파일은 이 기기에서 암호화돼요. 공유하면 복호화된 사본이 전송돼요.';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return '$page페이지';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return '$page/$total페이지';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return '$total페이지 중 $page페이지';
  }

  @override
  String viewerPdfTruncated(int count) {
    return '처음 $count페이지만 표시해요';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, 파일 $total개 중 $index번째';
  }

  @override
  String get homeSearchHint => '물품, 브랜드, 일련번호 검색…';

  @override
  String get clearSearch => '검색어 지우기';

  @override
  String get filterAll => '전체';

  @override
  String get sortLabel => '정렬';

  @override
  String get sortExpiry => '만료 임박순';

  @override
  String get sortName => '이름';

  @override
  String get sortPurchaseDate => '구매일';

  @override
  String get sortPrice => '가격';

  @override
  String get noMatchesTitle => '물품을 찾을 수 없어요';

  @override
  String get clearFilters => '필터 지우기';

  @override
  String get settingsExpiringTitle => '\"곧 만료\" 기준';

  @override
  String get settingsExpiringHint => '보증 만료까지 이 일수 이내로 남은 물품은 곧 만료로 표시돼요.';

  @override
  String get attentionTitle => '확인이 필요해요';

  @override
  String get overviewSubtitle => '모든 보증을 한곳에서';

  @override
  String get ringCaption => '보증 중';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '기한이 있는 항목의 $percent%가 보증 중($tracked개 중 $inWarranty개): 여유 있음 $active개, 곧 만료 $soon개, 만료 $expired개';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return '기한이 있는 $tracked개 중 $inWarranty개 보증 중';
  }

  @override
  String get overviewLegendActive => '여유 있음';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count개, 탭하여 필터링';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => '구매한 물건의 총 가치';

  @override
  String get reportsAddPrice => '구매 가격을 추가하면 총 금액을 볼 수 있어요';

  @override
  String reportsActive(int count) {
    return '보증 중 $count개';
  }

  @override
  String get reportsTimelineTitle => '향후 12개월 내 보증 만료';

  @override
  String reportsTimelinePeak(String month, int count) {
    return '최다: $month, $count개';
  }

  @override
  String get reportsTimelineNone => '향후 12개월 내 만료되는 보증이 없습니다';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      '앞으로 12개월 동안의 보증 만료를 보여 주는 막대 차트예요. 월별 내용은 아래 표에서 확인할 수 있어요.';

  @override
  String get reportsTableToggle => '표로 보기';

  @override
  String get reportsTableMonth => '월';

  @override
  String get reportsTableCount => '만료 예정 물품';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: $count개';
  }

  @override
  String get reportsBreakdownTitle => '방별';

  @override
  String get benefitBreakdown => '방별·카테고리별 금액 분포';

  @override
  String get reportsBreakdownByCategory => '카테고리별';

  @override
  String get reportsNoRoom => '방 없음';

  @override
  String reportsBreakdownRest(int count) {
    return '기타 ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return '다른 통화의 $items는 포함되지 않음';
  }

  @override
  String get reportsBreakdownLocked => 'Premium으로 방마다 가치를 확인하세요';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => '보험용 PDF 리포트 내보내기';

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
  String get reportExportTitle => '보험용 PDF 리포트';

  @override
  String get reportScopeTitle => '포함할 내용';

  @override
  String get reportScopeStatus => '상태';

  @override
  String get reportScopePick => '선택…';

  @override
  String get reportOptPhotos => '물품 사진 포함';

  @override
  String get reportOptReceipts => '부록에 영수증 포함';

  @override
  String get reportOptMask => '일련번호 가리기';

  @override
  String get reportOptMaskHint => '마지막 4자만 표시돼요';

  @override
  String get reportOptOwner => '소유자 이름(선택)';

  @override
  String get reportPreviewTitle => '1페이지 미리 보기';

  @override
  String get reportPreviewEmpty => '이 범위에는 물품이 없어요';

  @override
  String get reportPreviewFailed => '미리 보기를 표시할 수 없어요';

  @override
  String get reportExportAction => '내보내기 및 공유';

  @override
  String reportGenerating(int done, int total) {
    return 'PDF 만드는 중… $done/$total개';
  }

  @override
  String get reportFontJapanese => '일본어';

  @override
  String get reportFontKorean => '한국어';

  @override
  String get reportFontChineseSimplified => '중국어 간체';

  @override
  String get reportFontChineseTraditional => '중국어 번체';

  @override
  String get reportFontNeededTitle => '글꼴을 다운로드할까요?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return '이 보고서의 글자를 표시하려면 $fonts 글꼴($size)이 필요합니다. 한 번만 다운로드되며 이 기기에 저장됩니다.';
  }

  @override
  String get reportFontDownload => '다운로드';

  @override
  String reportFontDownloading(int percent) {
    return '글꼴 다운로드 중… $percent%';
  }

  @override
  String get reportFontFailedTitle => '글꼴을 다운로드하지 못했습니다';

  @override
  String get reportFontFailedBody => '지금 내보낼 수 있지만 일부 글자가 네모로 표시될 수 있습니다.';

  @override
  String get reportFontExportAnyway => '그래도 내보내기';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return '$fonts 글꼴($size)은 내보낼 때 다운로드됩니다.';
  }

  @override
  String reportSkippedSnack(int count) {
    return '이미지 $count개를 리포트에 포함하지 못했어요';
  }

  @override
  String get reportExportFailed => 'PDF를 만들 수 없어요';

  @override
  String get notifChannelWarranty => '보증 알림';

  @override
  String get notifChannelMaintenance => '유지 관리';

  @override
  String get notifChannelCustom => '사용자 지정 알림';

  @override
  String get notifTitleLastDay => '오늘이 보증 마지막 날이에요';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '보증 $days일 남음',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => '보증이 곧 끝나요';

  @override
  String notifBodyLastDay(String item) {
    return '$item: 오늘 점검하세요';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: 상태를 확인하고 필요하면 보증을 청구하세요';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: 보증이 $date에 끝나요($days일 남음). 그 전에 점검해 볼까요?';
  }

  @override
  String notifGroupTitle(int count) {
    return '곧 끝나는 보증 $count개';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: 오늘';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: $days일 남음';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody => '곧 끝나는 보증이 있어요. 앱을 열어 확인하세요.';

  @override
  String get notifGroupHiddenBody => '앱을 열어 확인하세요.';

  @override
  String get notifActionView => '보기';

  @override
  String get notifActionSnoozeSevenDays => '7일 뒤에 다시 알림';

  @override
  String get notifActionSnoozeToLastDay => '마지막 날에 다시 알림';

  @override
  String get notifActionDone => '완료';

  @override
  String get notifActionMute => '알림 중지';

  @override
  String remSegUpcoming(int count) {
    return '예정 ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return '기한 지남 ($count)';
  }

  @override
  String get remSegDone => '완료';

  @override
  String get remGroupToday => '오늘';

  @override
  String get remGroupThisWeek => '이번 주';

  @override
  String get remGroupThisMonth => '이번 달';

  @override
  String get remGroupLater => '나중';

  @override
  String remNextDates(String dates) {
    return '이후 알림 일정: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return '$date 종료';
  }

  @override
  String remNextAt(String date, String time) {
    return '다음 알림 일정: $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return '지난 알림 일정: $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return '완료로 표시했어요 ($milestone)';
  }

  @override
  String get remActionDone => '완료';

  @override
  String get remDoneSnack => '완료로 표시했어요';

  @override
  String get remSnoozedSevenDays => '7일 뒤로 미뤘어요';

  @override
  String get remSnoozedToLastDay => '마지막 날로 미뤘어요';

  @override
  String get remEmptyUpcoming => '예정된 알림 일정이 없어요';

  @override
  String get remEmptyUpcomingBody => '보증 및 직접 만든 알림 일정이 여기에 표시돼요.';

  @override
  String get remEmptyOverdue => '지난 알림 일정이 없어요';

  @override
  String get remEmptyOverdueBody => '기한이 지났지만 완료하지 않은 알림 일정이 여기에 표시돼요.';

  @override
  String get remEmptyDone => '완료한 알림 일정이 없어요';

  @override
  String get remEmptyDoneBody => '완료로 표시한 알림 일정이 여기에 표시돼요.';

  @override
  String remBadgeLabel(int count) {
    return '확인이 필요한 알림 일정 $count개';
  }

  @override
  String get setRemSection => '알림 일정';

  @override
  String get setRemEnabled => '보증 알림';

  @override
  String get setRemOffsets => '기본 알림 시점';

  @override
  String get setRemTime => '알림 시간';

  @override
  String remOffsetsValue(String days) {
    return '$days일 전';
  }

  @override
  String get remOffsetsSheetHint => '보증이 끝나기 며칠 전에 알릴지 선택하세요.';

  @override
  String get remOffsetOnDay => '마지막 날';

  @override
  String get remOffsetsUseDefault => '기본값 사용';

  @override
  String get remOffsetsNeedOne => '하나 이상 선택해 주세요';

  @override
  String get formRemSection => '알림 일정';

  @override
  String get formRemSwitch => '이 보증 알려 주기';

  @override
  String formRemOffsets(String value) {
    return '알림 시점: $value일 전';
  }

  @override
  String detailRemRow(int count) {
    return '알림 일정 (예정 $count개)';
  }

  @override
  String get detailRemOff => '보증 알림: 꺼짐';

  @override
  String get remBannerOff => '알림이 꺼져 있어요';

  @override
  String get remBannerEnable => '켜기';

  @override
  String get primerTitle => '제때 알림을 받아 보세요';

  @override
  String get primerBody =>
      'Smart Warranty가 보증이 끝나기 전에 알려 드려요. 알림 일정은 이 기기에만 저장돼요.';

  @override
  String get primerBodyReminder =>
      'Smart Warranty가 알림 일정이 되면 알려 드려요. 알림 일정은 이 기기에만 저장돼요.';

  @override
  String get primerAllow => '허용';

  @override
  String get primerLater => '나중에';

  @override
  String get notifHiddenCustomBody => '알림 일정이 있어요. 앱을 열어 확인하세요.';

  @override
  String get remAdd => '알림 일정 추가';

  @override
  String get remDeletedSnack => '알림 일정을 삭제했어요';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일마다 반복',
    );
    return '$_temp0';
  }

  @override
  String get remFormNewTitle => '새 알림 일정';

  @override
  String get remFormEditTitle => '알림 일정 수정';

  @override
  String get remFieldItem => '물품';

  @override
  String get remFieldTitle => '제목';

  @override
  String get remFieldDate => '날짜';

  @override
  String get remFieldTime => '시간';

  @override
  String get remFieldRepeat => '반복';

  @override
  String get remRepeatNone => '반복 안 함';

  @override
  String get remRepeatEveryN => '일수 반복';

  @override
  String get remRepeatDaysField => '알림 간격(일)';

  @override
  String get remErrItem => '물품을 선택해 주세요';

  @override
  String get remNoItemsTitle => '먼저 항목을 추가하세요';

  @override
  String get remNoItemsBody => '알림은 항목에 속합니다. 항목을 추가한 뒤 알림을 설정하세요.';

  @override
  String get remErrTitle => '제목을 입력해 주세요';

  @override
  String get remErrTitleLong => '80자 이하로 입력해 주세요';

  @override
  String get remErrDate => '날짜를 선택해 주세요';

  @override
  String get remErrPast => '오늘 또는 이후 날짜를 선택해 주세요';

  @override
  String get remErrRepeat => '1~365 사이의 숫자를 입력해 주세요';

  @override
  String get scanReviewTitle => '내용 확인';

  @override
  String get scanDiscardTitle => '스캔한 정보를 버릴까요?';

  @override
  String get scanReading => '영수증을 읽는 중…';

  @override
  String scanFoundCount(int count) {
    return '정보 $count개를 찾았어요';
  }

  @override
  String get scanFromReceipt => '영수증에서';

  @override
  String get scanTapToEnter => '—  (눌러서 입력)';

  @override
  String scanReceiptSays(String value) {
    return '영수증 내용: $value';
  }

  @override
  String get scanUseValue => '사용';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return '지난번에 $name에 $duration을(를) 입력했습니다';
  }

  @override
  String get scanNothingRead => '영수증에서 글자를 읽지 못했어요. 직접 입력할 수 있고, 사진은 첨부돼 있어요.';

  @override
  String get scanRetake => '다시 촬영';

  @override
  String get scanMoreDetails => '자세히';

  @override
  String get scanZoomReceipt => '영수증 사진 확대';

  @override
  String get quickAddScanCode => '코드 스캔';

  @override
  String get codeScanTitle => '코드 스캔';

  @override
  String get codeScanHint => '카메라를 바코드나 QR 코드에 비춰 주세요';

  @override
  String get codeManual => '코드 직접 입력';

  @override
  String get codeManualLabel => '코드';

  @override
  String get codeFlashTooltip => '플래시';

  @override
  String get codeCameraError => '카메라를 시작할 수 없습니다. 코드를 직접 입력할 수 있습니다.';

  @override
  String codeMatchTitle(String name) {
    return '$name은(는) 이미 저장되어 있어요';
  }

  @override
  String get codeUseAsSerial => '일련번호로 사용할까요?';

  @override
  String codeUseAsSerialBody(String serial) {
    return '이 코드는 일련번호처럼 보여요: $serial';
  }

  @override
  String get codeNotSerial => '아니요';

  @override
  String get codePrimerBody => '코드를 스캔하도록 카메라 접근을 허용할까요? 데이터는 기기 밖으로 나가지 않아요.';

  @override
  String get codeDeniedBody => '카메라 접근이 허용되지 않아 코드를 스캔할 수 없어요.';

  @override
  String get codeBlockedBody => '카메라 접근이 꺼져 있어요. 코드를 스캔하려면 시스템 설정에서 켜 주세요.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => '우리 집 소중한 물건을 빈틈없이 지켜 드려요';

  @override
  String get benefitItems => '물품 개수 무제한';

  @override
  String get benefitPdf => '보험용 PDF 리포트';

  @override
  String get benefitBackup => '사진과 영수증 포함 백업';

  @override
  String get benefitAppLock => '앱 잠금';

  @override
  String get benefitOcr => '영수증 스캔 무제한';

  @override
  String get benefitAttachments => '물품당 파일 개수 무제한';

  @override
  String get benefitCsv => 'CSV 내보내기';

  @override
  String get planYearly => '연간 플랜';

  @override
  String get planMonthly => '월간 플랜';

  @override
  String get planLifetime => '평생 이용';

  @override
  String pricePerYear(String price) {
    return '$price/년';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/월';
  }

  @override
  String paywallSave(int percent) {
    return '$percent% 절약';
  }

  @override
  String paywallTrialDays(int days) {
    return '$days일 무료 체험';
  }

  @override
  String get paywallTrialGeneric => '무료 체험';

  @override
  String paywallCtaTrialDays(int days) {
    return '$days일 무료로 체험하기';
  }

  @override
  String get paywallCtaTrial => '무료로 체험하기';

  @override
  String get paywallCtaBuy => '구매';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return '$days일 체험 후 해지할 때까지 $price에 자동 갱신돼요. Google Play에서 언제든 해지할 수 있어요.';
  }

  @override
  String paywallTrialTerms(String price) {
    return '무료 체험이 끝나면 해지할 때까지 $price에 자동 갱신돼요. Google Play에서 언제든 해지할 수 있어요.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. 해지할 때까지 자동 갱신돼요. Google Play에서 언제든 해지할 수 있어요.';
  }

  @override
  String get paywallLifetimeTerms => '한 번만 결제하며 자동 갱신되지 않아요.';

  @override
  String get paywallClose => '닫기';

  @override
  String get paywallRestore => '구매 복원';

  @override
  String get paywallTerms => '이용약관';

  @override
  String get paywallPrivacy => '개인정보처리방침';

  @override
  String get paywallOfferingError => '플랜을 불러오지 못했어요.';

  @override
  String get paywallBuying => '구매를 처리하고 있어요';

  @override
  String get paywallPending => '구매가 보류 중이에요. 완료되면 Premium이 켜져요.';

  @override
  String get paywallFailed => '구매가 완료되지 않았어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get paywallWelcomeTitle => 'Premium에 오신 것을 환영합니다';

  @override
  String get paywallContinue => '계속';

  @override
  String get restoreDone => 'Premium을 복원했어요.';

  @override
  String get restoreNone => '복원할 구매 내역이 없어요.';

  @override
  String get restoreFailed => '복원하지 못했어요. 데이터는 변경되지 않았어요.';

  @override
  String get purchaseRestoreFailed => '구매 내역을 복원하지 못했어요. 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get restoreBackupAction => '백업 복원';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Premium 보기';

  @override
  String itemsLimitTitle(int limit) {
    return '무료 물품 $limit/$limit개를 모두 사용했어요';
  }

  @override
  String get itemsLimitBody =>
      'Premium으로 업그레이드하면 물품을 원하는 만큼 추가할 수 있어요. 기존 물품은 그대로 유지돼요.';

  @override
  String get settingsSecuritySection => '보안';

  @override
  String get lockSettingTitle => '앱 잠금';

  @override
  String get lockAutoLockTitle => '잠금 시간';

  @override
  String get lockTimeoutImmediate => '즉시';

  @override
  String get lockTimeout1m => '1분';

  @override
  String get lockTimeout5m => '5분';

  @override
  String get lockScreenTitle => 'Smart Warranty가 잠겨 있어요';

  @override
  String get lockScreenBody =>
      '지문, 얼굴 또는 화면 잠금으로 잠금을 해제하세요. 최근 앱 화면에서는 내용이 숨겨집니다.';

  @override
  String get lockUnlock => '잠금 해제';

  @override
  String get lockAuthReasonUnlock => 'Smart Warranty 잠금 해제';

  @override
  String get lockAuthReasonEnable => '앱 잠금을 켜려면 인증해 주세요';

  @override
  String get lockAuthReasonDisable => '앱 잠금을 끄려면 인증해 주세요';

  @override
  String get lockEnableTitle => '앱 잠금 켜기';

  @override
  String get lockEnableBody =>
      '앱 잠금이 켜져 있는 동안 알림에 물품 이름이 표시되지 않아요. 앱 잠금은 다른 사람이 앱을 여는 것만 막으며, 추가 암호화는 하지 않아요.';

  @override
  String get lockEnableConfirm => '켜기';

  @override
  String get lockNoScreenLockTitle => '먼저 화면 잠금을 설정해 주세요';

  @override
  String get lockNoScreenLockBody =>
      '앱 잠금은 휴대폰의 화면 잠금을 사용해요. 시스템 설정에서 화면 잠금을 설정한 뒤 다시 시도해 주세요.';

  @override
  String get lockOpenSecuritySettings => '보안 설정 열기';

  @override
  String get lockTurnedOffTitle => '앱 잠금이 꺼졌어요';

  @override
  String get lockTurnedOffBody =>
      '휴대폰에 화면 잠금이 없어서 앱 잠금을 껐어요. 화면 잠금을 설정한 뒤 설정에서 앱 잠금을 다시 켜 주세요.';

  @override
  String get settingsUpgradeShort => '업그레이드';

  @override
  String get settingsManageShort => '관리';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '무료 $used/$limit개 사용';
  }

  @override
  String get backupLastToday => '오늘';

  @override
  String backupLastDaysAgo(int count) {
    return '$count일 전';
  }

  @override
  String get backupLastNever => '없음';

  @override
  String get settingsPremiumActive => 'Premium 이용 중';

  @override
  String get settingsPremiumLifetime => '평생 이용';

  @override
  String settingsPremiumUntil(String date) {
    return '$date까지 이용 가능';
  }

  @override
  String get settingsAppearanceSection => '화면';

  @override
  String get settingsThemeTitle => '테마';

  @override
  String get themeSystem => '시스템 설정';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get settingsComfortTitle => '편한 보기';

  @override
  String get settingsComfortHint =>
      '글자와 버튼을 키우고, 아이콘 아래에 이름을 표시하며, 카드를 단순하게 보여 줘요.';

  @override
  String get settingsDynamicColorTitle => '다이내믹 컬러';

  @override
  String get settingsDynamicColorHint =>
      '시스템 강조 색상을 사용해요. Android 12 이상이 필요해요. 보증 상태 색상은 그대로예요.';

  @override
  String get comfortPreviewItemName => '세탁기';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => '다용도실';

  @override
  String get onboardingSkip => '건너뛰기';

  @override
  String get onboardingContinue => '계속';

  @override
  String get onboardingStart => '시작하기';

  @override
  String get onboardingStep1Title => '모든 영수증을 한곳에';

  @override
  String get onboardingStep1Body => '영수증과 보증서를 찍어 두면 2초 만에 다시 찾을 수 있어요';

  @override
  String get onboardingStep2Title => '보증 만료일을 놓치지 마세요';

  @override
  String get onboardingStep2Body => '만료 30일 전, 7일 전, 그리고 만료일에 알려 드려요';

  @override
  String get onboardingStep3Title => '내 휴대폰 안에서만';

  @override
  String get onboardingStep3Body =>
      '계정이 필요 없어요. 영수증, 일련번호, 메모는 암호화되어 이 휴대폰에만 저장돼요';

  @override
  String onboardingPageOf(int current, int total) {
    return '$total단계 중 $current단계';
  }

  @override
  String get quickSetupTitle => '빠른 설정';

  @override
  String get quickSetupSubtitle => '통화와 표시 방식을 선택하세요.';

  @override
  String get quickSetupCurrencyHint => '새 항목과 합계에 사용됩니다. 언어에 맞춰 선택되었어요.';

  @override
  String get onboardingStep1Note => '계정 불필요 · 데이터는 내 휴대폰에만 저장됩니다';

  @override
  String get onboardingStep2Note => '알림 시점은 설정에서 언제든 바꿀 수 있어요';

  @override
  String get onboardingStep3Note => '지문 또는 얼굴로 앱 잠금';

  @override
  String get quickSetupBadge => '마지막 단계';

  @override
  String get quickSetupNote => '나중에 설정에서 변경할 수 있어요';

  @override
  String get quickSetupPreview => '미리보기';

  @override
  String get settingsCurrencyTitle => '통화';

  @override
  String get currencyPickerTitle => '통화 선택';

  @override
  String get currencySearchHint => '통화 코드로 검색';

  @override
  String get settingsBackupSection => '백업 및 이전';

  @override
  String get settingsOrganizeSection => '정리';

  @override
  String get settingsBackupSub => '항목을 파일로 저장합니다';

  @override
  String get settingsRestoreSub => '백업에서 항목을 되돌립니다';

  @override
  String get settingsImportSub => '스프레드시트에서 항목을 추가합니다';

  @override
  String get settingsExportSub => '항목 목록을 스프레드시트로 저장합니다';

  @override
  String get backupTitle => '백업';

  @override
  String get restoreTitle => '복원';

  @override
  String get backupStepContent => '내용';

  @override
  String get backupStepPassword => '비밀번호';

  @override
  String get backupStepSave => '저장';

  @override
  String backupFreeWarning(int files) {
    return '이 백업에는 사진과 영수증 $files개가 포함되지 않아요. 영수증은 보증을 청구할 때 증빙이 돼요. Premium은 모든 것을 백업해 줘요.';
  }

  @override
  String get backupThumbsOnly => '썸네일만 저장';

  @override
  String get backupTooLarge => '이 백업이 2GB를 넘어요. 썸네일만 저장하면 크기를 줄일 수 있어요.';

  @override
  String get backupTooLargeThumbs => '영수증과 문서는 원본을 유지하므로 이 백업은 여전히 2GB를 넘어요.';

  @override
  String get backupContinue => '계속';

  @override
  String get backupPasswordLabel => '비밀번호';

  @override
  String get backupPasswordConfirm => '비밀번호 확인';

  @override
  String get backupPasswordShow => '비밀번호 표시';

  @override
  String get backupPasswordHide => '비밀번호 숨기기';

  @override
  String get backupPasswordHelp => '8자 이상';

  @override
  String get backupPasswordTooShort => '8자 이상 입력해 주세요';

  @override
  String get backupPasswordMismatch => '비밀번호가 일치하지 않아요';

  @override
  String get backupStrengthWeak => '약함';

  @override
  String get backupStrengthFair => '보통';

  @override
  String get backupStrengthStrong => '강함';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty는 이 비밀번호를 복구할 수 없어요. 안전한 곳에 보관해 주세요.';

  @override
  String get backupPasswordSaved => '비밀번호를 안전한 곳에 저장했어요';

  @override
  String get backupNotEstimated => '추정 안 됨';

  @override
  String get backupMissingLength => '8자 이상의 비밀번호를 입력하세요.';

  @override
  String get backupMissingConfirm => '같은 비밀번호를 다시 입력하세요.';

  @override
  String get backupMissingTick => '비밀번호를 보관한 후 확인란을 선택하세요.';

  @override
  String get backupSaving => '백업을 만드는 중…';

  @override
  String backupProgress(int done, int total) {
    return '$total 중 $done';
  }

  @override
  String get backupPicking => '파일을 저장할 위치를 선택하세요';

  @override
  String get backupNotSavedTitle => '아직 저장되지 않았어요';

  @override
  String get backupNotSavedBody => '백업은 준비되었지만 저장할 위치를 선택하지 않았어요.';

  @override
  String get backupChooseLocation => '위치 선택';

  @override
  String get backupLeave => '나가기';

  @override
  String backupDoneTitle(int items) {
    return '물품 $items개를 백업했어요';
  }

  @override
  String get backupDoneTip =>
      '파일을 이 휴대폰 말고 다른 곳(Google Drive나 컴퓨터 등)에 보관하세요. 휴대폰을 잃어버려도 복원할 수 있어요.';

  @override
  String backupDoneSkippedFields(int count) {
    return '항목 $count개를 읽지 못해 비워 두었어요';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    return '파일 $count개를 읽지 못해 백업에 포함되지 않았어요';
  }

  @override
  String get backupDone => '완료';

  @override
  String get backupFailedStorage => '백업할 저장 공간이 부족해요.';

  @override
  String get backupFailedGeneric => '백업을 만들 수 없어요.';

  @override
  String get backupTryAgain => '다시 시도';

  @override
  String get backupStopTitle => '백업을 중지할까요?';

  @override
  String get backupStopBody => '완료되지 않은 파일은 삭제돼요.';

  @override
  String get backupStopConfirm => '중지';

  @override
  String get backupKeepGoing => '계속하기';

  @override
  String get backupContentHeading => '무엇을 백업하나요?';

  @override
  String get backupStatItems => '물품';

  @override
  String get backupStatFiles => '사진 및 서류';

  @override
  String backupLastAt(String when) {
    return '마지막 백업: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return '파일이 작아져요(약 $size). 영수증은 원본 그대로 보관돼요.';
  }

  @override
  String get backupEncryptedNote => '백업 파일은 다음 단계에서 설정하는 비밀번호로 암호화돼요.';

  @override
  String get backupPasswordHeading => '백업 비밀번호 설정';

  @override
  String get backupBack => '뒤로';

  @override
  String get backupDoneBody => '사진과 영수증이 파일에 들어 있으며 비밀번호로 암호화되어 있어요.';

  @override
  String get backupDoneBodyNoFiles => '이 파일에는 사진과 영수증이 없어요. 비밀번호로 암호화되어 있어요.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '물품 $items개 · 파일 $files개 · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '물품 $items개 · $size';
  }

  @override
  String get restoreChoosePrompt => '복원할 백업 파일(.swbackup)을 선택하세요.';

  @override
  String get restoreChooseFile => '파일 선택';

  @override
  String restorePasswordPrompt(String name) {
    return '$name의 비밀번호를 입력하세요';
  }

  @override
  String get restoreOpen => '열기';

  @override
  String get restoreWrongPassword => '비밀번호가 틀렸어요';

  @override
  String get restoreErrCorrupted =>
      '백업 파일이 손상되었거나 불완전해요. 이 휴대폰의 데이터는 변경되지 않았어요.';

  @override
  String get restoreErrNotBackup => 'Smart Warranty 백업 파일이 아니에요.';

  @override
  String get restoreErrNewer =>
      '이 백업은 더 최신 버전의 앱에서 만들어졌어요. 앱을 업데이트한 뒤 다시 시도해 주세요.';

  @override
  String get restoreNoFiles => '이 백업에는 사진이나 영수증이 없어요.';

  @override
  String get restoreThumbsOnly => '이 백업의 일부 사진은 썸네일만 있어요.';

  @override
  String get restoreUpdateExisting => '백업이 더 최신이면 이미 있는 물품을 업데이트';

  @override
  String get restoreAction => '복원';

  @override
  String get restoring => '복원하는 중…';

  @override
  String get restoreKeepOpenNote => '복원이 끝날 때까지 앱을 닫지 마세요.';

  @override
  String restoreDoneTitle(int added) {
    return '물품 $added개를 복원했어요';
  }

  @override
  String restoreDoneSkipped(int count) {
    return '이미 있는 물품 $count개는 건너뛰었어요';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '물품 $count개를 업데이트했어요';
  }

  @override
  String restoreDoneFiles(int count) {
    return '파일 $count개를 복원하지 못했어요';
  }

  @override
  String restoreDamaged(int count) {
    return '손상된 기록 $count개는 복원할 수 없어요';
  }

  @override
  String get restoreFailedStorage =>
      '복원할 저장 공간이 부족해요. 이 휴대전화의 저장 공간을 확보한 뒤 다시 시도하세요. 데이터는 변경되지 않았어요.';

  @override
  String get restoreRetryNote =>
      '지난 복원이 완료되지 않았어요. 데이터는 변경되지 않았어요. 다시 시도하려면 비밀번호를 입력하세요.';

  @override
  String get restoreChooseOther => '다른 파일 선택';

  @override
  String get backupBannerTitle => '물품을 백업하세요';

  @override
  String get backupBannerBody =>
      '30일이 넘었어요. 휴대폰을 잃어버려도 영수증을 잃지 않도록 백업을 저장해 두세요.';

  @override
  String get backupBannerAction => '백업';

  @override
  String get backupBannerDismiss => '닫기';

  @override
  String get csvImportTitle => 'CSV 가져오기';

  @override
  String get csvExportTitle => 'CSV 내보내기';

  @override
  String get csvPickPrompt => 'CSV 파일을 선택하세요. 열은 자동으로 맞춰지며, 다음 화면에서 조정할 수 있어요.';

  @override
  String get csvPickAction => '파일 선택';

  @override
  String get csvErrTooLarge => '파일이 5MB보다 커요.';

  @override
  String get csvErrUnreadable => '파일을 읽을 수 없어요.';

  @override
  String get csvErrEmpty => '파일에 데이터 행이 없어요.';

  @override
  String csvFileSummary(int rows, int columns) {
    return '$rows행 · $columns열';
  }

  @override
  String get csvAutoDetected => '자동 인식됨';

  @override
  String get csvMapTitle => '열을 Smart Warranty 항목에 맞추기';

  @override
  String get csvMapSkip => '건너뛰기';

  @override
  String get csvMapUnrecognized => '인식되지 않음';

  @override
  String get csvMapFileColumn => '파일의 열';

  @override
  String get csvMapNameRequired => '계속하려면 이름에 열을 맞춰 주세요';

  @override
  String get csvPreviewTitle => '첫 행 미리보기';

  @override
  String csvPreviewRow(int row) {
    return '$row행';
  }

  @override
  String csvImportRows(int count) {
    return '$count행 가져오기';
  }

  @override
  String get csvImportFailed => '가져올 수 없어요. 아무것도 추가되지 않았어요.';

  @override
  String csvOverLimitTitle(int count) {
    return '$count개를 더 추가하려면 Premium이 필요해요';
  }

  @override
  String get csvOverLimitBody =>
      '무료 플랜은 물품을 25개까지 담을 수 있어요. 나머지를 추가하려면 업그레이드하세요.';

  @override
  String get csvViewErrors => '오류 행 보기';

  @override
  String get csvErrorsTitle => '오류가 있는 행';

  @override
  String csvErrorRow(int row, String reasons) {
    return '$row행: $reasons';
  }

  @override
  String get csvShareErrors => '공유';

  @override
  String get csvDone => '완료';

  @override
  String get csvRowDateInvalid => '날짜가 올바르지 않아요';

  @override
  String get csvRowPriceUnreadable => '가격을 읽을 수 없어요';

  @override
  String get csvRowMonthsUnreadable => '보증 개월 수를 읽을 수 없어요';

  @override
  String get csvRowCategoryTooLong => '카테고리 이름이 너무 길어요';

  @override
  String get csvRowRoomTooLong => '방 이름이 너무 길어요';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => '이름';

  @override
  String get csvFieldCategory => '카테고리';

  @override
  String get csvFieldRoom => '방';

  @override
  String get csvFieldBrand => '브랜드';

  @override
  String get csvFieldModel => '모델';

  @override
  String get csvFieldSerial => '일련번호';

  @override
  String get csvFieldBarcode => '바코드';

  @override
  String get csvFieldPurchaseDate => '구매일';

  @override
  String get csvFieldPrice => '가격';

  @override
  String get csvFieldCurrency => '통화';

  @override
  String get csvFieldRetailer => '구매처';

  @override
  String get csvFieldInvoiceNo => '영수증 번호';

  @override
  String get csvFieldWarrantyMonths => '보증 개월 수';

  @override
  String get csvFieldWarrantyEnd => '보증 종료일';

  @override
  String get csvFieldStatus => '상태';

  @override
  String get csvFieldNotes => '메모';

  @override
  String get csvExportDelimiter => '구분자';

  @override
  String get csvDelimComma => '쉼표 ( , )';

  @override
  String get csvDelimSemicolon => '세미콜론 ( ; )';

  @override
  String get csvExportHint => '스프레드시트에서 모든 내용이 한 열에 나타나면 세미콜론을 사용하세요.';

  @override
  String get csvExportAction => '내보내기';

  @override
  String get csvExportFailed => '파일을 내보낼 수 없어요.';

  @override
  String get settingsVersionTitle => '버전';

  @override
  String get diagnosticsTitle => '진단';

  @override
  String get diagnosticsScheduled => '예약된 알림 일정';

  @override
  String get diagnosticsSchedulerError => '마지막 스케줄러 오류';

  @override
  String get diagnosticsAppError => '마지막 앱 오류';

  @override
  String get diagnosticsNone => '없음';

  @override
  String get diagnosticsDataSize => '데이터 크기';

  @override
  String get galleryTitle => '디자인 갤러리';

  @override
  String get galleryItemFridge => '냉장고';

  @override
  String get galleryItemWasher => '세탁기';

  @override
  String get galleryItemMicrowave => '전자레인지';

  @override
  String get galleryItemFan => '스탠드 선풍기';

  @override
  String get galleryRoom => '주방';

  @override
  String get galleryPaywallTitle => '물품 25개 한도';

  @override
  String get galleryPaywallBody => '업그레이드하면 원하는 만큼 추가할 수 있어요.';

  @override
  String get galleryButtonSave => '저장';

  @override
  String get galleryButtonTonal => '톤';

  @override
  String get galleryButtonCancel => '취소';

  @override
  String get galleryButtonText => '텍스트';

  @override
  String get galleryEmptyTitle => '아직 물품이 없어요';

  @override
  String get galleryEmptyBody => '첫 물품을 추가해서 보증을 관리해 보세요.';

  @override
  String get galleryEmptyAction => '물품 추가';

  @override
  String get settingsSupportSection => '지원';

  @override
  String get feedbackTitle => '의견 보내기';

  @override
  String get feedbackSubtitle => '기기 정보와 함께 이메일을 보내요';

  @override
  String get feedbackPreviewTitle => '이메일 미리 보기';

  @override
  String get feedbackPreviewNote => '이메일에는 이 정보만 포함돼요. 물품 정보는 포함되지 않아요.';

  @override
  String feedbackDevice(String value) {
    return '기기: $value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android: $value';
  }

  @override
  String feedbackAppVersion(String value) {
    return '앱 버전: $value';
  }

  @override
  String feedbackLocale(String value) {
    return '언어: $value';
  }

  @override
  String get feedbackSend => '보내기';

  @override
  String get feedbackSubject => 'Smart Warranty 의견';

  @override
  String feedbackNoMail(String email) {
    return '이메일 앱을 찾을 수 없어요. 주소를 복사했어요: $email';
  }

  @override
  String get rateTitle => '앱 평가하기';

  @override
  String get shareTitle => '친구에게 알리기';

  @override
  String shareText(String url) {
    return '저는 보증을 Smart Warranty로 관리해요. 개인정보가 안전하고 오프라인에서도 쓸 수 있어요: $url';
  }

  @override
  String get settingsLegalSection => '법적 고지';

  @override
  String get privacyPolicyTitle => '개인정보처리방침';

  @override
  String get termsTitle => '서비스 이용약관';

  @override
  String get licensesTitle => '오픈소스 라이선스';

  @override
  String get settingsDangerSection => '위험 구역';

  @override
  String get wipeTitle => '모든 데이터 삭제';

  @override
  String get wipeSubtitle => '이 기기의 모든 물품, 파일, 설정을 지워요';

  @override
  String get wipeDialogTitle => '모든 데이터를 삭제할까요?';

  @override
  String get wipeDialogBody =>
      '이 기기의 모든 물품, 사진, 문서, 알림 일정, 설정이 지워지며 복구할 수 없어요. 이미 내보낸 백업(.swbackup)과 CSV 파일은 저장한 위치에 그대로 남아요. Premium 플랜은 Google Play 계정에 연결되어 있어 영향을 받지 않아요.';

  @override
  String get wipeConfirmWord => '삭제';

  @override
  String wipeTypePrompt(String word) {
    return '확인하려면 \"$word\"를 입력하세요';
  }

  @override
  String get wipeConfirmButton => '모두 삭제';

  @override
  String get wipeRunning => '삭제하는 중…';

  @override
  String get wipeFailed => '모두 지우지 못했어요. 다시 시도해 주세요.';

  @override
  String get wipeRetry => '다시 시도';

  @override
  String get actionRetry => '다시 시도';

  @override
  String get actionGoBack => '돌아가기';

  @override
  String get unreadableTitle => '암호화 키를 잃어버렸습니다';

  @override
  String get unreadableBody =>
      '일련번호, 송장 번호, 메모, 첨부 파일을 더 이상 읽을 수 없습니다. 나머지는 그대로 유지할 수 있습니다.';

  @override
  String get unreadableAction => '키 재설정';

  @override
  String get keyResetDialogTitle => '암호화 키를 재설정할까요?';

  @override
  String get keyResetDialogLost => '삭제됨: 일련번호, 송장 번호, 메모, 첨부 파일, 임시 저장본.';

  @override
  String get keyResetDialogKept =>
      '유지됨: 이름, 브랜드, 모델, 구매일, 가격, 보증 기간, 알림 일정, 카테고리, 방.';

  @override
  String get keyResetFailed => '키를 재설정하지 못했습니다. 다시 시도하세요.';

  @override
  String get keyResetBannerTitle => '암호화 키를 재설정했습니다';

  @override
  String get keyResetBannerBody => '백업이 있다면 복원하여 일련번호, 메모, 첨부 파일을 되찾으세요.';

  @override
  String restoreDoneRepaired(int count) {
    return '물품 $count개의 일련번호, 메모, 파일을 되찾았습니다';
  }

  @override
  String get dbUnavailableTitle => '데이터를 열 수 없습니다';

  @override
  String get dbUnavailableBody =>
      '데이터는 이 휴대전화에 그대로 있지만 앱에서 열지 못했습니다. 앱을 다시 시작하여 다시 시도하세요.';

  @override
  String get dbUnavailableAction => '앱 다시 시작';

  @override
  String get keystoreStuckBody =>
      '앱이 아직 암호화 키를 읽지 못합니다. 휴대전화를 다시 시작한 후 다시 시도하세요. 그래도 안 되면 키를 재설정할 수 있습니다. 일련번호, 메모, 첨부 파일은 삭제되고 나머지는 모두 유지됩니다.';

  @override
  String get dbMigrationFailedBody =>
      '이번 업데이트에서 데이터를 열지 못했습니다. 데이터는 이 휴대폰에 안전하게 남아 있습니다. 수정 버전이 나오면 앱을 다시 업데이트하세요.';

  @override
  String dbCorruptBody(String date) {
    return '데이터 파일이 손상되었습니다. 마지막 업데이트 전에 만든 $date 사본이 이 휴대폰에 남아 있습니다.';
  }

  @override
  String get dbSnapshotRestoreAction => '이전 사본 복원';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return '$date 사본을 복원할까요?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return '$date 이후에 추가한 항목과 파일은 사라집니다. 그 후 앱이 다시 시작됩니다.';
  }

  @override
  String get dbSnapshotRestoreConfirm => '복원 후 다시 시작';

  @override
  String get dbCorruptNoCopyBody =>
      '데이터 파일이 손상되어 열 수 없습니다. 파일은 이 휴대폰에 그대로 남아 있습니다. 백업 파일이 있다면 그 파일에서 복원할 수 있습니다.';

  @override
  String get dbBackupRestoreAction => '백업에서 복원';

  @override
  String get dbBackupRestoreTitle => '백업에서 복원할까요?';

  @override
  String get dbBackupRestoreBody =>
      '손상된 데이터는 삭제되지 않고 따로 보관됩니다. 앱이 빈 데이터로 다시 시작되고 복원 화면이 열리며, 백업에 있는 내용만 되돌릴 수 있습니다. .swbackup 파일과 비밀번호를 준비하세요. 언어, 화면 모드, 앱 잠금 같은 설정은 다시 지정해야 합니다. 복원 화면을 나가면 빈 데이터로 시작합니다.';

  @override
  String get dbBackupRestoreConfirm => '계속하고 다시 시작';

  @override
  String get settingsLanguageTitle => '언어';

  @override
  String get settingsLanguageSystem => '시스템 기본값';

  @override
  String get supportTitle => '브랜드 지원';

  @override
  String get supportCall => '보증 문의 전화';

  @override
  String supportCallNumber(String phone) {
    return '$phone에 전화';
  }

  @override
  String get supportWebsite => '웹사이트';

  @override
  String get supportEmailAction => '이메일 보내기';

  @override
  String supportVerifiedOn(String date) {
    return '$date 확인됨';
  }

  @override
  String supportSource(String date) {
    return 'Smart Warranty 지원 연락처, $date 업데이트';
  }

  @override
  String get supportStale => '새 버전을 받지 못했습니다. 저장된 데이터를 표시합니다.';

  @override
  String get supportNeedsBrand => '이 물품에는 브랜드가 없어요.';

  @override
  String supportNoBrand(String brand) {
    return '$brand의 지원 정보가 아직 없습니다.';
  }

  @override
  String get supportNotPublished => '이 국가의 지원 연락처가 아직 없습니다.';

  @override
  String get supportOffline => '지원 연락처를 불러오지 못했습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get supportCountry => '국가';

  @override
  String get supportCountryNeeded => '브랜드 지원을 보려면 국가를 선택하세요.';

  @override
  String supportCountryChange(String country) {
    return '$country · 변경';
  }

  @override
  String get supportEditBrand => '브랜드 수정';

  @override
  String get supportCountrySearch => '국가 검색';

  @override
  String get supportChooseCountry => '국가 선택';

  @override
  String get restoreStepFile => '파일';

  @override
  String get restoreStepReview => '검토';

  @override
  String get restorePreviewNew => '새 물품';

  @override
  String get restorePreviewExisting => '이미 있음';

  @override
  String get restorePreviewMissing => '없거나 손상된 파일';

  @override
  String get restorePreviewKept => '그대로 유지';

  @override
  String get restorePreviewUpdated => '백업이 더 최신이면 업데이트';

  @override
  String get csvResultToAdd => '추가 예정';

  @override
  String get csvDiscardTitle => '저장하지 않은 데이터를 삭제할까요?';

  @override
  String get csvResultAdded => '추가됨';

  @override
  String get csvResultDuplicates => '중복';

  @override
  String get csvResultErrors => '오류';

  @override
  String get csvExporting => '내보내는 중…';

  @override
  String get paywallLoading => '요금제 불러오는 중…';

  @override
  String get lockTimeoutNeedsLock => '이 시간을 설정하려면 앱 잠금을 켜세요';

  @override
  String get reportsEmptyTitle => '아직 보고서 데이터가 없습니다';

  @override
  String get reportsEmptyBody => '물품과 가격을 추가하면 총액과 보증 만료 시점을 볼 수 있습니다.';

  @override
  String get csvPickHint => '이름 열은 필수입니다. 저장하기 전에 미리보기가 표시됩니다.';

  @override
  String get wizardStepBasic => '기본 정보';

  @override
  String get wizardNext => '다음';

  @override
  String get wizardBasicHint => '이름과 보증 기간만 있으면 저장할 수 있습니다.';

  @override
  String get wizardAttachHint => '영수증 사진이 있으면 보증 청구가 쉬워집니다.';

  @override
  String get wizardOptionalHint => '선택 사항입니다. 나중에 입력할 수 있습니다.';

  @override
  String get detailSectionEmpty => '아직 정보가 없습니다';

  @override
  String get detailSectionAdd => '추가';

  @override
  String get codeOpenExisting => '저장된 물품 열기';

  @override
  String get codeKeepCode => '이 코드를 그대로 사용';

  @override
  String get noWarrantyTitle => '보증 기간이 없습니다';

  @override
  String get noWarrantyBody => '이 물품에 대한 알림을 보내지 않습니다.';

  @override
  String get noWarrantySave => '그래도 저장';

  @override
  String get fieldResponsible => '담당자';

  @override
  String get noResponsible => '담당자 없음';

  @override
  String get householdTitle => '가족 구성원';

  @override
  String get householdLocalNote => '이 휴대전화에만 저장되며 동기화되지 않습니다.';

  @override
  String get householdEmpty => '아직 구성원이 없습니다';

  @override
  String get householdEmptyBody => '가족 구성원을 추가하면 항목마다 담당자를 지정할 수 있습니다.';

  @override
  String get householdAdd => '구성원 추가';

  @override
  String get newMemberTitle => '새 구성원';

  @override
  String get editMemberTitle => '구성원 편집';

  @override
  String get memberRoleLabel => '역할(선택)';

  @override
  String get errRoleTooLong => '역할은 40자 이내여야 합니다';

  @override
  String get csvRowMemberTooLong => '담당자 이름이 너무 깁니다';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '물품 $count개의 담당자가 해제됩니다.',
      zero: '영향을 받는 물품이 없습니다.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => '연장 보증 추가';

  @override
  String get coverageAddReturn => '반품 기한 추가';

  @override
  String get coverageKindExtended => '연장 보증';

  @override
  String get coverageKindReturn => '반품 기한';

  @override
  String get coverageNameLabel => '이름(선택)';

  @override
  String get coverageStartLabel => '시작일';

  @override
  String get coverageEndLabel => '종료일';

  @override
  String get coverageReturnEndLabel => '반품 마감일';

  @override
  String get coverageProviderLabel => '제공업체(선택)';

  @override
  String get coverageCostLabel => '비용(선택)';

  @override
  String coverageDaysChip(int count) {
    return '$count일';
  }

  @override
  String coverageMonthsChip(int count) {
    return '$count개월';
  }

  @override
  String coverageUntil(String date) {
    return '$date까지';
  }

  @override
  String get coverageStateActive => '유효';

  @override
  String get coverageStateEnded => '종료됨';

  @override
  String get coverageStateUpcoming => '시작 전';

  @override
  String get errCoverageEndRequired => '종료일을 선택하세요';

  @override
  String get errCoverageEndBeforeStart => '종료일이 시작일보다 빠릅니다';

  @override
  String errTooManyCoverages(int max) {
    return '항목당 최대 $max개까지 가능합니다';
  }

  @override
  String get errReturnWindowDuplicate => '이 항목에는 이미 반품 기한이 있습니다';

  @override
  String get detailSectionCoverage => '기타 보장';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '반품 기한까지 $days일 남음',
      zero: '오늘이 반품 마지막 날입니다',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item: $date까지 반품할 수 있습니다.';
  }

  @override
  String get notifHiddenReturnBody => '곧 끝나는 반품 기한이 있어요. 앱을 열어 확인하세요.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => '공유된 파일';

  @override
  String sharedCount(int count) {
    return '파일 수: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return '제외된 파일: $count.';
  }

  @override
  String get sharedLimits => '한 번에 이미지 또는 PDF 10개까지, 파일당 25 MB까지 가능합니다.';

  @override
  String get sharedCreate => '새 물품 만들기';

  @override
  String get sharedAttach => '기존 물품에 첨부';

  @override
  String get sharedPickItem => '물품 선택';

  @override
  String get sharedAttachAction => '첨부';

  @override
  String get sharedWaiting => '공유된 파일이 대기 중입니다. 여기서 작업을 마치면 표시됩니다.';

  @override
  String sharedAttached(String name, int count) {
    return '$name에 첨부된 파일: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return '첨부된 파일: $saved/$total';
  }

  @override
  String get sweepTitle => '방별로 추가';

  @override
  String get sweepHint => '집을 둘러보며 물품을 하나씩 촬영하세요';

  @override
  String get sweepPickRoom => '지금 어느 방에 계세요?';

  @override
  String get sweepNext => '다음 물품';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '물품 $count개 추가됨',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '물품 $count개에 보증이 없습니다. 만료 전에 알림을 받으려면 추가하세요.',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => '홈으로';

  @override
  String get sweepAnotherRoom => '다른 방 추가';

  @override
  String get sameReceiptTitle => '같은 영수증의 물품 추가';

  @override
  String sameReceiptPriceOf(String name) {
    return '$name 가격';
  }

  @override
  String get sameReceiptPriceHint => '영수증 합계일 수 있습니다. 이 물품만의 가격으로 바꿔 주세요.';

  @override
  String get scanLabelAction => '기기 라벨 스캔';

  @override
  String get readAgainAction => '다시 읽기';

  @override
  String get readSheetTitle => '찾은 정보';

  @override
  String get readCheckHint => '코드를 원본과 비교하세요. 0과 O, 1과 I는 혼동하기 쉽습니다.';

  @override
  String readCurrentValue(String value) {
    return '저장된 값: $value';
  }

  @override
  String get readReceiptTotal => '영수증 합계';

  @override
  String get readApply => '적용';

  @override
  String get readNothing => '정보를 읽지 못했습니다. 가까이에서 선명하게 찍은 사진이 가장 좋습니다.';

  @override
  String get readNothingNew => '새로운 정보가 없습니다. 이미 저장된 내용입니다.';

  @override
  String get missingLabel => '누락';

  @override
  String get missingWarranty => '보증 없음';

  @override
  String get missingReceipt => '영수증 없음';

  @override
  String get missingPhoto => '사진 없음';

  @override
  String get missingSerial => '일련번호 없음';

  @override
  String healthScore(int percent) {
    return '기록 $percent% 완성';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '보증 없는 물품 $count개',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '영수증 없는 물품 $count개',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '사진 없는 물품 $count개',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => '이달의 요약';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '앞으로 $days일 안에 끝나는 보증 $count개',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '정보가 부족한 물품 $count개',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => '30일 넘게 백업하지 않음';

  @override
  String get setDigest => '월간 요약';

  @override
  String get setDigestHint => '매월 1일, 알릴 내용이 없으면 건너뜀';

  @override
  String get checkupTitle => '보증이 끝나기 전에 점검하기';

  @override
  String get checkupOk => '이상 없음';

  @override
  String get checkupProblem => '문제 있음';

  @override
  String get checkupAllGood => '모두 이상 없음';

  @override
  String get checkupHint => '모든 항목에 답하면 완료할 수 있어요.';

  @override
  String get checkupClaim => '보증 청구하기';

  @override
  String get checkupContactSeller => '구매한 매장에 연락하고 남아 있는 구매 서류를 가져가세요.';

  @override
  String get checkupDisclaimer =>
      '직접 점검할 때 참고하는 제안이에요. 기사의 점검이나 제조사의 보증 조건을 대신하지 않아요. 기기를 분해하지 마세요.';

  @override
  String get checkupAllGoodSnack => '모두 정상으로 보여요';

  @override
  String get notifActionCheck => '점검하기';

  @override
  String get checkScreen => '화면에 불량 화소, 줄, 얼룩이 없음';

  @override
  String get checkTvSpeakers => '스피커 소리가 깨끗하고 잡음이 없음';

  @override
  String get checkTvPorts => 'HDMI와 USB 포트가 기기를 인식함';

  @override
  String get checkTvWifi => 'Wi-Fi 연결이 안정적임';

  @override
  String get checkTvRemote => '리모컨과 버튼이 작동함';

  @override
  String get checkTouch => '화면 모든 구석에서 터치가 반응함';

  @override
  String get checkBattery => '배터리가 빨리 닳거나 부풀지 않음';

  @override
  String get checkCharging => '충전이 안정적임';

  @override
  String get checkSoundAndCamera => '스피커, 마이크, 카메라가 작동함';

  @override
  String get checkKeyboard => '키보드와 터치패드가 작동함';

  @override
  String get checkLaptopPorts => '충전과 모든 포트가 작동함';

  @override
  String get checkLaptopHeat => '팬이 조용하고 과열되지 않음';

  @override
  String get checkCooling => '빠르고 고르게 시원해짐';

  @override
  String get checkDripping => '실내기에서 물이 떨어지지 않음';

  @override
  String get checkNoise => '이상한 소음이나 진동이 없음';

  @override
  String get checkSmell => '이상한 냄새가 없음';

  @override
  String get checkAcRemote => '리모컨과 모든 모드가 작동함';

  @override
  String get checkWashCycle => '세탁, 헹굼, 탈수가 끝까지 진행됨';

  @override
  String get checkWaterLeak => '물이 새지 않음';

  @override
  String get checkDoorSeal => '문과 고무 패킹이 꽉 닫힘';

  @override
  String get checkControls => '버튼과 조작 패널이 작동함';

  @override
  String get checkFridgeCold => '냉장실과 냉동실이 충분히 차가움';

  @override
  String get checkFrost => '물이나 성에가 비정상적으로 생기지 않음';

  @override
  String get checkLightAndPanel => '조명과 조작 패널이 작동함';

  @override
  String get checkLikeNew => '새것일 때처럼 잘 작동함';

  @override
  String get checkDamage => '깨지거나 헐겁거나 휜 곳이 없음';

  @override
  String get checkMovingParts => '버튼, 잠금장치, 움직이는 부품이 작동함';

  @override
  String get checkUnusualSigns => '이상한 소음, 냄새, 발열이 없음';

  @override
  String get checkAccessories => '함께 받은 액세서리가 아직 작동함';

  @override
  String get claimTitle => '고장 났나요?';

  @override
  String claimRow(String status) {
    return '보증 청구: $status';
  }

  @override
  String get claimStatusDraft => '미접수';

  @override
  String get claimStatusSubmitted => '접수됨';

  @override
  String get claimStatusResolved => '완료';

  @override
  String get claimStatusRejected => '거절됨';

  @override
  String get claimCoverTitle => '아직 보증 기간인가요?';

  @override
  String get claimCoverOwn => '기본 보증으로 보장됩니다';

  @override
  String claimReturnOpen(String date) {
    return '$date까지 반품할 수 있습니다';
  }

  @override
  String get claimPapersTitle => '서류';

  @override
  String get claimPaperHave => '있음';

  @override
  String get claimPaperMissing => '없음';

  @override
  String get claimContactTitle => '연락처';

  @override
  String claimContactSeller(String retailer) {
    return '구매처: $retailer';
  }

  @override
  String get claimFaultTitle => '고장 내용';

  @override
  String get claimFaultHint => '고장 내용과 발생 시점을 적어 주세요';

  @override
  String claimFaultPhotos(int count, int max) {
    return '고장 사진 ($count/$max)';
  }

  @override
  String get claimAddPhoto => '사진 추가';

  @override
  String get kindFaultPhoto => '고장 사진';

  @override
  String get claimRecordTitle => '청구 기록';

  @override
  String get claimFieldStatus => '상태';

  @override
  String get claimFieldDate => '접수일';

  @override
  String get claimFieldReference => '접수 번호';

  @override
  String get claimFollowUp => '진행 상황 확인을 알려 주기';

  @override
  String get claimFollowUpDate => '알림 날짜';

  @override
  String get claimFollowUpTitle => '보증 청구 진행 상황 확인';

  @override
  String get claimMarkSent => '접수됨으로 표시';

  @override
  String get claimSaved => '저장했습니다';

  @override
  String get claimClosedSnack => '청구를 종료했습니다';

  @override
  String get claimDelete => '청구 삭제';

  @override
  String get claimDeleteConfirm => '이 청구와 고장 사진을 삭제할까요?';

  @override
  String claimCheckFailed(String text) {
    return '문제 있음: $text';
  }

  @override
  String get claimPackTitle => '보증 청구 서류';

  @override
  String get claimPackAction => '서류 내보내기';

  @override
  String get claimPackMainWarranty => '기본 보증';

  @override
  String get claimPackWarning =>
      '이 파일에는 일련번호, 영수증, 고장 사진이 들어 있습니다. 제조사나 판매점에만 공유하세요.';

  @override
  String get claimPackSave => '기기에 저장';

  @override
  String get claimLookup => '제조사 사이트에서 보증 조회';

  @override
  String get claimLookupHint => '일련번호가 자동으로 복사됩니다';

  @override
  String get serviceTitle => '서비스 기록';

  @override
  String serviceRow(int count) {
    return '서비스 기록 ($count)';
  }

  @override
  String get serviceEmptyTitle => '아직 수리 기록이 없습니다';

  @override
  String get serviceEmptyBody => '수리를 기록하면 날짜, 비용, 영수증을 이 물품과 함께 보관할 수 있습니다.';

  @override
  String get repairTitle => '수리';

  @override
  String get repairAdd => '수리 추가';

  @override
  String get repairFieldDate => '수리 날짜';

  @override
  String get repairFieldDescription => '수리 내용';

  @override
  String get repairDescriptionHint => '예: 전원 보드 교체';

  @override
  String get repairErrDescription => '수리 내용을 입력하세요';

  @override
  String get repairMoreDetails => '세부 정보 추가';

  @override
  String get repairFieldProvider => '수리한 곳';

  @override
  String get repairFieldCost => '비용';

  @override
  String get repairFieldWarrantyEnd => '수리 보증 만료일';

  @override
  String get repairErrWarrantyEnd => '수리 날짜 이후여야 합니다';

  @override
  String repairWarrantyUntil(String date) {
    return '수리 보증: $date까지';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get repairAddBill => '영수증 추가';

  @override
  String get repairSaved => '수리를 저장했습니다';

  @override
  String get repairDelete => '수리 삭제';

  @override
  String get repairDeleteConfirm => '이 수리와 영수증을 삭제할까요?';

  @override
  String get claimRecordRepairTitle => '수리를 기록할까요?';

  @override
  String get claimRecordRepairBody => '이 수리의 날짜, 비용, 영수증을 물품과 함께 보관하세요.';

  @override
  String get claimRecordRepairSkip => '나중에';

  @override
  String get notifRepairTitle => '수리 보증이 곧 만료됩니다';

  @override
  String get notifRepairTitleToday => '수리 보증이 오늘 만료됩니다';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: 수리 보증은 $date까지입니다.';
  }

  @override
  String get repairRemindPro => 'Premium으로 알림 일정 받기';

  @override
  String get benefitMaintenance => '무제한 관리 계획';

  @override
  String get maintTitle => '정기 관리';

  @override
  String maintRow(int count) {
    return '정기 관리($count)';
  }

  @override
  String get maintSuggestRow => '정기적으로 필요한 작업 보기';

  @override
  String get maintSuggestHint => '제안 – 변경할 수 있습니다';

  @override
  String get maintAdd => '추가';

  @override
  String get maintAddOwn => '다른 작업 추가';

  @override
  String maintAdded(String title) {
    return '$title 추가됨';
  }

  @override
  String get maintEmptyTitle => '예정된 관리 없음';

  @override
  String get maintEmptyBody => '청소나 점검처럼 반복되는 작업을 추가하세요.';

  @override
  String get maintRecordDate => '완료 날짜';

  @override
  String get maintRecordPlace => '작업한 곳';

  @override
  String get maintRecordDelete => '관리 기록 삭제';

  @override
  String get maintRecordDeleteConfirm => '이 관리 기록을 삭제할까요? 계획은 유지됩니다.';

  @override
  String get taskAcFilter => '에어컨 필터 청소';

  @override
  String get taskAcService => '에어컨 전체 점검';

  @override
  String get taskWaterFilter => '정수 필터 교체';

  @override
  String get taskWaterTank => '물탱크 청소';

  @override
  String get taskWasherDrum => '세탁조 청소';

  @override
  String get taskWasherFilter => '배수 필터 청소';

  @override
  String get taskFridgeSeal => '문 패킹 청소';

  @override
  String get taskFridgeCoil => '응축기 코일 청소';

  @override
  String get taskTyres => '타이어 점검';

  @override
  String get taskVehicleService => '차량 정기 점검';

  @override
  String get taskLaptopVents => '통풍구 청소';

  @override
  String get calendarAdd => '캘린더에 추가';

  @override
  String calendarEventTitle(String item) {
    return '$item: 보증 종료';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle => '자동 백업이 작동하지 않습니다';

  @override
  String get notifAutoBackupBodyAction =>
      '앱을 열어 백업 폴더를 다시 선택하거나 백업 비밀번호를 입력하세요.';

  @override
  String get notifAutoBackupBodyWaiting =>
      '3일 동안 백업을 저장하지 못했습니다. 앱을 열어 백업 폴더를 확인하세요.';

  @override
  String get benefitAutoBackup => '자동 백업, 여러 버전 보관';

  @override
  String get autoBackupTitle => '자동 백업';

  @override
  String get autoBackupRowOff => '선택한 폴더에 백업을 알아서 저장합니다';

  @override
  String get autoBackupRowPaused => '일시 중지됨';

  @override
  String get autoBackupRowNotWorking => '작동하지 않음';

  @override
  String get autoBackupIntro =>
      'Smart Warranty는 데이터가 바뀌면 매일 또는 매주, 선택한 폴더에 암호화된 백업을 저장합니다. 비밀번호 없이는 누구도 파일을 열 수 없습니다.';

  @override
  String get autoBackupPausedTitle => '암호화 키 재설정 후 일시 중지됨';

  @override
  String get autoBackupPausedBody =>
      '폴더에 이미 있는 백업에는 사진과 영수증이 그대로 들어 있습니다. 필요하면 먼저 복원하세요. 새 백업이 오래된 백업을 차례로 대체합니다.';

  @override
  String get autoBackupResume => '백업 계속하기';

  @override
  String get autoBackupNoPremiumTitle => 'Premium이 종료되어 일시 중지됨';

  @override
  String get autoBackupNoPremiumBody =>
      '폴더, 비밀번호, 저장된 백업은 그대로 유지됩니다. Premium을 갱신하면 자동 백업이 다시 시작됩니다.';

  @override
  String get autoBackupFolderLostTitle => '백업 폴더에 접근할 수 없습니다';

  @override
  String get autoBackupFolderLostBody =>
      '앱이 더 이상 폴더에 접근할 수 없거나 폴더가 삭제되었습니다. 폴더를 다시 선택하세요. 비밀번호는 그대로입니다.';

  @override
  String get autoBackupKeyLostTitle => '백업 비밀번호를 다시 설정하세요';

  @override
  String get autoBackupKeyLostBody =>
      '이 휴대폰에 자동 백업의 키가 더 이상 없습니다. 계속하려면 비밀번호를 다시 설정하세요.';

  @override
  String get autoBackupFailingBody =>
      '며칠 동안 백업을 저장하지 못했습니다. 폴더가 아직 있고 여유 공간이 있는지 확인한 다음 지금 백업하세요.';

  @override
  String get autoBackupRetrying => '마지막 백업을 저장하지 못했습니다. 앱이 알아서 다시 시도합니다.';

  @override
  String get autoBackupOnDeviceTitle => '백업이 이 휴대폰 자체에 있습니다';

  @override
  String get autoBackupOnDeviceBody =>
      '휴대폰을 잃어버리거나 고장 나면 백업도 함께 사라집니다. 메모리 카드의 폴더나 다른 앱이 클라우드에 동기화하는 폴더를 선택하거나, 가끔 다른 곳에도 백업을 저장하세요.';

  @override
  String autoBackupVersions(int count) {
    return '폴더에 백업 $count개';
  }

  @override
  String get autoBackupNow => '지금 백업';

  @override
  String get autoBackupRunning => '백업 중…';

  @override
  String get autoBackupSaved => '백업을 저장했습니다';

  @override
  String get autoBackupUpToDate => '이미 최신 상태입니다';

  @override
  String get autoBackupBusy => '다른 백업 또는 복원이 진행 중입니다. 잠시 후 다시 시도하세요.';

  @override
  String get autoBackupFailed => '백업을 저장하지 못했습니다';

  @override
  String get autoBackupOptions => '일정 및 내용';

  @override
  String get autoBackupFrequency => '주기';

  @override
  String get autoBackupDaily => '매일';

  @override
  String get autoBackupWeekly => '매주';

  @override
  String get autoBackupKeep => '보관할 백업 수';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return '백업당 약 $size × $count개';
  }

  @override
  String get autoBackupFolderSection => '폴더 및 비밀번호';

  @override
  String get autoBackupFolder => '폴더';

  @override
  String get autoBackupChangeFolderTitle => '폴더를 변경할까요?';

  @override
  String get autoBackupChangeFolderBody =>
      '현재 폴더의 백업은 그대로 남습니다. 새 폴더에는 전체 백업을 저장합니다.';

  @override
  String get autoBackupChooseFolder => '폴더 선택';

  @override
  String get autoBackupCheckPassword => '비밀번호 확인';

  @override
  String get autoBackupCheckRight => '비밀번호가 맞습니다';

  @override
  String get autoBackupCheckWrong => '백업 비밀번호가 아닙니다';

  @override
  String get autoBackupChangePassword => '비밀번호 변경';

  @override
  String get autoBackupChangePasswordNote =>
      '새 비밀번호는 지금부터 만드는 백업에 적용됩니다. 폴더에 이미 있는 백업은 이전 비밀번호로 열립니다.';

  @override
  String get autoBackupPasswordChanged => '비밀번호를 변경했습니다';

  @override
  String get autoBackupOffTitle => '자동 백업을 끌까요?';

  @override
  String get autoBackupOffBody =>
      '저장된 백업은 폴더에 그대로 남습니다. 다시 켜려면 비밀번호를 설정하고 폴더를 한 번 더 선택해야 합니다.';

  @override
  String get autoBackupOffConfirm => '끄기';

  @override
  String get autoBackupFolderHeading => '백업을 저장할 위치를 선택하세요';

  @override
  String get autoBackupFolderHintOwn =>
      '전용 폴더를 만들거나 선택하세요. 예: Documents/SmartWarranty';

  @override
  String get autoBackupFolderHintSafe =>
      '휴대폰을 잃어버려도 안전하도록 메모리 카드의 폴더나 다른 앱이 클라우드에 동기화하는 폴더를 선택하세요.';

  @override
  String get backupBannerBodyOnDevice =>
      '자동 백업이 이 휴대폰에 저장되어 있습니다. 다른 곳에도 백업을 하나 더 저장하세요.';

  @override
  String get autoBackupNoticeBody => '확인하기 전까지 새 백업이 저장되지 않습니다.';

  @override
  String get autoBackupInvite => '자동 백업 켜기';

  @override
  String get diagnosticsAutoBackupError => '자동 백업 오류';

  @override
  String get ownershipTitle => '소유 비용';

  @override
  String get ownershipLocked => 'Premium으로 물건에 실제로 든 비용을 확인하세요';

  @override
  String get ownershipOpen => '자세히 보기';

  @override
  String get ownershipSpent => '총지출';

  @override
  String get ownershipPurchase => '구매';

  @override
  String ownershipPerYear(String amount) {
    return '연간 $amount';
  }

  @override
  String get ownershipByYear => '연도별 지출';

  @override
  String get ownershipByCategory => '카테고리별 지출';

  @override
  String get ownershipNoDate => '날짜 없음';

  @override
  String ownershipCovered(String percent) {
    return '구매 금액의 $percent가 아직 보증 기간입니다';
  }

  @override
  String get ownershipItems => '연간 비용순 물품';

  @override
  String get ownershipEstimate => '현재 추정 가치';

  @override
  String get ownershipEstimateNote =>
      '카테고리의 사용 수명에 걸쳐 구매가를 균등하게 줄인 추정치입니다. 감정가가 아닙니다.';

  @override
  String ownershipUndated(String items) {
    return '구매일이 없는 $items는 추정하지 않았습니다';
  }

  @override
  String get ownershipLifetimes => '물품 사용 수명';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count년',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return '수리비가 구매가의 $percent에 달했습니다. 새 제품 가격과 비교해 보세요.';
  }

  @override
  String get benefitOwnership => '소유 비용: 수리, 정기 관리, 가치';
}
