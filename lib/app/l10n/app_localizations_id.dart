// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'Beranda';

  @override
  String get homeEmpty => 'Belum ada barang';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get categoriesAndRooms => 'Kategori & ruangan';

  @override
  String get categoriesTab => 'Kategori';

  @override
  String get roomsTab => 'Ruangan';

  @override
  String get unnamedItem => 'Tanpa nama';

  @override
  String get uncategorized => 'Tanpa kategori';

  @override
  String get createNew => 'Buat baru';

  @override
  String get searchHint => 'Cari';

  @override
  String get noResults => 'Tidak ada hasil';

  @override
  String get actionRename => 'Ganti nama';

  @override
  String get actionHide => 'Sembunyikan';

  @override
  String get actionUnhide => 'Tampilkan';

  @override
  String get actionDelete => 'Hapus';

  @override
  String get actionCancel => 'Batal';

  @override
  String get actionSave => 'Simpan';

  @override
  String get hiddenBadge => 'Tersembunyi';

  @override
  String get newCategoryTitle => 'Kategori baru';

  @override
  String get newRoomTitle => 'Ruangan baru';

  @override
  String get renameTitle => 'Ganti nama';

  @override
  String get nameLabel => 'Nama';

  @override
  String get errNameRequired => 'Nama wajib diisi';

  @override
  String get errNameTooLong => 'Nama maksimal 40 karakter';

  @override
  String get errNameDuplicate => 'Nama ini sudah digunakan';

  @override
  String get errGeneric => 'Terjadi kesalahan. Coba lagi.';

  @override
  String deleteTitle(String name) {
    return 'Hapus \"$name\"?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count barang akan dipindahkan ke Tanpa kategori.',
      one: '1 barang akan dipindahkan ke Tanpa kategori.',
      zero: 'Tidak ada barang yang terpengaruh.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'TV';

  @override
  String get catMobile => 'Ponsel';

  @override
  String get catLaptop => 'Komputer';

  @override
  String get catAirConditioner => 'AC';

  @override
  String get catWashingMachine => 'Mesin cuci';

  @override
  String get catRefrigerator => 'Kulkas';

  @override
  String get catWaterPurifier => 'Penjernih air';

  @override
  String get catVehicle => 'Kendaraan';

  @override
  String get catElectrical => 'Listrik / inverter';

  @override
  String get catFurniture => 'Furnitur';

  @override
  String get catTools => 'Perkakas';

  @override
  String get catJewelry => 'Perhiasan';

  @override
  String get catOther => 'Lainnya';

  @override
  String get roomLiving => 'Ruang tamu';

  @override
  String get roomBedroom => 'Kamar tidur';

  @override
  String get roomKitchen => 'Dapur';

  @override
  String get roomBathroom => 'Kamar mandi';

  @override
  String get roomOffice => 'Kantor rumah';

  @override
  String get roomGarage => 'Garasi';

  @override
  String get roomBalcony => 'Balkon';

  @override
  String get itemFormNewTitle => 'Tambah barang';

  @override
  String get itemFormEditTitle => 'Ubah barang';

  @override
  String get closeTooltip => 'Tutup';

  @override
  String get fieldName => 'Nama barang';

  @override
  String get requiredMark => 'wajib';

  @override
  String get fieldCategory => 'Kategori';

  @override
  String get fieldRoom => 'Ruangan';

  @override
  String get sectionPurchase => 'Pembelian';

  @override
  String get fieldPurchaseDate => 'Tanggal pembelian';

  @override
  String get fieldPrice => 'Harga';

  @override
  String get fieldCurrency => 'Mata uang';

  @override
  String get fieldRetailer => 'Penjual';

  @override
  String get sectionWarranty => 'Garansi';

  @override
  String get modeMonths => 'Bulan';

  @override
  String get modeUntil => 'Tanggal berakhir';

  @override
  String get fieldMonths => 'Bulan';

  @override
  String get monthsSuffix => 'bulan';

  @override
  String get fieldExpiryDate => 'Garansi berakhir pada';

  @override
  String warrantyExpires(String date) {
    return 'Berakhir: $date';
  }

  @override
  String get sectionProduct => 'Detail produk';

  @override
  String get fieldBrand => 'Merek';

  @override
  String get fieldModel => 'Model';

  @override
  String get fieldSerial => 'Nomor seri';

  @override
  String get fieldBarcode => 'Barcode';

  @override
  String get fieldInvoiceNo => 'Nomor faktur';

  @override
  String get fieldNotes => 'Catatan';

  @override
  String get clearDate => 'Hapus tanggal';

  @override
  String get errItemNameTooLong => 'Nama maksimal 160 karakter';

  @override
  String get errPurchaseInFuture =>
      'Tanggal pembelian tidak boleh di masa depan';

  @override
  String get errNeedPurchaseDate =>
      'Tanggal pembelian diperlukan untuk menghitung masa berlaku';

  @override
  String get errEndBeforePurchase =>
      'Tanggal berakhir tidak boleh sebelum tanggal pembelian';

  @override
  String get errPriceNegative => 'Harga tidak boleh negatif';

  @override
  String get errPriceInvalid => 'Masukkan jumlah yang valid';

  @override
  String get errMonthsRange => 'Masukkan 0 sampai 600 bulan';

  @override
  String errFieldTooLong(int max) {
    return 'Terlalu panjang (maks. $max karakter)';
  }

  @override
  String get discardTitle => 'Buang perubahan?';

  @override
  String get discardKeepEditing => 'Lanjut mengedit';

  @override
  String get discardConfirm => 'Buang';

  @override
  String get draftFoundTitle => 'Anda punya draf yang belum disimpan';

  @override
  String get draftRestore => 'Pulihkan';

  @override
  String get saveErrNotFound => 'Barang ini sudah tidak ada.';

  @override
  String get saveErrStale =>
      'Barang ini diubah di tempat lain. Kembali dan buka lagi.';

  @override
  String get saveErrCrypto =>
      'Data terenkripsi tidak dapat diamankan atau dibaca.';

  @override
  String get saveErrStorage => 'Ruang penyimpanan tidak cukup.';

  @override
  String get loadErrCrypto =>
      'Data terenkripsi tidak dapat dibaca. Pulihkan dari cadangan.';

  @override
  String get loadErrNotFound => 'Barang tidak ditemukan.';

  @override
  String get navReminders => 'Pengingat';

  @override
  String get navReports => 'Laporan';

  @override
  String get emptyHomeTitle => 'Mulai dari barang termahal Anda';

  @override
  String get emptyHomeBody =>
      'Tambahkan barang pertama Anda dan Smart Warranty akan memantau garansinya serta mengingatkan Anda sebelum berakhir.';

  @override
  String get emptyHomeAction => 'Tambah barang';

  @override
  String get homeGreetingMorning => 'Selamat pagi';

  @override
  String get homeGreetingNoon => 'Selamat siang';

  @override
  String get homeGreetingAfternoon => 'Selamat sore';

  @override
  String get homeGreetingEvening => 'Selamat malam';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'Tambah barang';

  @override
  String get quickAddScanReceipt => 'Pindai struk';

  @override
  String get quickAddScanReceiptHint => 'Mengisi nama, tanggal, dan harga';

  @override
  String get quickAddManual => 'Isi manual';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sisa $count pindaian gratis bulan ini',
      one: 'Sisa 1 pindaian gratis bulan ini',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => 'Tidak ada sisa pindaian gratis bulan ini';

  @override
  String quickAddOcrBadge(int count) {
    return 'Sisa $count';
  }

  @override
  String get quickAddManualHint => 'Cukup ketik nama';

  @override
  String get quickAddPickPhoto => 'Foto';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr =>
      'File akan dilampirkan, tidak dibaca otomatis';

  @override
  String get receiptTip =>
      'Letakkan struk di permukaan gelap dengan cahaya yang cukup';

  @override
  String get cameraPrimerBody =>
      'Izinkan akses kamera untuk memotret struk? Foto tetap ada di perangkat Anda.';

  @override
  String get cameraDeniedBody =>
      'Akses kamera tidak diizinkan. Anda tetap bisa memilih foto yang sudah ada.';

  @override
  String get cameraBlockedBody =>
      'Akses kamera dimatikan. Aktifkan di Pengaturan sistem, atau pilih foto yang sudah ada.';

  @override
  String get cameraAllow => 'Izinkan';

  @override
  String get cameraChoosePhoto => 'Pilih foto';

  @override
  String get openSettings => 'Buka Pengaturan';

  @override
  String get actionClose => 'Tutup';

  @override
  String get fabAddItem => 'Tambah barang';

  @override
  String itemDeleted(String name) {
    return '$name dihapus';
  }

  @override
  String get actionUndo => 'Urungkan';

  @override
  String get actionRestore => 'Pulihkan';

  @override
  String get recentlyDeletedTitle => 'Baru dihapus';

  @override
  String get recentlyDeletedEmpty => 'Tidak ada yang dihapus';

  @override
  String get recentlyDeletedNote =>
      'Barang yang dihapus disimpan selama 30 hari agar bisa dipulihkan.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sisa $count hari',
      one: 'sisa 1 hari',
    );
    return 'Dihapus $date · $_temp0';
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
  String get actionEdit => 'Ubah';

  @override
  String menuActionsFor(String name) {
    return 'Tindakan untuk $name';
  }

  @override
  String get menuActions => 'Tindakan';

  @override
  String get statusActive => 'Dalam garansi';

  @override
  String get statusExpiringSoon => 'Segera berakhir';

  @override
  String get statusExpired => 'Berakhir';

  @override
  String get statusNone => 'Tidak ada info garansi';

  @override
  String get remainingLastDay => 'Hari ini hari terakhir garansi';

  @override
  String get expiredYesterday => 'Berakhir kemarin';

  @override
  String get warrantyNoInfo => 'Belum ada informasi garansi';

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
    return 'Sisa $text';
  }

  @override
  String expiredAgo(String text) {
    return 'Berakhir $text lalu';
  }

  @override
  String get attachStripLabel => 'Lampiran';

  @override
  String get attachAddPhoto => 'Foto';

  @override
  String get attachAddReceipt => 'Struk';

  @override
  String get attachSheetTitle => 'Tambah file';

  @override
  String get attachKindHeading => 'Jenis file';

  @override
  String get kindPhoto => 'Foto';

  @override
  String get kindReceipt => 'Struk';

  @override
  String get kindWarrantyCard => 'Kartu garansi';

  @override
  String get kindManual => 'Buku panduan';

  @override
  String get kindServiceBill => 'Tagihan servis';

  @override
  String get kindOther => 'Lainnya';

  @override
  String get attachSourceCamera => 'Ambil foto';

  @override
  String get attachSourceGallery => 'Pilih foto';

  @override
  String get attachSourcePdf => 'Pilih PDF';

  @override
  String get attachRemove => 'Hapus file';

  @override
  String get attachProcessing => 'Memproses file';

  @override
  String get actionProcessing => 'Memproses';

  @override
  String get attachErrStorageFull =>
      'Penyimpanan penuh. Kosongkan ruang lalu coba lagi.';

  @override
  String get attachErrTooLarge => 'File ini terlalu besar (maksimal 25 MB).';

  @override
  String get attachErrUnsupported =>
      'Hanya file JPEG, PNG, WebP, dan PDF yang didukung.';

  @override
  String get attachErrCorrupt => 'File ini tidak dapat dibaca.';

  @override
  String get attachErrNotFound => 'File tidak ditemukan.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Barang disimpan, tetapi $count file tidak dapat dilampirkan.',
      one: 'Barang disimpan, tetapi 1 file tidak dapat dilampirkan.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'Gandakan';

  @override
  String get actionShareInfo => 'Bagikan info';

  @override
  String savedNamed(String name) {
    return '$name disimpan';
  }

  @override
  String get itemDuplicated => 'Barang digandakan';

  @override
  String get openInvoice => 'Buka struk';

  @override
  String get addWarrantyInfo => 'Tambah garansi';

  @override
  String get detailSectionProduct => 'Produk';

  @override
  String get serialShow => 'Tampilkan';

  @override
  String get serialHide => 'Sembunyikan';

  @override
  String get serialCopy => 'Salin';

  @override
  String get serialCopied => 'Nomor seri disalin';

  @override
  String itemCopyName(String name) {
    return '$name (salinan)';
  }

  @override
  String attachGridTitle(int count) {
    return 'Foto & dokumen ($count)';
  }

  @override
  String get viewerActionShare => 'Bagikan';

  @override
  String get viewerActionChangeKind => 'Ubah jenis';

  @override
  String get viewerChangeKindTitle => 'Ubah jenis file';

  @override
  String get viewerEncryptedNote =>
      'File dienkripsi di perangkat ini. Saat dibagikan, salinan yang sudah didekripsi akan dikirim.';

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
    return 'Halaman $page dari $total';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'Hanya menampilkan $count halaman pertama';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, file $index dari $total';
  }

  @override
  String get homeSearchHint => 'Cari barang, merek, nomor seri…';

  @override
  String get clearSearch => 'Hapus pencarian';

  @override
  String get filterAll => 'Semua';

  @override
  String get sortLabel => 'Urutkan';

  @override
  String get sortExpiry => 'Segera berakhir dulu';

  @override
  String get sortName => 'Nama';

  @override
  String get sortPurchaseDate => 'Tanggal pembelian';

  @override
  String get sortPrice => 'Harga';

  @override
  String get noMatchesTitle => 'Barang tidak ditemukan';

  @override
  String get clearFilters => 'Hapus filter';

  @override
  String get settingsExpiringTitle => 'Batas \"Segera berakhir\"';

  @override
  String get settingsExpiringHint =>
      'Barang yang garansinya berakhir dalam jumlah hari ini dihitung sebagai segera berakhir.';

  @override
  String get attentionTitle => 'Perlu perhatian';

  @override
  String get overviewSubtitle => 'Semua garansi Anda di satu tempat';

  @override
  String get ringCaption => 'masih garansi';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '$percent% barang bertanggal masih bergaransi, $inWarranty dari $tracked: $active masih lama, $soon segera habis, $expired habis';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return '$inWarranty dari $tracked barang bertanggal masih bergaransi';
  }

  @override
  String get overviewLegendActive => 'Masih lama';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count, ketuk untuk memfilter';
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
      other: '$count barang',
      one: '1 barang',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'Total nilai barang yang dibeli';

  @override
  String get reportsAddPrice =>
      'Tambahkan harga pembelian untuk melihat total nilai';

  @override
  String reportsActive(int count) {
    return '$count dalam garansi';
  }

  @override
  String get reportsTimelineTitle => 'Garansi berakhir dalam 12 bulan ke depan';

  @override
  String reportsTimelinePeak(String month, int count) {
    return 'Tertinggi: $month, $count barang';
  }

  @override
  String get reportsTimelineNone =>
      'Tidak ada garansi yang berakhir dalam 12 bulan ke depan';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'Diagram batang garansi yang berakhir dalam 12 bulan ke depan. Tabel di bawah mencantumkan setiap bulan.';

  @override
  String get reportsTableToggle => 'Lihat sebagai tabel';

  @override
  String get reportsTableMonth => 'Bulan';

  @override
  String get reportsTableCount => 'Barang berakhir';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: $count barang';
  }

  @override
  String get reportsBreakdownTitle => 'Menurut ruangan';

  @override
  String get benefitBreakdown => 'Rincian nilai per ruangan dan kategori';

  @override
  String get reportsBreakdownByCategory => 'Menurut kategori';

  @override
  String get reportsNoRoom => 'Tanpa ruangan';

  @override
  String reportsBreakdownRest(int count) {
    return 'Lainnya ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return '$items dalam mata uang lain tidak dihitung';
  }

  @override
  String get reportsBreakdownLocked =>
      'Lihat nilai tiap ruangan dengan Premium';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => 'Ekspor laporan PDF untuk asuransi';

  @override
  String get reportPdfTitle => 'Laporan garansi untuk asuransi';

  @override
  String reportPdfGenerated(String date) {
    return 'Dibuat pada $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'Pemilik: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'Barang: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'Dalam garansi: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'Total nilai: $amount';
  }

  @override
  String get reportPdfColumnItem => 'Barang';

  @override
  String get reportPdfColumnBrandModel => 'Merek / model';

  @override
  String get reportPdfColumnSerial => 'Nomor seri';

  @override
  String get reportPdfColumnPurchased => 'Dibeli';

  @override
  String get reportPdfColumnPrice => 'Harga';

  @override
  String get reportPdfColumnStatus => 'Garansi';

  @override
  String get reportPdfAppendix => 'Lampiran: struk';

  @override
  String reportPdfReceiptOf(String name) {
    return 'Struk: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return '$count gambar tidak dapat disertakan dalam laporan ini';
  }

  @override
  String get reportPdfFooter => 'Harga sesuai catatan pemilik';

  @override
  String reportPdfPage(String page, String total) {
    return 'Halaman $page / $total';
  }

  @override
  String get reportExportTitle => 'Laporan PDF asuransi';

  @override
  String get reportScopeTitle => 'Yang disertakan';

  @override
  String get reportScopeStatus => 'Status';

  @override
  String get reportScopePick => 'Pilih…';

  @override
  String get reportOptPhotos => 'Sertakan foto barang';

  @override
  String get reportOptReceipts => 'Sertakan struk di lampiran';

  @override
  String get reportOptMask => 'Sembunyikan nomor seri';

  @override
  String get reportOptMaskHint => 'Hanya 4 karakter terakhir yang ditampilkan';

  @override
  String get reportOptOwner => 'Nama pemilik (opsional)';

  @override
  String get reportPreviewTitle => 'Pratinjau halaman 1';

  @override
  String get reportPreviewEmpty => 'Tidak ada barang dalam cakupan ini';

  @override
  String get reportPreviewFailed => 'Pratinjau tidak dapat ditampilkan';

  @override
  String get reportExportAction => 'Ekspor & bagikan';

  @override
  String reportGenerating(int done, int total) {
    return 'Membuat PDF… $done/$total barang';
  }

  @override
  String get reportFontJapanese => 'Jepang';

  @override
  String get reportFontKorean => 'Korea';

  @override
  String get reportFontChineseSimplified => 'Mandarin Sederhana';

  @override
  String get reportFontChineseTraditional => 'Mandarin Tradisional';

  @override
  String get reportFontNeededTitle => 'Unduh font?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'Laporan ini memerlukan font $fonts ($size) untuk menampilkan teksnya. Font diunduh sekali dan disimpan di perangkat ini.';
  }

  @override
  String get reportFontDownload => 'Unduh';

  @override
  String reportFontDownloading(int percent) {
    return 'Mengunduh font… $percent%';
  }

  @override
  String get reportFontFailedTitle => 'Font tidak terunduh';

  @override
  String get reportFontFailedBody =>
      'Anda tetap bisa mengekspor sekarang, tetapi beberapa karakter mungkin tampil sebagai kotak.';

  @override
  String get reportFontExportAnyway => 'Tetap ekspor';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'Font $fonts ($size) akan diunduh saat Anda mengekspor.';
  }

  @override
  String reportSkippedSnack(int count) {
    return '$count gambar tidak dapat disertakan dalam laporan';
  }

  @override
  String get reportExportFailed => 'PDF tidak dapat dibuat';

  @override
  String get notifChannelWarranty => 'Pengingat garansi';

  @override
  String get notifChannelMaintenance => 'Perawatan';

  @override
  String get notifChannelCustom => 'Pengingat khusus';

  @override
  String get notifTitleLastDay => 'Hari ini hari terakhir garansi';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Sisa garansi $days hari',
      one: 'Sisa garansi 1 hari',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'Garansi segera berakhir';

  @override
  String notifBodyLastDay(String item) {
    return '$item: periksa hari ini';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: periksa dan klaim garansi jika perlu';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: garansi berakhir pada $date (sisa $days hari). Periksa sebelum itu?';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count garansi segera berakhir';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: hari ini';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: sisa $days hari';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody =>
      'Ada garansi yang segera berakhir. Buka aplikasi untuk melihat.';

  @override
  String get notifGroupHiddenBody => 'Buka aplikasi untuk melihat.';

  @override
  String get notifActionView => 'Lihat';

  @override
  String get notifActionSnoozeSevenDays => 'Tunda 7 hari';

  @override
  String get notifActionSnoozeToLastDay => 'Tunda sampai hari terakhir';

  @override
  String get notifActionDone => 'Selesai';

  @override
  String get notifActionMute => 'Berhenti mengingatkan';

  @override
  String remSegUpcoming(int count) {
    return 'Mendatang ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'Terlewat ($count)';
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
  String get remGroupLater => 'Nanti';

  @override
  String remNextDates(String dates) {
    return 'Pengingat selanjutnya: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'Berakhir $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'Pengingat berikutnya: $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'Diingatkan: $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'Ditandai selesai ($milestone)';
  }

  @override
  String get remActionDone => 'Selesai';

  @override
  String get remDoneSnack => 'Ditandai selesai';

  @override
  String get remSnoozedSevenDays => 'Ditunda 7 hari';

  @override
  String get remSnoozedToLastDay => 'Ditunda sampai hari terakhir';

  @override
  String get remEmptyUpcoming => 'Belum ada pengingat mendatang';

  @override
  String get remEmptyUpcomingBody =>
      'Pengingat garansi dan buatan Anda muncul di sini.';

  @override
  String get remEmptyOverdue => 'Tidak ada pengingat terlewat';

  @override
  String get remEmptyOverdueBody =>
      'Pengingat yang lewat tanggal dan belum selesai muncul di sini.';

  @override
  String get remEmptyDone => 'Belum ada pengingat selesai';

  @override
  String get remEmptyDoneBody =>
      'Pengingat yang Anda tandai selesai muncul di sini.';

  @override
  String remBadgeLabel(int count) {
    return '$count pengingat perlu perhatian';
  }

  @override
  String get setRemSection => 'Pengingat';

  @override
  String get setRemEnabled => 'Pengingat garansi';

  @override
  String get setRemOffsets => 'Hari pengingat default';

  @override
  String get setRemTime => 'Waktu pengingat';

  @override
  String remOffsetsValue(String days) {
    return '$days hari sebelumnya';
  }

  @override
  String get remOffsetsSheetHint =>
      'Pilih kapan Anda ingin diingatkan sebelum garansi berakhir.';

  @override
  String get remOffsetOnDay => 'Pada hari terakhir';

  @override
  String get remOffsetsUseDefault => 'Gunakan default';

  @override
  String get remOffsetsNeedOne => 'Pilih setidaknya satu';

  @override
  String get formRemSection => 'Pengingat';

  @override
  String get formRemSwitch => 'Ingatkan saya tentang garansi ini';

  @override
  String formRemOffsets(String value) {
    return 'Ingatkan sebelumnya: $value hari';
  }

  @override
  String detailRemRow(int count) {
    return 'Pengingat ($count mendatang)';
  }

  @override
  String get detailRemOff => 'Pengingat garansi: mati';

  @override
  String get remBannerOff => 'Notifikasi dimatikan';

  @override
  String get remBannerEnable => 'Aktifkan';

  @override
  String get primerTitle => 'Dapatkan pengingat tepat waktu';

  @override
  String get primerBody =>
      'Smart Warranty dapat memberi tahu Anda sebelum garansi berakhir. Pengingat tetap ada di perangkat ini.';

  @override
  String get primerBodyReminder =>
      'Smart Warranty dapat memberi tahu Anda saat pengingat jatuh tempo. Pengingat tetap ada di perangkat ini.';

  @override
  String get primerAllow => 'Izinkan';

  @override
  String get primerLater => 'Nanti saja';

  @override
  String get notifHiddenCustomBody =>
      'Anda punya pengingat. Buka aplikasi untuk melihat.';

  @override
  String get remAdd => 'Tambah pengingat';

  @override
  String get remDeletedSnack => 'Pengingat dihapus';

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
  String get remFormNewTitle => 'Pengingat baru';

  @override
  String get remFormEditTitle => 'Ubah pengingat';

  @override
  String get remFieldItem => 'Barang';

  @override
  String get remFieldTitle => 'Judul';

  @override
  String get remFieldDate => 'Tanggal';

  @override
  String get remFieldTime => 'Waktu';

  @override
  String get remFieldRepeat => 'Ulangi';

  @override
  String get remRepeatNone => 'Tidak berulang';

  @override
  String get remRepeatEveryN => 'Interval hari';

  @override
  String get remRepeatDaysField => 'Jarak hari antar pengingat';

  @override
  String get remErrItem => 'Pilih barang';

  @override
  String get remNoItemsTitle => 'Tambahkan barang dulu';

  @override
  String get remNoItemsBody =>
      'Pengingat dimiliki oleh sebuah barang. Tambahkan barang, lalu atur pengingatnya.';

  @override
  String get remErrTitle => 'Masukkan judul';

  @override
  String get remErrTitleLong => 'Gunakan maksimal 80 karakter';

  @override
  String get remErrDate => 'Pilih tanggal';

  @override
  String get remErrPast => 'Pilih hari ini atau tanggal setelahnya';

  @override
  String get remErrRepeat => 'Gunakan angka 1 sampai 365';

  @override
  String get scanReviewTitle => 'Periksa detail';

  @override
  String get scanDiscardTitle => 'Buang info hasil pindaian?';

  @override
  String get scanReading => 'Membaca struk…';

  @override
  String scanFoundCount(int count) {
    return 'Ditemukan $count detail';
  }

  @override
  String get scanFromReceipt => 'Dari struk';

  @override
  String get scanTapToEnter => '—  (ketuk untuk mengisi)';

  @override
  String scanReceiptSays(String value) {
    return 'Tertulis di struk: $value';
  }

  @override
  String get scanUseValue => 'Gunakan';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'Terakhir kali Anda memasukkan $duration untuk $name';
  }

  @override
  String get scanNothingRead =>
      'Tidak ada teks yang terbaca pada struk. Anda tetap bisa mengisinya manual – foto sudah dilampirkan.';

  @override
  String get scanRetake => 'Ambil ulang';

  @override
  String get scanMoreDetails => 'Detail lainnya';

  @override
  String get scanZoomReceipt => 'Perbesar foto struk';

  @override
  String get quickAddScanCode => 'Pindai kode';

  @override
  String get codeScanTitle => 'Pindai kode';

  @override
  String get codeScanHint => 'Arahkan kamera ke barcode atau kode QR';

  @override
  String get codeManual => 'Masukkan kode manual';

  @override
  String get codeManualLabel => 'Kode';

  @override
  String get codeFlashTooltip => 'Lampu kilat';

  @override
  String get codeCameraError =>
      'Kamera tidak dapat dimulai. Anda masih bisa memasukkan kode secara manual.';

  @override
  String codeMatchTitle(String name) {
    return 'Anda sudah menyimpan $name';
  }

  @override
  String get codeUseAsSerial => 'Gunakan sebagai nomor seri?';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'Kode ini tampak seperti nomor seri: $serial';
  }

  @override
  String get codeNotSerial => 'Tidak';

  @override
  String get codePrimerBody =>
      'Izinkan akses kamera untuk memindai kode? Tidak ada yang keluar dari perangkat Anda.';

  @override
  String get codeDeniedBody =>
      'Akses kamera tidak diizinkan, jadi kode tidak dapat dipindai.';

  @override
  String get codeBlockedBody =>
      'Akses kamera dimatikan. Aktifkan di Pengaturan sistem untuk memindai kode.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle =>
      'Perlindungan penuh untuk barang-barang rumah Anda';

  @override
  String get benefitItems => 'Barang tanpa batas';

  @override
  String get benefitPdf => 'Laporan PDF untuk asuransi';

  @override
  String get benefitBackup => 'Cadangan beserta foto dan struk';

  @override
  String get benefitAppLock => 'Kunci aplikasi';

  @override
  String get benefitOcr => 'Pindai struk tanpa batas';

  @override
  String get benefitAttachments => 'File tanpa batas per barang';

  @override
  String get benefitCsv => 'Ekspor CSV';

  @override
  String get planYearly => 'Paket tahunan';

  @override
  String get planMonthly => 'Paket bulanan';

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
    return 'Hemat $percent%';
  }

  @override
  String paywallTrialDays(int days) {
    return 'Uji coba gratis $days hari';
  }

  @override
  String get paywallTrialGeneric => 'Uji coba gratis';

  @override
  String paywallCtaTrialDays(int days) {
    return 'Coba gratis $days hari';
  }

  @override
  String get paywallCtaTrial => 'Coba gratis';

  @override
  String get paywallCtaBuy => 'Beli';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return 'Setelah uji coba $days hari, diperpanjang otomatis seharga $price sampai Anda membatalkan. Batalkan kapan saja di Google Play.';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'Setelah uji coba gratis, diperpanjang otomatis seharga $price sampai Anda membatalkan. Batalkan kapan saja di Google Play.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. Diperpanjang otomatis sampai Anda membatalkan. Batalkan kapan saja di Google Play.';
  }

  @override
  String get paywallLifetimeTerms =>
      'Pembayaran sekali, tanpa perpanjangan otomatis.';

  @override
  String get paywallClose => 'Tutup';

  @override
  String get paywallRestore => 'Pulihkan pembelian';

  @override
  String get paywallTerms => 'Ketentuan';

  @override
  String get paywallPrivacy => 'Privasi';

  @override
  String get paywallOfferingError => 'Paket tidak dapat dimuat.';

  @override
  String get paywallBuying => 'Memproses pembelian Anda';

  @override
  String get paywallPending =>
      'Pembelian Anda sedang menunggu. Premium aktif setelah selesai.';

  @override
  String get paywallFailed => 'Pembelian tidak berhasil. Coba lagi nanti.';

  @override
  String get paywallWelcomeTitle => 'Selamat datang di Premium';

  @override
  String get paywallContinue => 'Lanjut';

  @override
  String get restoreDone => 'Premium dipulihkan.';

  @override
  String get restoreNone => 'Tidak ada pembelian yang bisa dipulihkan.';

  @override
  String get restoreFailed => 'Pemulihan gagal. Data Anda tidak berubah.';

  @override
  String get purchaseRestoreFailed =>
      'Pembelian tidak dapat dipulihkan. Periksa koneksi Anda dan coba lagi.';

  @override
  String get restoreBackupAction => 'Pulihkan cadangan';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Lihat Premium';

  @override
  String itemsLimitTitle(int limit) {
    return 'Anda sudah memakai $limit/$limit barang gratis';
  }

  @override
  String get itemsLimitBody =>
      'Beralih ke Premium untuk menambah barang sebanyak yang Anda mau. Barang yang ada tetap seperti semula.';

  @override
  String get settingsSecuritySection => 'Keamanan';

  @override
  String get lockSettingTitle => 'Kunci aplikasi';

  @override
  String get lockAutoLockTitle => 'Kunci setelah';

  @override
  String get lockTimeoutImmediate => 'Segera';

  @override
  String get lockTimeout1m => '1 menit';

  @override
  String get lockTimeout5m => '5 menit';

  @override
  String get lockScreenTitle => 'Smart Warranty terkunci';

  @override
  String get lockScreenBody =>
      'Gunakan sidik jari, wajah, atau kunci layar untuk membuka. Konten disembunyikan dari layar aplikasi terbaru.';

  @override
  String get lockUnlock => 'Buka kunci';

  @override
  String get lockAuthReasonUnlock => 'Buka kunci Smart Warranty';

  @override
  String get lockAuthReasonEnable =>
      'Konfirmasi untuk mengaktifkan Kunci aplikasi';

  @override
  String get lockAuthReasonDisable =>
      'Konfirmasi untuk menonaktifkan Kunci aplikasi';

  @override
  String get lockEnableTitle => 'Aktifkan Kunci aplikasi';

  @override
  String get lockEnableBody =>
      'Notifikasi tidak akan menampilkan nama barang saat Kunci aplikasi aktif. Kunci aplikasi hanya mencegah orang lain membuka aplikasi; tidak menambah enkripsi.';

  @override
  String get lockEnableConfirm => 'Aktifkan';

  @override
  String get lockNoScreenLockTitle => 'Atur kunci layar terlebih dahulu';

  @override
  String get lockNoScreenLockBody =>
      'Kunci aplikasi memakai kunci layar ponsel Anda. Atur di pengaturan sistem, lalu coba lagi.';

  @override
  String get lockOpenSecuritySettings => 'Buka pengaturan keamanan';

  @override
  String get lockTurnedOffTitle => 'Kunci aplikasi dimatikan';

  @override
  String get lockTurnedOffBody =>
      'Ponsel Anda tidak lagi memiliki kunci layar, jadi kunci aplikasi dimatikan. Atur kunci layar, lalu aktifkan lagi kunci aplikasi di Pengaturan.';

  @override
  String get settingsUpgradeShort => 'Tingkatkan';

  @override
  String get settingsManageShort => 'Kelola';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '$used/$limit barang gratis terpakai';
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
    return 'Berlaku hingga $date';
  }

  @override
  String get settingsAppearanceSection => 'Tampilan';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get settingsComfortTitle => 'Tampilan Nyaman';

  @override
  String get settingsComfortHint =>
      'Teks dan tombol lebih besar, label di bawah ikon, kartu lebih sederhana.';

  @override
  String get settingsDynamicColorTitle => 'Warna dinamis';

  @override
  String get settingsDynamicColorHint =>
      'Gunakan warna aksen sistem. Memerlukan Android 12 atau lebih baru. Warna status garansi tetap sama.';

  @override
  String get comfortPreviewItemName => 'Mesin cuci';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'Ruang cuci';

  @override
  String get onboardingSkip => 'Lewati';

  @override
  String get onboardingContinue => 'Lanjut';

  @override
  String get onboardingStart => 'Mulai';

  @override
  String get onboardingStep1Title => 'Semua struk Anda, satu tempat';

  @override
  String get onboardingStep1Body =>
      'Foto struk dan kartu garansi, temukan lagi dalam 2 detik';

  @override
  String get onboardingStep2Title => 'Jangan lewatkan batas garansi';

  @override
  String get onboardingStep2Body =>
      'Pengingat 30 hari dan 7 hari sebelumnya, serta pada hari berakhir';

  @override
  String get onboardingStep3Title => 'Privat di ponsel Anda';

  @override
  String get onboardingStep3Body =>
      'Tanpa akun. Struk, nomor seri, dan catatan dienkripsi dan hanya tersimpan di ponsel ini';

  @override
  String onboardingPageOf(int current, int total) {
    return 'Langkah $current dari $total';
  }

  @override
  String get quickSetupTitle => 'Pengaturan cepat';

  @override
  String get quickSetupSubtitle => 'Pilih mata uang dan gaya tampilan.';

  @override
  String get quickSetupCurrencyHint =>
      'Dipakai untuk barang baru dan total. Dipilih sesuai bahasa Anda.';

  @override
  String get onboardingStep1Note => 'Tanpa akun · data tetap di ponsel Anda';

  @override
  String get onboardingStep2Note =>
      'Anda dapat mengubah waktu pengingat kapan saja di Pengaturan';

  @override
  String get onboardingStep3Note =>
      'Kunci aplikasi dengan sidik jari atau wajah';

  @override
  String get quickSetupBadge => 'Langkah terakhir';

  @override
  String get quickSetupNote => 'Anda dapat mengubahnya nanti di Pengaturan';

  @override
  String get quickSetupPreview => 'Pratinjau';

  @override
  String get settingsCurrencyTitle => 'Mata uang';

  @override
  String get currencyPickerTitle => 'Pilih mata uang';

  @override
  String get currencySearchHint => 'Cari berdasarkan kode mata uang';

  @override
  String get settingsBackupSection => 'Cadangan & transfer';

  @override
  String get settingsOrganizeSection => 'Atur';

  @override
  String get settingsBackupSub => 'Simpan barang Anda ke dalam file';

  @override
  String get settingsRestoreSub => 'Kembalikan barang dari cadangan';

  @override
  String get settingsImportSub => 'Tambahkan barang dari spreadsheet';

  @override
  String get settingsExportSub => 'Simpan daftar barang sebagai spreadsheet';

  @override
  String get backupTitle => 'Cadangkan';

  @override
  String get restoreTitle => 'Pulihkan';

  @override
  String get backupStepContent => 'Isi';

  @override
  String get backupStepPassword => 'Kata sandi';

  @override
  String get backupStepSave => 'Simpan';

  @override
  String backupFreeWarning(int files) {
    return 'Cadangan ini tidak akan menyertakan $files foto dan struk. Struk adalah bukti Anda saat mengklaim garansi. Premium mencadangkan semuanya.';
  }

  @override
  String get backupThumbsOnly => 'Simpan gambar mini saja';

  @override
  String get backupTooLarge =>
      'Cadangan ini lebih dari 2 GB. Simpan thumbnail saja agar lebih kecil.';

  @override
  String get backupTooLargeThumbs =>
      'Cadangan ini masih lebih dari 2 GB karena struk dan dokumen tetap disimpan aslinya.';

  @override
  String get backupContinue => 'Lanjut';

  @override
  String get backupPasswordLabel => 'Kata sandi';

  @override
  String get backupPasswordConfirm => 'Konfirmasi kata sandi';

  @override
  String get backupPasswordShow => 'Tampilkan kata sandi';

  @override
  String get backupPasswordHide => 'Sembunyikan kata sandi';

  @override
  String get backupPasswordHelp => 'Minimal 8 karakter';

  @override
  String get backupPasswordTooShort => 'Gunakan minimal 8 karakter';

  @override
  String get backupPasswordMismatch => 'Kata sandi tidak cocok';

  @override
  String get backupStrengthWeak => 'Lemah';

  @override
  String get backupStrengthFair => 'Cukup';

  @override
  String get backupStrengthStrong => 'Kuat';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty tidak dapat memulihkan kata sandi ini. Simpan di tempat yang aman.';

  @override
  String get backupPasswordSaved =>
      'Saya sudah menyimpan kata sandi di tempat aman';

  @override
  String get backupNotEstimated => 'Belum diperkirakan';

  @override
  String get backupMissingLength => 'Masukkan kata sandi minimal 8 karakter.';

  @override
  String get backupMissingConfirm => 'Masukkan lagi kata sandi yang sama.';

  @override
  String get backupMissingTick =>
      'Centang kotak setelah Anda menyimpan kata sandi.';

  @override
  String get backupSaving => 'Membuat cadangan…';

  @override
  String backupProgress(int done, int total) {
    return '$done dari $total';
  }

  @override
  String get backupPicking => 'Pilih lokasi penyimpanan file';

  @override
  String get backupNotSavedTitle => 'Belum disimpan';

  @override
  String get backupNotSavedBody =>
      'Cadangan sudah siap, tetapi Anda belum memilih lokasi penyimpanannya.';

  @override
  String get backupChooseLocation => 'Pilih lokasi';

  @override
  String get backupLeave => 'Tinggalkan';

  @override
  String backupDoneTitle(int items) {
    return '$items barang dicadangkan';
  }

  @override
  String get backupDoneTip =>
      'Simpan file di tempat selain ponsel ini, misalnya Google Drive atau komputer. Jika ponsel hilang, Anda tetap bisa memulihkan.';

  @override
  String backupDoneSkippedFields(int count) {
    return '$count kolom tidak dapat dibaca dan dibiarkan kosong';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    return '$count file tidak dapat dibaca dan tidak ada di cadangan';
  }

  @override
  String get backupDone => 'Selesai';

  @override
  String get backupFailedStorage => 'Ruang kosong tidak cukup untuk cadangan.';

  @override
  String get backupFailedGeneric => 'Cadangan tidak dapat dibuat.';

  @override
  String get backupTryAgain => 'Coba lagi';

  @override
  String get backupStopTitle => 'Hentikan pencadangan?';

  @override
  String get backupStopBody => 'File yang belum selesai akan dihapus.';

  @override
  String get backupStopConfirm => 'Hentikan';

  @override
  String get backupKeepGoing => 'Lanjutkan';

  @override
  String get backupContentHeading => 'Apa yang akan dicadangkan?';

  @override
  String get backupStatItems => 'barang';

  @override
  String get backupStatFiles => 'foto & dokumen';

  @override
  String backupLastAt(String when) {
    return 'Cadangan terakhir: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'File lebih kecil, sekitar $size. Struk tetap dalam ukuran penuh.';
  }

  @override
  String get backupEncryptedNote =>
      'File cadangan dienkripsi dengan kata sandi yang Anda atur di langkah berikutnya.';

  @override
  String get backupPasswordHeading => 'Atur kata sandi untuk cadangan';

  @override
  String get backupBack => 'Kembali';

  @override
  String get backupDoneBody =>
      'Foto dan struk ada di dalam file, dienkripsi dengan kata sandi Anda.';

  @override
  String get backupDoneBodyNoFiles =>
      'Foto dan struk tidak ada di file ini. File dienkripsi dengan kata sandi Anda.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items barang · $files file · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items barang · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'Pilih file cadangan (.swbackup) yang ingin dipulihkan.';

  @override
  String get restoreChooseFile => 'Pilih file';

  @override
  String restorePasswordPrompt(String name) {
    return 'Masukkan kata sandi untuk $name';
  }

  @override
  String get restoreOpen => 'Buka';

  @override
  String get restoreWrongPassword => 'Kata sandi salah';

  @override
  String get restoreErrCorrupted =>
      'File cadangan rusak atau tidak lengkap. Tidak ada yang berubah di ponsel ini.';

  @override
  String get restoreErrNotBackup => 'Ini bukan cadangan Smart Warranty.';

  @override
  String get restoreErrNewer =>
      'Cadangan ini dibuat oleh aplikasi versi lebih baru. Perbarui aplikasi lalu coba lagi.';

  @override
  String get restoreNoFiles => 'Cadangan ini tidak berisi foto atau struk.';

  @override
  String get restoreThumbsOnly =>
      'Beberapa foto di cadangan ini hanya berupa thumbnail.';

  @override
  String get restoreUpdateExisting =>
      'Perbarui barang yang sudah ada jika cadangan lebih baru';

  @override
  String get restoreAction => 'Pulihkan';

  @override
  String get restoring => 'Memulihkan…';

  @override
  String get restoreKeepOpenNote =>
      'Biarkan aplikasi tetap terbuka sampai pemulihan selesai.';

  @override
  String restoreDoneTitle(int added) {
    return '$added barang dipulihkan';
  }

  @override
  String restoreDoneSkipped(int count) {
    return '$count barang yang sudah ada dilewati';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '$count barang diperbarui';
  }

  @override
  String restoreDoneFiles(int count) {
    return '$count file tidak dapat dipulihkan';
  }

  @override
  String restoreDamaged(int count) {
    return '$count catatan rusak tidak dapat dipulihkan';
  }

  @override
  String get restoreFailedStorage =>
      'Ruang kosong tidak cukup untuk memulihkan. Kosongkan ruang di ponsel ini, lalu coba lagi. Data Anda tidak berubah.';

  @override
  String get restoreRetryNote =>
      'Pemulihan terakhir belum selesai. Data Anda tidak berubah. Masukkan kata sandi untuk mencoba lagi.';

  @override
  String get restoreChooseOther => 'Pilih file lain';

  @override
  String get backupBannerTitle => 'Cadangkan barang Anda';

  @override
  String get backupBannerBody =>
      'Sudah lebih dari 30 hari. Simpan cadangan agar struk Anda tidak ikut hilang bersama ponsel.';

  @override
  String get backupBannerAction => 'Cadangkan';

  @override
  String get backupBannerDismiss => 'Tutup';

  @override
  String get csvImportTitle => 'Impor CSV';

  @override
  String get csvExportTitle => 'Ekspor CSV';

  @override
  String get csvPickPrompt =>
      'Pilih file CSV. Kolom dicocokkan otomatis dan Anda dapat menyesuaikannya di langkah berikutnya.';

  @override
  String get csvPickAction => 'Pilih file';

  @override
  String get csvErrTooLarge => 'File lebih besar dari 5 MB.';

  @override
  String get csvErrUnreadable => 'File tidak dapat dibaca.';

  @override
  String get csvErrEmpty => 'File tidak memiliki baris data.';

  @override
  String csvFileSummary(int rows, int columns) {
    return '$rows baris · $columns kolom';
  }

  @override
  String get csvAutoDetected => 'terdeteksi otomatis';

  @override
  String get csvMapTitle => 'Cocokkan kolom dengan kolom Smart Warranty';

  @override
  String get csvMapSkip => 'Lewati';

  @override
  String get csvMapUnrecognized => 'Tidak dikenali';

  @override
  String get csvMapFileColumn => 'Kolom di file';

  @override
  String get csvMapNameRequired =>
      'Cocokkan satu kolom dengan Nama untuk melanjutkan';

  @override
  String get csvPreviewTitle => 'Pratinjau baris pertama';

  @override
  String csvPreviewRow(int row) {
    return 'Baris $row';
  }

  @override
  String csvImportRows(int count) {
    return 'Impor $count baris';
  }

  @override
  String get csvImportFailed =>
      'Tidak dapat mengimpor. Tidak ada yang ditambahkan.';

  @override
  String csvOverLimitTitle(int count) {
    return '$count barang lagi memerlukan Premium';
  }

  @override
  String get csvOverLimitBody =>
      'Paket Gratis memuat 25 barang. Tingkatkan untuk menambah sisanya.';

  @override
  String get csvViewErrors => 'Lihat baris galat';

  @override
  String get csvErrorsTitle => 'Baris dengan galat';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'Baris $row: $reasons';
  }

  @override
  String get csvShareErrors => 'Bagikan';

  @override
  String get csvDone => 'Selesai';

  @override
  String get csvRowDateInvalid => 'Tanggal tidak valid';

  @override
  String get csvRowPriceUnreadable => 'Harga tidak dapat dibaca';

  @override
  String get csvRowMonthsUnreadable => 'Bulan garansi tidak dapat dibaca';

  @override
  String get csvRowCategoryTooLong => 'Nama kategori terlalu panjang';

  @override
  String get csvRowRoomTooLong => 'Nama ruangan terlalu panjang';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => 'Nama';

  @override
  String get csvFieldCategory => 'Kategori';

  @override
  String get csvFieldRoom => 'Ruangan';

  @override
  String get csvFieldBrand => 'Merek';

  @override
  String get csvFieldModel => 'Model';

  @override
  String get csvFieldSerial => 'Nomor seri';

  @override
  String get csvFieldBarcode => 'Barcode';

  @override
  String get csvFieldPurchaseDate => 'Tanggal pembelian';

  @override
  String get csvFieldPrice => 'Harga';

  @override
  String get csvFieldCurrency => 'Mata uang';

  @override
  String get csvFieldRetailer => 'Penjual';

  @override
  String get csvFieldInvoiceNo => 'Nomor faktur';

  @override
  String get csvFieldWarrantyMonths => 'Bulan garansi';

  @override
  String get csvFieldWarrantyEnd => 'Garansi berakhir';

  @override
  String get csvFieldStatus => 'Status';

  @override
  String get csvFieldNotes => 'Catatan';

  @override
  String get csvExportDelimiter => 'Pemisah';

  @override
  String get csvDelimComma => 'Koma ( , )';

  @override
  String get csvDelimSemicolon => 'Titik koma ( ; )';

  @override
  String get csvExportHint =>
      'Gunakan titik koma jika spreadsheet Anda membuka semuanya dalam satu kolom.';

  @override
  String get csvExportAction => 'Ekspor';

  @override
  String get csvExportFailed => 'File tidak dapat diekspor.';

  @override
  String get settingsVersionTitle => 'Versi';

  @override
  String get diagnosticsTitle => 'Diagnostik';

  @override
  String get diagnosticsScheduled => 'Pengingat terjadwal';

  @override
  String get diagnosticsSchedulerError => 'Galat penjadwal terakhir';

  @override
  String get diagnosticsAppError => 'Galat aplikasi terakhir';

  @override
  String get diagnosticsNone => 'Tidak ada';

  @override
  String get diagnosticsDataSize => 'Ukuran data';

  @override
  String get galleryTitle => 'Galeri desain';

  @override
  String get galleryItemFridge => 'Kulkas';

  @override
  String get galleryItemWasher => 'Mesin cuci';

  @override
  String get galleryItemMicrowave => 'Microwave';

  @override
  String get galleryItemFan => 'Kipas berdiri';

  @override
  String get galleryRoom => 'Dapur';

  @override
  String get galleryPaywallTitle => 'Batas 25 barang';

  @override
  String get galleryPaywallBody =>
      'Tingkatkan untuk menambah sebanyak yang Anda mau.';

  @override
  String get galleryButtonSave => 'Simpan';

  @override
  String get galleryButtonTonal => 'Tonal';

  @override
  String get galleryButtonCancel => 'Batal';

  @override
  String get galleryButtonText => 'Teks';

  @override
  String get galleryEmptyTitle => 'Belum ada barang';

  @override
  String get galleryEmptyBody =>
      'Tambahkan barang pertama Anda untuk memantau garansinya.';

  @override
  String get galleryEmptyAction => 'Tambah barang';

  @override
  String get settingsSupportSection => 'Dukungan';

  @override
  String get feedbackTitle => 'Kirim masukan';

  @override
  String get feedbackSubtitle =>
      'Kirim email kepada kami beserta detail perangkat Anda';

  @override
  String get feedbackPreviewTitle => 'Pratinjau email Anda';

  @override
  String get feedbackPreviewNote =>
      'Email Anda hanya akan berisi informasi ini. Barang Anda tidak pernah disertakan.';

  @override
  String feedbackDevice(String value) {
    return 'Perangkat: $value';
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
  String get feedbackSend => 'Kirim';

  @override
  String get feedbackSubject => 'Masukan untuk Smart Warranty';

  @override
  String feedbackNoMail(String email) {
    return 'Aplikasi email tidak ditemukan. Alamat disalin: $email';
  }

  @override
  String get rateTitle => 'Beri nilai aplikasi';

  @override
  String get shareTitle => 'Beri tahu teman';

  @override
  String shareText(String url) {
    return 'Saya menyimpan garansi di Smart Warranty. Aplikasinya privat dan berfungsi offline: $url';
  }

  @override
  String get settingsLegalSection => 'Hukum';

  @override
  String get privacyPolicyTitle => 'Kebijakan privasi';

  @override
  String get termsTitle => 'Ketentuan layanan';

  @override
  String get licensesTitle => 'Lisensi sumber terbuka';

  @override
  String get settingsDangerSection => 'Zona bahaya';

  @override
  String get wipeTitle => 'Hapus semua data';

  @override
  String get wipeSubtitle =>
      'Hapus setiap barang, file, dan pengaturan di perangkat ini';

  @override
  String get wipeDialogTitle => 'Hapus semua data?';

  @override
  String get wipeDialogBody =>
      'Setiap barang, foto, dokumen, pengingat, dan pengaturan di perangkat ini akan dihapus dan tidak dapat dipulihkan. File cadangan (.swbackup) dan CSV yang sudah Anda ekspor tetap berada di tempat Anda menyimpannya. Paket Premium Anda terkait dengan akun Google Play Anda dan tidak terpengaruh.';

  @override
  String get wipeConfirmWord => 'HAPUS';

  @override
  String wipeTypePrompt(String word) {
    return 'Ketik $word untuk mengonfirmasi';
  }

  @override
  String get wipeConfirmButton => 'Hapus semuanya';

  @override
  String get wipeRunning => 'Menghapus…';

  @override
  String get wipeFailed => 'Tidak dapat menghapus semuanya. Coba lagi.';

  @override
  String get wipeRetry => 'Coba lagi';

  @override
  String get actionRetry => 'Coba lagi';

  @override
  String get actionGoBack => 'Kembali';

  @override
  String get unreadableTitle => 'Kunci enkripsi hilang';

  @override
  String get unreadableBody =>
      'Nomor seri, nomor faktur, catatan, dan lampiran tidak dapat dibaca lagi. Sisanya dapat dipertahankan.';

  @override
  String get unreadableAction => 'Atur ulang kunci';

  @override
  String get keyResetDialogTitle => 'Atur ulang kunci enkripsi?';

  @override
  String get keyResetDialogLost =>
      'Akan dihapus: nomor seri, nomor faktur, catatan, lampiran, dan draf.';

  @override
  String get keyResetDialogKept =>
      'Tetap disimpan: nama, merek, model, tanggal pembelian, harga, tanggal garansi, pengingat, kategori, dan ruangan.';

  @override
  String get keyResetFailed => 'Kunci tidak dapat diatur ulang. Coba lagi.';

  @override
  String get keyResetBannerTitle => 'Kunci enkripsi telah diatur ulang';

  @override
  String get keyResetBannerBody =>
      'Jika Anda punya cadangan, pulihkan untuk mendapatkan kembali nomor seri, catatan, dan lampiran.';

  @override
  String restoreDoneRepaired(int count) {
    return '$count barang mendapatkan kembali nomor seri, catatan, dan filenya';
  }

  @override
  String get dbUnavailableTitle => 'Data Anda tidak dapat dibuka';

  @override
  String get dbUnavailableBody =>
      'Data Anda masih ada di ponsel ini, tetapi aplikasi tidak dapat membukanya. Mulai ulang aplikasi untuk mencoba lagi.';

  @override
  String get dbUnavailableAction => 'Mulai ulang aplikasi';

  @override
  String get keystoreStuckBody =>
      'Aplikasi masih tidak dapat membaca kunci enkripsinya. Mulai ulang ponsel Anda, lalu coba lagi. Jika tidak berhasil, Anda dapat mengatur ulang kunci: nomor seri, catatan, dan lampiran akan dihapus, semua yang lain tetap disimpan.';

  @override
  String get dbMigrationFailedBody =>
      'Pembaruan ini tidak dapat membuka data Anda. Data Anda masih aman di ponsel ini. Perbarui aplikasi lagi saat perbaikan tersedia.';

  @override
  String dbCorruptBody(String date) {
    return 'File data Anda rusak. Salinan dari $date, dibuat sebelum pembaruan terakhir, masih ada di ponsel ini.';
  }

  @override
  String get dbSnapshotRestoreAction => 'Pulihkan salinan sebelumnya';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return 'Pulihkan salinan dari $date?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return 'Barang dan file yang ditambahkan setelah $date akan hilang. Aplikasi akan dimulai ulang setelahnya.';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'Pulihkan dan mulai ulang';

  @override
  String get dbCorruptNoCopyBody =>
      'File data Anda rusak dan tidak dapat dibuka. File tetap disimpan di ponsel ini. Jika Anda punya file cadangan, Anda dapat memulihkan darinya.';

  @override
  String get dbBackupRestoreAction => 'Pulihkan dari cadangan';

  @override
  String get dbBackupRestoreTitle => 'Pulihkan dari cadangan?';

  @override
  String get dbBackupRestoreBody =>
      'Data yang rusak disisihkan, tidak dihapus. Aplikasi dimulai ulang dengan data kosong dan membuka Pulihkan, yang hanya mengembalikan isi cadangan Anda. Siapkan file .swbackup dan kata sandinya. Pengaturan seperti bahasa, tampilan, dan kunci aplikasi perlu diatur ulang. Jika Anda keluar dari Pulihkan, Anda mulai dengan data kosong.';

  @override
  String get dbBackupRestoreConfirm => 'Lanjutkan dan mulai ulang';

  @override
  String get settingsLanguageTitle => 'Bahasa';

  @override
  String get settingsLanguageSystem => 'Default sistem';

  @override
  String get supportTitle => 'Dukungan merek';

  @override
  String get supportCall => 'Hubungi untuk garansi';

  @override
  String supportCallNumber(String phone) {
    return 'Hubungi $phone';
  }

  @override
  String get supportWebsite => 'Situs web';

  @override
  String get supportEmailAction => 'Kirim email';

  @override
  String supportVerifiedOn(String date) {
    return 'Diverifikasi pada $date';
  }

  @override
  String supportSource(String date) {
    return 'Direktori dukungan Smart Warranty, diperbarui $date';
  }

  @override
  String get supportStale =>
      'Tidak bisa mendapatkan versi terbaru. Menampilkan data tersimpan.';

  @override
  String get supportNeedsBrand => 'Barang ini belum punya merek.';

  @override
  String supportNoBrand(String brand) {
    return 'Belum ada info dukungan untuk $brand.';
  }

  @override
  String get supportNotPublished =>
      'Belum ada direktori dukungan untuk negara ini.';

  @override
  String get supportOffline =>
      'Direktori dukungan tidak bisa dimuat. Periksa koneksi lalu coba lagi.';

  @override
  String get supportCountry => 'Negara';

  @override
  String get supportCountryNeeded =>
      'Pilih negara Anda untuk melihat dukungan merek.';

  @override
  String supportCountryChange(String country) {
    return '$country · Ubah';
  }

  @override
  String get supportEditBrand => 'Ubah merek';

  @override
  String get supportCountrySearch => 'Cari negara';

  @override
  String get supportChooseCountry => 'Pilih negara';

  @override
  String get restoreStepFile => 'File';

  @override
  String get restoreStepReview => 'Tinjau';

  @override
  String get restorePreviewNew => 'Barang baru';

  @override
  String get restorePreviewExisting => 'Sudah ada';

  @override
  String get restorePreviewMissing => 'File hilang atau rusak';

  @override
  String get restorePreviewKept => 'Dibiarkan apa adanya';

  @override
  String get restorePreviewUpdated => 'Diperbarui jika cadangan lebih baru';

  @override
  String get csvResultToAdd => 'Akan ditambahkan';

  @override
  String get csvDiscardTitle => 'Buang data yang belum disimpan?';

  @override
  String get csvResultAdded => 'Ditambahkan';

  @override
  String get csvResultDuplicates => 'Duplikat';

  @override
  String get csvResultErrors => 'Kesalahan';

  @override
  String get csvExporting => 'Mengekspor…';

  @override
  String get paywallLoading => 'Memuat paket…';

  @override
  String get lockTimeoutNeedsLock =>
      'Aktifkan kunci aplikasi untuk mengatur waktu ini';

  @override
  String get reportsEmptyTitle => 'Belum ada data laporan';

  @override
  String get reportsEmptyBody =>
      'Tambahkan barang beserta harganya untuk melihat nilai total dan kapan garansi berakhir.';

  @override
  String get csvPickHint =>
      'Kolom nama wajib ada. Anda akan melihat pratinjau sebelum apa pun disimpan.';

  @override
  String get wizardStepBasic => 'Dasar';

  @override
  String get wizardNext => 'Berikutnya';

  @override
  String get wizardBasicHint => 'Nama dan garansi sudah cukup untuk menyimpan.';

  @override
  String get wizardAttachHint => 'Foto struk memudahkan klaim garansi.';

  @override
  String get wizardOptionalHint => 'Opsional. Anda bisa mengisinya nanti.';

  @override
  String get detailSectionEmpty => 'Belum ada informasi';

  @override
  String get detailSectionAdd => 'Tambah';

  @override
  String get codeOpenExisting => 'Buka barang yang ada';

  @override
  String get codeKeepCode => 'Tetap gunakan kode ini';

  @override
  String get noWarrantyTitle => 'Belum ada masa garansi';

  @override
  String get noWarrantyBody =>
      'Aplikasi tidak akan mengingatkan Anda tentang barang ini.';

  @override
  String get noWarrantySave => 'Tetap simpan';

  @override
  String get fieldResponsible => 'Penanggung jawab';

  @override
  String get noResponsible => 'Belum ditentukan';

  @override
  String get householdTitle => 'Anggota keluarga';

  @override
  String get householdLocalNote =>
      'Hanya disimpan di ponsel ini, tidak disinkronkan.';

  @override
  String get householdEmpty => 'Belum ada anggota';

  @override
  String get householdEmptyBody =>
      'Tambahkan anggota rumah tangga agar bisa menentukan siapa yang mengurus setiap barang.';

  @override
  String get householdAdd => 'Tambah anggota';

  @override
  String get newMemberTitle => 'Anggota baru';

  @override
  String get editMemberTitle => 'Ubah anggota';

  @override
  String get memberRoleLabel => 'Peran (opsional)';

  @override
  String get errRoleTooLong => 'Peran maksimal 40 karakter';

  @override
  String get csvRowMemberTooLong => 'Nama penanggung jawab terlalu panjang';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count barang tidak lagi memiliki penanggung jawab.',
      zero: 'Tidak ada barang yang terpengaruh.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'Tambah garansi tambahan';

  @override
  String get coverageAddReturn => 'Tambah batas pengembalian';

  @override
  String get coverageKindExtended => 'Garansi tambahan';

  @override
  String get coverageKindReturn => 'Batas pengembalian';

  @override
  String get coverageNameLabel => 'Nama (opsional)';

  @override
  String get coverageStartLabel => 'Tanggal mulai';

  @override
  String get coverageEndLabel => 'Tanggal berakhir';

  @override
  String get coverageReturnEndLabel => 'Kembalikan sebelum';

  @override
  String get coverageProviderLabel => 'Penyedia (opsional)';

  @override
  String get coverageCostLabel => 'Biaya (opsional)';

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
    return 'Sampai $date';
  }

  @override
  String get coverageStateActive => 'Aktif';

  @override
  String get coverageStateEnded => 'Berakhir';

  @override
  String get coverageStateUpcoming => 'Belum mulai';

  @override
  String get errCoverageEndRequired => 'Pilih tanggal berakhir';

  @override
  String get errCoverageEndBeforeStart =>
      'Tanggal berakhir sebelum tanggal mulai';

  @override
  String errTooManyCoverages(int max) {
    return 'Maksimal $max perlindungan per barang';
  }

  @override
  String get errReturnWindowDuplicate =>
      'Barang ini sudah punya batas pengembalian';

  @override
  String get detailSectionCoverage => 'Perlindungan lain';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari lagi untuk pengembalian',
      zero: 'Hari terakhir untuk pengembalian',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item dapat dikembalikan sampai $date.';
  }

  @override
  String get notifHiddenReturnBody =>
      'Ada batas pengembalian yang segera berakhir. Buka aplikasi untuk melihat.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'File yang dibagikan';

  @override
  String sharedCount(int count) {
    return 'Jumlah file: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'File yang dilewati: $count.';
  }

  @override
  String get sharedLimits =>
      'Maksimal 10 gambar atau PDF sekali berbagi, masing-masing 25 MB.';

  @override
  String get sharedCreate => 'Buat barang baru';

  @override
  String get sharedAttach => 'Lampirkan ke barang yang ada';

  @override
  String get sharedPickItem => 'Pilih barang';

  @override
  String get sharedAttachAction => 'Lampirkan';

  @override
  String get sharedWaiting =>
      'File yang dibagikan sedang menunggu dan akan muncul setelah Anda selesai di sini.';

  @override
  String sharedAttached(String name, int count) {
    return 'File yang dilampirkan ke $name: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'File yang dilampirkan: $saved dari $total';
  }

  @override
  String get sweepTitle => 'Tambah per ruangan';

  @override
  String get sweepHint => 'Kelilingi rumah dan foto barang satu per satu';

  @override
  String get sweepPickRoom => 'Anda sedang di ruangan mana?';

  @override
  String get sweepNext => 'Barang berikutnya';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count barang ditambahkan',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count barang belum punya garansi. Tambahkan agar diingatkan sebelum habis.',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => 'Ke Beranda';

  @override
  String get sweepAnotherRoom => 'Tambah ruangan lain';

  @override
  String get sameReceiptTitle => 'Tambah barang dari struk ini';

  @override
  String sameReceiptPriceOf(String name) {
    return 'Harga $name';
  }

  @override
  String get sameReceiptPriceHint =>
      'Ini mungkin total struk. Ubah menjadi harga barang ini saja.';

  @override
  String get scanLabelAction => 'Pindai label perangkat';

  @override
  String get readAgainAction => 'Baca ulang';

  @override
  String get readSheetTitle => 'Detail yang ditemukan';

  @override
  String get readCheckHint =>
      'Bandingkan setiap kode dengan aslinya: 0 dan O, 1 dan I mudah tertukar.';

  @override
  String readCurrentValue(String value) {
    return 'Tersimpan: $value';
  }

  @override
  String get readReceiptTotal => 'Total struk';

  @override
  String get readApply => 'Terapkan';

  @override
  String get readNothing =>
      'Tidak ada detail yang terbaca. Foto yang tajam dan dekat memberi hasil terbaik.';

  @override
  String get readNothingNew =>
      'Tidak ada yang baru: detail ini sudah tersimpan.';

  @override
  String get missingLabel => 'Belum ada';

  @override
  String get missingWarranty => 'Tanpa garansi';

  @override
  String get missingReceipt => 'Tanpa struk';

  @override
  String get missingPhoto => 'Tanpa foto';

  @override
  String get missingSerial => 'Tanpa nomor seri';

  @override
  String healthScore(int percent) {
    return 'Data $percent% lengkap';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count barang tanpa garansi',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count barang tanpa struk',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count barang tanpa foto',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => 'Ringkasan bulanan Anda';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count garansi berakhir dalam $days hari ke depan',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count barang datanya belum lengkap',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => 'Lebih dari 30 hari tanpa cadangan';

  @override
  String get setDigest => 'Ringkasan bulanan';

  @override
  String get setDigestHint =>
      'Setiap tanggal 1, dilewati jika tidak ada yang perlu dilaporkan';

  @override
  String get checkupTitle => 'Periksa sebelum garansi berakhir';

  @override
  String get checkupOk => 'Baik';

  @override
  String get checkupProblem => 'Ada masalah';

  @override
  String get checkupAllGood => 'Semua baik';

  @override
  String get checkupHint => 'Jawab semua poin untuk menyelesaikan.';

  @override
  String get checkupClaim => 'Klaim garansi';

  @override
  String get checkupContactSeller =>
      'Hubungi toko tempat Anda membelinya dan bawa dokumen pembelian yang masih ada.';

  @override
  String get checkupDisclaimer =>
      'Ini adalah saran untuk pemeriksaan sendiri. Ini tidak menggantikan teknisi atau ketentuan garansi produsen. Jangan membongkar perangkat.';

  @override
  String get checkupAllGoodSnack => 'Semuanya terlihat baik';

  @override
  String get notifActionCheck => 'Periksa';

  @override
  String get checkScreen =>
      'Layar tidak memiliki piksel mati, garis, atau noda';

  @override
  String get checkTvSpeakers => 'Speaker jernih, tidak kresek';

  @override
  String get checkTvPorts => 'Port HDMI dan USB mendeteksi perangkat';

  @override
  String get checkTvWifi => 'Wi-Fi tetap tersambung';

  @override
  String get checkTvRemote => 'Remote dan tombol berfungsi';

  @override
  String get checkTouch => 'Layar sentuh merespons di setiap sudut';

  @override
  String get checkBattery => 'Baterai tidak cepat habis atau menggembung';

  @override
  String get checkCharging => 'Pengisian daya stabil';

  @override
  String get checkSoundAndCamera => 'Speaker, mikrofon, dan kamera berfungsi';

  @override
  String get checkKeyboard => 'Keyboard dan touchpad berfungsi';

  @override
  String get checkLaptopPorts => 'Pengisian daya dan semua port berfungsi';

  @override
  String get checkLaptopHeat => 'Kipas tidak berisik dan tidak terlalu panas';

  @override
  String get checkCooling => 'Cepat dingin dan merata';

  @override
  String get checkDripping => 'Unit dalam ruangan tidak meneteskan air';

  @override
  String get checkNoise => 'Tidak ada suara atau getaran yang tidak biasa';

  @override
  String get checkSmell => 'Tidak ada bau yang tidak biasa';

  @override
  String get checkAcRemote => 'Remote dan semua mode berfungsi';

  @override
  String get checkWashCycle => 'Mencuci, membilas, dan memeras sampai selesai';

  @override
  String get checkWaterLeak => 'Tidak ada kebocoran air';

  @override
  String get checkDoorSeal => 'Pintu dan karetnya menutup rapat';

  @override
  String get checkControls => 'Tombol dan panel kontrol berfungsi';

  @override
  String get checkFridgeCold => 'Kulkas dan freezer cukup dingin';

  @override
  String get checkFrost =>
      'Tidak ada penumpukan air atau bunga es yang tidak biasa';

  @override
  String get checkLightAndPanel => 'Lampu dan panel kontrol berfungsi';

  @override
  String get checkLikeNew => 'Berfungsi sebaik saat masih baru';

  @override
  String get checkDamage => 'Tidak ada yang retak, longgar, atau bengkok';

  @override
  String get checkMovingParts => 'Tombol, kunci, dan bagian bergerak berfungsi';

  @override
  String get checkUnusualSigns =>
      'Tidak ada suara, bau, atau panas yang tidak biasa';

  @override
  String get checkAccessories => 'Aksesori bawaannya masih berfungsi';

  @override
  String get claimTitle => 'Ada yang rusak?';

  @override
  String claimRow(String status) {
    return 'Klaim garansi: $status';
  }

  @override
  String get claimStatusDraft => 'Belum dikirim';

  @override
  String get claimStatusSubmitted => 'Terkirim';

  @override
  String get claimStatusResolved => 'Selesai';

  @override
  String get claimStatusRejected => 'Ditolak';

  @override
  String get claimCoverTitle => 'Masih bergaransi?';

  @override
  String get claimCoverOwn => 'Ditanggung garansi barang ini';

  @override
  String claimReturnOpen(String date) {
    return 'Masih bisa dikembalikan sampai $date';
  }

  @override
  String get claimPapersTitle => 'Dokumen';

  @override
  String get claimPaperHave => 'Ada';

  @override
  String get claimPaperMissing => 'Belum ada';

  @override
  String get claimContactTitle => 'Kontak';

  @override
  String claimContactSeller(String retailer) {
    return 'Dibeli di $retailer';
  }

  @override
  String get claimFaultTitle => 'Apa yang rusak';

  @override
  String get claimFaultHint => 'Jelaskan kerusakan dan kapan terjadinya';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'Foto kerusakan ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'Tambah foto';

  @override
  String get kindFaultPhoto => 'Foto kerusakan';

  @override
  String get claimRecordTitle => 'Catat klaim';

  @override
  String get claimFieldStatus => 'Status';

  @override
  String get claimFieldDate => 'Tanggal dikirim';

  @override
  String get claimFieldReference => 'Nomor tiket';

  @override
  String get claimFollowUp => 'Ingatkan saya untuk menindaklanjuti';

  @override
  String get claimFollowUpDate => 'Tanggal pengingat';

  @override
  String get claimFollowUpTitle => 'Tindak lanjuti klaim garansi';

  @override
  String get claimMarkSent => 'Tandai sudah dikirim';

  @override
  String get claimSaved => 'Tersimpan';

  @override
  String get claimClosedSnack => 'Klaim ditutup';

  @override
  String get claimDelete => 'Hapus klaim';

  @override
  String get claimDeleteConfirm => 'Hapus klaim ini beserta foto kerusakannya?';

  @override
  String claimCheckFailed(String text) {
    return 'Bermasalah: $text';
  }

  @override
  String get claimPackTitle => 'Berkas klaim garansi';

  @override
  String get claimPackAction => 'Ekspor berkas';

  @override
  String get claimPackMainWarranty => 'Garansi utama';

  @override
  String get claimPackWarning =>
      'Berkas ini berisi nomor seri, struk, dan foto kerusakan Anda. Bagikan hanya kepada produsen atau toko.';

  @override
  String get claimPackSave => 'Simpan ke perangkat';

  @override
  String get claimLookup => 'Cek garansi di situs produsen';

  @override
  String get claimLookupHint => 'Nomor seri Anda disalin otomatis';

  @override
  String get serviceTitle => 'Riwayat servis';

  @override
  String serviceRow(int count) {
    return 'Riwayat servis ($count)';
  }

  @override
  String get serviceEmptyTitle => 'Belum ada perbaikan';

  @override
  String get serviceEmptyBody =>
      'Catat perbaikan untuk menyimpan tanggal, biaya, dan notanya bersama barang ini.';

  @override
  String get repairTitle => 'Perbaikan';

  @override
  String get repairAdd => 'Tambah perbaikan';

  @override
  String get repairFieldDate => 'Tanggal perbaikan';

  @override
  String get repairFieldDescription => 'Apa yang dikerjakan';

  @override
  String get repairDescriptionHint => 'Contoh: papan daya diganti';

  @override
  String get repairErrDescription => 'Jelaskan apa yang dikerjakan';

  @override
  String get repairMoreDetails => 'Tambah detail';

  @override
  String get repairFieldProvider => 'Diperbaiki oleh';

  @override
  String get repairFieldCost => 'Biaya';

  @override
  String get repairFieldWarrantyEnd => 'Garansi perbaikan sampai';

  @override
  String get repairErrWarrantyEnd => 'Tidak boleh sebelum tanggal perbaikan';

  @override
  String repairWarrantyUntil(String date) {
    return 'Garansi perbaikan sampai $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count dari $max';
  }

  @override
  String get repairAddBill => 'Tambah nota';

  @override
  String get repairSaved => 'Perbaikan disimpan';

  @override
  String get repairDelete => 'Hapus perbaikan';

  @override
  String get repairDeleteConfirm => 'Hapus perbaikan ini beserta notanya?';

  @override
  String get claimRecordRepairTitle => 'Catat perbaikannya?';

  @override
  String get claimRecordRepairBody =>
      'Simpan tanggal, biaya, dan nota perbaikan ini bersama barang.';

  @override
  String get claimRecordRepairSkip => 'Nanti saja';

  @override
  String get notifRepairTitle => 'Garansi perbaikan segera berakhir';

  @override
  String get notifRepairTitleToday => 'Garansi perbaikan berakhir hari ini';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: perbaikan dijamin sampai $date.';
  }

  @override
  String get repairRemindPro => 'Dapatkan pengingat dengan Premium';

  @override
  String get benefitMaintenance => 'Rencana perawatan tanpa batas';

  @override
  String get maintTitle => 'Perawatan';

  @override
  String maintRow(int count) {
    return 'Perawatan ($count)';
  }

  @override
  String get maintSuggestRow => 'Lihat perawatan rutin barang ini';

  @override
  String get maintSuggestHint => 'Saran – dapat Anda ubah';

  @override
  String get maintAdd => 'Tambah';

  @override
  String get maintAddOwn => 'Tambah tugas lain';

  @override
  String maintAdded(String title) {
    return '$title ditambahkan';
  }

  @override
  String get maintEmptyTitle => 'Belum ada rencana perawatan';

  @override
  String get maintEmptyBody =>
      'Tambahkan tugas berulang, seperti pembersihan atau pemeriksaan.';

  @override
  String get maintRecordDate => 'Tanggal dikerjakan';

  @override
  String get maintRecordPlace => 'Dikerjakan oleh';

  @override
  String get maintRecordDelete => 'Hapus catatan perawatan';

  @override
  String get maintRecordDeleteConfirm =>
      'Hapus catatan perawatan ini? Rencananya tetap ada.';

  @override
  String get taskAcFilter => 'Bersihkan filter udara';

  @override
  String get taskAcService => 'Servis lengkap AC';

  @override
  String get taskWaterFilter => 'Ganti filter air';

  @override
  String get taskWaterTank => 'Bersihkan tangki air';

  @override
  String get taskWasherDrum => 'Bersihkan tabung cuci';

  @override
  String get taskWasherFilter => 'Bersihkan filter pembuangan';

  @override
  String get taskFridgeSeal => 'Bersihkan karet pintu';

  @override
  String get taskFridgeCoil => 'Bersihkan kondensor';

  @override
  String get taskTyres => 'Periksa ban';

  @override
  String get taskVehicleService => 'Servis rutin kendaraan';

  @override
  String get taskLaptopVents => 'Bersihkan ventilasi pendingin';

  @override
  String get calendarAdd => 'Tambahkan ke kalender';

  @override
  String calendarEventTitle(String item) {
    return '$item: garansi berakhir';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle => 'Pencadangan otomatis tidak berjalan';

  @override
  String get notifAutoBackupBodyAction =>
      'Buka aplikasi untuk memilih ulang folder cadangan atau memasukkan kata sandi cadangan.';

  @override
  String get notifAutoBackupBodyWaiting =>
      'Sudah 3 hari tidak ada cadangan yang tersimpan. Buka aplikasi untuk memeriksa folder cadangan.';

  @override
  String get benefitAutoBackup =>
      'Pencadangan otomatis, beberapa versi disimpan';

  @override
  String get autoBackupTitle => 'Pencadangan otomatis';

  @override
  String get autoBackupRowOff =>
      'Menyimpan cadangan sendiri ke folder pilihan Anda';

  @override
  String get autoBackupRowPaused => 'Dijeda';

  @override
  String get autoBackupRowNotWorking => 'Tidak berjalan';

  @override
  String get autoBackupIntro =>
      'Smart Warranty menyimpan cadangan terenkripsi ke folder pilihan Anda, setiap hari atau setiap minggu, saat data Anda berubah. Tanpa kata sandi Anda, tidak ada yang bisa membuka file tersebut.';

  @override
  String get autoBackupPausedTitle =>
      'Dijeda setelah kunci enkripsi diatur ulang';

  @override
  String get autoBackupPausedBody =>
      'Cadangan yang sudah ada di folder masih menyimpan foto dan struk Anda. Pulihkan salah satunya dulu jika Anda memerlukannya: cadangan baru akan menggantikan yang lama.';

  @override
  String get autoBackupResume => 'Lanjutkan pencadangan';

  @override
  String get autoBackupNoPremiumTitle => 'Dijeda karena Premium telah berakhir';

  @override
  String get autoBackupNoPremiumBody =>
      'Folder, kata sandi, dan cadangan yang tersimpan tetap disimpan. Pencadangan otomatis berjalan lagi saat Anda memperpanjang Premium.';

  @override
  String get autoBackupFolderLostTitle =>
      'Folder cadangan tidak dapat dijangkau';

  @override
  String get autoBackupFolderLostBody =>
      'Aplikasi tidak lagi punya akses ke folder, atau folder telah dihapus. Pilih folder lagi. Kata sandi Anda tetap sama.';

  @override
  String get autoBackupKeyLostTitle => 'Atur ulang kata sandi cadangan';

  @override
  String get autoBackupKeyLostBody =>
      'Ponsel ini tidak lagi menyimpan kunci cadangan otomatis Anda. Atur kata sandi lagi untuk melanjutkan.';

  @override
  String get autoBackupFailingBody =>
      'Sudah beberapa hari tidak ada cadangan yang bisa disimpan. Periksa apakah folder masih ada dan punya ruang kosong, lalu cadangkan sekarang.';

  @override
  String get autoBackupRetrying =>
      'Cadangan terakhir tidak bisa disimpan. Aplikasi akan mencoba lagi dengan sendirinya.';

  @override
  String get autoBackupOnDeviceTitle => 'Cadangan berada di ponsel ini sendiri';

  @override
  String get autoBackupOnDeviceBody =>
      'Jika ponsel hilang atau rusak, cadangan ikut hilang. Pilih folder di kartu memori, atau folder yang disinkronkan aplikasi lain ke cloud, atau sesekali simpan cadangan di tempat lain.';

  @override
  String autoBackupVersions(int count) {
    return '$count cadangan di folder';
  }

  @override
  String get autoBackupNow => 'Cadangkan sekarang';

  @override
  String get autoBackupRunning => 'Mencadangkan…';

  @override
  String get autoBackupSaved => 'Cadangan disimpan';

  @override
  String get autoBackupUpToDate => 'Sudah yang terbaru';

  @override
  String get autoBackupBusy =>
      'Pencadangan atau pemulihan lain sedang berjalan. Coba lagi sebentar lagi.';

  @override
  String get autoBackupFailed => 'Cadangan tidak bisa disimpan';

  @override
  String get autoBackupOptions => 'Jadwal dan isi';

  @override
  String get autoBackupFrequency => 'Seberapa sering';

  @override
  String get autoBackupDaily => 'Setiap hari';

  @override
  String get autoBackupWeekly => 'Setiap minggu';

  @override
  String get autoBackupKeep => 'Jumlah cadangan yang disimpan';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'Sekitar $size per cadangan × $count';
  }

  @override
  String get autoBackupFolderSection => 'Folder dan kata sandi';

  @override
  String get autoBackupFolder => 'Folder';

  @override
  String get autoBackupChangeFolderTitle => 'Ganti folder?';

  @override
  String get autoBackupChangeFolderBody =>
      'Cadangan di folder saat ini tetap di sana. Aplikasi menyimpan cadangan lengkap ke folder baru.';

  @override
  String get autoBackupChooseFolder => 'Pilih folder';

  @override
  String get autoBackupCheckPassword => 'Periksa kata sandi';

  @override
  String get autoBackupCheckRight => 'Kata sandi benar';

  @override
  String get autoBackupCheckWrong => 'Ini bukan kata sandi cadangan';

  @override
  String get autoBackupChangePassword => 'Ganti kata sandi';

  @override
  String get autoBackupChangePasswordNote =>
      'Kata sandi baru berlaku untuk cadangan yang dibuat mulai sekarang. Cadangan yang sudah ada di folder tetap dibuka dengan kata sandi lama.';

  @override
  String get autoBackupPasswordChanged => 'Kata sandi diganti';

  @override
  String get autoBackupOffTitle => 'Matikan pencadangan otomatis?';

  @override
  String get autoBackupOffBody =>
      'Cadangan yang tersimpan tetap ada di folder. Untuk menyalakannya lagi, Anda perlu mengatur kata sandi dan memilih folder sekali lagi.';

  @override
  String get autoBackupOffConfirm => 'Matikan';

  @override
  String get autoBackupFolderHeading => 'Pilih tempat menyimpan cadangan';

  @override
  String get autoBackupFolderHintOwn =>
      'Buat atau pilih folder tersendiri, misalnya Documents/SmartWarranty.';

  @override
  String get autoBackupFolderHintSafe =>
      'Agar aman jika ponsel hilang, pilih folder di kartu memori, atau folder yang disinkronkan aplikasi lain ke cloud.';

  @override
  String get backupBannerBodyOnDevice =>
      'Cadangan otomatis disimpan di ponsel ini. Simpan satu cadangan lagi di tempat lain.';

  @override
  String get autoBackupNoticeBody =>
      'Tidak ada cadangan baru yang disimpan sampai Anda memeriksanya.';

  @override
  String get autoBackupInvite => 'Nyalakan pencadangan otomatis';

  @override
  String get diagnosticsAutoBackupError => 'Kesalahan pencadangan otomatis';

  @override
  String get ownershipTitle => 'Biaya kepemilikan';

  @override
  String get ownershipLocked =>
      'Lihat biaya sebenarnya barang Anda dengan Premium';

  @override
  String get ownershipOpen => 'Lihat detail';

  @override
  String get ownershipSpent => 'Total pengeluaran';

  @override
  String get ownershipPurchase => 'Pembelian';

  @override
  String ownershipPerYear(String amount) {
    return '$amount per tahun';
  }

  @override
  String get ownershipByYear => 'Pengeluaran per tahun';

  @override
  String get ownershipByCategory => 'Pengeluaran per kategori';

  @override
  String get ownershipNoDate => 'Tanpa tanggal';

  @override
  String ownershipCovered(String percent) {
    return '$percent dari nilai pembelian masih bergaransi';
  }

  @override
  String get ownershipItems => 'Barang menurut biaya per tahun';

  @override
  String get ownershipEstimate => 'Perkiraan nilai saat ini';

  @override
  String get ownershipEstimateNote =>
      'Perkiraan yang menurunkan harga secara merata selama masa pakai kategorinya. Ini bukan penilaian resmi.';

  @override
  String ownershipUndated(String items) {
    return '$items tanpa tanggal pembelian tidak diperkirakan';
  }

  @override
  String get ownershipLifetimes => 'Masa pakai barang';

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
    return 'Perbaikan sudah menghabiskan $percent dari harga beli. Bandingkan dengan harga barang baru.';
  }

  @override
  String get benefitOwnership =>
      'Biaya kepemilikan: perbaikan, perawatan, dan nilai';
}
