// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'Trang chủ';

  @override
  String get homeEmpty => 'Chưa có đồ dùng nào';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get categoriesAndRooms => 'Danh mục & phòng';

  @override
  String get categoriesTab => 'Danh mục';

  @override
  String get roomsTab => 'Phòng';

  @override
  String get unnamedItem => 'Chưa đặt tên';

  @override
  String get uncategorized => 'Chưa phân loại';

  @override
  String get createNew => 'Tạo mới';

  @override
  String get searchHint => 'Tìm kiếm';

  @override
  String get noResults => 'Không có kết quả';

  @override
  String get actionRename => 'Đổi tên';

  @override
  String get actionHide => 'Ẩn';

  @override
  String get actionUnhide => 'Hiện';

  @override
  String get actionDelete => 'Xóa';

  @override
  String get actionCancel => 'Hủy';

  @override
  String get actionSave => 'Lưu';

  @override
  String get hiddenBadge => 'Đã ẩn';

  @override
  String get newCategoryTitle => 'Danh mục mới';

  @override
  String get newRoomTitle => 'Phòng mới';

  @override
  String get renameTitle => 'Đổi tên';

  @override
  String get nameLabel => 'Tên';

  @override
  String get errNameRequired => 'Cần nhập tên';

  @override
  String get errNameTooLong => 'Tên tối đa 40 ký tự';

  @override
  String get errNameDuplicate => 'Tên này đã được dùng';

  @override
  String get errGeneric => 'Có lỗi xảy ra. Hãy thử lại.';

  @override
  String deleteTitle(String name) {
    return 'Xóa \"$name\"?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đồ sẽ chuyển về Chưa phân loại.',
      zero: 'Không có đồ nào bị ảnh hưởng.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'Tivi';

  @override
  String get catMobile => 'Điện thoại';

  @override
  String get catLaptop => 'Máy tính';

  @override
  String get catAirConditioner => 'Máy lạnh';

  @override
  String get catWashingMachine => 'Máy giặt';

  @override
  String get catRefrigerator => 'Tủ lạnh';

  @override
  String get catWaterPurifier => 'Máy lọc nước';

  @override
  String get catVehicle => 'Xe';

  @override
  String get catElectrical => 'Điện / inverter';

  @override
  String get catFurniture => 'Nội thất';

  @override
  String get catTools => 'Dụng cụ';

  @override
  String get catJewelry => 'Trang sức';

  @override
  String get catOther => 'Khác';

  @override
  String get roomLiving => 'Phòng khách';

  @override
  String get roomBedroom => 'Phòng ngủ';

  @override
  String get roomKitchen => 'Bếp';

  @override
  String get roomBathroom => 'Phòng tắm';

  @override
  String get roomOffice => 'Phòng làm việc';

  @override
  String get roomGarage => 'Gara';

  @override
  String get roomBalcony => 'Ban công';

  @override
  String get itemFormNewTitle => 'Thêm đồ';

  @override
  String get itemFormEditTitle => 'Sửa đồ';

  @override
  String get closeTooltip => 'Đóng';

  @override
  String get fieldName => 'Tên đồ';

  @override
  String get requiredMark => 'bắt buộc';

  @override
  String get fieldCategory => 'Danh mục';

  @override
  String get fieldRoom => 'Phòng';

  @override
  String get sectionPurchase => 'Mua hàng';

  @override
  String get fieldPurchaseDate => 'Ngày mua';

  @override
  String get fieldPrice => 'Giá';

  @override
  String get fieldCurrency => 'Tiền tệ';

  @override
  String get fieldRetailer => 'Nơi mua';

  @override
  String get sectionWarranty => 'Bảo hành';

  @override
  String get modeMonths => 'Số tháng';

  @override
  String get modeUntil => 'Ngày hết hạn';

  @override
  String get fieldMonths => 'Số tháng';

  @override
  String get monthsSuffix => 'tháng';

  @override
  String get fieldExpiryDate => 'Hết hạn vào ngày';

  @override
  String warrantyExpires(String date) {
    return 'Hết hạn: $date';
  }

  @override
  String get sectionProduct => 'Chi tiết sản phẩm';

  @override
  String get fieldBrand => 'Hãng';

  @override
  String get fieldModel => 'Model';

  @override
  String get fieldSerial => 'Số serial';

  @override
  String get fieldBarcode => 'Mã vạch';

  @override
  String get fieldInvoiceNo => 'Số hóa đơn';

  @override
  String get fieldNotes => 'Ghi chú';

  @override
  String get clearDate => 'Xóa ngày';

  @override
  String get errItemNameTooLong => 'Tên tối đa 160 ký tự';

  @override
  String get errPurchaseInFuture => 'Ngày mua không được ở tương lai';

  @override
  String get errNeedPurchaseDate => 'Cần ngày mua để tính hạn';

  @override
  String get errEndBeforePurchase => 'Hạn bảo hành phải sau ngày mua';

  @override
  String get errPriceNegative => 'Giá không được âm';

  @override
  String get errPriceInvalid => 'Nhập số tiền hợp lệ';

  @override
  String get errMonthsRange => 'Nhập từ 0 đến 600 tháng';

  @override
  String errFieldTooLong(int max) {
    return 'Quá dài (tối đa $max ký tự)';
  }

  @override
  String get discardTitle => 'Bỏ thay đổi?';

  @override
  String get discardKeepEditing => 'Tiếp tục sửa';

  @override
  String get discardConfirm => 'Bỏ';

  @override
  String get draftFoundTitle => 'Bạn có bản nháp chưa lưu';

  @override
  String get draftRestore => 'Khôi phục';

  @override
  String get saveErrNotFound => 'Đồ này không còn tồn tại.';

  @override
  String get saveErrStale =>
      'Đồ này đã được sửa ở nơi khác. Hãy quay lại và mở lại.';

  @override
  String get saveErrCrypto => 'Không thể bảo vệ hoặc đọc dữ liệu đã mã hóa.';

  @override
  String get saveErrStorage => 'Không đủ dung lượng lưu trữ.';

  @override
  String get loadErrCrypto =>
      'Không đọc được dữ liệu đã mã hóa. Hãy khôi phục từ bản sao lưu.';

  @override
  String get loadErrNotFound => 'Không tìm thấy đồ.';

  @override
  String get navReminders => 'Nhắc hạn';

  @override
  String get navReports => 'Báo cáo';

  @override
  String get emptyHomeTitle => 'Bắt đầu với món đồ đắt nhất';

  @override
  String get emptyHomeBody =>
      'Chụp hóa đơn, Smart Warranty sẽ tự điền phần còn lại và nhắc bạn trước khi hết hạn.';

  @override
  String get emptyHomeAction => 'Thêm đồ mới';

  @override
  String get homeGreetingMorning => 'Chào buổi sáng';

  @override
  String get homeGreetingNoon => 'Chào buổi trưa';

  @override
  String get homeGreetingAfternoon => 'Chào buổi chiều';

  @override
  String get homeGreetingEvening => 'Chào buổi tối';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'Thêm đồ mới';

  @override
  String get quickAddScanReceipt => 'Quét hóa đơn';

  @override
  String get quickAddScanReceiptHint => 'Tự điền tên, ngày, giá';

  @override
  String get quickAddManual => 'Nhập tay';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $count lượt miễn phí tháng này',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => 'Hết lượt miễn phí tháng này';

  @override
  String quickAddOcrBadge(int count) {
    return 'Còn $count lượt';
  }

  @override
  String get quickAddManualHint => 'Chỉ cần nhập tên';

  @override
  String get quickAddPickPhoto => 'Ảnh';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr => 'Tệp sẽ được đính kèm, không tự đọc';

  @override
  String get receiptTip => 'Đặt hóa đơn trên nền tối, đủ sáng';

  @override
  String get cameraPrimerBody =>
      'Cho phép dùng camera để chụp hóa đơn? Ảnh chỉ lưu trên máy bạn.';

  @override
  String get cameraDeniedBody =>
      'Chưa có quyền camera. Bạn vẫn có thể chọn ảnh có sẵn.';

  @override
  String get cameraBlockedBody =>
      'Quyền camera đang bị tắt. Bật lại trong Cài đặt hệ thống, hoặc chọn ảnh có sẵn.';

  @override
  String get cameraAllow => 'Cho phép';

  @override
  String get cameraChoosePhoto => 'Chọn ảnh';

  @override
  String get openSettings => 'Mở cài đặt';

  @override
  String get actionClose => 'Đóng';

  @override
  String get fabAddItem => 'Thêm đồ';

  @override
  String itemDeleted(String name) {
    return 'Đã xóa $name';
  }

  @override
  String get actionUndo => 'Hoàn tác';

  @override
  String get actionRestore => 'Khôi phục';

  @override
  String get recentlyDeletedTitle => 'Đã xóa gần đây';

  @override
  String get recentlyDeletedEmpty => 'Chưa có đồ nào bị xóa';

  @override
  String get recentlyDeletedNote =>
      'Đồ đã xóa được giữ 30 ngày để bạn khôi phục.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ngày',
    );
    return 'Đã xóa $date · Còn $_temp0';
  }

  @override
  String itemRestored(String name) {
    return 'Đã khôi phục $name';
  }

  @override
  String restoreItemSemantics(String name) {
    return 'Khôi phục $name';
  }

  @override
  String get actionEdit => 'Sửa';

  @override
  String menuActionsFor(String name) {
    return 'Thao tác cho $name';
  }

  @override
  String get menuActions => 'Thao tác';

  @override
  String get statusActive => 'Còn bảo hành';

  @override
  String get statusExpiringSoon => 'Sắp hết';

  @override
  String get statusExpired => 'Đã hết';

  @override
  String get statusNone => 'Chưa có thông tin';

  @override
  String get remainingLastDay => 'Hôm nay là ngày cuối bảo hành';

  @override
  String get expiredYesterday => 'Hết hạn hôm qua';

  @override
  String get warrantyNoInfo => 'Chưa có thông tin bảo hành';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ngày',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tháng',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count năm',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return 'Còn $text';
  }

  @override
  String expiredAgo(String text) {
    return 'Hết hạn $text trước';
  }

  @override
  String get attachStripLabel => 'Tệp đính kèm';

  @override
  String get attachAddPhoto => 'Ảnh';

  @override
  String get attachAddReceipt => 'Hóa đơn';

  @override
  String get attachSheetTitle => 'Thêm tệp';

  @override
  String get attachKindHeading => 'Loại tệp';

  @override
  String get kindPhoto => 'Ảnh';

  @override
  String get kindReceipt => 'Hóa đơn';

  @override
  String get kindWarrantyCard => 'Phiếu bảo hành';

  @override
  String get kindManual => 'HDSD';

  @override
  String get kindServiceBill => 'Phiếu sửa chữa';

  @override
  String get kindOther => 'Khác';

  @override
  String get attachSourceCamera => 'Chụp ảnh';

  @override
  String get attachSourceGallery => 'Chọn ảnh từ thư viện';

  @override
  String get attachSourcePdf => 'Chọn tệp PDF';

  @override
  String get attachRemove => 'Xóa tệp';

  @override
  String get attachProcessing => 'Đang xử lý tệp';

  @override
  String get actionProcessing => 'Đang xử lý';

  @override
  String get attachErrStorageFull =>
      'Bộ nhớ đầy. Hãy giải phóng dung lượng rồi thử lại.';

  @override
  String get attachErrTooLarge => 'Tệp quá lớn (tối đa 25 MB).';

  @override
  String get attachErrUnsupported => 'Chỉ nhận ảnh JPEG, PNG, WebP hoặc PDF.';

  @override
  String get attachErrCorrupt => 'Không đọc được tệp này.';

  @override
  String get attachErrNotFound => 'Không tìm thấy tệp.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã lưu đồ, nhưng $count tệp chưa gắn được.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'Nhân bản';

  @override
  String get actionShareInfo => 'Chia sẻ thông tin';

  @override
  String savedNamed(String name) {
    return 'Đã lưu $name';
  }

  @override
  String get itemDuplicated => 'Đã nhân bản';

  @override
  String get openInvoice => 'Mở hóa đơn';

  @override
  String get addWarrantyInfo => 'Thêm bảo hành';

  @override
  String get detailSectionProduct => 'Sản phẩm';

  @override
  String get serialShow => 'Hiện';

  @override
  String get serialHide => 'Ẩn';

  @override
  String get serialCopy => 'Sao chép';

  @override
  String get serialCopied => 'Đã sao chép số serial';

  @override
  String itemCopyName(String name) {
    return '$name (bản sao)';
  }

  @override
  String attachGridTitle(int count) {
    return 'Ảnh & giấy tờ ($count)';
  }

  @override
  String get viewerActionShare => 'Chia sẻ';

  @override
  String get viewerActionChangeKind => 'Đổi loại';

  @override
  String get viewerChangeKindTitle => 'Đổi loại tệp';

  @override
  String get viewerEncryptedNote =>
      'Tệp được mã hóa trên máy. Khi chia sẻ, một bản sao giải mã sẽ được gửi đi.';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return 'Trang $page';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return 'Trang $page/$total';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return 'Trang $page trên $total';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'Chỉ hiển thị $count trang đầu';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, tệp $index trên $total';
  }

  @override
  String get homeSearchHint => 'Tìm đồ, hãng, serial…';

  @override
  String get clearSearch => 'Xóa tìm kiếm';

  @override
  String get filterAll => 'Tất cả';

  @override
  String get sortLabel => 'Sắp xếp';

  @override
  String get sortExpiry => 'Hết hạn sớm nhất';

  @override
  String get sortName => 'Tên';

  @override
  String get sortPurchaseDate => 'Ngày mua';

  @override
  String get sortPrice => 'Giá';

  @override
  String get noMatchesTitle => 'Không tìm thấy đồ nào';

  @override
  String get clearFilters => 'Xóa bộ lọc';

  @override
  String get settingsExpiringTitle => 'Ngưỡng \"Sắp hết\"';

  @override
  String get settingsExpiringHint =>
      'Đồ có bảo hành kết thúc trong số ngày này được tính là sắp hết.';

  @override
  String get attentionTitle => 'Cần chú ý';

  @override
  String get overviewSubtitle => 'Mọi bảo hành của bạn trong một chỗ';

  @override
  String get ringCaption => 'còn bảo hành';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '$percent% đồ có hạn còn bảo hành, $inWarranty trên $tracked: $active còn dài hạn, $soon sắp hết, $expired đã hết';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return '$inWarranty/$tracked đồ có hạn còn bảo hành';
  }

  @override
  String get overviewLegendActive => 'Còn dài hạn';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count, nhấn để lọc';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ngày',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đồ vật',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'Tổng giá trị đồ đã mua';

  @override
  String get reportsAddPrice => 'Thêm giá mua để thấy tổng giá trị';

  @override
  String reportsActive(int count) {
    return '$count còn bảo hành';
  }

  @override
  String get reportsTimelineTitle => 'Hết bảo hành 12 tháng tới';

  @override
  String reportsTimelinePeak(String month, int count) {
    return 'Cao nhất: $month, $count món';
  }

  @override
  String get reportsTimelineNone =>
      'Không có đồ nào hết bảo hành trong 12 tháng tới';

  @override
  String get reportsMonthAxisPattern => '\'T\'M';

  @override
  String get reportsChartSemantics =>
      'Biểu đồ cột số đồ hết bảo hành trong 12 tháng tới. Bảng bên dưới liệt kê từng tháng.';

  @override
  String get reportsTableToggle => 'Xem dạng bảng';

  @override
  String get reportsTableMonth => 'Tháng';

  @override
  String get reportsTableCount => 'Đồ hết hạn';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: $count đồ';
  }

  @override
  String get reportsBreakdownTitle => 'Theo phòng';

  @override
  String get benefitBreakdown => 'Phân bổ giá trị theo phòng và danh mục';

  @override
  String get reportsBreakdownByCategory => 'Theo danh mục';

  @override
  String get reportsNoRoom => 'Chưa có phòng';

  @override
  String reportsBreakdownRest(int count) {
    return 'Khác ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return 'Không tính $items ở tiền tệ khác';
  }

  @override
  String get reportsBreakdownLocked => 'Xem giá trị từng phòng với Premium';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => 'Xuất báo cáo PDF cho bảo hiểm';

  @override
  String get reportPdfTitle => 'Báo cáo bảo hành cho bảo hiểm';

  @override
  String reportPdfGenerated(String date) {
    return 'Tạo ngày $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'Chủ sở hữu: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'Số đồ: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'Còn bảo hành: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'Tổng giá trị: $amount';
  }

  @override
  String get reportPdfColumnItem => 'Đồ vật';

  @override
  String get reportPdfColumnBrandModel => 'Hãng / model';

  @override
  String get reportPdfColumnSerial => 'Số serial';

  @override
  String get reportPdfColumnPurchased => 'Ngày mua';

  @override
  String get reportPdfColumnPrice => 'Giá';

  @override
  String get reportPdfColumnStatus => 'Bảo hành';

  @override
  String get reportPdfAppendix => 'Phụ lục: hóa đơn';

  @override
  String reportPdfReceiptOf(String name) {
    return 'Hóa đơn: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return '$count ảnh không đưa vào được báo cáo này';
  }

  @override
  String get reportPdfFooter => 'Giá do chủ sở hữu tự ghi nhận';

  @override
  String reportPdfPage(String page, String total) {
    return 'Trang $page / $total';
  }

  @override
  String get reportExportTitle => 'Báo cáo PDF cho bảo hiểm';

  @override
  String get reportScopeTitle => 'Nội dung báo cáo';

  @override
  String get reportScopeStatus => 'Trạng thái';

  @override
  String get reportScopePick => 'Chọn…';

  @override
  String get reportOptPhotos => 'Kèm ảnh đồ vật';

  @override
  String get reportOptReceipts => 'Kèm hóa đơn ở phụ lục';

  @override
  String get reportOptMask => 'Che số serial';

  @override
  String get reportOptMaskHint => 'Chỉ hiện 4 ký tự cuối';

  @override
  String get reportOptOwner => 'Tên chủ sở hữu (không bắt buộc)';

  @override
  String get reportPreviewTitle => 'Xem trước trang 1';

  @override
  String get reportPreviewEmpty => 'Không có đồ nào trong phạm vi này';

  @override
  String get reportPreviewFailed => 'Không hiện được bản xem trước';

  @override
  String get reportExportAction => 'Xuất & chia sẻ';

  @override
  String reportGenerating(int done, int total) {
    return 'Đang tạo PDF… $done/$total đồ';
  }

  @override
  String get reportFontJapanese => 'tiếng Nhật';

  @override
  String get reportFontKorean => 'tiếng Hàn';

  @override
  String get reportFontChineseSimplified => 'tiếng Trung giản thể';

  @override
  String get reportFontChineseTraditional => 'tiếng Trung phồn thể';

  @override
  String get reportFontNeededTitle => 'Tải phông chữ?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'Báo cáo này cần phông chữ $fonts ($size) để hiển thị chữ. Phông chữ chỉ tải một lần và được giữ trên máy.';
  }

  @override
  String get reportFontDownload => 'Tải về';

  @override
  String reportFontDownloading(int percent) {
    return 'Đang tải phông chữ… $percent%';
  }

  @override
  String get reportFontFailedTitle => 'Không tải được phông chữ';

  @override
  String get reportFontFailedBody =>
      'Bạn vẫn có thể xuất ngay, nhưng một số ký tự có thể hiện thành ô vuông.';

  @override
  String get reportFontExportAnyway => 'Vẫn xuất';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'Phông chữ $fonts ($size) sẽ được tải khi bạn xuất.';
  }

  @override
  String reportSkippedSnack(int count) {
    return '$count ảnh không đưa vào được báo cáo';
  }

  @override
  String get reportExportFailed => 'Không tạo được PDF';

  @override
  String get notifChannelWarranty => 'Nhắc bảo hành';

  @override
  String get notifChannelMaintenance => 'Bảo dưỡng';

  @override
  String get notifChannelCustom => 'Nhắc tùy chỉnh';

  @override
  String get notifTitleLastDay => 'Hôm nay là ngày cuối bảo hành';

  @override
  String notifTitleDaysLeft(int days) {
    return 'Còn $days ngày bảo hành';
  }

  @override
  String get notifTitleSoon => 'Sắp hết bảo hành';

  @override
  String notifBodyLastDay(String item) {
    return '$item – kiểm tra ngay hôm nay';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item – kiểm tra máy và gửi bảo hành nếu cần';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item hết bảo hành ngày $date (còn $days ngày). Kiểm tra trước nhé?';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count bảo hành sắp hết hạn';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: hôm nay';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: còn $days ngày';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody => 'Một bảo hành sắp hết hạn. Mở ứng dụng để xem.';

  @override
  String get notifGroupHiddenBody => 'Mở ứng dụng để xem.';

  @override
  String get notifActionView => 'Xem';

  @override
  String get notifActionSnoozeSevenDays => 'Hoãn 7 ngày';

  @override
  String get notifActionSnoozeToLastDay => 'Hoãn đến ngày cuối';

  @override
  String get notifActionDone => 'Đã xong';

  @override
  String get notifActionMute => 'Không cần nhắc nữa';

  @override
  String remSegUpcoming(int count) {
    return 'Sắp tới ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'Quá hạn ($count)';
  }

  @override
  String get remSegDone => 'Đã xong';

  @override
  String get remGroupToday => 'Hôm nay';

  @override
  String get remGroupThisWeek => 'Tuần này';

  @override
  String get remGroupThisMonth => 'Tháng này';

  @override
  String get remGroupLater => 'Sau đó';

  @override
  String remNextDates(String dates) {
    return 'Các lần nhắc sau: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'Hết hạn $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'Nhắc lần tới: $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'Đã nhắc: $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'Đã đánh dấu xong ($milestone)';
  }

  @override
  String get remActionDone => 'Đã xong';

  @override
  String get remDoneSnack => 'Đã đánh dấu xong';

  @override
  String get remSnoozedSevenDays => 'Đã hoãn 7 ngày';

  @override
  String get remSnoozedToLastDay => 'Đã hoãn đến ngày cuối';

  @override
  String get remEmptyUpcoming => 'Chưa có nhắc sắp tới';

  @override
  String get remEmptyUpcomingBody =>
      'Nhắc bảo hành và nhắc tự tạo sẽ hiện ở đây.';

  @override
  String get remEmptyOverdue => 'Không có nhắc quá hạn';

  @override
  String get remEmptyOverdueBody =>
      'Nhắc đã quá hạn mà chưa xong sẽ hiện ở đây.';

  @override
  String get remEmptyDone => 'Chưa có nhắc hoàn thành';

  @override
  String get remEmptyDoneBody => 'Nhắc bạn đánh dấu đã xong sẽ hiện ở đây.';

  @override
  String remBadgeLabel(int count) {
    return '$count nhắc cần xử lý';
  }

  @override
  String get setRemSection => 'Nhắc hạn';

  @override
  String get setRemEnabled => 'Nhắc hạn bảo hành';

  @override
  String get setRemOffsets => 'Mốc nhắc mặc định';

  @override
  String get setRemTime => 'Giờ nhắc';

  @override
  String remOffsetsValue(String days) {
    return '$days ngày trước';
  }

  @override
  String get remOffsetsSheetHint => 'Chọn lúc nhắc trước khi hết bảo hành.';

  @override
  String get remOffsetOnDay => 'Đúng ngày cuối';

  @override
  String get remOffsetsUseDefault => 'Dùng mặc định';

  @override
  String get remOffsetsNeedOne => 'Chọn ít nhất một mốc';

  @override
  String get formRemSection => 'Nhắc hạn';

  @override
  String get formRemSwitch => 'Nhắc hạn cho đồ này';

  @override
  String formRemOffsets(String value) {
    return 'Nhắc trước: $value ngày';
  }

  @override
  String detailRemRow(int count) {
    return 'Nhắc hạn ($count sắp tới)';
  }

  @override
  String get detailRemOff => 'Nhắc hạn bảo hành: Đã tắt';

  @override
  String get remBannerOff => 'Thông báo đang tắt';

  @override
  String get remBannerEnable => 'Bật lại';

  @override
  String get primerTitle => 'Nhận nhắc đúng lúc';

  @override
  String get primerBody =>
      'Smart Warranty có thể báo trước khi bảo hành hết hạn. Nhắc hạn chỉ nằm trên máy này.';

  @override
  String get primerBodyReminder =>
      'Smart Warranty có thể báo khi một nhắc hạn đến ngày. Nhắc hạn chỉ nằm trên máy này.';

  @override
  String get primerAllow => 'Cho phép';

  @override
  String get primerLater => 'Để sau';

  @override
  String get notifHiddenCustomBody =>
      'Bạn có một nhắc hạn. Mở ứng dụng để xem.';

  @override
  String get remAdd => 'Thêm nhắc hạn';

  @override
  String get remDeletedSnack => 'Đã xóa nhắc hạn';

  @override
  String remRepeatsEvery(int days) {
    return 'Lặp mỗi $days ngày';
  }

  @override
  String get remFormNewTitle => 'Nhắc hạn mới';

  @override
  String get remFormEditTitle => 'Sửa nhắc hạn';

  @override
  String get remFieldItem => 'Đồ';

  @override
  String get remFieldTitle => 'Tiêu đề';

  @override
  String get remFieldDate => 'Ngày';

  @override
  String get remFieldTime => 'Giờ';

  @override
  String get remFieldRepeat => 'Lặp lại';

  @override
  String get remRepeatNone => 'Không lặp';

  @override
  String get remRepeatEveryN => 'Lặp theo số ngày';

  @override
  String get remRepeatDaysField => 'Số ngày giữa các lần';

  @override
  String get remErrItem => 'Chọn một đồ';

  @override
  String get remNoItemsTitle => 'Hãy thêm đồ trước';

  @override
  String get remNoItemsBody =>
      'Mỗi lời nhắc thuộc về một món đồ. Hãy thêm đồ rồi đặt lời nhắc.';

  @override
  String get remErrTitle => 'Nhập tiêu đề';

  @override
  String get remErrTitleLong => 'Tối đa 80 ký tự';

  @override
  String get remErrDate => 'Chọn ngày';

  @override
  String get remErrPast => 'Chọn hôm nay hoặc ngày sau';

  @override
  String get remErrRepeat => 'Nhập số từ 1 đến 365';

  @override
  String get scanReviewTitle => 'Kiểm tra thông tin';

  @override
  String get scanDiscardTitle => 'Bỏ thông tin đã quét?';

  @override
  String get scanReading => 'Đang đọc hóa đơn…';

  @override
  String scanFoundCount(int count) {
    return 'Đã tìm thấy $count thông tin';
  }

  @override
  String get scanFromReceipt => 'Từ hóa đơn';

  @override
  String get scanTapToEnter => '—  (chạm để nhập)';

  @override
  String scanReceiptSays(String value) {
    return 'Hóa đơn ghi: $value';
  }

  @override
  String get scanUseValue => 'Dùng';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'Lần trước bạn nhập $duration cho $name';
  }

  @override
  String get scanNothingRead =>
      'Không đọc được chữ trên hóa đơn. Bạn vẫn có thể nhập tay – ảnh đã được đính kèm.';

  @override
  String get scanRetake => 'Chụp lại';

  @override
  String get scanMoreDetails => 'Thêm chi tiết';

  @override
  String get scanZoomReceipt => 'Phóng to ảnh hóa đơn';

  @override
  String get quickAddScanCode => 'Quét mã';

  @override
  String get codeScanTitle => 'Quét mã';

  @override
  String get codeScanHint => 'Hướng camera vào mã vạch hoặc QR';

  @override
  String get codeManual => 'Nhập mã thủ công';

  @override
  String get codeManualLabel => 'Mã';

  @override
  String get codeFlashTooltip => 'Đèn flash';

  @override
  String get codeCameraError =>
      'Không bật được camera. Bạn vẫn có thể nhập mã bằng tay.';

  @override
  String codeMatchTitle(String name) {
    return 'Bạn đã lưu $name';
  }

  @override
  String get codeUseAsSerial => 'Dùng làm số serial?';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'Mã này giống số serial: $serial';
  }

  @override
  String get codeNotSerial => 'Không';

  @override
  String get codePrimerBody =>
      'Cho phép dùng camera để quét mã? Không có gì rời khỏi máy bạn.';

  @override
  String get codeDeniedBody => 'Chưa có quyền camera nên chưa quét được mã.';

  @override
  String get codeBlockedBody =>
      'Quyền camera đang bị tắt. Bật lại trong Cài đặt hệ thống để quét mã.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => 'Bảo vệ trọn vẹn tài sản gia đình';

  @override
  String get benefitItems => 'Không giới hạn đồ vật';

  @override
  String get benefitPdf => 'Báo cáo PDF cho bảo hiểm';

  @override
  String get benefitBackup => 'Sao lưu kèm ảnh và hóa đơn';

  @override
  String get benefitAppLock => 'Khóa ứng dụng';

  @override
  String get benefitOcr => 'Quét hóa đơn không giới hạn';

  @override
  String get benefitAttachments => 'Không giới hạn tệp mỗi đồ';

  @override
  String get benefitCsv => 'Xuất dữ liệu CSV';

  @override
  String get planYearly => 'Gói năm';

  @override
  String get planMonthly => 'Gói tháng';

  @override
  String get planLifetime => 'Trọn đời';

  @override
  String pricePerYear(String price) {
    return '$price/năm';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/tháng';
  }

  @override
  String paywallSave(int percent) {
    return 'Tiết kiệm $percent%';
  }

  @override
  String paywallTrialDays(int days) {
    return 'Dùng thử miễn phí $days ngày';
  }

  @override
  String get paywallTrialGeneric => 'Dùng thử miễn phí';

  @override
  String paywallCtaTrialDays(int days) {
    return 'Dùng thử miễn phí $days ngày';
  }

  @override
  String get paywallCtaTrial => 'Dùng thử miễn phí';

  @override
  String get paywallCtaBuy => 'Mua';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return 'Sau $days ngày dùng thử, tự động gia hạn với giá $price cho đến khi bạn hủy. Hủy bất cứ lúc nào trên Google Play.';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'Sau thời gian dùng thử, tự động gia hạn với giá $price cho đến khi bạn hủy. Hủy bất cứ lúc nào trên Google Play.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. Tự động gia hạn cho đến khi bạn hủy. Hủy bất cứ lúc nào trên Google Play.';
  }

  @override
  String get paywallLifetimeTerms =>
      'Thanh toán một lần, không tự động gia hạn.';

  @override
  String get paywallClose => 'Đóng';

  @override
  String get paywallRestore => 'Khôi phục giao dịch';

  @override
  String get paywallTerms => 'Điều khoản';

  @override
  String get paywallPrivacy => 'Quyền riêng tư';

  @override
  String get paywallOfferingError => 'Không tải được các gói.';

  @override
  String get paywallBuying => 'Đang xử lý giao dịch';

  @override
  String get paywallPending =>
      'Giao dịch đang chờ xử lý. Premium sẽ bật khi hoàn tất.';

  @override
  String get paywallFailed => 'Chưa mua được. Thử lại sau.';

  @override
  String get paywallWelcomeTitle => 'Chào mừng đến với Premium';

  @override
  String get paywallContinue => 'Tiếp tục';

  @override
  String get restoreDone => 'Đã khôi phục Premium.';

  @override
  String get restoreNone => 'Không tìm thấy giao dịch để khôi phục.';

  @override
  String get restoreFailed =>
      'Khôi phục không thành công. Dữ liệu của bạn không bị thay đổi.';

  @override
  String get purchaseRestoreFailed =>
      'Không khôi phục được giao dịch. Kiểm tra kết nối rồi thử lại.';

  @override
  String get restoreBackupAction => 'Khôi phục bản sao lưu';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Xem Premium';

  @override
  String itemsLimitTitle(int limit) {
    return 'Bạn đã dùng $limit/$limit đồ miễn phí';
  }

  @override
  String get itemsLimitBody =>
      'Nâng cấp Premium để thêm không giới hạn. Các đồ hiện có vẫn giữ nguyên.';

  @override
  String get settingsSecuritySection => 'Bảo mật';

  @override
  String get lockSettingTitle => 'Khóa ứng dụng';

  @override
  String get lockAutoLockTitle => 'Tự khóa sau';

  @override
  String get lockTimeoutImmediate => 'Ngay lập tức';

  @override
  String get lockTimeout1m => '1 phút';

  @override
  String get lockTimeout5m => '5 phút';

  @override
  String get lockScreenTitle => 'Smart Warranty đang khóa';

  @override
  String get lockScreenBody =>
      'Dùng vân tay, khuôn mặt hoặc mã khóa màn hình để mở. Nội dung được ẩn khỏi màn hình đa nhiệm.';

  @override
  String get lockUnlock => 'Mở khóa';

  @override
  String get lockAuthReasonUnlock => 'Mở khóa Smart Warranty';

  @override
  String get lockAuthReasonEnable => 'Xác nhận để bật khóa ứng dụng';

  @override
  String get lockAuthReasonDisable => 'Xác nhận để tắt khóa ứng dụng';

  @override
  String get lockEnableTitle => 'Bật khóa ứng dụng';

  @override
  String get lockEnableBody =>
      'Thông báo sẽ không hiện tên đồ vật khi khóa đang bật. Khóa ứng dụng chỉ chặn người khác mở ứng dụng, không thêm lớp mã hóa.';

  @override
  String get lockEnableConfirm => 'Bật';

  @override
  String get lockNoScreenLockTitle => 'Cần đặt khóa màn hình trước';

  @override
  String get lockNoScreenLockBody =>
      'Khóa ứng dụng dùng khóa màn hình của máy. Hãy đặt khóa màn hình trong cài đặt hệ thống rồi thử lại.';

  @override
  String get lockOpenSecuritySettings => 'Mở cài đặt bảo mật';

  @override
  String get lockTurnedOffTitle => 'Đã tắt khóa ứng dụng';

  @override
  String get lockTurnedOffBody =>
      'Điện thoại không còn khóa màn hình nên khóa ứng dụng đã được tắt. Hãy đặt khóa màn hình rồi bật lại trong Cài đặt.';

  @override
  String get settingsUpgradeShort => 'Nâng cấp';

  @override
  String get settingsManageShort => 'Quản lý';

  @override
  String settingsFreeUsage(int used, int limit) {
    return 'Đã dùng $used/$limit đồ miễn phí';
  }

  @override
  String get backupLastToday => 'Hôm nay';

  @override
  String backupLastDaysAgo(int count) {
    return '$count ngày trước';
  }

  @override
  String get backupLastNever => 'Chưa sao lưu';

  @override
  String get settingsPremiumActive => 'Premium đang hoạt động';

  @override
  String get settingsPremiumLifetime => 'Trọn đời';

  @override
  String settingsPremiumUntil(String date) {
    return 'Có hiệu lực đến $date';
  }

  @override
  String get settingsAppearanceSection => 'Giao diện';

  @override
  String get settingsThemeTitle => 'Chủ đề';

  @override
  String get themeSystem => 'Hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get settingsComfortTitle => 'Comfort View';

  @override
  String get settingsComfortHint =>
      'Chữ và nút lớn hơn, nhãn dưới biểu tượng, thẻ gọn hơn.';

  @override
  String get settingsDynamicColorTitle => 'Màu động';

  @override
  String get settingsDynamicColorHint =>
      'Dùng màu nhấn của hệ thống. Cần Android 12 trở lên. Màu trạng thái bảo hành giữ nguyên.';

  @override
  String get comfortPreviewItemName => 'Máy giặt';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'Phòng giặt';

  @override
  String get onboardingSkip => 'Bỏ qua';

  @override
  String get onboardingContinue => 'Tiếp tục';

  @override
  String get onboardingStart => 'Bắt đầu';

  @override
  String get onboardingStep1Title => 'Mọi hóa đơn, một chỗ';

  @override
  String get onboardingStep1Body =>
      'Chụp hóa đơn và phiếu bảo hành, tìm lại trong 2 giây.';

  @override
  String get onboardingStep2Title => 'Không bỏ lỡ hạn bảo hành';

  @override
  String get onboardingStep2Body =>
      'Nhắc trước 30 ngày, 7 ngày và đúng ngày hết hạn.';

  @override
  String get onboardingStep3Title => 'Riêng tư trên máy bạn';

  @override
  String get onboardingStep3Body =>
      'Không cần tài khoản. Hóa đơn, số serial và ghi chú được mã hóa, chỉ nằm trên điện thoại này.';

  @override
  String onboardingPageOf(int current, int total) {
    return 'Bước $current trên $total';
  }

  @override
  String get quickSetupTitle => 'Thiết lập nhanh';

  @override
  String get quickSetupSubtitle => 'Chọn tiền tệ và kiểu hiển thị phù hợp.';

  @override
  String get quickSetupCurrencyHint =>
      'Dùng cho đồ mới và tổng giá trị. Đã chọn theo ngôn ngữ của bạn.';

  @override
  String get onboardingStep1Note =>
      'Không cần tài khoản · dữ liệu nằm trên máy bạn';

  @override
  String get onboardingStep2Note =>
      'Bạn đổi mốc nhắc bất cứ lúc nào trong Cài đặt';

  @override
  String get onboardingStep3Note => 'Khóa app bằng vân tay hoặc khuôn mặt';

  @override
  String get quickSetupBadge => 'Bước cuối';

  @override
  String get quickSetupNote => 'Bạn có thể đổi sau trong Cài đặt';

  @override
  String get quickSetupPreview => 'Xem trước';

  @override
  String get settingsCurrencyTitle => 'Tiền tệ';

  @override
  String get currencyPickerTitle => 'Chọn tiền tệ';

  @override
  String get currencySearchHint => 'Tìm theo mã tiền tệ';

  @override
  String get settingsBackupSection => 'Sao lưu & chuyển dữ liệu';

  @override
  String get settingsOrganizeSection => 'Tổ chức';

  @override
  String get settingsBackupSub => 'Lưu đồ của bạn vào một tệp';

  @override
  String get settingsRestoreSub => 'Đưa đồ trở lại từ bản sao lưu';

  @override
  String get settingsImportSub => 'Thêm đồ từ bảng tính';

  @override
  String get settingsExportSub => 'Lưu danh sách đồ thành bảng tính';

  @override
  String get backupTitle => 'Sao lưu';

  @override
  String get restoreTitle => 'Khôi phục';

  @override
  String get backupStepContent => 'Nội dung';

  @override
  String get backupStepPassword => 'Mật khẩu';

  @override
  String get backupStepSave => 'Lưu tệp';

  @override
  String backupFreeWarning(int files) {
    return 'Bản sao lưu này không gồm $files ảnh và hóa đơn. Hóa đơn là bằng chứng khi đi bảo hành – Premium sao lưu đầy đủ.';
  }

  @override
  String get backupThumbsOnly => 'Chỉ giữ ảnh thu nhỏ';

  @override
  String get backupTooLarge =>
      'Bản sao lưu này lớn hơn 2 GB. Hãy chỉ giữ ảnh thu nhỏ để file nhỏ hơn.';

  @override
  String get backupTooLargeThumbs =>
      'Bản sao lưu này vẫn lớn hơn 2 GB vì hóa đơn và tài liệu giữ nguyên bản.';

  @override
  String get backupContinue => 'Tiếp tục';

  @override
  String get backupPasswordLabel => 'Mật khẩu';

  @override
  String get backupPasswordConfirm => 'Nhập lại mật khẩu';

  @override
  String get backupPasswordShow => 'Hiện mật khẩu';

  @override
  String get backupPasswordHide => 'Ẩn mật khẩu';

  @override
  String get backupPasswordHelp => 'Ít nhất 8 ký tự';

  @override
  String get backupPasswordTooShort => 'Dùng ít nhất 8 ký tự';

  @override
  String get backupPasswordMismatch => 'Mật khẩu nhập lại không khớp';

  @override
  String get backupStrengthWeak => 'Yếu';

  @override
  String get backupStrengthFair => 'Vừa';

  @override
  String get backupStrengthStrong => 'Mạnh';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty không thể khôi phục mật khẩu này. Hãy lưu ở nơi an toàn.';

  @override
  String get backupPasswordSaved => 'Tôi đã lưu mật khẩu ở nơi an toàn';

  @override
  String get backupNotEstimated => 'Chưa ước tính';

  @override
  String get backupMissingLength => 'Nhập mật khẩu từ 8 ký tự trở lên.';

  @override
  String get backupMissingConfirm => 'Nhập lại đúng mật khẩu.';

  @override
  String get backupMissingTick => 'Đánh dấu ô xác nhận đã lưu mật khẩu.';

  @override
  String get backupSaving => 'Đang tạo bản sao lưu…';

  @override
  String backupProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get backupPicking => 'Chọn nơi lưu tệp';

  @override
  String get backupNotSavedTitle => 'Chưa lưu tệp';

  @override
  String get backupNotSavedBody =>
      'Bản sao lưu đã sẵn sàng nhưng bạn chưa chọn nơi lưu.';

  @override
  String get backupChooseLocation => 'Chọn nơi lưu';

  @override
  String get backupLeave => 'Thoát';

  @override
  String backupDoneTitle(int items) {
    return 'Đã sao lưu $items đồ';
  }

  @override
  String get backupDoneTip =>
      'Lưu tệp ở nơi khác điện thoại này, ví dụ Google Drive hoặc máy tính. Nếu mất máy, bạn vẫn khôi phục được.';

  @override
  String backupDoneSkippedFields(int count) {
    return '$count trường không đọc được nên để trống';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    return '$count tệp không đọc được nên không có trong bản sao lưu';
  }

  @override
  String get backupDone => 'Xong';

  @override
  String get backupFailedStorage => 'Không đủ dung lượng trống để sao lưu.';

  @override
  String get backupFailedGeneric => 'Không thể tạo bản sao lưu.';

  @override
  String get backupTryAgain => 'Thử lại';

  @override
  String get backupStopTitle => 'Dừng sao lưu?';

  @override
  String get backupStopBody => 'Tệp chưa hoàn tất sẽ bị xóa.';

  @override
  String get backupStopConfirm => 'Dừng';

  @override
  String get backupKeepGoing => 'Tiếp tục';

  @override
  String get backupContentHeading => 'Sẽ sao lưu những gì?';

  @override
  String get backupStatItems => 'đồ vật';

  @override
  String get backupStatFiles => 'ảnh & giấy tờ';

  @override
  String backupLastAt(String when) {
    return 'Lần sao lưu gần nhất: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'Tệp nhỏ hơn, còn khoảng $size. Hóa đơn vẫn giữ nguyên bản.';
  }

  @override
  String get backupEncryptedNote =>
      'Tệp sao lưu được mã hóa bằng mật khẩu bạn đặt ở bước sau.';

  @override
  String get backupPasswordHeading => 'Đặt mật khẩu cho bản sao lưu';

  @override
  String get backupBack => 'Quay lại';

  @override
  String get backupDoneBody =>
      'Cả ảnh và hóa đơn đều nằm trong tệp, đã được mã hóa bằng mật khẩu của bạn.';

  @override
  String get backupDoneBodyNoFiles =>
      'Tệp không gồm ảnh và hóa đơn, đã được mã hóa bằng mật khẩu của bạn.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items đồ · $files tệp · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items đồ · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'Chọn tệp sao lưu (.swbackup) bạn muốn khôi phục.';

  @override
  String get restoreChooseFile => 'Chọn tệp';

  @override
  String restorePasswordPrompt(String name) {
    return 'Nhập mật khẩu của $name';
  }

  @override
  String get restoreOpen => 'Mở';

  @override
  String get restoreWrongPassword => 'Sai mật khẩu';

  @override
  String get restoreErrCorrupted =>
      'Tệp sao lưu bị hỏng hoặc không đầy đủ. Không có dữ liệu nào bị thay đổi.';

  @override
  String get restoreErrNotBackup =>
      'Đây không phải tệp sao lưu của Smart Warranty.';

  @override
  String get restoreErrNewer =>
      'Bản sao lưu này được tạo bởi phiên bản app mới hơn. Hãy cập nhật app rồi thử lại.';

  @override
  String get restoreNoFiles => 'Bản sao lưu không gồm ảnh và hóa đơn.';

  @override
  String get restoreThumbsOnly =>
      'Một số ảnh trong bản sao lưu này chỉ còn ảnh thu nhỏ.';

  @override
  String get restoreUpdateExisting =>
      'Cập nhật đồ đã có nếu bản sao lưu mới hơn';

  @override
  String get restoreAction => 'Khôi phục';

  @override
  String get restoring => 'Đang khôi phục…';

  @override
  String get restoreKeepOpenNote =>
      'Đừng đóng ứng dụng cho đến khi khôi phục xong.';

  @override
  String restoreDoneTitle(int added) {
    return 'Đã khôi phục $added đồ';
  }

  @override
  String restoreDoneSkipped(int count) {
    return '$count đồ đã có được bỏ qua';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '$count đồ đã được cập nhật';
  }

  @override
  String restoreDoneFiles(int count) {
    return '$count tệp không khôi phục được';
  }

  @override
  String restoreDamaged(int count) {
    return '$count bản ghi bị hỏng, không khôi phục được';
  }

  @override
  String get restoreFailedStorage =>
      'Không đủ dung lượng trống để khôi phục. Hãy giải phóng bộ nhớ trên điện thoại rồi thử lại. Dữ liệu của bạn không bị thay đổi.';

  @override
  String get restoreRetryNote =>
      'Lần khôi phục trước chưa hoàn tất. Dữ liệu của bạn không bị thay đổi. Nhập mật khẩu để thử lại.';

  @override
  String get restoreChooseOther => 'Chọn tệp khác';

  @override
  String get backupBannerTitle => 'Hãy sao lưu đồ của bạn';

  @override
  String get backupBannerBody =>
      'Đã hơn 30 ngày. Hãy lưu một bản sao lưu để mất điện thoại không mất hóa đơn.';

  @override
  String get backupBannerAction => 'Sao lưu';

  @override
  String get backupBannerDismiss => 'Đóng';

  @override
  String get csvImportTitle => 'Nhập CSV';

  @override
  String get csvExportTitle => 'Xuất CSV';

  @override
  String get csvPickPrompt =>
      'Chọn tệp CSV. Ứng dụng tự nhận cột, bạn có thể chỉnh ở bước sau.';

  @override
  String get csvPickAction => 'Chọn tệp';

  @override
  String get csvErrTooLarge => 'Tệp lớn hơn 5 MB.';

  @override
  String get csvErrUnreadable => 'Không đọc được tệp.';

  @override
  String get csvErrEmpty => 'Tệp không có dòng dữ liệu nào.';

  @override
  String csvFileSummary(int rows, int columns) {
    return '$rows dòng · $columns cột';
  }

  @override
  String get csvAutoDetected => 'đã nhận dạng tự động';

  @override
  String get csvMapTitle => 'Ghép cột với trường của ứng dụng';

  @override
  String get csvMapSkip => 'Bỏ qua';

  @override
  String get csvMapUnrecognized => 'Chưa nhận ra';

  @override
  String get csvMapFileColumn => 'Cột trong tệp';

  @override
  String get csvMapNameRequired => 'Hãy ghép một cột với Tên để tiếp tục';

  @override
  String get csvPreviewTitle => 'Xem trước dòng đầu';

  @override
  String csvPreviewRow(int row) {
    return 'Dòng $row';
  }

  @override
  String csvImportRows(int count) {
    return 'Nhập $count dòng';
  }

  @override
  String get csvImportFailed => 'Không nhập được. Chưa có món nào được thêm.';

  @override
  String csvOverLimitTitle(int count) {
    return 'Còn $count món cần Premium';
  }

  @override
  String get csvOverLimitBody =>
      'Gói Free chứa tối đa 25 món. Nâng cấp để thêm phần còn lại.';

  @override
  String get csvViewErrors => 'Xem dòng lỗi';

  @override
  String get csvErrorsTitle => 'Các dòng lỗi';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'Dòng $row: $reasons';
  }

  @override
  String get csvShareErrors => 'Chia sẻ';

  @override
  String get csvDone => 'Xong';

  @override
  String get csvRowDateInvalid => 'Ngày không hợp lệ';

  @override
  String get csvRowPriceUnreadable => 'Không đọc được giá';

  @override
  String get csvRowMonthsUnreadable => 'Không đọc được số tháng bảo hành';

  @override
  String get csvRowCategoryTooLong => 'Tên danh mục quá dài';

  @override
  String get csvRowRoomTooLong => 'Tên phòng quá dài';

  @override
  String get csvFieldId => 'Mã';

  @override
  String get csvFieldName => 'Tên';

  @override
  String get csvFieldCategory => 'Danh mục';

  @override
  String get csvFieldRoom => 'Phòng';

  @override
  String get csvFieldBrand => 'Hãng';

  @override
  String get csvFieldModel => 'Mẫu';

  @override
  String get csvFieldSerial => 'Số serial';

  @override
  String get csvFieldBarcode => 'Mã vạch';

  @override
  String get csvFieldPurchaseDate => 'Ngày mua';

  @override
  String get csvFieldPrice => 'Giá';

  @override
  String get csvFieldCurrency => 'Tiền tệ';

  @override
  String get csvFieldRetailer => 'Nơi mua';

  @override
  String get csvFieldInvoiceNo => 'Số hóa đơn';

  @override
  String get csvFieldWarrantyMonths => 'Số tháng bảo hành';

  @override
  String get csvFieldWarrantyEnd => 'Hạn bảo hành';

  @override
  String get csvFieldStatus => 'Trạng thái';

  @override
  String get csvFieldNotes => 'Ghi chú';

  @override
  String get csvExportDelimiter => 'Dấu phân cách';

  @override
  String get csvDelimComma => 'Dấu phẩy ( , )';

  @override
  String get csvDelimSemicolon => 'Dấu chấm phẩy ( ; )';

  @override
  String get csvExportHint =>
      'Dùng dấu chấm phẩy nếu bảng tính mở ra chỉ một cột.';

  @override
  String get csvExportAction => 'Xuất';

  @override
  String get csvExportFailed => 'Không xuất được tệp.';

  @override
  String get settingsVersionTitle => 'Phiên bản';

  @override
  String get diagnosticsTitle => 'Chẩn đoán';

  @override
  String get diagnosticsScheduled => 'Nhắc hạn đã lên lịch';

  @override
  String get diagnosticsSchedulerError => 'Lỗi lên lịch gần nhất';

  @override
  String get diagnosticsAppError => 'Lỗi ứng dụng gần nhất';

  @override
  String get diagnosticsNone => 'Không có';

  @override
  String get diagnosticsDataSize => 'Kích thước dữ liệu';

  @override
  String get galleryTitle => 'Thư viện thiết kế';

  @override
  String get galleryItemFridge => 'Tủ lạnh';

  @override
  String get galleryItemWasher => 'Máy giặt';

  @override
  String get galleryItemMicrowave => 'Lò vi sóng';

  @override
  String get galleryItemFan => 'Quạt đứng';

  @override
  String get galleryRoom => 'Bếp';

  @override
  String get galleryPaywallTitle => 'Giới hạn 25 món';

  @override
  String get galleryPaywallBody => 'Nâng cấp để thêm không giới hạn.';

  @override
  String get galleryButtonSave => 'Lưu';

  @override
  String get galleryButtonTonal => 'Tonal';

  @override
  String get galleryButtonCancel => 'Hủy';

  @override
  String get galleryButtonText => 'Text';

  @override
  String get galleryEmptyTitle => 'Chưa có món nào';

  @override
  String get galleryEmptyBody => 'Thêm món đầu tiên để theo dõi bảo hành.';

  @override
  String get galleryEmptyAction => 'Thêm món';

  @override
  String get settingsSupportSection => 'Hỗ trợ';

  @override
  String get feedbackTitle => 'Gửi phản hồi';

  @override
  String get feedbackSubtitle => 'Gửi email kèm thông tin thiết bị';

  @override
  String get feedbackPreviewTitle => 'Xem trước email';

  @override
  String get feedbackPreviewNote =>
      'Email chỉ kèm các thông tin này. Dữ liệu đồ vật của bạn không bao giờ được gửi.';

  @override
  String feedbackDevice(String value) {
    return 'Thiết bị: $value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android: $value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'Phiên bản ứng dụng: $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'Ngôn ngữ: $value';
  }

  @override
  String get feedbackSend => 'Gửi';

  @override
  String get feedbackSubject => 'Phản hồi Smart Warranty';

  @override
  String feedbackNoMail(String email) {
    return 'Không tìm thấy ứng dụng email. Đã sao chép địa chỉ: $email';
  }

  @override
  String get rateTitle => 'Đánh giá ứng dụng';

  @override
  String get shareTitle => 'Giới thiệu bạn bè';

  @override
  String shareText(String url) {
    return 'Mình lưu bảo hành bằng Smart Warranty. Ứng dụng riêng tư, dùng được khi không có mạng: $url';
  }

  @override
  String get settingsLegalSection => 'Pháp lý';

  @override
  String get privacyPolicyTitle => 'Chính sách quyền riêng tư';

  @override
  String get termsTitle => 'Điều khoản sử dụng';

  @override
  String get licensesTitle => 'Giấy phép mã nguồn mở';

  @override
  String get settingsDangerSection => 'Vùng nguy hiểm';

  @override
  String get wipeTitle => 'Xóa toàn bộ dữ liệu';

  @override
  String get wipeSubtitle => 'Xóa mọi đồ vật, tệp và cài đặt trên thiết bị này';

  @override
  String get wipeDialogTitle => 'Xóa toàn bộ dữ liệu?';

  @override
  String get wipeDialogBody =>
      'Mọi đồ vật, ảnh, tài liệu, nhắc hạn và cài đặt trên thiết bị này sẽ bị xóa và không thể khôi phục. Tệp sao lưu (.swbackup) và CSV bạn đã xuất vẫn còn ở nơi bạn đã lưu. Gói Premium gắn với tài khoản Google Play nên không bị ảnh hưởng.';

  @override
  String get wipeConfirmWord => 'XÓA';

  @override
  String wipeTypePrompt(String word) {
    return 'Gõ $word để xác nhận';
  }

  @override
  String get wipeConfirmButton => 'Xóa tất cả';

  @override
  String get wipeRunning => 'Đang xóa…';

  @override
  String get wipeFailed => 'Không xóa hết được. Hãy thử lại.';

  @override
  String get wipeRetry => 'Thử lại';

  @override
  String get actionRetry => 'Thử lại';

  @override
  String get actionGoBack => 'Quay lại';

  @override
  String get unreadableTitle => 'Mất khóa mã hóa';

  @override
  String get unreadableBody =>
      'Không còn đọc được số serial, số hóa đơn, ghi chú và tệp đính kèm. Phần còn lại vẫn giữ được.';

  @override
  String get unreadableAction => 'Đặt lại khóa';

  @override
  String get keyResetDialogTitle => 'Đặt lại khóa mã hóa?';

  @override
  String get keyResetDialogLost =>
      'Sẽ bị xóa: số serial, số hóa đơn, ghi chú, tệp đính kèm và bản nháp.';

  @override
  String get keyResetDialogKept =>
      'Vẫn giữ: tên, hãng, model, ngày mua, giá, hạn bảo hành, nhắc hạn, danh mục và phòng.';

  @override
  String get keyResetFailed => 'Không đặt lại được khóa. Hãy thử lại.';

  @override
  String get keyResetBannerTitle => 'Đã đặt lại khóa mã hóa';

  @override
  String get keyResetBannerBody =>
      'Nếu có bản sao lưu, hãy khôi phục để lấy lại số serial, ghi chú và tệp đính kèm.';

  @override
  String restoreDoneRepaired(int count) {
    return '$count đồ đã lấy lại số serial, ghi chú và tệp';
  }

  @override
  String get dbUnavailableTitle => 'Không mở được dữ liệu';

  @override
  String get dbUnavailableBody =>
      'Dữ liệu của bạn vẫn còn trên máy, nhưng ứng dụng chưa mở được. Khởi động lại ứng dụng để thử lại.';

  @override
  String get dbUnavailableAction => 'Khởi động lại ứng dụng';

  @override
  String get keystoreStuckBody =>
      'Ứng dụng vẫn chưa đọc được khóa mã hóa. Hãy khởi động lại điện thoại rồi thử lại. Nếu vẫn không được, bạn có thể đặt lại khóa: số serial, ghi chú và tệp đính kèm sẽ bị xóa, mọi thứ khác được giữ lại.';

  @override
  String get dbMigrationFailedBody =>
      'Bản cập nhật này chưa mở được dữ liệu của bạn. Dữ liệu vẫn an toàn trên máy. Hãy cập nhật ứng dụng khi có bản sửa.';

  @override
  String dbCorruptBody(String date) {
    return 'Tệp dữ liệu bị hỏng. Trên máy vẫn còn bản sao ngày $date, tạo trước lần cập nhật gần nhất.';
  }

  @override
  String get dbSnapshotRestoreAction => 'Khôi phục bản sao trước đó';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return 'Khôi phục bản sao ngày $date?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return 'Sản phẩm và tệp thêm sau ngày $date sẽ mất. Ứng dụng sẽ khởi động lại sau đó.';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'Khôi phục và khởi động lại';

  @override
  String get dbCorruptNoCopyBody =>
      'Tệp dữ liệu bị hỏng và không mở được. Tệp vẫn được giữ trên máy. Nếu có tệp sao lưu, bạn có thể khôi phục từ đó.';

  @override
  String get dbBackupRestoreAction => 'Khôi phục từ bản sao lưu';

  @override
  String get dbBackupRestoreTitle => 'Khôi phục từ bản sao lưu?';

  @override
  String get dbBackupRestoreBody =>
      'Dữ liệu hỏng được cất riêng, không bị xóa. Ứng dụng khởi động lại với dữ liệu trống và mở màn Khôi phục, chỉ lấy lại được những gì có trong bản sao lưu. Hãy chuẩn bị sẵn tệp .swbackup và mật khẩu của nó. Các cài đặt như ngôn ngữ, giao diện và khóa ứng dụng cần đặt lại. Nếu thoát màn Khôi phục, bạn sẽ bắt đầu với dữ liệu trống.';

  @override
  String get dbBackupRestoreConfirm => 'Tiếp tục và khởi động lại';

  @override
  String get settingsLanguageTitle => 'Ngôn ngữ';

  @override
  String get settingsLanguageSystem => 'Theo hệ thống';

  @override
  String get supportTitle => 'Hỗ trợ hãng';

  @override
  String get supportCall => 'Gọi bảo hành';

  @override
  String supportCallNumber(String phone) {
    return 'Gọi $phone';
  }

  @override
  String get supportWebsite => 'Trang web';

  @override
  String get supportEmailAction => 'Gửi email';

  @override
  String supportVerifiedOn(String date) {
    return 'Xác minh ngày $date';
  }

  @override
  String supportSource(String date) {
    return 'Danh bạ hỗ trợ Smart Warranty, cập nhật ngày $date';
  }

  @override
  String get supportStale =>
      'Không tải được bản mới. Đang hiện dữ liệu đã lưu.';

  @override
  String get supportNeedsBrand => 'Đồ này chưa có hãng.';

  @override
  String supportNoBrand(String brand) {
    return 'Chưa có thông tin hỗ trợ cho $brand.';
  }

  @override
  String get supportNotPublished => 'Chưa có danh bạ hỗ trợ cho quốc gia này.';

  @override
  String get supportOffline =>
      'Không tải được danh bạ hỗ trợ. Kiểm tra kết nối rồi thử lại.';

  @override
  String get supportCountry => 'Quốc gia';

  @override
  String get supportCountryNeeded =>
      'Chọn quốc gia của bạn để xem hỗ trợ hãng.';

  @override
  String supportCountryChange(String country) {
    return '$country · Đổi';
  }

  @override
  String get supportEditBrand => 'Sửa hãng';

  @override
  String get supportCountrySearch => 'Tìm quốc gia';

  @override
  String get supportChooseCountry => 'Chọn quốc gia';

  @override
  String get restoreStepFile => 'Tệp';

  @override
  String get restoreStepReview => 'Kiểm tra';

  @override
  String get restorePreviewNew => 'Đồ mới';

  @override
  String get restorePreviewExisting => 'Đã có';

  @override
  String get restorePreviewMissing => 'Tệp thiếu hoặc hỏng';

  @override
  String get restorePreviewKept => 'Giữ nguyên';

  @override
  String get restorePreviewUpdated => 'Cập nhật nếu bản sao lưu mới hơn';

  @override
  String get csvResultToAdd => 'Sẽ thêm';

  @override
  String get csvDiscardTitle => 'Bỏ dữ liệu chưa lưu?';

  @override
  String get csvResultAdded => 'Đã thêm';

  @override
  String get csvResultDuplicates => 'Trùng';

  @override
  String get csvResultErrors => 'Lỗi';

  @override
  String get csvExporting => 'Đang xuất…';

  @override
  String get paywallLoading => 'Đang tải các gói…';

  @override
  String get lockTimeoutNeedsLock => 'Bật khóa ứng dụng để chọn thời gian';

  @override
  String get reportsEmptyTitle => 'Chưa có dữ liệu báo cáo';

  @override
  String get reportsEmptyBody =>
      'Thêm đồ và giá mua để xem tổng giá trị và thời điểm hết bảo hành.';

  @override
  String get csvPickHint =>
      'Cột tên là bắt buộc. Bạn sẽ được xem trước, chưa lưu gì ngay.';

  @override
  String get wizardStepBasic => 'Cơ bản';

  @override
  String get wizardNext => 'Tiếp';

  @override
  String get wizardBasicHint =>
      'Chỉ cần tên và thời hạn bảo hành là đủ để lưu.';

  @override
  String get wizardAttachHint =>
      'Ảnh hóa đơn giúp bạn yêu cầu bảo hành dễ hơn.';

  @override
  String get wizardOptionalHint => 'Không bắt buộc. Bạn có thể điền sau.';

  @override
  String get detailSectionEmpty => 'Chưa điền thông tin';

  @override
  String get detailSectionAdd => 'Thêm';

  @override
  String get codeOpenExisting => 'Mở đồ đã có';

  @override
  String get codeKeepCode => 'Vẫn dùng mã này';

  @override
  String get noWarrantyTitle => 'Chưa có thời hạn bảo hành';

  @override
  String get noWarrantyBody => 'App sẽ không nhắc bạn về món đồ này.';

  @override
  String get noWarrantySave => 'Vẫn lưu';

  @override
  String get fieldResponsible => 'Người phụ trách';

  @override
  String get noResponsible => 'Chưa có người phụ trách';

  @override
  String get householdTitle => 'Thành viên gia đình';

  @override
  String get householdLocalNote => 'Chỉ lưu trên máy này, chưa đồng bộ';

  @override
  String get householdEmpty => 'Chưa có thành viên nào';

  @override
  String get householdEmptyBody =>
      'Thêm những người trong nhà để chọn ai phụ trách từng món đồ.';

  @override
  String get householdAdd => 'Thêm thành viên';

  @override
  String get newMemberTitle => 'Thành viên mới';

  @override
  String get editMemberTitle => 'Sửa thành viên';

  @override
  String get memberRoleLabel => 'Vai trò (không bắt buộc)';

  @override
  String get errRoleTooLong => 'Vai trò tối đa 40 ký tự';

  @override
  String get csvRowMemberTooLong => 'Tên người phụ trách quá dài';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đồ sẽ bỏ người phụ trách.',
      zero: 'Không có đồ nào bị ảnh hưởng.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'Thêm bảo hành mở rộng';

  @override
  String get coverageAddReturn => 'Thêm hạn đổi trả';

  @override
  String get coverageKindExtended => 'Bảo hành mở rộng';

  @override
  String get coverageKindReturn => 'Hạn đổi trả';

  @override
  String get coverageNameLabel => 'Tên (không bắt buộc)';

  @override
  String get coverageStartLabel => 'Ngày bắt đầu';

  @override
  String get coverageEndLabel => 'Ngày kết thúc';

  @override
  String get coverageReturnEndLabel => 'Đổi trả đến ngày';

  @override
  String get coverageProviderLabel => 'Nhà cung cấp (không bắt buộc)';

  @override
  String get coverageCostLabel => 'Chi phí (không bắt buộc)';

  @override
  String coverageDaysChip(int count) {
    return '$count ngày';
  }

  @override
  String coverageMonthsChip(int count) {
    return '$count tháng';
  }

  @override
  String coverageUntil(String date) {
    return 'Đến $date';
  }

  @override
  String get coverageStateActive => 'Còn hiệu lực';

  @override
  String get coverageStateEnded => 'Đã hết';

  @override
  String get coverageStateUpcoming => 'Chưa bắt đầu';

  @override
  String get errCoverageEndRequired => 'Chọn ngày kết thúc';

  @override
  String get errCoverageEndBeforeStart => 'Ngày kết thúc trước ngày bắt đầu';

  @override
  String errTooManyCoverages(int max) {
    return 'Mỗi đồ tối đa $max lớp bảo vệ';
  }

  @override
  String get errReturnWindowDuplicate => 'Đồ này đã có hạn đổi trả';

  @override
  String get detailSectionCoverage => 'Lớp bảo vệ khác';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Còn $days ngày để đổi trả',
      zero: 'Hôm nay là ngày cuối để đổi trả',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item đổi trả được đến $date.';
  }

  @override
  String get notifHiddenReturnBody =>
      'Một hạn đổi trả sắp hết. Mở ứng dụng để xem.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'Tệp được chia sẻ';

  @override
  String sharedCount(int count) {
    return 'Số tệp: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'Số tệp bị bỏ qua: $count.';
  }

  @override
  String get sharedLimits =>
      'Mỗi lần nhận tối đa 10 ảnh hoặc PDF, mỗi tệp 25 MB.';

  @override
  String get sharedCreate => 'Tạo đồ mới';

  @override
  String get sharedAttach => 'Đính vào đồ có sẵn';

  @override
  String get sharedPickItem => 'Chọn đồ';

  @override
  String get sharedAttachAction => 'Đính kèm';

  @override
  String get sharedWaiting =>
      'Tệp được chia sẻ đang chờ. Tệp sẽ hiện khi bạn xong việc ở đây.';

  @override
  String sharedAttached(String name, int count) {
    return 'Số tệp đã đính vào $name: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'Đã đính kèm $saved/$total tệp';
  }

  @override
  String get sweepTitle => 'Thêm nhanh theo phòng';

  @override
  String get sweepHint => 'Đi một vòng quanh nhà, chụp từng món đồ';

  @override
  String get sweepPickRoom => 'Bạn đang ở phòng nào?';

  @override
  String get sweepNext => 'Món tiếp theo';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã thêm $count món',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count món chưa có bảo hành. Bổ sung để được nhắc trước khi hết hạn.',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => 'Về Trang chủ';

  @override
  String get sweepAnotherRoom => 'Thêm phòng khác';

  @override
  String get sameReceiptTitle => 'Thêm món cùng hóa đơn';

  @override
  String sameReceiptPriceOf(String name) {
    return 'Giá của $name';
  }

  @override
  String get sameReceiptPriceHint =>
      'Giá này có thể là tổng hóa đơn. Hãy sửa thành giá riêng của món này.';

  @override
  String get scanLabelAction => 'Quét nhãn máy';

  @override
  String get readAgainAction => 'Đọc lại';

  @override
  String get readSheetTitle => 'Thông tin đọc được';

  @override
  String get readCheckHint =>
      'So từng mã với bản in: 0 và O, 1 và I rất dễ nhầm.';

  @override
  String readCurrentValue(String value) {
    return 'Hiện có: $value';
  }

  @override
  String get readReceiptTotal => 'Tổng hóa đơn';

  @override
  String get readApply => 'Áp dụng';

  @override
  String get readNothing =>
      'Không đọc được thông tin nào. Ảnh rõ nét, chụp gần sẽ dễ đọc hơn.';

  @override
  String get readNothingNew =>
      'Không có gì mới: các thông tin này đã được lưu.';

  @override
  String get missingLabel => 'Còn thiếu';

  @override
  String get missingWarranty => 'Thiếu bảo hành';

  @override
  String get missingReceipt => 'Thiếu hóa đơn';

  @override
  String get missingPhoto => 'Thiếu ảnh';

  @override
  String get missingSerial => 'Thiếu số serial';

  @override
  String healthScore(int percent) {
    return 'Hồ sơ đầy đủ $percent%';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count món thiếu bảo hành',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count món thiếu hóa đơn',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count món thiếu ảnh',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => 'Tổng kết tháng';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bảo hành hết hạn trong $days ngày tới',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count món cần hoàn thiện hồ sơ',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => 'Hơn 30 ngày chưa sao lưu';

  @override
  String get setDigest => 'Bản tin hằng tháng';

  @override
  String get setDigestHint => 'Vào ngày 1, bỏ qua tháng không có gì cần báo';

  @override
  String get checkupTitle => 'Kiểm tra trước khi hết bảo hành';

  @override
  String get checkupOk => 'Ổn';

  @override
  String get checkupProblem => 'Có vấn đề';

  @override
  String get checkupAllGood => 'Ổn cả';

  @override
  String get checkupHint => 'Trả lời hết các mục để hoàn tất.';

  @override
  String get checkupClaim => 'Yêu cầu bảo hành';

  @override
  String get checkupContactSeller =>
      'Hãy liên hệ nơi mua và mang theo giấy tờ mua hàng bạn còn giữ.';

  @override
  String get checkupDisclaimer =>
      'Đây là gợi ý để bạn tự kiểm tra, không thay cho thợ hay điều kiện bảo hành của hãng. Đừng tháo máy.';

  @override
  String get checkupAllGoodSnack => 'Mọi thứ đều ổn';

  @override
  String get notifActionCheck => 'Kiểm tra';

  @override
  String get checkScreen => 'Màn hình không có điểm chết, sọc hay ố màu';

  @override
  String get checkTvSpeakers => 'Loa rõ, không rè';

  @override
  String get checkTvPorts => 'Cổng HDMI và USB nhận thiết bị';

  @override
  String get checkTvWifi => 'Wi-Fi kết nối ổn định';

  @override
  String get checkTvRemote => 'Điều khiển và nút bấm hoạt động';

  @override
  String get checkTouch => 'Cảm ứng nhạy ở mọi góc';

  @override
  String get checkBattery => 'Pin không tụt nhanh hay phồng';

  @override
  String get checkCharging => 'Sạc vào ổn định';

  @override
  String get checkSoundAndCamera => 'Loa, micro và camera hoạt động';

  @override
  String get checkKeyboard => 'Bàn phím và bàn di chuột hoạt động';

  @override
  String get checkLaptopPorts => 'Sạc và các cổng hoạt động';

  @override
  String get checkLaptopHeat => 'Quạt không ồn, máy không quá nóng';

  @override
  String get checkCooling => 'Lạnh nhanh và đều';

  @override
  String get checkDripping => 'Dàn lạnh không chảy nước';

  @override
  String get checkNoise => 'Không có tiếng ồn hay rung lạ';

  @override
  String get checkSmell => 'Không có mùi lạ';

  @override
  String get checkAcRemote => 'Điều khiển và các chế độ hoạt động';

  @override
  String get checkWashCycle => 'Giặt, xả và vắt hết chu trình';

  @override
  String get checkWaterLeak => 'Không rò nước';

  @override
  String get checkDoorSeal => 'Cửa và gioăng kín';

  @override
  String get checkControls => 'Nút và bảng điều khiển hoạt động';

  @override
  String get checkFridgeCold => 'Ngăn mát và ngăn đá đủ lạnh';

  @override
  String get checkFrost => 'Không đọng nước hay đóng tuyết bất thường';

  @override
  String get checkLightAndPanel => 'Đèn và bảng điều khiển hoạt động';

  @override
  String get checkLikeNew => 'Dùng được như lúc mới mua';

  @override
  String get checkDamage => 'Không nứt vỡ, lỏng hay biến dạng';

  @override
  String get checkMovingParts => 'Nút, khóa và phần chuyển động hoạt động';

  @override
  String get checkUnusualSigns =>
      'Không có tiếng ồn, mùi hay độ nóng bất thường';

  @override
  String get checkAccessories => 'Phụ kiện đi kèm còn dùng được';

  @override
  String get claimTitle => 'Đồ hỏng?';

  @override
  String claimRow(String status) {
    return 'Yêu cầu bảo hành: $status';
  }

  @override
  String get claimStatusDraft => 'Chưa gửi';

  @override
  String get claimStatusSubmitted => 'Đã gửi';

  @override
  String get claimStatusResolved => 'Đã xong';

  @override
  String get claimStatusRejected => 'Bị từ chối';

  @override
  String get claimCoverTitle => 'Còn bảo hành không?';

  @override
  String get claimCoverOwn => 'Đang trong bảo hành chính';

  @override
  String claimReturnOpen(String date) {
    return 'Còn đổi trả được đến $date';
  }

  @override
  String get claimPapersTitle => 'Giấy tờ';

  @override
  String get claimPaperHave => 'Đã có';

  @override
  String get claimPaperMissing => 'Còn thiếu';

  @override
  String get claimContactTitle => 'Liên hệ';

  @override
  String claimContactSeller(String retailer) {
    return 'Mua tại $retailer';
  }

  @override
  String get claimFaultTitle => 'Mô tả lỗi';

  @override
  String get claimFaultHint => 'Mô tả lỗi và khi nào xảy ra';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'Ảnh lỗi ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'Thêm ảnh';

  @override
  String get kindFaultPhoto => 'Ảnh lỗi';

  @override
  String get claimRecordTitle => 'Ghi lại yêu cầu';

  @override
  String get claimFieldStatus => 'Trạng thái';

  @override
  String get claimFieldDate => 'Ngày gửi';

  @override
  String get claimFieldReference => 'Mã phiếu';

  @override
  String get claimFollowUp => 'Nhắc tôi theo dõi';

  @override
  String get claimFollowUpDate => 'Ngày nhắc';

  @override
  String get claimFollowUpTitle => 'Theo dõi yêu cầu bảo hành';

  @override
  String get claimMarkSent => 'Đánh dấu đã gửi';

  @override
  String get claimSaved => 'Đã lưu';

  @override
  String get claimClosedSnack => 'Đã đóng yêu cầu';

  @override
  String get claimDelete => 'Xóa yêu cầu';

  @override
  String get claimDeleteConfirm => 'Xóa yêu cầu này và ảnh lỗi của nó?';

  @override
  String claimCheckFailed(String text) {
    return 'Không đạt: $text';
  }

  @override
  String get claimPackTitle => 'Hồ sơ yêu cầu bảo hành';

  @override
  String get claimPackAction => 'Xuất hồ sơ';

  @override
  String get claimPackMainWarranty => 'Bảo hành chính';

  @override
  String get claimPackWarning =>
      'File này có số serial, hóa đơn và ảnh lỗi. Chỉ gửi cho hãng hoặc nơi bán.';

  @override
  String get claimPackSave => 'Lưu vào máy';

  @override
  String get claimLookup => 'Tra cứu bảo hành trên web hãng';

  @override
  String get claimLookupHint => 'Số serial sẽ được chép sẵn';

  @override
  String get serviceTitle => 'Lịch sử dịch vụ';

  @override
  String serviceRow(int count) {
    return 'Lịch sử dịch vụ ($count)';
  }

  @override
  String get serviceEmptyTitle => 'Chưa có lần sửa nào';

  @override
  String get serviceEmptyBody =>
      'Ghi lại một lần sửa để giữ ngày, chi phí và hóa đơn cùng Đồ này.';

  @override
  String get repairTitle => 'Lần sửa';

  @override
  String get repairAdd => 'Thêm lần sửa';

  @override
  String get repairFieldDate => 'Ngày sửa';

  @override
  String get repairFieldDescription => 'Đã làm gì';

  @override
  String get repairDescriptionHint => 'Ví dụ: thay bo nguồn';

  @override
  String get repairErrDescription => 'Hãy mô tả việc đã làm';

  @override
  String get repairMoreDetails => 'Thêm chi tiết';

  @override
  String get repairFieldProvider => 'Nơi sửa';

  @override
  String get repairFieldCost => 'Chi phí';

  @override
  String get repairFieldWarrantyEnd => 'Bảo hành sửa đến';

  @override
  String get repairErrWarrantyEnd => 'Phải từ ngày sửa trở đi';

  @override
  String repairWarrantyUntil(String date) {
    return 'Bảo hành sửa đến $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get repairAddBill => 'Thêm hóa đơn';

  @override
  String get repairSaved => 'Đã lưu lần sửa';

  @override
  String get repairDelete => 'Xóa lần sửa';

  @override
  String get repairDeleteConfirm => 'Xóa lần sửa này cùng hóa đơn của nó?';

  @override
  String get claimRecordRepairTitle => 'Ghi lại lần sửa?';

  @override
  String get claimRecordRepairBody =>
      'Giữ ngày, chi phí và hóa đơn của lần sửa này cùng Đồ.';

  @override
  String get claimRecordRepairSkip => 'Để sau';

  @override
  String get notifRepairTitle => 'Bảo hành sửa chữa sắp hết';

  @override
  String get notifRepairTitleToday => 'Bảo hành sửa chữa hết hôm nay';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: lần sửa được bảo hành đến $date.';
  }

  @override
  String get repairRemindPro => 'Bật nhắc với Premium';

  @override
  String get benefitMaintenance => 'Không giới hạn kế hoạch bảo dưỡng';

  @override
  String get maintTitle => 'Bảo dưỡng';

  @override
  String maintRow(int count) {
    return 'Bảo dưỡng ($count)';
  }

  @override
  String get maintSuggestRow => 'Xem việc nên làm định kỳ';

  @override
  String get maintSuggestHint => 'Gợi ý – bạn có thể đổi';

  @override
  String get maintAdd => 'Thêm';

  @override
  String get maintAddOwn => 'Thêm việc khác';

  @override
  String maintAdded(String title) {
    return 'Đã thêm $title';
  }

  @override
  String get maintEmptyTitle => 'Chưa có kế hoạch bảo dưỡng';

  @override
  String get maintEmptyBody =>
      'Thêm một việc lặp lại, như vệ sinh hay kiểm tra.';

  @override
  String get maintRecordDate => 'Ngày làm';

  @override
  String get maintRecordPlace => 'Nơi làm';

  @override
  String get maintRecordDelete => 'Xóa lần bảo dưỡng';

  @override
  String get maintRecordDeleteConfirm =>
      'Xóa lần bảo dưỡng này? Kế hoạch vẫn được giữ.';

  @override
  String get taskAcFilter => 'Vệ sinh lưới lọc';

  @override
  String get taskAcService => 'Bảo dưỡng toàn bộ máy lạnh';

  @override
  String get taskWaterFilter => 'Thay lõi lọc nước';

  @override
  String get taskWaterTank => 'Vệ sinh bình chứa nước';

  @override
  String get taskWasherDrum => 'Vệ sinh lồng giặt';

  @override
  String get taskWasherFilter => 'Vệ sinh lọc cặn';

  @override
  String get taskFridgeSeal => 'Vệ sinh gioăng cửa';

  @override
  String get taskFridgeCoil => 'Vệ sinh dàn nóng';

  @override
  String get taskTyres => 'Kiểm tra lốp xe';

  @override
  String get taskVehicleService => 'Bảo dưỡng xe định kỳ';

  @override
  String get taskLaptopVents => 'Vệ sinh khe tản nhiệt';

  @override
  String get calendarAdd => 'Thêm vào lịch';

  @override
  String calendarEventTitle(String item) {
    return '$item: hết bảo hành';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle => 'Sao lưu tự động đang không chạy';

  @override
  String get notifAutoBackupBodyAction =>
      'Mở ứng dụng để chọn lại thư mục sao lưu hoặc nhập mật khẩu sao lưu.';

  @override
  String get notifAutoBackupBodyWaiting =>
      'Đã 3 ngày không lưu được bản sao lưu nào. Mở ứng dụng để kiểm tra thư mục sao lưu.';

  @override
  String get benefitAutoBackup => 'Sao lưu tự động, giữ nhiều phiên bản';

  @override
  String get autoBackupTitle => 'Sao lưu tự động';

  @override
  String get autoBackupRowOff => 'Tự lưu bản sao lưu vào thư mục bạn chọn';

  @override
  String get autoBackupRowPaused => 'Đang tạm dừng';

  @override
  String get autoBackupRowNotWorking => 'Đang không chạy';

  @override
  String get autoBackupIntro =>
      'Smart Warranty tự lưu một bản sao lưu đã mã hóa vào thư mục bạn chọn, hằng ngày hoặc hằng tuần, khi dữ liệu có thay đổi. Không có mật khẩu của bạn thì không ai mở được các tệp này.';

  @override
  String get autoBackupPausedTitle => 'Đã tạm dừng sau khi đặt lại khóa mã hóa';

  @override
  String get autoBackupPausedBody =>
      'Các bản sao lưu đã có trong thư mục vẫn giữ ảnh và hóa đơn của bạn. Hãy khôi phục trước nếu bạn cần chúng: các bản mới sẽ thay dần các bản cũ.';

  @override
  String get autoBackupResume => 'Tiếp tục sao lưu';

  @override
  String get autoBackupNoPremiumTitle => 'Đã tạm dừng vì Premium đã hết';

  @override
  String get autoBackupNoPremiumBody =>
      'Thư mục, mật khẩu và các bản đã lưu vẫn được giữ. Sao lưu tự động sẽ chạy lại khi bạn gia hạn Premium.';

  @override
  String get autoBackupFolderLostTitle => 'Không vào được thư mục sao lưu';

  @override
  String get autoBackupFolderLostBody =>
      'Ứng dụng không còn quyền vào thư mục, hoặc thư mục đã bị xóa. Hãy chọn lại thư mục. Mật khẩu của bạn vẫn giữ nguyên.';

  @override
  String get autoBackupKeyLostTitle => 'Hãy đặt lại mật khẩu sao lưu';

  @override
  String get autoBackupKeyLostBody =>
      'Điện thoại này không còn giữ khóa của các bản sao lưu tự động. Hãy đặt lại mật khẩu để tiếp tục.';

  @override
  String get autoBackupFailingBody =>
      'Đã nhiều ngày không lưu được bản sao lưu nào. Hãy kiểm tra xem thư mục còn đó và còn chỗ trống không, rồi bấm Sao lưu ngay.';

  @override
  String get autoBackupRetrying =>
      'Lần sao lưu gần nhất chưa lưu được. Ứng dụng sẽ tự thử lại.';

  @override
  String get autoBackupOnDeviceTitle =>
      'Bản sao lưu nằm trên chính điện thoại này';

  @override
  String get autoBackupOnDeviceBody =>
      'Mất hoặc hỏng máy thì mất luôn các bản này. Hãy chọn thư mục trên thẻ nhớ, hoặc thư mục được một ứng dụng khác đồng bộ lên đám mây, hoặc thỉnh thoảng lưu thêm một bản ra nơi khác.';

  @override
  String autoBackupVersions(int count) {
    return '$count bản sao lưu trong thư mục';
  }

  @override
  String get autoBackupNow => 'Sao lưu ngay';

  @override
  String get autoBackupRunning => 'Đang sao lưu…';

  @override
  String get autoBackupSaved => 'Đã lưu bản sao lưu';

  @override
  String get autoBackupUpToDate => 'Đã là bản mới nhất';

  @override
  String get autoBackupBusy =>
      'Đang có một lần sao lưu hoặc khôi phục khác chạy. Hãy thử lại sau ít phút.';

  @override
  String get autoBackupFailed => 'Không lưu được bản sao lưu';

  @override
  String get autoBackupOptions => 'Lịch và nội dung';

  @override
  String get autoBackupFrequency => 'Tần suất';

  @override
  String get autoBackupDaily => 'Hằng ngày';

  @override
  String get autoBackupWeekly => 'Hằng tuần';

  @override
  String get autoBackupKeep => 'Số bản giữ lại';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'Khoảng $size mỗi bản × $count bản';
  }

  @override
  String get autoBackupFolderSection => 'Thư mục và mật khẩu';

  @override
  String get autoBackupFolder => 'Thư mục';

  @override
  String get autoBackupChangeFolderTitle => 'Đổi thư mục?';

  @override
  String get autoBackupChangeFolderBody =>
      'Các bản sao lưu ở thư mục hiện tại vẫn nằm ở đó. Ứng dụng sẽ lưu một bản đầy đủ vào thư mục mới.';

  @override
  String get autoBackupChooseFolder => 'Chọn thư mục';

  @override
  String get autoBackupCheckPassword => 'Kiểm tra mật khẩu';

  @override
  String get autoBackupCheckRight => 'Mật khẩu đúng';

  @override
  String get autoBackupCheckWrong => 'Đây không phải mật khẩu sao lưu';

  @override
  String get autoBackupChangePassword => 'Đổi mật khẩu';

  @override
  String get autoBackupChangePasswordNote =>
      'Mật khẩu mới dùng cho các bản sao lưu từ bây giờ. Các bản đã có trong thư mục vẫn mở bằng mật khẩu cũ.';

  @override
  String get autoBackupPasswordChanged => 'Đã đổi mật khẩu';

  @override
  String get autoBackupOffTitle => 'Tắt sao lưu tự động?';

  @override
  String get autoBackupOffBody =>
      'Các bản đã lưu vẫn ở trong thư mục. Muốn bật lại, bạn sẽ đặt mật khẩu và chọn thư mục lần nữa.';

  @override
  String get autoBackupOffConfirm => 'Tắt';

  @override
  String get autoBackupFolderHeading => 'Chọn nơi lưu các bản sao lưu';

  @override
  String get autoBackupFolderHintOwn =>
      'Hãy tạo hoặc chọn một thư mục riêng, ví dụ Documents/SmartWarranty.';

  @override
  String get autoBackupFolderHintSafe =>
      'Để an toàn khi mất máy, hãy chọn thư mục trên thẻ nhớ, hoặc thư mục được một ứng dụng khác đồng bộ lên đám mây.';

  @override
  String get backupBannerBodyOnDevice =>
      'Bản sao lưu tự động đang nằm trên máy này. Hãy lưu thêm một bản ra ngoài.';

  @override
  String get autoBackupNoticeBody =>
      'Chưa có bản sao lưu mới nào được lưu cho đến khi bạn xem lại.';

  @override
  String get autoBackupInvite => 'Bật sao lưu tự động';

  @override
  String get diagnosticsAutoBackupError => 'Lỗi sao lưu tự động';

  @override
  String get ownershipTitle => 'Chi phí sở hữu';

  @override
  String get ownershipLocked => 'Xem đồ đạc thực sự tốn bao nhiêu với Premium';

  @override
  String get ownershipOpen => 'Xem chi tiết';

  @override
  String get ownershipSpent => 'Tổng đã chi';

  @override
  String get ownershipPurchase => 'Mua';

  @override
  String ownershipPerYear(String amount) {
    return '$amount mỗi năm';
  }

  @override
  String get ownershipByYear => 'Chi tiêu theo năm';

  @override
  String get ownershipByCategory => 'Chi tiêu theo danh mục';

  @override
  String get ownershipNoDate => 'Không có ngày';

  @override
  String ownershipCovered(String percent) {
    return '$percent giá trị mua vẫn còn bảo hành';
  }

  @override
  String get ownershipItems => 'Đồ theo chi phí mỗi năm';

  @override
  String get ownershipEstimate => 'Giá trị hiện tại ước tính';

  @override
  String get ownershipEstimateNote =>
      'Ước tính bằng cách giảm đều giá mua theo tuổi thọ của danh mục. Đây không phải định giá.';

  @override
  String ownershipUndated(String items) {
    return 'Chưa ước tính $items thiếu ngày mua';
  }

  @override
  String get ownershipLifetimes => 'Tuổi thọ đồ vật';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count năm',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'Đã chi $percent giá mua cho sửa chữa. Hãy so với giá mua mới.';
  }

  @override
  String get benefitOwnership =>
      'Chi phí sở hữu: sửa chữa, bảo dưỡng và giá trị';
}
