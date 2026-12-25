// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'Utama';

  @override
  String get homeEmpty => 'Belum ada item';

  @override
  String get settingsTitle => 'Tetapan';

  @override
  String get categoriesAndRooms => 'Kategori & bilik';

  @override
  String get categoriesTab => 'Kategori';

  @override
  String get roomsTab => 'Bilik';

  @override
  String get unnamedItem => 'Tiada nama';

  @override
  String get uncategorized => 'Tiada kategori';

  @override
  String get createNew => 'Cipta baharu';

  @override
  String get searchHint => 'Cari';

  @override
  String get noResults => 'Tiada padanan';

  @override
  String get actionRename => 'Namakan semula';

  @override
  String get actionHide => 'Sembunyikan';

  @override
  String get actionUnhide => 'Tunjukkan';

  @override
  String get actionDelete => 'Padam';

  @override
  String get actionCancel => 'Batal';

  @override
  String get actionSave => 'Simpan';

  @override
  String get hiddenBadge => 'Disembunyikan';

  @override
  String get newCategoryTitle => 'Kategori baharu';

  @override
  String get newRoomTitle => 'Bilik baharu';

  @override
  String get renameTitle => 'Namakan semula';

  @override
  String get nameLabel => 'Nama';

  @override
  String get errNameRequired => 'Nama diperlukan';

  @override
  String get errNameTooLong => 'Nama mestilah tidak melebihi 40 aksara';

  @override
  String get errNameDuplicate => 'Nama ini sudah digunakan';

  @override
  String get errGeneric => 'Berlaku ralat. Sila cuba lagi.';

  @override
  String deleteTitle(String name) {
    return 'Padam \"$name\"?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count item akan dipindahkan ke Tiada kategori.',
      one: '1 item akan dipindahkan ke Tiada kategori.',
      zero: 'Tiada item terjejas.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'TV';

  @override
  String get catMobile => 'Telefon';

  @override
  String get catLaptop => 'Komputer';

  @override
  String get catAirConditioner => 'Penghawa dingin';

  @override
  String get catWashingMachine => 'Mesin basuh';

  @override
  String get catRefrigerator => 'Peti sejuk';

  @override
  String get catWaterPurifier => 'Penapis air';

  @override
  String get catVehicle => 'Kenderaan';

  @override
  String get catElectrical => 'Elektrik / penyongsang';

  @override
  String get catFurniture => 'Perabot';

  @override
  String get catTools => 'Peralatan';

  @override
  String get catJewelry => 'Barang kemas';

  @override
  String get catOther => 'Lain-lain';

  @override
  String get roomLiving => 'Ruang tamu';

  @override
  String get roomBedroom => 'Bilik tidur';

  @override
  String get roomKitchen => 'Dapur';

  @override
  String get roomBathroom => 'Bilik air';

  @override
  String get roomOffice => 'Pejabat di rumah';

  @override
  String get roomGarage => 'Garaj';

  @override
  String get roomBalcony => 'Balkoni';

  @override
  String get itemFormNewTitle => 'Tambah item';

  @override
  String get itemFormEditTitle => 'Sunting item';

  @override
  String get closeTooltip => 'Tutup';

  @override
  String get fieldName => 'Nama item';

  @override
  String get requiredMark => 'wajib';

  @override
  String get fieldCategory => 'Kategori';

  @override
  String get fieldRoom => 'Bilik';

  @override
  String get sectionPurchase => 'Pembelian';

  @override
  String get fieldPurchaseDate => 'Tarikh pembelian';

  @override
  String get fieldPrice => 'Harga';

  @override
  String get fieldCurrency => 'Mata wang';

  @override
  String get fieldRetailer => 'Peruncit';

  @override
  String get sectionWarranty => 'Waranti';

  @override
  String get modeMonths => 'Bulan';

  @override
  String get modeUntil => 'Tarikh tamat';

  @override
  String get fieldMonths => 'Bulan';

  @override
  String get monthsSuffix => 'bulan';

  @override
  String get fieldExpiryDate => 'Waranti tamat pada';

  @override
  String warrantyExpires(String date) {
    return 'Tamat: $date';
  }

  @override
  String get sectionProduct => 'Butiran produk';

  @override
  String get fieldBrand => 'Jenama';

  @override
  String get fieldModel => 'Model';

  @override
  String get fieldSerial => 'Nombor siri';

  @override
  String get fieldBarcode => 'Kod bar';

  @override
  String get fieldInvoiceNo => 'Nombor invois';

  @override
  String get fieldNotes => 'Nota';

  @override
  String get clearDate => 'Kosongkan tarikh';

  @override
  String get errItemNameTooLong => 'Nama mestilah tidak melebihi 160 aksara';

  @override
  String get errPurchaseInFuture =>
      'Tarikh pembelian tidak boleh pada masa hadapan';

  @override
  String get errNeedPurchaseDate =>
      'Tarikh pembelian diperlukan untuk mengira tarikh tamat';

  @override
  String get errEndBeforePurchase =>
      'Tarikh tamat tidak boleh sebelum tarikh pembelian';

  @override
  String get errPriceNegative => 'Harga tidak boleh negatif';

  @override
  String get errPriceInvalid => 'Masukkan jumlah yang sah';

  @override
  String get errMonthsRange => 'Masukkan 0 hingga 600 bulan';

  @override
  String errFieldTooLong(int max) {
    return 'Terlalu panjang (maksimum $max aksara)';
  }

  @override
  String get discardTitle => 'Buang perubahan?';

  @override
  String get discardKeepEditing => 'Teruskan menyunting';

  @override
  String get discardConfirm => 'Buang';

  @override
  String get draftFoundTitle => 'Anda mempunyai draf yang belum disimpan';

  @override
  String get draftRestore => 'Pulihkan';

  @override
  String get saveErrNotFound => 'Item ini sudah tidak wujud.';

  @override
  String get saveErrStale =>
      'Item ini telah diubah di tempat lain. Kembali dan buka semula.';

  @override
  String get saveErrCrypto =>
      'Tidak dapat melindungi atau membaca data yang disulitkan.';

  @override
  String get saveErrStorage => 'Ruang storan tidak mencukupi.';

  @override
  String get loadErrCrypto =>
      'Tidak dapat membaca data yang disulitkan. Pulihkan daripada sandaran.';

  @override
  String get loadErrNotFound => 'Item tidak ditemui.';

  @override
  String get navReminders => 'Peringatan';

  @override
  String get navReports => 'Laporan';

  @override
  String get emptyHomeTitle => 'Mulakan dengan item anda yang paling mahal';

  @override
  String get emptyHomeBody =>
      'Tambah item pertama anda dan Smart Warranty akan menjejak waranti serta mengingatkan anda sebelum tamat.';

  @override
  String get emptyHomeAction => 'Tambah item';

  @override
  String get homeGreetingMorning => 'Selamat pagi';

  @override
  String get homeGreetingNoon => 'Selamat tengah hari';

  @override
  String get homeGreetingAfternoon => 'Selamat petang';

  @override
  String get homeGreetingEvening => 'Selamat malam';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'Tambah item';

  @override
  String get quickAddScanReceipt => 'Imbas resit';

  @override
  String get quickAddScanReceiptHint => 'Mengisi nama, tarikh dan harga';

  @override
  String get quickAddManual => 'Masukkan secara manual';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imbasan percuma lagi bulan ini',
      one: '1 imbasan percuma lagi bulan ini',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => 'Tiada imbasan percuma lagi bulan ini';

  @override
  String quickAddOcrBadge(int count) {
    return 'Baki $count';
  }

  @override
  String get quickAddManualHint => 'Hanya taip nama';

  @override
  String get quickAddPickPhoto => 'Foto';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr =>
      'Fail akan dilampirkan, tidak dibaca secara automatik';

  @override
  String get receiptTip =>
      'Letakkan resit di atas permukaan gelap dengan pencahayaan yang baik';

  @override
  String get cameraPrimerBody =>
      'Benarkan akses kamera untuk memotret resit? Foto kekal pada peranti anda.';

  @override
  String get cameraDeniedBody =>
      'Akses kamera tidak diberikan. Anda masih boleh memilih foto sedia ada.';

  @override
  String get cameraBlockedBody =>
      'Akses kamera dimatikan. Hidupkan dalam Tetapan sistem, atau pilih foto sedia ada.';

  @override
  String get cameraAllow => 'Benarkan';

  @override
  String get cameraChoosePhoto => 'Pilih foto';

  @override
  String get openSettings => 'Buka Tetapan';

  @override
  String get actionClose => 'Tutup';

  @override
  String get fabAddItem => 'Tambah item';

  @override
  String itemDeleted(String name) {
    return '$name dipadam';
  }

  @override
  String get actionUndo => 'Buat asal';

  @override
  String get actionRestore => 'Pulihkan';

  @override
  String get recentlyDeletedTitle => 'Baru dipadam';

  @override
  String get recentlyDeletedEmpty => 'Tiada yang dipadam';

  @override
  String get recentlyDeletedNote =>
      'Item yang dipadam disimpan selama 30 hari supaya anda boleh memulihkannya.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'baki $count hari',
      one: 'baki 1 hari',
    );
    return 'Dipadam $date · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return '$name dipulihkan';
  }

  @override
  String restoreItemSemantics(String name) {
    return 'Pulihkan $name';
  }

  @override
  String get actionEdit => 'Sunting';

  @override
  String menuActionsFor(String name) {
    return 'Tindakan untuk $name';
  }

  @override
  String get menuActions => 'Tindakan';

  @override
  String get statusActive => 'Dalam waranti';

  @override
  String get statusExpiringSoon => 'Hampir tamat';

  @override
  String get statusExpired => 'Tamat';

  @override
  String get statusNone => 'Tiada maklumat waranti';

  @override
  String get remainingLastDay => 'Hari terakhir waranti hari ini';

  @override
  String get expiredYesterday => 'Tamat semalam';

  @override
  String get warrantyNoInfo => 'Belum ada maklumat waranti';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
      one: '1 hari',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bulan',
      one: '1 bulan',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tahun',
      one: '1 tahun',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return 'Baki $text';
  }

  @override
  String expiredAgo(String text) {
    return 'Tamat $text yang lalu';
  }

  @override
  String get attachStripLabel => 'Lampiran';

  @override
  String get attachAddPhoto => 'Foto';

  @override
  String get attachAddReceipt => 'Resit';

  @override
  String get attachSheetTitle => 'Tambah fail';

  @override
  String get attachKindHeading => 'Jenis fail';

  @override
  String get kindPhoto => 'Foto';

  @override
  String get kindReceipt => 'Resit';

  @override
  String get kindWarrantyCard => 'Kad waranti';

  @override
  String get kindManual => 'Manual';

  @override
  String get kindServiceBill => 'Bil servis';

  @override
  String get kindOther => 'Lain-lain';

  @override
  String get attachSourceCamera => 'Ambil foto';

  @override
  String get attachSourceGallery => 'Pilih foto';

  @override
  String get attachSourcePdf => 'Pilih PDF';

  @override
  String get attachRemove => 'Buang fail';

  @override
  String get attachProcessing => 'Memproses fail';

  @override
  String get actionProcessing => 'Sedang diproses';

  @override
  String get attachErrStorageFull =>
      'Storan penuh. Kosongkan sedikit ruang dan cuba lagi.';

  @override
  String get attachErrTooLarge => 'Fail ini terlalu besar (maksimum 25 MB).';

  @override
  String get attachErrUnsupported =>
      'Hanya fail JPEG, PNG, WebP dan PDF disokong.';

  @override
  String get attachErrCorrupt => 'Fail ini tidak dapat dibaca.';

  @override
  String get attachErrNotFound => 'Fail tidak ditemui.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Item disimpan, tetapi $count fail tidak dapat dilampirkan.',
      one: 'Item disimpan, tetapi 1 fail tidak dapat dilampirkan.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'Gandakan';

  @override
  String get actionShareInfo => 'Kongsi maklumat';

  @override
  String savedNamed(String name) {
    return '$name disimpan';
  }

  @override
  String get itemDuplicated => 'Item digandakan';

  @override
  String get openInvoice => 'Buka resit';

  @override
  String get addWarrantyInfo => 'Tambah waranti';

  @override
  String get detailSectionProduct => 'Produk';

  @override
  String get serialShow => 'Tunjukkan';

  @override
  String get serialHide => 'Sembunyikan';

  @override
  String get serialCopy => 'Salin';

  @override
  String get serialCopied => 'Nombor siri disalin';

  @override
  String itemCopyName(String name) {
    return '$name (salinan)';
  }

  @override
  String attachGridTitle(int count) {
    return 'Foto & dokumen ($count)';
  }

  @override
  String get viewerActionShare => 'Kongsi';

  @override
  String get viewerActionChangeKind => 'Tukar jenis';

  @override
  String get viewerChangeKindTitle => 'Tukar jenis fail';

  @override
  String get viewerEncryptedNote =>
      'Fail disulitkan pada peranti ini. Apabila anda berkongsi, salinan yang dinyahsulit dihantar.';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return 'Halaman $page';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return 'Halaman $page/$total';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return 'Halaman $page daripada $total';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'Hanya $count halaman pertama dipaparkan';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, fail $index daripada $total';
  }

  @override
  String get homeSearchHint => 'Cari item, jenama, nombor siri…';

  @override
  String get clearSearch => 'Kosongkan carian';

  @override
  String get filterAll => 'Semua';

  @override
  String get sortLabel => 'Isih';

  @override
  String get sortExpiry => 'Hampir tamat dahulu';

  @override
  String get sortName => 'Nama';

  @override
  String get sortPurchaseDate => 'Tarikh pembelian';

  @override
  String get sortPrice => 'Harga';

  @override
  String get noMatchesTitle => 'Tiada item ditemui';

  @override
  String get clearFilters => 'Kosongkan penapis';

  @override
  String get settingsExpiringTitle => 'Ambang untuk \"Hampir tamat\"';

  @override
  String get settingsExpiringHint =>
      'Item yang waranti tamat dalam bilangan hari ini dikira hampir tamat.';

  @override
  String get attentionTitle => 'Perlu perhatian';

  @override
  String get overviewSubtitle => 'Semua waranti anda di satu tempat';

  @override
  String get ringCaption => 'dalam waranti';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '$percent% item bertarikh dalam waranti, $inWarranty daripada $tracked: $active masih lama, $soon hampir tamat, $expired tamat';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return '$inWarranty daripada $tracked item bertarikh dalam waranti';
  }

  @override
  String get overviewLegendActive => 'Masih lama';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count, ketik untuk menapis';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
      one: '1 hari',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count item',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'Jumlah nilai barang yang dibeli';

  @override
  String get reportsAddPrice =>
      'Tambah harga pembelian untuk melihat jumlah nilai';

  @override
  String reportsActive(int count) {
    return '$count dalam waranti';
  }

  @override
  String get reportsTimelineTitle => 'Waranti tamat dalam 12 bulan akan datang';

  @override
  String reportsTimelinePeak(String month, int count) {
    return 'Tertinggi: $month, $count barang';
  }

  @override
  String get reportsTimelineNone =>
      'Tiada waranti tamat dalam 12 bulan akan datang';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'Carta bar waranti yang tamat dalam 12 bulan akan datang. Jadual di bawah menyenaraikan setiap bulan.';

  @override
  String get reportsTableToggle => 'Lihat sebagai jadual';

  @override
  String get reportsTableMonth => 'Bulan';

  @override
  String get reportsTableCount => 'Item hampir tamat';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: $count item';
  }

  @override
  String get reportsBreakdownTitle => 'Mengikut bilik';

  @override
  String get benefitBreakdown => 'Pecahan nilai mengikut bilik dan kategori';

  @override
  String get reportsBreakdownByCategory => 'Mengikut kategori';

  @override
  String get reportsNoRoom => 'Tiada bilik';

  @override
  String reportsBreakdownRest(int count) {
    return 'Lain-lain ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return '$items dalam mata wang lain tidak dikira';
  }

  @override
  String get reportsBreakdownLocked =>
      'Lihat nilai setiap bilik dengan Premium';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => 'Eksport laporan PDF insurans';

  @override
  String get reportPdfTitle => 'Laporan waranti untuk insurans';

  @override
  String reportPdfGenerated(String date) {
    return 'Dijana pada $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'Pemilik: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'Item: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'Dalam waranti: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'Jumlah nilai: $amount';
  }

  @override
  String get reportPdfColumnItem => 'Item';

  @override
  String get reportPdfColumnBrandModel => 'Jenama / model';

  @override
  String get reportPdfColumnSerial => 'Nombor siri';

  @override
  String get reportPdfColumnPurchased => 'Dibeli';

  @override
  String get reportPdfColumnPrice => 'Harga';

  @override
  String get reportPdfColumnStatus => 'Waranti';

  @override
  String get reportPdfAppendix => 'Lampiran: resit';

  @override
  String reportPdfReceiptOf(String name) {
    return 'Resit: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return '$count imej tidak dapat disertakan dalam laporan ini';
  }

  @override
  String get reportPdfFooter => 'Harga seperti yang direkodkan oleh pemilik';

  @override
  String reportPdfPage(String page, String total) {
    return 'Halaman $page / $total';
  }

  @override
  String get reportExportTitle => 'Laporan PDF insurans';

  @override
  String get reportScopeTitle => 'Apa yang disertakan';

  @override
  String get reportScopeStatus => 'Status';

  @override
  String get reportScopePick => 'Pilih…';

  @override
  String get reportOptPhotos => 'Sertakan foto item';

  @override
  String get reportOptReceipts => 'Sertakan resit dalam lampiran';

  @override
  String get reportOptMask => 'Sembunyikan nombor siri';

  @override
  String get reportOptMaskHint => 'Hanya 4 aksara terakhir dipaparkan';

  @override
  String get reportOptOwner => 'Nama pemilik (pilihan)';

  @override
  String get reportPreviewTitle => 'Pratonton halaman 1';

  @override
  String get reportPreviewEmpty => 'Tiada item dalam skop ini';

  @override
  String get reportPreviewFailed => 'Pratonton tidak dapat dipaparkan';

  @override
  String get reportExportAction => 'Eksport & kongsi';

  @override
  String reportGenerating(int done, int total) {
    return 'Mencipta PDF… $done/$total item';
  }

  @override
  String get reportFontJapanese => 'Jepun';

  @override
  String get reportFontKorean => 'Korea';

  @override
  String get reportFontChineseSimplified => 'Cina Ringkas';

  @override
  String get reportFontChineseTraditional => 'Cina Tradisional';

  @override
  String get reportFontNeededTitle => 'Muat turun fon?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'Laporan ini memerlukan fon $fonts ($size) untuk memaparkan teksnya. Fon dimuat turun sekali dan disimpan pada peranti ini.';
  }

  @override
  String get reportFontDownload => 'Muat turun';

  @override
  String reportFontDownloading(int percent) {
    return 'Memuat turun fon… $percent%';
  }

  @override
  String get reportFontFailedTitle => 'Fon tidak dimuat turun';

  @override
  String get reportFontFailedBody =>
      'Anda masih boleh mengeksport sekarang, tetapi sesetengah aksara mungkin dipaparkan sebagai kotak.';

  @override
  String get reportFontExportAnyway => 'Eksport juga';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'Fon $fonts ($size) akan dimuat turun apabila anda mengeksport.';
  }

  @override
  String reportSkippedSnack(int count) {
    return '$count imej tidak dapat disertakan dalam laporan';
  }

  @override
  String get reportExportFailed => 'PDF tidak dapat dicipta';

  @override
  String get notifChannelWarranty => 'Peringatan waranti';

  @override
  String get notifChannelMaintenance => 'Penyelenggaraan';

  @override
  String get notifChannelCustom => 'Peringatan tersuai';

  @override
  String get notifTitleLastDay => 'Hari terakhir waranti hari ini';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Baki waranti $days hari',
      one: 'Baki waranti 1 hari',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'Waranti hampir tamat';

  @override
  String notifBodyLastDay(String item) {
    return '$item: semak hari ini';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: semak dan tuntut waranti jika perlu';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: waranti tamat pada $date (baki $days hari). Semak sebelum itu?';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count waranti hampir tamat';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: hari ini';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: baki $days hari';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody =>
      'Sebuah waranti hampir tamat. Buka aplikasi untuk melihat.';

  @override
  String get notifGroupHiddenBody => 'Buka aplikasi untuk melihat.';

  @override
  String get notifActionView => 'Lihat';

  @override
  String get notifActionSnoozeSevenDays => 'Tunda 7 hari';

  @override
  String get notifActionSnoozeToLastDay => 'Tunda ke hari terakhir';

  @override
  String get notifActionDone => 'Selesai';

  @override
  String get notifActionMute => 'Berhenti mengingatkan';

  @override
  String remSegUpcoming(int count) {
    return 'Akan datang ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'Tertunggak ($count)';
  }

  @override
  String get remSegDone => 'Selesai';

  @override
  String get remGroupToday => 'Hari ini';

  @override
  String get remGroupThisWeek => 'Minggu ini';

  @override
  String get remGroupThisMonth => 'Bulan ini';

  @override
  String get remGroupLater => 'Kemudian';

  @override
  String remNextDates(String dates) {
    return 'Peringatan kemudian: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'Tamat $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'Peringatan seterusnya: $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'Diingatkan: $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'Ditandakan selesai ($milestone)';
  }

  @override
  String get remActionDone => 'Selesai';

  @override
  String get remDoneSnack => 'Ditandakan sebagai selesai';

  @override
  String get remSnoozedSevenDays => 'Ditunda selama 7 hari';

  @override
  String get remSnoozedToLastDay => 'Ditunda ke hari terakhir';

  @override
  String get remEmptyUpcoming => 'Tiada peringatan akan datang';

  @override
  String get remEmptyUpcomingBody =>
      'Peringatan waranti dan tersuai dipaparkan di sini.';

  @override
  String get remEmptyOverdue => 'Tiada peringatan tertunggak';

  @override
  String get remEmptyOverdueBody =>
      'Peringatan yang sudah lepas tarikh tetapi belum selesai dipaparkan di sini.';

  @override
  String get remEmptyDone => 'Tiada peringatan selesai';

  @override
  String get remEmptyDoneBody =>
      'Peringatan yang anda tandakan selesai dipaparkan di sini.';

  @override
  String remBadgeLabel(int count) {
    return '$count peringatan perlu perhatian';
  }

  @override
  String get setRemSection => 'Peringatan';

  @override
  String get setRemEnabled => 'Peringatan waranti';

  @override
  String get setRemOffsets => 'Hari peringatan lalai';

  @override
  String get setRemTime => 'Masa peringatan';

  @override
  String remOffsetsValue(String days) {
    return '$days hari sebelum';
  }

  @override
  String get remOffsetsSheetHint =>
      'Pilih bila anda mahu diingatkan sebelum waranti tamat.';

  @override
  String get remOffsetOnDay => 'Pada hari terakhir';

  @override
  String get remOffsetsUseDefault => 'Guna lalai';

  @override
  String get remOffsetsNeedOne => 'Pilih sekurang-kurangnya satu';

  @override
  String get formRemSection => 'Peringatan';

  @override
  String get formRemSwitch => 'Ingatkan saya tentang waranti ini';

  @override
  String formRemOffsets(String value) {
    return 'Ingatkan sebelum: $value hari';
  }

  @override
  String detailRemRow(int count) {
    return 'Peringatan ($count akan datang)';
  }

  @override
  String get detailRemOff => 'Peringatan waranti: mati';

  @override
  String get remBannerOff => 'Pemberitahuan dimatikan';

  @override
  String get remBannerEnable => 'Hidupkan';

  @override
  String get primerTitle => 'Dapatkan peringatan tepat pada masanya';

  @override
  String get primerBody =>
      'Smart Warranty boleh memberitahu anda sebelum waranti tamat. Peringatan kekal pada peranti ini.';

  @override
  String get primerBodyReminder =>
      'Smart Warranty boleh memberitahu anda apabila tiba masa peringatan. Peringatan kekal pada peranti ini.';

  @override
  String get primerAllow => 'Benarkan';

  @override
  String get primerLater => 'Bukan sekarang';

  @override
  String get notifHiddenCustomBody =>
      'Anda mempunyai peringatan. Buka aplikasi untuk melihat.';

  @override
  String get remAdd => 'Tambah peringatan';

  @override
  String get remDeletedSnack => 'Peringatan dipadam';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari',
      one: 'hari',
    );
    return 'Berulang setiap $_temp0';
  }

  @override
  String get remFormNewTitle => 'Peringatan baharu';

  @override
  String get remFormEditTitle => 'Sunting peringatan';

  @override
  String get remFieldItem => 'Item';

  @override
  String get remFieldTitle => 'Tajuk';

  @override
  String get remFieldDate => 'Tarikh';

  @override
  String get remFieldTime => 'Masa';

  @override
  String get remFieldRepeat => 'Ulang';

  @override
  String get remRepeatNone => 'Tidak berulang';

  @override
  String get remRepeatEveryN => 'Selang hari';

  @override
  String get remRepeatDaysField => 'Hari antara peringatan';

  @override
  String get remErrItem => 'Pilih item';

  @override
  String get remNoItemsTitle => 'Tambah item dahulu';

  @override
  String get remNoItemsBody =>
      'Peringatan tergolong dalam sesuatu item. Tambah item, kemudian tetapkan peringatan.';

  @override
  String get remErrTitle => 'Masukkan tajuk';

  @override
  String get remErrTitleLong => 'Gunakan paling banyak 80 aksara';

  @override
  String get remErrDate => 'Pilih tarikh';

  @override
  String get remErrPast => 'Pilih hari ini atau tarikh selepasnya';

  @override
  String get remErrRepeat => 'Gunakan nombor dari 1 hingga 365';

  @override
  String get scanReviewTitle => 'Semak butiran';

  @override
  String get scanDiscardTitle => 'Buang maklumat yang diimbas?';

  @override
  String get scanReading => 'Membaca resit…';

  @override
  String scanFoundCount(int count) {
    return '$count butiran ditemui';
  }

  @override
  String get scanFromReceipt => 'Daripada resit';

  @override
  String get scanTapToEnter => '—  (ketik untuk mengisi)';

  @override
  String scanReceiptSays(String value) {
    return 'Resit tertulis: $value';
  }

  @override
  String get scanUseValue => 'Guna';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'Kali terakhir anda memasukkan $duration untuk $name';
  }

  @override
  String get scanNothingRead =>
      'Tiada teks pada resit dapat dibaca. Anda masih boleh mengisinya sendiri – foto telah dilampirkan.';

  @override
  String get scanRetake => 'Ambil semula';

  @override
  String get scanMoreDetails => 'Butiran lanjut';

  @override
  String get scanZoomReceipt => 'Zum foto resit';

  @override
  String get quickAddScanCode => 'Imbas kod';

  @override
  String get codeScanTitle => 'Imbas kod';

  @override
  String get codeScanHint => 'Halakan kamera ke kod bar atau kod QR';

  @override
  String get codeManual => 'Masukkan kod secara manual';

  @override
  String get codeManualLabel => 'Kod';

  @override
  String get codeFlashTooltip => 'Denyar';

  @override
  String get codeCameraError =>
      'Kamera tidak dapat dimulakan. Anda masih boleh memasukkan kod secara manual.';

  @override
  String codeMatchTitle(String name) {
    return 'Anda sudah menyimpan $name';
  }

  @override
  String get codeUseAsSerial => 'Guna sebagai nombor siri?';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'Kod ini kelihatan seperti nombor siri: $serial';
  }

  @override
  String get codeNotSerial => 'Tidak';

  @override
  String get codePrimerBody =>
      'Benarkan akses kamera untuk mengimbas kod? Tiada apa-apa keluar daripada peranti anda.';

  @override
  String get codeDeniedBody =>
      'Akses kamera tidak diberikan, jadi kod tidak dapat diimbas.';

  @override
  String get codeBlockedBody =>
      'Akses kamera dimatikan. Hidupkan dalam Tetapan sistem untuk mengimbas kod.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => 'Perlindungan penuh untuk barangan rumah anda';

  @override
  String get benefitItems => 'Item tanpa had';

  @override
  String get benefitPdf => 'Laporan PDF untuk insurans';

  @override
  String get benefitBackup => 'Sandaran dengan foto dan resit';

  @override
  String get benefitAppLock => 'Kunci aplikasi';

  @override
  String get benefitOcr => 'Imbasan resit tanpa had';

  @override
  String get benefitAttachments => 'Fail tanpa had bagi setiap item';

  @override
  String get benefitCsv => 'Eksport CSV';

  @override
  String get planYearly => 'Pelan tahunan';

  @override
  String get planMonthly => 'Pelan bulanan';

  @override
  String get planLifetime => 'Seumur hidup';

  @override
  String pricePerYear(String price) {
    return '$price/tahun';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/bulan';
  }

  @override
  String paywallSave(int percent) {
    return 'Jimat $percent%';
  }

  @override
  String paywallTrialDays(int days) {
    return 'Percubaan percuma $days hari';
  }

  @override
  String get paywallTrialGeneric => 'Percubaan percuma';

  @override
  String paywallCtaTrialDays(int days) {
    return 'Cuba percuma selama $days hari';
  }

  @override
  String get paywallCtaTrial => 'Cuba percuma';

  @override
  String get paywallCtaBuy => 'Beli';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return 'Selepas percubaan $days hari, diperbaharui secara automatik pada $price sehingga anda membatalkannya. Batalkan bila-bila masa di Google Play.';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'Selepas percubaan percuma, diperbaharui secara automatik pada $price sehingga anda membatalkannya. Batalkan bila-bila masa di Google Play.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. Diperbaharui secara automatik sehingga anda membatalkannya. Batalkan bila-bila masa di Google Play.';
  }

  @override
  String get paywallLifetimeTerms =>
      'Bayaran sekali, tiada pembaharuan automatik.';

  @override
  String get paywallClose => 'Tutup';

  @override
  String get paywallRestore => 'Pulihkan pembelian';

  @override
  String get paywallTerms => 'Terma';

  @override
  String get paywallPrivacy => 'Privasi';

  @override
  String get paywallOfferingError => 'Pelan tidak dapat dimuatkan.';

  @override
  String get paywallBuying => 'Memproses pembelian anda';

  @override
  String get paywallPending =>
      'Pembelian anda sedang menunggu. Premium akan diaktifkan sebaik sahaja selesai.';

  @override
  String get paywallFailed => 'Pembelian tidak berjaya. Cuba lagi nanti.';

  @override
  String get paywallWelcomeTitle => 'Selamat datang ke Premium';

  @override
  String get paywallContinue => 'Teruskan';

  @override
  String get restoreDone => 'Premium dipulihkan.';

  @override
  String get restoreNone => 'Tiada pembelian ditemui untuk dipulihkan.';

  @override
  String get restoreFailed => 'Pemulihan gagal. Data anda tidak diubah.';

  @override
  String get purchaseRestoreFailed =>
      'Pembelian tidak dapat dipulihkan. Semak sambungan anda dan cuba lagi.';

  @override
  String get restoreBackupAction => 'Pulihkan sandaran';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Lihat Premium';

  @override
  String itemsLimitTitle(int limit) {
    return 'Anda telah menggunakan $limit/$limit item percuma';
  }

  @override
  String get itemsLimitBody =>
      'Dapatkan Premium untuk menambah item sebanyak yang anda mahu. Item sedia ada kekal seperti sedia ada.';

  @override
  String get settingsSecuritySection => 'Keselamatan';

  @override
  String get lockSettingTitle => 'Kunci aplikasi';

  @override
  String get lockAutoLockTitle => 'Kunci selepas';

  @override
  String get lockTimeoutImmediate => 'Serta-merta';

  @override
  String get lockTimeout1m => '1 minit';

  @override
  String get lockTimeout5m => '5 minit';

  @override
  String get lockScreenTitle => 'Smart Warranty dikunci';

  @override
  String get lockScreenBody =>
      'Gunakan cap jari, wajah atau kunci skrin untuk membuka. Kandungan disembunyikan daripada skrin apl terkini.';

  @override
  String get lockUnlock => 'Buka kunci';

  @override
  String get lockAuthReasonUnlock => 'Buka kunci Smart Warranty';

  @override
  String get lockAuthReasonEnable => 'Sahkan untuk menghidupkan kunci aplikasi';

  @override
  String get lockAuthReasonDisable => 'Sahkan untuk mematikan kunci aplikasi';

  @override
  String get lockEnableTitle => 'Hidupkan kunci aplikasi';

  @override
  String get lockEnableBody =>
      'Pemberitahuan tidak akan memaparkan nama item semasa kunci aplikasi dihidupkan. Kunci aplikasi hanya menghalang orang lain daripada membuka aplikasi; ia tidak menambah penyulitan.';

  @override
  String get lockEnableConfirm => 'Hidupkan';

  @override
  String get lockNoScreenLockTitle => 'Tetapkan kunci skrin dahulu';

  @override
  String get lockNoScreenLockBody =>
      'Kunci aplikasi menggunakan kunci skrin telefon anda. Tetapkan satu dalam tetapan sistem, kemudian cuba lagi.';

  @override
  String get lockOpenSecuritySettings => 'Buka tetapan keselamatan';

  @override
  String get lockTurnedOffTitle => 'Kunci aplikasi dimatikan';

  @override
  String get lockTurnedOffBody =>
      'Telefon anda tiada kunci skrin lagi, jadi kunci aplikasi telah dimatikan. Tetapkan kunci skrin, kemudian hidupkan semula kunci aplikasi dalam Tetapan.';

  @override
  String get settingsUpgradeShort => 'Naik taraf';

  @override
  String get settingsManageShort => 'Urus';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '$used/$limit barang percuma digunakan';
  }

  @override
  String get backupLastToday => 'Hari ini';

  @override
  String backupLastDaysAgo(int count) {
    return '$count hari lalu';
  }

  @override
  String get backupLastNever => 'Belum pernah';

  @override
  String get settingsPremiumActive => 'Premium aktif';

  @override
  String get settingsPremiumLifetime => 'Seumur hidup';

  @override
  String settingsPremiumUntil(String date) {
    return 'Sah sehingga $date';
  }

  @override
  String get settingsAppearanceSection => 'Penampilan';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Cerah';

  @override
  String get themeDark => 'Gelap';

  @override
  String get settingsComfortTitle => 'Paparan Selesa';

  @override
  String get settingsComfortHint =>
      'Teks dan butang lebih besar, label di bawah ikon, kad lebih ringkas.';

  @override
  String get settingsDynamicColorTitle => 'Warna dinamik';

  @override
  String get settingsDynamicColorHint =>
      'Guna warna aksen sistem. Memerlukan Android 12 atau lebih baharu. Warna status waranti kekal sama.';

  @override
  String get comfortPreviewItemName => 'Mesin basuh';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'Bilik dobi';

  @override
  String get onboardingSkip => 'Langkau';

  @override
  String get onboardingContinue => 'Teruskan';

  @override
  String get onboardingStart => 'Mulakan';

  @override
  String get onboardingStep1Title => 'Semua resit anda, di satu tempat';

  @override
  String get onboardingStep1Body =>
      'Ambil gambar resit dan kad waranti, cari semula dalam 2 saat';

  @override
  String get onboardingStep2Title => 'Jangan terlepas tarikh akhir waranti';

  @override
  String get onboardingStep2Body =>
      'Peringatan 30 hari dan 7 hari sebelum, serta pada hari tamat';

  @override
  String get onboardingStep3Title => 'Peribadi pada telefon anda';

  @override
  String get onboardingStep3Body =>
      'Tiada akaun diperlukan. Resit, nombor siri dan nota disulitkan dan kekal pada telefon ini sahaja';

  @override
  String onboardingPageOf(int current, int total) {
    return 'Langkah $current daripada $total';
  }

  @override
  String get quickSetupTitle => 'Persediaan pantas';

  @override
  String get quickSetupSubtitle => 'Pilih mata wang dan gaya paparan.';

  @override
  String get quickSetupCurrencyHint =>
      'Digunakan untuk item baharu dan jumlah. Dipilih mengikut bahasa anda.';

  @override
  String get onboardingStep1Note =>
      'Tiada akaun diperlukan · data kekal pada telefon anda';

  @override
  String get onboardingStep2Note =>
      'Anda boleh menukar masa peringatan bila-bila masa dalam Tetapan';

  @override
  String get onboardingStep3Note => 'Kunci app dengan cap jari atau wajah';

  @override
  String get quickSetupBadge => 'Langkah terakhir';

  @override
  String get quickSetupNote => 'Anda boleh menukarnya kemudian dalam Tetapan';

  @override
  String get quickSetupPreview => 'Pratonton';

  @override
  String get settingsCurrencyTitle => 'Mata wang';

  @override
  String get currencyPickerTitle => 'Pilih mata wang';

  @override
  String get currencySearchHint => 'Cari mengikut kod mata wang';

  @override
  String get settingsBackupSection => 'Sandaran & pemindahan';

  @override
  String get settingsOrganizeSection => 'Susun';

  @override
  String get settingsBackupSub => 'Simpan item anda ke dalam fail';

  @override
  String get settingsRestoreSub => 'Pulihkan item daripada sandaran';

  @override
  String get settingsImportSub => 'Tambah item daripada hamparan';

  @override
  String get settingsExportSub => 'Simpan senarai item sebagai hamparan';

  @override
  String get backupTitle => 'Sandarkan';

  @override
  String get restoreTitle => 'Pulihkan';

  @override
  String get backupStepContent => 'Kandungan';

  @override
  String get backupStepPassword => 'Kata laluan';

  @override
  String get backupStepSave => 'Simpan';

  @override
  String backupFreeWarning(int files) {
    return 'Sandaran ini tidak akan merangkumi $files foto dan resit. Resit ialah bukti anda semasa menuntut waranti. Premium menyandarkan segala-galanya.';
  }

  @override
  String get backupThumbsOnly => 'Simpan imej kecil sahaja';

  @override
  String get backupTooLarge =>
      'Sandaran ini melebihi 2 GB. Simpan imej kecil sahaja untuk mengecilkannya.';

  @override
  String get backupTooLargeThumbs =>
      'Sandaran ini masih melebihi 2 GB kerana resit dan dokumen kekal asal.';

  @override
  String get backupContinue => 'Teruskan';

  @override
  String get backupPasswordLabel => 'Kata laluan';

  @override
  String get backupPasswordConfirm => 'Sahkan kata laluan';

  @override
  String get backupPasswordShow => 'Tunjukkan kata laluan';

  @override
  String get backupPasswordHide => 'Sembunyikan kata laluan';

  @override
  String get backupPasswordHelp => 'Sekurang-kurangnya 8 aksara';

  @override
  String get backupPasswordTooShort => 'Gunakan sekurang-kurangnya 8 aksara';

  @override
  String get backupPasswordMismatch => 'Kata laluan tidak sepadan';

  @override
  String get backupStrengthWeak => 'Lemah';

  @override
  String get backupStrengthFair => 'Sederhana';

  @override
  String get backupStrengthStrong => 'Kuat';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty tidak dapat memulihkan kata laluan ini. Simpan di tempat yang selamat.';

  @override
  String get backupPasswordSaved =>
      'Saya telah menyimpan kata laluan di tempat selamat';

  @override
  String get backupNotEstimated => 'Belum dianggar';

  @override
  String get backupMissingLength =>
      'Masukkan kata laluan sekurang-kurangnya 8 aksara.';

  @override
  String get backupMissingConfirm => 'Masukkan semula kata laluan yang sama.';

  @override
  String get backupMissingTick =>
      'Tandakan kotak selepas anda menyimpan kata laluan.';

  @override
  String get backupSaving => 'Membuat sandaran…';

  @override
  String backupProgress(int done, int total) {
    return '$done daripada $total';
  }

  @override
  String get backupPicking => 'Pilih tempat untuk menyimpan fail';

  @override
  String get backupNotSavedTitle => 'Belum disimpan';

  @override
  String get backupNotSavedBody =>
      'Sandaran sudah siap, tetapi anda belum memilih tempat untuk menyimpannya.';

  @override
  String get backupChooseLocation => 'Pilih lokasi';

  @override
  String get backupLeave => 'Keluar';

  @override
  String backupDoneTitle(int items) {
    return '$items item disandarkan';
  }

  @override
  String get backupDoneTip =>
      'Simpan fail di tempat selain telefon ini, seperti Google Drive atau komputer. Jika telefon hilang, anda masih boleh memulihkan.';

  @override
  String backupDoneSkippedFields(int count) {
    return '$count medan tidak dapat dibaca dan dibiarkan kosong';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    return '$count fail tidak dapat dibaca dan tiada dalam sandaran';
  }

  @override
  String get backupDone => 'Selesai';

  @override
  String get backupFailedStorage =>
      'Ruang kosong tidak mencukupi untuk sandaran.';

  @override
  String get backupFailedGeneric => 'Sandaran tidak dapat dibuat.';

  @override
  String get backupTryAgain => 'Cuba lagi';

  @override
  String get backupStopTitle => 'Hentikan sandaran?';

  @override
  String get backupStopBody => 'Fail yang belum siap akan dipadam.';

  @override
  String get backupStopConfirm => 'Henti';

  @override
  String get backupKeepGoing => 'Teruskan';

  @override
  String get backupContentHeading => 'Apakah yang akan disandarkan?';

  @override
  String get backupStatItems => 'item';

  @override
  String get backupStatFiles => 'foto & dokumen';

  @override
  String backupLastAt(String when) {
    return 'Sandaran terakhir: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'Fail lebih kecil, kira-kira $size. Resit kekal dalam saiz penuh.';
  }

  @override
  String get backupEncryptedNote =>
      'Fail sandaran disulitkan dengan kata laluan yang anda tetapkan pada langkah seterusnya.';

  @override
  String get backupPasswordHeading => 'Tetapkan kata laluan untuk sandaran';

  @override
  String get backupBack => 'Kembali';

  @override
  String get backupDoneBody =>
      'Foto dan resit ada dalam fail, disulitkan dengan kata laluan anda.';

  @override
  String get backupDoneBodyNoFiles =>
      'Foto dan resit tiada dalam fail ini. Fail ini disulitkan dengan kata laluan anda.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items item · $files fail · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items item · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'Pilih fail sandaran (.swbackup) yang ingin dipulihkan.';

  @override
  String get restoreChooseFile => 'Pilih fail';

  @override
  String restorePasswordPrompt(String name) {
    return 'Masukkan kata laluan untuk $name';
  }

  @override
  String get restoreOpen => 'Buka';

  @override
  String get restoreWrongPassword => 'Kata laluan salah';

  @override
  String get restoreErrCorrupted =>
      'Fail sandaran rosak atau tidak lengkap. Tiada apa-apa pada telefon ini diubah.';

  @override
  String get restoreErrNotBackup => 'Ini bukan sandaran Smart Warranty.';

  @override
  String get restoreErrNewer =>
      'Sandaran ini dibuat oleh versi aplikasi yang lebih baharu. Kemas kini aplikasi dan cuba lagi.';

  @override
  String get restoreNoFiles => 'Sandaran ini tiada foto atau resit.';

  @override
  String get restoreThumbsOnly =>
      'Sesetengah foto dalam sandaran ini hanya imej kecil.';

  @override
  String get restoreUpdateExisting =>
      'Kemas kini item yang sudah ada jika sandaran lebih baharu';

  @override
  String get restoreAction => 'Pulihkan';

  @override
  String get restoring => 'Memulihkan…';

  @override
  String get restoreKeepOpenNote =>
      'Biarkan aplikasi terbuka sehingga pemulihan selesai.';

  @override
  String restoreDoneTitle(int added) {
    return '$added item dipulihkan';
  }

  @override
  String restoreDoneSkipped(int count) {
    return '$count item yang sudah ada telah dilangkau';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '$count item telah dikemas kini';
  }

  @override
  String restoreDoneFiles(int count) {
    return '$count fail tidak dapat dipulihkan';
  }

  @override
  String restoreDamaged(int count) {
    return '$count rekod rosak tidak dapat dipulihkan';
  }

  @override
  String get restoreFailedStorage =>
      'Ruang kosong tidak mencukupi untuk memulihkan. Kosongkan ruang pada telefon ini, kemudian cuba lagi. Data anda tidak diubah.';

  @override
  String get restoreRetryNote =>
      'Pemulihan terakhir tidak selesai. Data anda tidak diubah. Masukkan kata laluan untuk mencuba lagi.';

  @override
  String get restoreChooseOther => 'Pilih fail lain';

  @override
  String get backupBannerTitle => 'Sandarkan item anda';

  @override
  String get backupBannerBody =>
      'Sudah lebih 30 hari. Simpan sandaran supaya telefon yang hilang tidak membawa pergi resit anda.';

  @override
  String get backupBannerAction => 'Sandarkan';

  @override
  String get backupBannerDismiss => 'Tutup';

  @override
  String get csvImportTitle => 'Import CSV';

  @override
  String get csvExportTitle => 'Eksport CSV';

  @override
  String get csvPickPrompt =>
      'Pilih fail CSV. Lajur dipadankan untuk anda, dan anda boleh melaraskannya seterusnya.';

  @override
  String get csvPickAction => 'Pilih fail';

  @override
  String get csvErrTooLarge => 'Fail lebih besar daripada 5 MB.';

  @override
  String get csvErrUnreadable => 'Fail tidak dapat dibaca.';

  @override
  String get csvErrEmpty => 'Fail tidak mempunyai baris data.';

  @override
  String csvFileSummary(int rows, int columns) {
    return '$rows baris · $columns lajur';
  }

  @override
  String get csvAutoDetected => 'dikesan secara automatik';

  @override
  String get csvMapTitle => 'Padankan lajur dengan medan Smart Warranty';

  @override
  String get csvMapSkip => 'Langkau';

  @override
  String get csvMapUnrecognized => 'Tidak dikenali';

  @override
  String get csvMapFileColumn => 'Lajur dalam fail';

  @override
  String get csvMapNameRequired =>
      'Padankan satu lajur dengan Nama untuk meneruskan';

  @override
  String get csvPreviewTitle => 'Pratonton baris pertama';

  @override
  String csvPreviewRow(int row) {
    return 'Baris $row';
  }

  @override
  String csvImportRows(int count) {
    return 'Import $count baris';
  }

  @override
  String get csvImportFailed =>
      'Tidak dapat mengimport. Tiada apa-apa ditambah.';

  @override
  String csvOverLimitTitle(int count) {
    return '$count lagi item memerlukan Premium';
  }

  @override
  String get csvOverLimitBody =>
      'Pelan Percuma memuatkan 25 item. Naik taraf untuk menambah yang selebihnya.';

  @override
  String get csvViewErrors => 'Lihat baris ralat';

  @override
  String get csvErrorsTitle => 'Baris dengan ralat';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'Baris $row: $reasons';
  }

  @override
  String get csvShareErrors => 'Kongsi';

  @override
  String get csvDone => 'Selesai';

  @override
  String get csvRowDateInvalid => 'Tarikh tidak sah';

  @override
  String get csvRowPriceUnreadable => 'Harga tidak dapat dibaca';

  @override
  String get csvRowMonthsUnreadable => 'Bulan waranti tidak dapat dibaca';

  @override
  String get csvRowCategoryTooLong => 'Nama kategori terlalu panjang';

  @override
  String get csvRowRoomTooLong => 'Nama bilik terlalu panjang';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => 'Nama';

  @override
  String get csvFieldCategory => 'Kategori';

  @override
  String get csvFieldRoom => 'Bilik';

  @override
  String get csvFieldBrand => 'Jenama';

  @override
  String get csvFieldModel => 'Model';

  @override
  String get csvFieldSerial => 'Nombor siri';

  @override
  String get csvFieldBarcode => 'Kod bar';

  @override
  String get csvFieldPurchaseDate => 'Tarikh pembelian';

  @override
  String get csvFieldPrice => 'Harga';

  @override
  String get csvFieldCurrency => 'Mata wang';

  @override
  String get csvFieldRetailer => 'Peruncit';

  @override
  String get csvFieldInvoiceNo => 'Nombor invois';

  @override
  String get csvFieldWarrantyMonths => 'Bulan waranti';

  @override
  String get csvFieldWarrantyEnd => 'Waranti tamat';

  @override
  String get csvFieldStatus => 'Status';

  @override
  String get csvFieldNotes => 'Nota';

  @override
  String get csvExportDelimiter => 'Pemisah';

  @override
  String get csvDelimComma => 'Koma ( , )';

  @override
  String get csvDelimSemicolon => 'Koma bertitik ( ; )';

  @override
  String get csvExportHint =>
      'Gunakan koma bertitik jika hamparan anda membuka semuanya dalam satu lajur.';

  @override
  String get csvExportAction => 'Eksport';

  @override
  String get csvExportFailed => 'Fail tidak dapat dieksport.';

  @override
  String get settingsVersionTitle => 'Versi';

  @override
  String get diagnosticsTitle => 'Diagnostik';

  @override
  String get diagnosticsScheduled => 'Peringatan berjadual';

  @override
  String get diagnosticsSchedulerError => 'Ralat penjadual terakhir';

  @override
  String get diagnosticsAppError => 'Ralat aplikasi terakhir';

  @override
  String get diagnosticsNone => 'Tiada';

  @override
  String get diagnosticsDataSize => 'Saiz data';

  @override
  String get galleryTitle => 'Galeri reka bentuk';

  @override
  String get galleryItemFridge => 'Peti sejuk';

  @override
  String get galleryItemWasher => 'Mesin basuh';

  @override
  String get galleryItemMicrowave => 'Ketuhar gelombang mikro';

  @override
  String get galleryItemFan => 'Kipas berdiri';

  @override
  String get galleryRoom => 'Dapur';

  @override
  String get galleryPaywallTitle => 'Had 25 item';

  @override
  String get galleryPaywallBody =>
      'Naik taraf untuk menambah sebanyak yang anda mahu.';

  @override
  String get galleryButtonSave => 'Simpan';

  @override
  String get galleryButtonTonal => 'Tonal';

  @override
  String get galleryButtonCancel => 'Batal';

  @override
  String get galleryButtonText => 'Teks';

  @override
  String get galleryEmptyTitle => 'Belum ada item';

  @override
  String get galleryEmptyBody =>
      'Tambah item pertama anda untuk menjejak waranti.';

  @override
  String get galleryEmptyAction => 'Tambah item';

  @override
  String get settingsSupportSection => 'Sokongan';

  @override
  String get feedbackTitle => 'Hantar maklum balas';

  @override
  String get feedbackSubtitle => 'E-mel kami bersama butiran peranti anda';

  @override
  String get feedbackPreviewTitle => 'Pratonton e-mel anda';

  @override
  String get feedbackPreviewNote =>
      'E-mel anda hanya akan merangkumi maklumat ini. Item anda tidak pernah disertakan.';

  @override
  String feedbackDevice(String value) {
    return 'Peranti: $value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android: $value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'Versi aplikasi: $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'Bahasa: $value';
  }

  @override
  String get feedbackSend => 'Hantar';

  @override
  String get feedbackSubject => 'Maklum balas Smart Warranty';

  @override
  String feedbackNoMail(String email) {
    return 'Tiada aplikasi e-mel ditemui. Alamat disalin: $email';
  }

  @override
  String get rateTitle => 'Nilaikan aplikasi';

  @override
  String get shareTitle => 'Beritahu rakan';

  @override
  String shareText(String url) {
    return 'Saya menyimpan waranti saya dalam Smart Warranty. Ia peribadi dan berfungsi tanpa talian: $url';
  }

  @override
  String get settingsLegalSection => 'Perundangan';

  @override
  String get privacyPolicyTitle => 'Dasar privasi';

  @override
  String get termsTitle => 'Syarat perkhidmatan';

  @override
  String get licensesTitle => 'Lesen sumber terbuka';

  @override
  String get settingsDangerSection => 'Zon bahaya';

  @override
  String get wipeTitle => 'Padam semua data';

  @override
  String get wipeSubtitle =>
      'Hapuskan setiap item, fail dan tetapan pada peranti ini';

  @override
  String get wipeDialogTitle => 'Padam semua data?';

  @override
  String get wipeDialogBody =>
      'Setiap item, foto, dokumen, peringatan dan tetapan pada peranti ini akan dihapuskan dan tidak boleh dipulihkan. Fail sandaran (.swbackup) dan CSV yang telah anda eksport kekal di tempat anda menyimpannya. Pelan Premium anda milik akaun Google Play anda dan tidak terjejas.';

  @override
  String get wipeConfirmWord => 'PADAM';

  @override
  String wipeTypePrompt(String word) {
    return 'Taip $word untuk mengesahkan';
  }

  @override
  String get wipeConfirmButton => 'Padam segala-galanya';

  @override
  String get wipeRunning => 'Memadam…';

  @override
  String get wipeFailed =>
      'Tidak dapat menghapuskan segala-galanya. Cuba lagi.';

  @override
  String get wipeRetry => 'Cuba lagi';

  @override
  String get actionRetry => 'Cuba lagi';

  @override
  String get actionGoBack => 'Kembali';

  @override
  String get unreadableTitle => 'Kunci penyulitan hilang';

  @override
  String get unreadableBody =>
      'Nombor siri, nombor invois, nota dan lampiran tidak lagi boleh dibaca. Selebihnya boleh dikekalkan.';

  @override
  String get unreadableAction => 'Tetapkan semula kunci';

  @override
  String get keyResetDialogTitle => 'Tetapkan semula kunci penyulitan?';

  @override
  String get keyResetDialogLost =>
      'Akan dibuang: nombor siri, nombor invois, nota, lampiran dan draf.';

  @override
  String get keyResetDialogKept =>
      'Dikekalkan: nama, jenama, model, tarikh pembelian, harga, tarikh waranti, peringatan, kategori dan bilik.';

  @override
  String get keyResetFailed =>
      'Kunci tidak dapat ditetapkan semula. Cuba lagi.';

  @override
  String get keyResetBannerTitle => 'Kunci penyulitan telah ditetapkan semula';

  @override
  String get keyResetBannerBody =>
      'Jika anda mempunyai sandaran, pulihkannya untuk mendapatkan semula nombor siri, nota dan lampiran.';

  @override
  String restoreDoneRepaired(int count) {
    return '$count item mendapat semula nombor siri, nota dan failnya';
  }

  @override
  String get dbUnavailableTitle => 'Data anda tidak dapat dibuka';

  @override
  String get dbUnavailableBody =>
      'Data anda masih ada dalam telefon ini, tetapi apl tidak dapat membukanya. Mulakan semula apl untuk mencuba lagi.';

  @override
  String get dbUnavailableAction => 'Mulakan semula apl';

  @override
  String get keystoreStuckBody =>
      'Apl masih tidak dapat membaca kunci penyulitannya. Mulakan semula telefon anda dan cuba lagi. Jika itu tidak membantu, anda boleh menetapkan semula kunci: nombor siri, nota dan lampiran akan dibuang, semua yang lain disimpan.';

  @override
  String get dbMigrationFailedBody =>
      'Kemas kini ini tidak dapat membuka data anda. Data anda masih selamat dalam telefon ini. Kemas kini apl sekali lagi apabila pembetulan tersedia.';

  @override
  String dbCorruptBody(String date) {
    return 'Fail data anda rosak. Salinan dari $date, dibuat sebelum kemas kini terakhir, masih ada dalam telefon ini.';
  }

  @override
  String get dbSnapshotRestoreAction => 'Pulihkan salinan terdahulu';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return 'Pulihkan salinan dari $date?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return 'Item dan fail yang ditambah selepas $date akan hilang. Apl akan dimulakan semula selepas itu.';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'Pulihkan dan mulakan semula';

  @override
  String get dbCorruptNoCopyBody =>
      'Fail data anda rosak dan tidak dapat dibuka. Fail itu kekal di telefon ini. Jika anda mempunyai fail sandaran, anda boleh memulihkan daripadanya.';

  @override
  String get dbBackupRestoreAction => 'Pulihkan daripada sandaran';

  @override
  String get dbBackupRestoreTitle => 'Pulihkan daripada sandaran?';

  @override
  String get dbBackupRestoreBody =>
      'Data yang rosak diketepikan, bukan dipadam. Aplikasi dimulakan semula dengan data kosong dan membuka Pulihkan, yang hanya mengembalikan kandungan sandaran anda. Sediakan fail .swbackup dan kata laluannya. Tetapan seperti bahasa, paparan dan kunci aplikasi perlu ditetapkan semula. Jika anda keluar dari Pulihkan, anda bermula dengan data kosong.';

  @override
  String get dbBackupRestoreConfirm => 'Teruskan dan mulakan semula';

  @override
  String get settingsLanguageTitle => 'Bahasa';

  @override
  String get settingsLanguageSystem => 'Lalai sistem';

  @override
  String get supportTitle => 'Sokongan jenama';

  @override
  String get supportCall => 'Hubungi untuk waranti';

  @override
  String supportCallNumber(String phone) {
    return 'Hubungi $phone';
  }

  @override
  String get supportWebsite => 'Laman web';

  @override
  String get supportEmailAction => 'Hantar e-mel';

  @override
  String supportVerifiedOn(String date) {
    return 'Disahkan pada $date';
  }

  @override
  String supportSource(String date) {
    return 'Direktori sokongan Smart Warranty, dikemas kini $date';
  }

  @override
  String get supportStale =>
      'Tidak dapat versi lebih baharu. Memaparkan data yang disimpan.';

  @override
  String get supportNeedsBrand => 'Item ini belum ada jenama.';

  @override
  String supportNoBrand(String brand) {
    return 'Belum ada maklumat sokongan untuk $brand.';
  }

  @override
  String get supportNotPublished =>
      'Belum ada direktori sokongan untuk negara ini.';

  @override
  String get supportOffline =>
      'Direktori sokongan tidak dapat dimuatkan. Semak sambungan dan cuba lagi.';

  @override
  String get supportCountry => 'Negara';

  @override
  String get supportCountryNeeded =>
      'Pilih negara anda untuk melihat sokongan jenama.';

  @override
  String supportCountryChange(String country) {
    return '$country · Tukar';
  }

  @override
  String get supportEditBrand => 'Sunting jenama';

  @override
  String get supportCountrySearch => 'Cari negara';

  @override
  String get supportChooseCountry => 'Pilih negara';

  @override
  String get restoreStepFile => 'Fail';

  @override
  String get restoreStepReview => 'Semak';

  @override
  String get restorePreviewNew => 'Item baharu';

  @override
  String get restorePreviewExisting => 'Sudah ada';

  @override
  String get restorePreviewMissing => 'Fail hilang atau rosak';

  @override
  String get restorePreviewKept => 'Dikekalkan';

  @override
  String get restorePreviewUpdated => 'Dikemas kini jika sandaran lebih baharu';

  @override
  String get csvResultToAdd => 'Akan ditambah';

  @override
  String get csvDiscardTitle => 'Buang data yang belum disimpan?';

  @override
  String get csvResultAdded => 'Ditambah';

  @override
  String get csvResultDuplicates => 'Pendua';

  @override
  String get csvResultErrors => 'Ralat';

  @override
  String get csvExporting => 'Mengeksport…';

  @override
  String get paywallLoading => 'Memuatkan pelan…';

  @override
  String get lockTimeoutNeedsLock =>
      'Hidupkan kunci aplikasi untuk menetapkan masa ini';

  @override
  String get reportsEmptyTitle => 'Belum ada data laporan';

  @override
  String get reportsEmptyBody =>
      'Tambah item dan harganya untuk melihat jumlah nilai dan bila waranti tamat.';

  @override
  String get csvPickHint =>
      'Lajur nama diperlukan. Anda akan melihat pratonton sebelum apa-apa disimpan.';

  @override
  String get wizardStepBasic => 'Asas';

  @override
  String get wizardNext => 'Seterusnya';

  @override
  String get wizardBasicHint => 'Nama dan waranti sudah cukup untuk menyimpan.';

  @override
  String get wizardAttachHint => 'Foto resit memudahkan tuntutan waranti.';

  @override
  String get wizardOptionalHint => 'Pilihan. Anda boleh mengisinya kemudian.';

  @override
  String get detailSectionEmpty => 'Belum ada maklumat';

  @override
  String get detailSectionAdd => 'Tambah';

  @override
  String get codeOpenExisting => 'Buka barang sedia ada';

  @override
  String get codeKeepCode => 'Tetap guna kod ini';

  @override
  String get noWarrantyTitle => 'Tiada tempoh waranti lagi';

  @override
  String get noWarrantyBody =>
      'Aplikasi tidak akan mengingatkan anda tentang barang ini.';

  @override
  String get noWarrantySave => 'Simpan juga';

  @override
  String get fieldResponsible => 'Orang bertanggungjawab';

  @override
  String get noResponsible => 'Belum ditetapkan';

  @override
  String get householdTitle => 'Ahli isi rumah';

  @override
  String get householdLocalNote =>
      'Disimpan pada telefon ini sahaja, tidak disegerakkan.';

  @override
  String get householdEmpty => 'Belum ada ahli';

  @override
  String get householdEmptyBody =>
      'Tambah ahli isi rumah supaya anda boleh nyatakan siapa menjaga setiap item.';

  @override
  String get householdAdd => 'Tambah ahli';

  @override
  String get newMemberTitle => 'Ahli baharu';

  @override
  String get editMemberTitle => 'Edit ahli';

  @override
  String get memberRoleLabel => 'Peranan (pilihan)';

  @override
  String get errRoleTooLong => 'Peranan mestilah 40 aksara atau kurang';

  @override
  String get csvRowMemberTooLong =>
      'Nama orang bertanggungjawab terlalu panjang';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count barang tidak lagi mempunyai orang bertanggungjawab.',
      zero: 'Tiada barang yang terjejas.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'Tambah waranti lanjutan';

  @override
  String get coverageAddReturn => 'Tambah tempoh pemulangan';

  @override
  String get coverageKindExtended => 'Waranti lanjutan';

  @override
  String get coverageKindReturn => 'Tempoh pemulangan';

  @override
  String get coverageNameLabel => 'Nama (pilihan)';

  @override
  String get coverageStartLabel => 'Tarikh mula';

  @override
  String get coverageEndLabel => 'Tarikh tamat';

  @override
  String get coverageReturnEndLabel => 'Pulangkan sebelum';

  @override
  String get coverageProviderLabel => 'Penyedia (pilihan)';

  @override
  String get coverageCostLabel => 'Kos (pilihan)';

  @override
  String coverageDaysChip(int count) {
    return '$count hari';
  }

  @override
  String coverageMonthsChip(int count) {
    return '$count bulan';
  }

  @override
  String coverageUntil(String date) {
    return 'Sehingga $date';
  }

  @override
  String get coverageStateActive => 'Aktif';

  @override
  String get coverageStateEnded => 'Tamat';

  @override
  String get coverageStateUpcoming => 'Belum bermula';

  @override
  String get errCoverageEndRequired => 'Pilih tarikh tamat';

  @override
  String get errCoverageEndBeforeStart =>
      'Tarikh tamat lebih awal daripada tarikh mula';

  @override
  String errTooManyCoverages(int max) {
    return 'Maksimum $max perlindungan bagi setiap barang';
  }

  @override
  String get errReturnWindowDuplicate =>
      'Barang ini sudah ada tempoh pemulangan';

  @override
  String get detailSectionCoverage => 'Perlindungan lain';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari lagi untuk pemulangan',
      zero: 'Hari terakhir untuk pemulangan',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item boleh dipulangkan sehingga $date.';
  }

  @override
  String get notifHiddenReturnBody =>
      'Satu tempoh pemulangan hampir tamat. Buka aplikasi untuk melihat.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'Fail yang dikongsi';

  @override
  String sharedCount(int count) {
    return 'Bilangan fail: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'Fail yang ditinggalkan: $count.';
  }

  @override
  String get sharedLimits =>
      'Maksimum 10 imej atau PDF setiap kali, 25 MB setiap satu.';

  @override
  String get sharedCreate => 'Cipta item baharu';

  @override
  String get sharedAttach => 'Lampirkan pada item sedia ada';

  @override
  String get sharedPickItem => 'Pilih item';

  @override
  String get sharedAttachAction => 'Lampirkan';

  @override
  String get sharedWaiting =>
      'Fail yang dikongsi sedang menunggu dan akan dipaparkan selepas anda selesai di sini.';

  @override
  String sharedAttached(String name, int count) {
    return 'Fail yang dilampirkan pada $name: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'Fail yang dilampirkan: $saved daripada $total';
  }

  @override
  String get sweepTitle => 'Tambah mengikut bilik';

  @override
  String get sweepHint =>
      'Kelilingi rumah dan ambil gambar item satu demi satu';

  @override
  String get sweepPickRoom => 'Anda berada di bilik mana?';

  @override
  String get sweepNext => 'Item seterusnya';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count item ditambah',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count item belum ada waranti. Tambahkannya untuk diingatkan sebelum tamat tempoh.',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => 'Ke Utama';

  @override
  String get sweepAnotherRoom => 'Tambah bilik lain';

  @override
  String get sameReceiptTitle => 'Tambah item daripada resit ini';

  @override
  String sameReceiptPriceOf(String name) {
    return 'Harga $name';
  }

  @override
  String get sameReceiptPriceHint =>
      'Ini mungkin jumlah resit. Tukar kepada harga item ini sahaja.';

  @override
  String get scanLabelAction => 'Imbas label peranti';

  @override
  String get readAgainAction => 'Baca semula';

  @override
  String get readSheetTitle => 'Butiran ditemui';

  @override
  String get readCheckHint =>
      'Bandingkan setiap kod dengan yang asal: 0 dan O, 1 dan I mudah tertukar.';

  @override
  String readCurrentValue(String value) {
    return 'Disimpan: $value';
  }

  @override
  String get readReceiptTotal => 'Jumlah resit';

  @override
  String get readApply => 'Guna';

  @override
  String get readNothing =>
      'Tiada butiran dapat dibaca. Foto yang jelas dan dekat memberi hasil terbaik.';

  @override
  String get readNothingNew => 'Tiada yang baharu: butiran ini sudah disimpan.';

  @override
  String get missingLabel => 'Belum ada';

  @override
  String get missingWarranty => 'Tiada waranti';

  @override
  String get missingReceipt => 'Tiada resit';

  @override
  String get missingPhoto => 'Tiada foto';

  @override
  String get missingSerial => 'Tiada nombor siri';

  @override
  String healthScore(int percent) {
    return 'Rekod $percent% lengkap';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count item tiada waranti',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count item tiada resit',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count item tiada foto',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => 'Ringkasan bulanan anda';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waranti tamat dalam $days hari akan datang',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count item dengan rekod tidak lengkap',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => 'Lebih 30 hari tanpa sandaran';

  @override
  String get setDigest => 'Ringkasan bulanan';

  @override
  String get setDigestHint =>
      'Pada 1 hari bulan, dilangkau jika tiada apa-apa untuk dilaporkan';

  @override
  String get checkupTitle => 'Semak sebelum waranti tamat';

  @override
  String get checkupOk => 'Baik';

  @override
  String get checkupProblem => 'Ada masalah';

  @override
  String get checkupAllGood => 'Semua baik';

  @override
  String get checkupHint => 'Jawab semua perkara untuk selesai.';

  @override
  String get checkupClaim => 'Tuntut waranti';

  @override
  String get checkupContactSeller =>
      'Hubungi kedai tempat anda membelinya dan bawa dokumen pembelian yang masih ada.';

  @override
  String get checkupDisclaimer =>
      'Ini cadangan untuk semakan anda sendiri. Ia tidak menggantikan juruteknik atau syarat waranti pengeluar. Jangan buka peranti.';

  @override
  String get checkupAllGoodSnack => 'Semuanya kelihatan baik';

  @override
  String get notifActionCheck => 'Semak';

  @override
  String get checkScreen => 'Skrin tiada piksel mati, garisan atau tompok';

  @override
  String get checkTvSpeakers => 'Pembesar suara jelas, tidak berdesir';

  @override
  String get checkTvPorts => 'Port HDMI dan USB mengesan peranti';

  @override
  String get checkTvWifi => 'Wi-Fi kekal bersambung';

  @override
  String get checkTvRemote => 'Alat kawalan jauh dan butang berfungsi';

  @override
  String get checkTouch => 'Skrin sentuh bertindak balas di setiap sudut';

  @override
  String get checkBattery => 'Bateri tidak cepat habis atau kembung';

  @override
  String get checkCharging => 'Pengecasan stabil';

  @override
  String get checkSoundAndCamera =>
      'Pembesar suara, mikrofon dan kamera berfungsi';

  @override
  String get checkKeyboard => 'Papan kekunci dan pad sentuh berfungsi';

  @override
  String get checkLaptopPorts => 'Pengecasan dan semua port berfungsi';

  @override
  String get checkLaptopHeat => 'Kipas senyap dan tidak terlalu panas';

  @override
  String get checkCooling => 'Cepat sejuk dan sekata';

  @override
  String get checkDripping => 'Unit dalaman tidak menitiskan air';

  @override
  String get checkNoise => 'Tiada bunyi atau getaran luar biasa';

  @override
  String get checkSmell => 'Tiada bau luar biasa';

  @override
  String get checkAcRemote => 'Alat kawalan jauh dan semua mod berfungsi';

  @override
  String get checkWashCycle => 'Membasuh, membilas dan memutar hingga selesai';

  @override
  String get checkWaterLeak => 'Tiada kebocoran air';

  @override
  String get checkDoorSeal => 'Pintu dan getahnya tertutup rapat';

  @override
  String get checkControls => 'Butang dan panel kawalan berfungsi';

  @override
  String get checkFridgeCold => 'Peti sejuk dan penyejuk beku cukup sejuk';

  @override
  String get checkFrost => 'Tiada pengumpulan air atau fros yang luar biasa';

  @override
  String get checkLightAndPanel => 'Lampu dan panel kawalan berfungsi';

  @override
  String get checkLikeNew => 'Berfungsi sebaik ketika masih baharu';

  @override
  String get checkDamage => 'Tiada yang retak, longgar atau bengkok';

  @override
  String get checkMovingParts =>
      'Butang, kunci dan bahagian bergerak berfungsi';

  @override
  String get checkUnusualSigns => 'Tiada bunyi, bau atau haba luar biasa';

  @override
  String get checkAccessories => 'Aksesori yang disertakan masih berfungsi';

  @override
  String get claimTitle => 'Ada yang rosak?';

  @override
  String claimRow(String status) {
    return 'Tuntutan waranti: $status';
  }

  @override
  String get claimStatusDraft => 'Belum dihantar';

  @override
  String get claimStatusSubmitted => 'Dihantar';

  @override
  String get claimStatusResolved => 'Selesai';

  @override
  String get claimStatusRejected => 'Ditolak';

  @override
  String get claimCoverTitle => 'Masih dalam waranti?';

  @override
  String get claimCoverOwn => 'Dilindungi waranti item ini';

  @override
  String claimReturnOpen(String date) {
    return 'Masih boleh dipulangkan hingga $date';
  }

  @override
  String get claimPapersTitle => 'Dokumen';

  @override
  String get claimPaperHave => 'Ada';

  @override
  String get claimPaperMissing => 'Tiada';

  @override
  String get claimContactTitle => 'Hubungi';

  @override
  String claimContactSeller(String retailer) {
    return 'Dibeli di $retailer';
  }

  @override
  String get claimFaultTitle => 'Apa yang rosak';

  @override
  String get claimFaultHint => 'Terangkan kerosakan dan bila ia berlaku';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'Foto kerosakan ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'Tambah foto';

  @override
  String get kindFaultPhoto => 'Foto kerosakan';

  @override
  String get claimRecordTitle => 'Rekod tuntutan';

  @override
  String get claimFieldStatus => 'Status';

  @override
  String get claimFieldDate => 'Tarikh dihantar';

  @override
  String get claimFieldReference => 'Nombor tiket';

  @override
  String get claimFollowUp => 'Ingatkan saya untuk susulan';

  @override
  String get claimFollowUpDate => 'Tarikh peringatan';

  @override
  String get claimFollowUpTitle => 'Susuli tuntutan waranti';

  @override
  String get claimMarkSent => 'Tandakan sebagai dihantar';

  @override
  String get claimSaved => 'Disimpan';

  @override
  String get claimClosedSnack => 'Tuntutan ditutup';

  @override
  String get claimDelete => 'Padam tuntutan';

  @override
  String get claimDeleteConfirm => 'Padam tuntutan ini dan foto kerosakannya?';

  @override
  String claimCheckFailed(String text) {
    return 'Bermasalah: $text';
  }

  @override
  String get claimPackTitle => 'Fail tuntutan waranti';

  @override
  String get claimPackAction => 'Eksport fail';

  @override
  String get claimPackMainWarranty => 'Waranti utama';

  @override
  String get claimPackWarning =>
      'Fail ini mengandungi nombor siri, resit dan foto kerosakan anda. Kongsikan hanya dengan pengeluar atau kedai.';

  @override
  String get claimPackSave => 'Simpan ke peranti';

  @override
  String get claimLookup => 'Semak waranti di laman pengeluar';

  @override
  String get claimLookupHint => 'Nombor siri anda disalin untuk anda';

  @override
  String get serviceTitle => 'Sejarah servis';

  @override
  String serviceRow(int count) {
    return 'Sejarah servis ($count)';
  }

  @override
  String get serviceEmptyTitle => 'Belum ada pembaikan';

  @override
  String get serviceEmptyBody =>
      'Rekodkan pembaikan untuk menyimpan tarikh, kos dan bilnya bersama item ini.';

  @override
  String get repairTitle => 'Pembaikan';

  @override
  String get repairAdd => 'Tambah pembaikan';

  @override
  String get repairFieldDate => 'Tarikh pembaikan';

  @override
  String get repairFieldDescription => 'Apa yang dilakukan';

  @override
  String get repairDescriptionHint => 'Contohnya: papan kuasa diganti';

  @override
  String get repairErrDescription => 'Terangkan apa yang dilakukan';

  @override
  String get repairMoreDetails => 'Tambah butiran';

  @override
  String get repairFieldProvider => 'Dibaiki oleh';

  @override
  String get repairFieldCost => 'Kos';

  @override
  String get repairFieldWarrantyEnd => 'Waranti pembaikan hingga';

  @override
  String get repairErrWarrantyEnd => 'Tidak boleh sebelum tarikh pembaikan';

  @override
  String repairWarrantyUntil(String date) {
    return 'Waranti pembaikan hingga $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count daripada $max';
  }

  @override
  String get repairAddBill => 'Tambah bil';

  @override
  String get repairSaved => 'Pembaikan disimpan';

  @override
  String get repairDelete => 'Padam pembaikan';

  @override
  String get repairDeleteConfirm => 'Padam pembaikan ini dan bilnya?';

  @override
  String get claimRecordRepairTitle => 'Rekodkan pembaikan?';

  @override
  String get claimRecordRepairBody =>
      'Simpan tarikh, kos dan bil pembaikan ini bersama item.';

  @override
  String get claimRecordRepairSkip => 'Bukan sekarang';

  @override
  String get notifRepairTitle => 'Waranti pembaikan hampir tamat';

  @override
  String get notifRepairTitleToday => 'Waranti pembaikan tamat hari ini';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: pembaikan dilindungi hingga $date.';
  }

  @override
  String get repairRemindPro => 'Dapatkan peringatan dengan Premium';

  @override
  String get benefitMaintenance => 'Pelan penyelenggaraan tanpa had';

  @override
  String get maintTitle => 'Penyelenggaraan';

  @override
  String maintRow(int count) {
    return 'Penyelenggaraan ($count)';
  }

  @override
  String get maintSuggestRow => 'Lihat keperluan berkala item ini';

  @override
  String get maintSuggestHint => 'Cadangan – anda boleh ubah';

  @override
  String get maintAdd => 'Tambah';

  @override
  String get maintAddOwn => 'Tambah tugas lain';

  @override
  String maintAdded(String title) {
    return '$title ditambah';
  }

  @override
  String get maintEmptyTitle => 'Tiada penyelenggaraan dirancang';

  @override
  String get maintEmptyBody =>
      'Tambah tugas berulang, seperti pembersihan atau pemeriksaan.';

  @override
  String get maintRecordDate => 'Tarikh dilakukan';

  @override
  String get maintRecordPlace => 'Dilakukan oleh';

  @override
  String get maintRecordDelete => 'Padam rekod penyelenggaraan';

  @override
  String get maintRecordDeleteConfirm =>
      'Padam rekod penyelenggaraan ini? Pelan akan kekal.';

  @override
  String get taskAcFilter => 'Bersihkan penapis udara';

  @override
  String get taskAcService => 'Servis penuh penyaman udara';

  @override
  String get taskWaterFilter => 'Tukar penapis air';

  @override
  String get taskWaterTank => 'Bersihkan tangki air';

  @override
  String get taskWasherDrum => 'Bersihkan dram';

  @override
  String get taskWasherFilter => 'Bersihkan penapis saliran';

  @override
  String get taskFridgeSeal => 'Bersihkan getah pintu';

  @override
  String get taskFridgeCoil => 'Bersihkan gegelung kondenser';

  @override
  String get taskTyres => 'Periksa tayar';

  @override
  String get taskVehicleService => 'Servis berkala kenderaan';

  @override
  String get taskLaptopVents => 'Bersihkan lubang pengudaraan';

  @override
  String get calendarAdd => 'Tambah ke kalendar';

  @override
  String calendarEventTitle(String item) {
    return '$item: waranti tamat';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle => 'Sandaran automatik tidak berfungsi';

  @override
  String get notifAutoBackupBodyAction =>
      'Buka aplikasi untuk memilih semula folder sandaran atau memasukkan kata laluan sandaran.';

  @override
  String get notifAutoBackupBodyWaiting =>
      'Tiada sandaran dapat disimpan selama 3 hari. Buka aplikasi untuk menyemak folder sandaran.';

  @override
  String get benefitAutoBackup => 'Sandaran automatik, beberapa versi disimpan';

  @override
  String get autoBackupTitle => 'Sandaran automatik';

  @override
  String get autoBackupRowOff =>
      'Menyimpan sandaran sendiri ke folder pilihan anda';

  @override
  String get autoBackupRowPaused => 'Dijeda';

  @override
  String get autoBackupRowNotWorking => 'Tidak berfungsi';

  @override
  String get autoBackupIntro =>
      'Smart Warranty menyimpan sandaran yang disulitkan ke folder pilihan anda, setiap hari atau setiap minggu, apabila data anda berubah. Tanpa kata laluan anda, tiada sesiapa boleh membuka fail tersebut.';

  @override
  String get autoBackupPausedTitle =>
      'Dijeda selepas kunci penyulitan ditetapkan semula';

  @override
  String get autoBackupPausedBody =>
      'Sandaran yang sudah ada dalam folder masih menyimpan foto dan resit anda. Pulihkan salah satu dahulu jika anda memerlukannya: sandaran baharu akan menggantikan yang lama.';

  @override
  String get autoBackupResume => 'Teruskan sandaran';

  @override
  String get autoBackupNoPremiumTitle => 'Dijeda kerana Premium telah tamat';

  @override
  String get autoBackupNoPremiumBody =>
      'Folder, kata laluan dan sandaran yang disimpan dikekalkan. Sandaran automatik bermula semula apabila anda memperbaharui Premium.';

  @override
  String get autoBackupFolderLostTitle => 'Folder sandaran tidak dapat dicapai';

  @override
  String get autoBackupFolderLostBody =>
      'Aplikasi tidak lagi mempunyai akses ke folder, atau folder telah dialih keluar. Pilih folder sekali lagi. Kata laluan anda kekal sama.';

  @override
  String get autoBackupKeyLostTitle => 'Tetapkan semula kata laluan sandaran';

  @override
  String get autoBackupKeyLostBody =>
      'Telefon ini tidak lagi menyimpan kunci sandaran automatik anda. Tetapkan kata laluan sekali lagi untuk meneruskan.';

  @override
  String get autoBackupFailingBody =>
      'Sudah beberapa hari tiada sandaran dapat disimpan. Semak sama ada folder masih wujud dan mempunyai ruang kosong, kemudian sandarkan sekarang.';

  @override
  String get autoBackupRetrying =>
      'Sandaran terakhir tidak dapat disimpan. Aplikasi akan mencuba lagi dengan sendirinya.';

  @override
  String get autoBackupOnDeviceTitle =>
      'Sandaran berada pada telefon ini sendiri';

  @override
  String get autoBackupOnDeviceBody =>
      'Jika telefon hilang atau rosak, sandaran turut hilang. Pilih folder pada kad memori, atau folder yang diselaraskan oleh aplikasi lain ke awan, atau sekali-sekala simpan sandaran di tempat lain.';

  @override
  String autoBackupVersions(int count) {
    return '$count sandaran dalam folder';
  }

  @override
  String get autoBackupNow => 'Sandarkan sekarang';

  @override
  String get autoBackupRunning => 'Sedang menyandarkan…';

  @override
  String get autoBackupSaved => 'Sandaran disimpan';

  @override
  String get autoBackupUpToDate => 'Sudah yang terkini';

  @override
  String get autoBackupBusy =>
      'Sandaran atau pemulihan lain sedang berjalan. Cuba lagi sebentar lagi.';

  @override
  String get autoBackupFailed => 'Sandaran tidak dapat disimpan';

  @override
  String get autoBackupOptions => 'Jadual dan kandungan';

  @override
  String get autoBackupFrequency => 'Kekerapan';

  @override
  String get autoBackupDaily => 'Setiap hari';

  @override
  String get autoBackupWeekly => 'Setiap minggu';

  @override
  String get autoBackupKeep => 'Bilangan sandaran disimpan';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'Kira-kira $size setiap sandaran × $count';
  }

  @override
  String get autoBackupFolderSection => 'Folder dan kata laluan';

  @override
  String get autoBackupFolder => 'Folder';

  @override
  String get autoBackupChangeFolderTitle => 'Tukar folder?';

  @override
  String get autoBackupChangeFolderBody =>
      'Sandaran dalam folder semasa kekal di situ. Aplikasi menyimpan sandaran penuh ke folder baharu.';

  @override
  String get autoBackupChooseFolder => 'Pilih folder';

  @override
  String get autoBackupCheckPassword => 'Semak kata laluan';

  @override
  String get autoBackupCheckRight => 'Kata laluan betul';

  @override
  String get autoBackupCheckWrong => 'Ini bukan kata laluan sandaran';

  @override
  String get autoBackupChangePassword => 'Tukar kata laluan';

  @override
  String get autoBackupChangePasswordNote =>
      'Kata laluan baharu digunakan untuk sandaran yang dibuat mulai sekarang. Sandaran yang sudah ada dalam folder masih dibuka dengan kata laluan lama.';

  @override
  String get autoBackupPasswordChanged => 'Kata laluan ditukar';

  @override
  String get autoBackupOffTitle => 'Matikan sandaran automatik?';

  @override
  String get autoBackupOffBody =>
      'Sandaran yang disimpan kekal dalam folder. Untuk menghidupkannya semula, anda perlu menetapkan kata laluan dan memilih folder sekali lagi.';

  @override
  String get autoBackupOffConfirm => 'Matikan';

  @override
  String get autoBackupFolderHeading => 'Pilih tempat sandaran disimpan';

  @override
  String get autoBackupFolderHintOwn =>
      'Cipta atau pilih folder tersendiri, contohnya Documents/SmartWarranty.';

  @override
  String get autoBackupFolderHintSafe =>
      'Supaya selamat jika telefon hilang, pilih folder pada kad memori, atau folder yang diselaraskan oleh aplikasi lain ke awan.';

  @override
  String get backupBannerBodyOnDevice =>
      'Sandaran automatik disimpan pada telefon ini. Simpan satu lagi sandaran di tempat lain.';

  @override
  String get autoBackupNoticeBody =>
      'Tiada sandaran baharu disimpan sehingga anda menyemaknya.';

  @override
  String get autoBackupInvite => 'Hidupkan sandaran automatik';

  @override
  String get diagnosticsAutoBackupError => 'Ralat sandaran automatik';

  @override
  String get ownershipTitle => 'Kos pemilikan';

  @override
  String get ownershipLocked => 'Lihat kos sebenar barang anda dengan Premium';

  @override
  String get ownershipOpen => 'Lihat butiran';

  @override
  String get ownershipSpent => 'Jumlah perbelanjaan';

  @override
  String get ownershipPurchase => 'Pembelian';

  @override
  String ownershipPerYear(String amount) {
    return '$amount setahun';
  }

  @override
  String get ownershipByYear => 'Perbelanjaan mengikut tahun';

  @override
  String get ownershipByCategory => 'Perbelanjaan mengikut kategori';

  @override
  String get ownershipNoDate => 'Tiada tarikh';

  @override
  String ownershipCovered(String percent) {
    return '$percent daripada nilai pembelian masih dalam waranti';
  }

  @override
  String get ownershipItems => 'Item mengikut kos setahun';

  @override
  String get ownershipEstimate => 'Anggaran nilai semasa';

  @override
  String get ownershipEstimateNote =>
      'Anggaran yang menurunkan harga secara sekata sepanjang hayat guna kategorinya. Ini bukan penilaian rasmi.';

  @override
  String ownershipUndated(String items) {
    return '$items tanpa tarikh pembelian tidak dianggarkan';
  }

  @override
  String get ownershipLifetimes => 'Hayat guna item';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tahun',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'Pembaikan telah menelan $percent daripada harga belian. Bandingkan dengan harga yang baharu.';
  }

  @override
  String get benefitOwnership =>
      'Kos pemilikan: pembaikan, penyelenggaraan dan nilai';
}
