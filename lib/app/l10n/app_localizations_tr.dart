// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'Ana sayfa';

  @override
  String get homeEmpty => 'Henüz eşya yok';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get categoriesAndRooms => 'Kategoriler ve odalar';

  @override
  String get categoriesTab => 'Kategoriler';

  @override
  String get roomsTab => 'Odalar';

  @override
  String get unnamedItem => 'Adsız';

  @override
  String get uncategorized => 'Kategorisiz';

  @override
  String get createNew => 'Yeni oluştur';

  @override
  String get searchHint => 'Ara';

  @override
  String get noResults => 'Eşleşme yok';

  @override
  String get actionRename => 'Yeniden adlandır';

  @override
  String get actionHide => 'Gizle';

  @override
  String get actionUnhide => 'Göster';

  @override
  String get actionDelete => 'Sil';

  @override
  String get actionCancel => 'İptal';

  @override
  String get actionSave => 'Kaydet';

  @override
  String get hiddenBadge => 'Gizli';

  @override
  String get newCategoryTitle => 'Yeni kategori';

  @override
  String get newRoomTitle => 'Yeni oda';

  @override
  String get renameTitle => 'Yeniden adlandır';

  @override
  String get nameLabel => 'Ad';

  @override
  String get errNameRequired => 'Ad gerekli';

  @override
  String get errNameTooLong => 'Ad en fazla 40 karakter olabilir';

  @override
  String get errNameDuplicate => 'Bu ad zaten kullanılıyor';

  @override
  String get errGeneric => 'Bir sorun oluştu. Lütfen tekrar deneyin.';

  @override
  String deleteTitle(String name) {
    return '“$name” silinsin mi?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eşya Kategorisiz’e taşınacak.',
      one: '1 eşya Kategorisiz’e taşınacak.',
      zero: 'Hiçbir eşya etkilenmeyecek.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'TV';

  @override
  String get catMobile => 'Telefon';

  @override
  String get catLaptop => 'Bilgisayar';

  @override
  String get catAirConditioner => 'Klima';

  @override
  String get catWashingMachine => 'Çamaşır makinesi';

  @override
  String get catRefrigerator => 'Buzdolabı';

  @override
  String get catWaterPurifier => 'Su arıtma cihazı';

  @override
  String get catVehicle => 'Araç';

  @override
  String get catElectrical => 'Elektrik / inverter';

  @override
  String get catFurniture => 'Mobilya';

  @override
  String get catTools => 'Aletler';

  @override
  String get catJewelry => 'Mücevher';

  @override
  String get catOther => 'Diğer';

  @override
  String get roomLiving => 'Oturma odası';

  @override
  String get roomBedroom => 'Yatak odası';

  @override
  String get roomKitchen => 'Mutfak';

  @override
  String get roomBathroom => 'Banyo';

  @override
  String get roomOffice => 'Ev ofisi';

  @override
  String get roomGarage => 'Garaj';

  @override
  String get roomBalcony => 'Balkon';

  @override
  String get itemFormNewTitle => 'Eşya ekle';

  @override
  String get itemFormEditTitle => 'Eşyayı düzenle';

  @override
  String get closeTooltip => 'Kapat';

  @override
  String get fieldName => 'Eşya adı';

  @override
  String get requiredMark => 'zorunlu';

  @override
  String get fieldCategory => 'Kategori';

  @override
  String get fieldRoom => 'Oda';

  @override
  String get sectionPurchase => 'Satın alma';

  @override
  String get fieldPurchaseDate => 'Satın alma tarihi';

  @override
  String get fieldPrice => 'Fiyat';

  @override
  String get fieldCurrency => 'Para birimi';

  @override
  String get fieldRetailer => 'Satıcı';

  @override
  String get sectionWarranty => 'Garanti';

  @override
  String get modeMonths => 'Ay';

  @override
  String get modeUntil => 'Bitiş tarihi';

  @override
  String get fieldMonths => 'Ay';

  @override
  String get monthsSuffix => 'ay';

  @override
  String get fieldExpiryDate => 'Garanti bitiş tarihi';

  @override
  String warrantyExpires(String date) {
    return 'Bitiş: $date';
  }

  @override
  String get sectionProduct => 'Ürün bilgileri';

  @override
  String get fieldBrand => 'Marka';

  @override
  String get fieldModel => 'Model';

  @override
  String get fieldSerial => 'Seri numarası';

  @override
  String get fieldBarcode => 'Barkod';

  @override
  String get fieldInvoiceNo => 'Fatura numarası';

  @override
  String get fieldNotes => 'Notlar';

  @override
  String get clearDate => 'Tarihi temizle';

  @override
  String get errItemNameTooLong => 'Ad en fazla 160 karakter olabilir';

  @override
  String get errPurchaseInFuture => 'Satın alma tarihi gelecekte olamaz';

  @override
  String get errNeedPurchaseDate =>
      'Bitiş tarihini hesaplamak için satın alma tarihi gerekli';

  @override
  String get errEndBeforePurchase =>
      'Bitiş tarihi satın alma tarihinden önce olamaz';

  @override
  String get errPriceNegative => 'Fiyat negatif olamaz';

  @override
  String get errPriceInvalid => 'Geçerli bir tutar girin';

  @override
  String get errMonthsRange => '0 ile 600 arasında ay girin';

  @override
  String errFieldTooLong(int max) {
    return 'Çok uzun (en fazla $max karakter)';
  }

  @override
  String get discardTitle => 'Değişiklikler silinsin mi?';

  @override
  String get discardKeepEditing => 'Düzenlemeye devam et';

  @override
  String get discardConfirm => 'Sil';

  @override
  String get draftFoundTitle => 'Kaydedilmemiş bir taslağınız var';

  @override
  String get draftRestore => 'Geri yükle';

  @override
  String get saveErrNotFound => 'Bu eşya artık yok.';

  @override
  String get saveErrStale =>
      'Bu eşya başka bir yerde değiştirildi. Geri dönüp yeniden açın.';

  @override
  String get saveErrCrypto => 'Şifreli veriler korunamadı veya okunamadı.';

  @override
  String get saveErrStorage => 'Depolama alanı yetersiz.';

  @override
  String get loadErrCrypto =>
      'Şifreli veriler okunamıyor. Yedekten geri yükleyin.';

  @override
  String get loadErrNotFound => 'Eşya bulunamadı.';

  @override
  String get navReminders => 'Hatırlatıcılar';

  @override
  String get navReports => 'Raporlar';

  @override
  String get emptyHomeTitle => 'En pahalı eşyanızla başlayın';

  @override
  String get emptyHomeBody =>
      'İlk eşyanızı ekleyin; Smart Warranty garantisini takip eder ve bitmeden önce sizi uyarır.';

  @override
  String get emptyHomeAction => 'Eşya ekle';

  @override
  String get homeGreetingMorning => 'Günaydın';

  @override
  String get homeGreetingNoon => 'İyi öğlenler';

  @override
  String get homeGreetingAfternoon => 'İyi günler';

  @override
  String get homeGreetingEvening => 'İyi akşamlar';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'Eşya ekle';

  @override
  String get quickAddScanReceipt => 'Fişi tara';

  @override
  String get quickAddScanReceiptHint => 'Ad, tarih ve fiyatı doldurur';

  @override
  String get quickAddManual => 'Elle gir';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu ay $count ücretsiz tarama hakkı kaldı',
      one: 'Bu ay 1 ücretsiz tarama hakkı kaldı',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => 'Bu ay ücretsiz tarama hakkı kalmadı';

  @override
  String quickAddOcrBadge(int count) {
    return '$count hak kaldı';
  }

  @override
  String get quickAddManualHint => 'Sadece adı yazın';

  @override
  String get quickAddPickPhoto => 'Fotoğraf';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr => 'Dosya eklenecek, otomatik okunmayacak';

  @override
  String get receiptTip => 'Fişi koyu bir yüzeye, iyi ışıkta koyun';

  @override
  String get cameraPrimerBody =>
      'Fişi fotoğraflamak için kamera erişimine izin verilsin mi? Fotoğraf cihazınızda kalır.';

  @override
  String get cameraDeniedBody =>
      'Kamera erişimi verilmedi. Yine de var olan bir fotoğrafı seçebilirsiniz.';

  @override
  String get cameraBlockedBody =>
      'Kamera erişimi kapalı. Sistem ayarlarından açın veya var olan bir fotoğrafı seçin.';

  @override
  String get cameraAllow => 'İzin ver';

  @override
  String get cameraChoosePhoto => 'Fotoğraf seç';

  @override
  String get openSettings => 'Ayarları aç';

  @override
  String get actionClose => 'Kapat';

  @override
  String get fabAddItem => 'Eşya ekle';

  @override
  String itemDeleted(String name) {
    return '$name silindi';
  }

  @override
  String get actionUndo => 'Geri al';

  @override
  String get actionRestore => 'Geri yükle';

  @override
  String get recentlyDeletedTitle => 'Son silinenler';

  @override
  String get recentlyDeletedEmpty => 'Silinen bir şey yok';

  @override
  String get recentlyDeletedNote =>
      'Silinen eşyalar 30 gün saklanır, böylece geri yükleyebilirsiniz.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün kaldı',
      one: '1 gün kaldı',
    );
    return '$date tarihinde silindi · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return '$name geri yüklendi';
  }

  @override
  String restoreItemSemantics(String name) {
    return '$name öğesini geri yükle';
  }

  @override
  String get actionEdit => 'Düzenle';

  @override
  String menuActionsFor(String name) {
    return 'İşlemler: $name';
  }

  @override
  String get menuActions => 'İşlemler';

  @override
  String get statusActive => 'Garantili';

  @override
  String get statusExpiringSoon => 'Yakında bitiyor';

  @override
  String get statusExpired => 'Bitti';

  @override
  String get statusNone => 'Garanti bilgisi yok';

  @override
  String get remainingLastDay => 'Garantinin son günü bugün';

  @override
  String get expiredYesterday => 'Dün bitti';

  @override
  String get warrantyNoInfo => 'Henüz garanti bilgisi yok';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ay',
      one: '1 ay',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yıl',
      one: '1 yıl',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return '$text kaldı';
  }

  @override
  String expiredAgo(String text) {
    return '$text önce bitti';
  }

  @override
  String get attachStripLabel => 'Ekler';

  @override
  String get attachAddPhoto => 'Fotoğraf';

  @override
  String get attachAddReceipt => 'Fiş';

  @override
  String get attachSheetTitle => 'Dosya ekle';

  @override
  String get attachKindHeading => 'Dosya türü';

  @override
  String get kindPhoto => 'Fotoğraf';

  @override
  String get kindReceipt => 'Fiş';

  @override
  String get kindWarrantyCard => 'Garanti belgesi';

  @override
  String get kindManual => 'Kullanım kılavuzu';

  @override
  String get kindServiceBill => 'Servis faturası';

  @override
  String get kindOther => 'Diğer';

  @override
  String get attachSourceCamera => 'Fotoğraf çek';

  @override
  String get attachSourceGallery => 'Fotoğraf seç';

  @override
  String get attachSourcePdf => 'PDF seç';

  @override
  String get attachRemove => 'Dosyayı kaldır';

  @override
  String get attachProcessing => 'Dosya işleniyor';

  @override
  String get actionProcessing => 'İşleniyor';

  @override
  String get attachErrStorageFull =>
      'Depolama alanı dolu. Yer açıp tekrar deneyin.';

  @override
  String get attachErrTooLarge => 'Bu dosya çok büyük (en fazla 25 MB).';

  @override
  String get attachErrUnsupported =>
      'Yalnızca JPEG, PNG, WebP ve PDF dosyaları desteklenir.';

  @override
  String get attachErrCorrupt => 'Bu dosya okunamadı.';

  @override
  String get attachErrNotFound => 'Dosya bulunamadı.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eşya kaydedildi ancak $count dosya eklenemedi.',
      one: 'Eşya kaydedildi ancak 1 dosya eklenemedi.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'Kopyasını oluştur';

  @override
  String get actionShareInfo => 'Bilgileri paylaş';

  @override
  String savedNamed(String name) {
    return '$name kaydedildi';
  }

  @override
  String get itemDuplicated => 'Eşyanın kopyası oluşturuldu';

  @override
  String get openInvoice => 'Fişi aç';

  @override
  String get addWarrantyInfo => 'Garanti ekle';

  @override
  String get detailSectionProduct => 'Ürün';

  @override
  String get serialShow => 'Göster';

  @override
  String get serialHide => 'Gizle';

  @override
  String get serialCopy => 'Kopyala';

  @override
  String get serialCopied => 'Seri numarası kopyalandı';

  @override
  String itemCopyName(String name) {
    return '$name (kopya)';
  }

  @override
  String attachGridTitle(int count) {
    return 'Fotoğraflar ve belgeler ($count)';
  }

  @override
  String get viewerActionShare => 'Paylaş';

  @override
  String get viewerActionChangeKind => 'Türü değiştir';

  @override
  String get viewerChangeKindTitle => 'Dosya türünü değiştir';

  @override
  String get viewerEncryptedNote =>
      'Dosyalar bu cihazda şifrelenir. Paylaştığınızda şifresi çözülmüş bir kopya gönderilir.';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return 'Sayfa $page';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return 'Sayfa $page/$total';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return 'Sayfa $page / $total';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'Yalnızca ilk $count sayfa gösteriliyor';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, dosya $index / $total';
  }

  @override
  String get homeSearchHint => 'Eşya, marka, seri numarası ara…';

  @override
  String get clearSearch => 'Aramayı temizle';

  @override
  String get filterAll => 'Tümü';

  @override
  String get sortLabel => 'Sırala';

  @override
  String get sortExpiry => 'Önce bitecekler';

  @override
  String get sortName => 'Ad';

  @override
  String get sortPurchaseDate => 'Satın alma tarihi';

  @override
  String get sortPrice => 'Fiyat';

  @override
  String get noMatchesTitle => 'Eşya bulunamadı';

  @override
  String get clearFilters => 'Filtreleri temizle';

  @override
  String get settingsExpiringTitle => '“Yakında bitiyor” eşiği';

  @override
  String get settingsExpiringHint =>
      'Garantisi bu kadar gün içinde biten eşyalar yakında bitiyor sayılır.';

  @override
  String get attentionTitle => 'Dikkat gerektirenler';

  @override
  String get overviewSubtitle => 'Tüm garantileriniz tek yerde';

  @override
  String get ringCaption => 'garantide';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return 'Tarihli eşyaların %$percent kadarı garantide, $tracked eşyadan $inWarranty: $active uzun süre geçerli, $soon yakında bitecek, $expired bitti';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return 'Tarihli $tracked eşyadan $inWarranty tanesi garantide';
  }

  @override
  String get overviewLegendActive => 'Uzun süre geçerli';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count, filtrelemek için dokunun';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eşya',
      one: '1 eşya',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'Satın alınan eşyaların toplam değeri';

  @override
  String get reportsAddPrice =>
      'Toplam değeri görmek için satın alma fiyatı ekleyin';

  @override
  String reportsActive(int count) {
    return 'Garantili: $count';
  }

  @override
  String get reportsTimelineTitle => 'Önümüzdeki 12 ayda biten garantiler';

  @override
  String reportsTimelinePeak(String month, int count) {
    return 'En yüksek: $month, $count eşya';
  }

  @override
  String get reportsTimelineNone => 'Önümüzdeki 12 ayda biten garanti yok';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'Sonraki 12 ayda biten garantilerin sütun grafiği. Aşağıdaki tabloda tüm aylar listelenir.';

  @override
  String get reportsTableToggle => 'Tablo olarak göster';

  @override
  String get reportsTableMonth => 'Ay';

  @override
  String get reportsTableCount => 'Biten eşyalar';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: $count eşya';
  }

  @override
  String get reportsBreakdownTitle => 'Odaya göre';

  @override
  String get benefitBreakdown => 'Odaya ve kategoriye göre değer dağılımı';

  @override
  String get reportsBreakdownByCategory => 'Kategoriye göre';

  @override
  String get reportsNoRoom => 'Odasız';

  @override
  String reportsBreakdownRest(int count) {
    return 'Diğer ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return 'Başka para birimlerindeki $items dahil değil';
  }

  @override
  String get reportsBreakdownLocked => 'Premium ile her odanın değerini görün';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => 'Sigorta için PDF raporu dışa aktar';

  @override
  String get reportPdfTitle => 'Sigorta için garanti raporu';

  @override
  String reportPdfGenerated(String date) {
    return 'Oluşturulma tarihi: $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'Sahibi: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'Eşya: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'Garantili: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'Toplam değer: $amount';
  }

  @override
  String get reportPdfColumnItem => 'Eşya';

  @override
  String get reportPdfColumnBrandModel => 'Marka / model';

  @override
  String get reportPdfColumnSerial => 'Seri no';

  @override
  String get reportPdfColumnPurchased => 'Satın alma';

  @override
  String get reportPdfColumnPrice => 'Fiyat';

  @override
  String get reportPdfColumnStatus => 'Garanti';

  @override
  String get reportPdfAppendix => 'Ek: fişler';

  @override
  String reportPdfReceiptOf(String name) {
    return 'Fiş: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return '$count görsel bu rapora eklenemedi';
  }

  @override
  String get reportPdfFooter => 'Fiyatlar sahibi tarafından girildiği gibidir';

  @override
  String reportPdfPage(String page, String total) {
    return 'Sayfa $page / $total';
  }

  @override
  String get reportExportTitle => 'Sigorta PDF raporu';

  @override
  String get reportScopeTitle => 'Neler dahil edilsin';

  @override
  String get reportScopeStatus => 'Durum';

  @override
  String get reportScopePick => 'Seç…';

  @override
  String get reportOptPhotos => 'Eşya fotoğraflarını ekle';

  @override
  String get reportOptReceipts => 'Fişleri eke ekle';

  @override
  String get reportOptMask => 'Seri numaralarını gizle';

  @override
  String get reportOptMaskHint => 'Yalnızca son 4 karakter gösterilir';

  @override
  String get reportOptOwner => 'Sahibinin adı (isteğe bağlı)';

  @override
  String get reportPreviewTitle => '1. sayfa önizlemesi';

  @override
  String get reportPreviewEmpty => 'Bu kapsamda eşya yok';

  @override
  String get reportPreviewFailed => 'Önizleme gösterilemedi';

  @override
  String get reportExportAction => 'Dışa aktar ve paylaş';

  @override
  String reportGenerating(int done, int total) {
    return 'PDF oluşturuluyor… $done/$total eşya';
  }

  @override
  String get reportFontJapanese => 'Japonca';

  @override
  String get reportFontKorean => 'Korece';

  @override
  String get reportFontChineseSimplified => 'Basitleştirilmiş Çince';

  @override
  String get reportFontChineseTraditional => 'Geleneksel Çince';

  @override
  String get reportFontNeededTitle => 'Yazı tipi indirilsin mi?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'Bu raporun metnini göstermek için $fonts yazı tipi ($size) gerekiyor. Bir kez indirilir ve bu cihazda saklanır.';
  }

  @override
  String get reportFontDownload => 'İndir';

  @override
  String reportFontDownloading(int percent) {
    return 'Yazı tipi indiriliyor… %$percent';
  }

  @override
  String get reportFontFailedTitle => 'Yazı tipi indirilemedi';

  @override
  String get reportFontFailedBody =>
      'Şimdi dışa aktarabilirsiniz, ancak bazı karakterler kutu olarak görünebilir.';

  @override
  String get reportFontExportAnyway => 'Yine de dışa aktar';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return '$fonts yazı tipi ($size) dışa aktarırken indirilecek.';
  }

  @override
  String reportSkippedSnack(int count) {
    return '$count görsel rapora eklenemedi';
  }

  @override
  String get reportExportFailed => 'PDF oluşturulamadı';

  @override
  String get notifChannelWarranty => 'Garanti hatırlatıcıları';

  @override
  String get notifChannelMaintenance => 'Bakım';

  @override
  String get notifChannelCustom => 'Özel hatırlatıcılar';

  @override
  String get notifTitleLastDay => 'Garantinin son günü bugün';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Garantinin bitmesine $days gün kaldı',
      one: 'Garantinin bitmesine 1 gün kaldı',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'Garanti yakında bitiyor';

  @override
  String notifBodyLastDay(String item) {
    return '$item: bugün kontrol edin';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: kontrol edin, gerekirse garantiden yararlanın';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: garanti $date tarihinde bitiyor ($days gün kaldı). Öncesinde kontrol etmek ister misiniz?';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count garanti yakında bitiyor';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: bugün';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: $days gün kaldı';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody =>
      'Bir garanti yakında bitiyor. Görmek için uygulamayı açın.';

  @override
  String get notifGroupHiddenBody => 'Görmek için uygulamayı açın.';

  @override
  String get notifActionView => 'Görüntüle';

  @override
  String get notifActionSnoozeSevenDays => '7 gün ertele';

  @override
  String get notifActionSnoozeToLastDay => 'Son güne ertele';

  @override
  String get notifActionDone => 'Tamam';

  @override
  String get notifActionMute => 'Hatırlatmayı durdur';

  @override
  String remSegUpcoming(int count) {
    return 'Yaklaşanlar ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'Geciken ($count)';
  }

  @override
  String get remSegDone => 'Tamamlanan';

  @override
  String get remGroupToday => 'Bugün';

  @override
  String get remGroupThisWeek => 'Bu hafta';

  @override
  String get remGroupThisMonth => 'Bu ay';

  @override
  String get remGroupLater => 'Daha sonra';

  @override
  String remNextDates(String dates) {
    return 'Diğer hatırlatmalar: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'Bitiş: $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'Sonraki hatırlatma: $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'Hatırlatıldı: $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'Tamamlandı olarak işaretlendi ($milestone)';
  }

  @override
  String get remActionDone => 'Tamam';

  @override
  String get remDoneSnack => 'Tamamlandı olarak işaretlendi';

  @override
  String get remSnoozedSevenDays => '7 gün ertelendi';

  @override
  String get remSnoozedToLastDay => 'Son güne ertelendi';

  @override
  String get remEmptyUpcoming => 'Yaklaşan hatırlatıcı yok';

  @override
  String get remEmptyUpcomingBody =>
      'Garanti ve özel hatırlatıcılar burada görünür.';

  @override
  String get remEmptyOverdue => 'Geciken hatırlatıcı yok';

  @override
  String get remEmptyOverdueBody =>
      'Tarihi geçmiş ve tamamlanmamış hatırlatıcılar burada görünür.';

  @override
  String get remEmptyDone => 'Tamamlanan hatırlatıcı yok';

  @override
  String get remEmptyDoneBody =>
      'Tamamlandı olarak işaretlediğiniz hatırlatıcılar burada görünür.';

  @override
  String remBadgeLabel(int count) {
    return 'Dikkat gerektiren hatırlatıcı: $count';
  }

  @override
  String get setRemSection => 'Hatırlatıcılar';

  @override
  String get setRemEnabled => 'Garanti hatırlatıcıları';

  @override
  String get setRemOffsets => 'Varsayılan hatırlatma günleri';

  @override
  String get setRemTime => 'Hatırlatma saati';

  @override
  String remOffsetsValue(String days) {
    return '$days gün önce';
  }

  @override
  String get remOffsetsSheetHint =>
      'Garanti bitmeden ne zaman hatırlatılacağını seçin.';

  @override
  String get remOffsetOnDay => 'Son gün';

  @override
  String get remOffsetsUseDefault => 'Varsayılanı kullan';

  @override
  String get remOffsetsNeedOne => 'En az birini seçin';

  @override
  String get formRemSection => 'Hatırlatıcılar';

  @override
  String get formRemSwitch => 'Bu garantiyi bana hatırlat';

  @override
  String formRemOffsets(String value) {
    return 'Şu kadar önce hatırlat: $value gün';
  }

  @override
  String detailRemRow(int count) {
    return 'Hatırlatıcılar (yaklaşan: $count)';
  }

  @override
  String get detailRemOff => 'Garanti hatırlatıcıları: kapalı';

  @override
  String get remBannerOff => 'Bildirimler kapalı';

  @override
  String get remBannerEnable => 'Aç';

  @override
  String get primerTitle => 'Zamanında hatırlatma alın';

  @override
  String get primerBody =>
      'Smart Warranty, garanti bitmeden önce size bildirim gönderebilir. Hatırlatıcılar bu cihazda kalır.';

  @override
  String get primerBodyReminder =>
      'Smart Warranty, bir hatırlatıcının zamanı geldiğinde size bildirim gönderebilir. Hatırlatıcılar bu cihazda kalır.';

  @override
  String get primerAllow => 'İzin ver';

  @override
  String get primerLater => 'Şimdi değil';

  @override
  String get notifHiddenCustomBody =>
      'Bir hatırlatıcınız var. Görmek için uygulamayı açın.';

  @override
  String get remAdd => 'Hatırlatıcı ekle';

  @override
  String get remDeletedSnack => 'Hatırlatıcı silindi';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Her $days günde bir tekrarlanır',
      one: 'Her gün tekrarlanır',
    );
    return '$_temp0';
  }

  @override
  String get remFormNewTitle => 'Yeni hatırlatıcı';

  @override
  String get remFormEditTitle => 'Hatırlatıcıyı düzenle';

  @override
  String get remFieldItem => 'Eşya';

  @override
  String get remFieldTitle => 'Başlık';

  @override
  String get remFieldDate => 'Tarih';

  @override
  String get remFieldTime => 'Saat';

  @override
  String get remFieldRepeat => 'Tekrar';

  @override
  String get remRepeatNone => 'Tekrarlanmaz';

  @override
  String get remRepeatEveryN => 'Gün aralığı';

  @override
  String get remRepeatDaysField => 'Hatırlatıcılar arası gün sayısı';

  @override
  String get remErrItem => 'Bir eşya seçin';

  @override
  String get remNoItemsTitle => 'Önce bir eşya ekleyin';

  @override
  String get remNoItemsBody =>
      'Bir hatırlatıcı bir eşyaya aittir. Önce eşya ekleyin, sonra hatırlatıcıyı ayarlayın.';

  @override
  String get remErrTitle => 'Bir başlık girin';

  @override
  String get remErrTitleLong => 'En fazla 80 karakter kullanın';

  @override
  String get remErrDate => 'Bir tarih seçin';

  @override
  String get remErrPast => 'Bugünü veya sonraki bir tarihi seçin';

  @override
  String get remErrRepeat => '1 ile 365 arasında bir sayı girin';

  @override
  String get scanReviewTitle => 'Bilgileri gözden geçirin';

  @override
  String get scanDiscardTitle => 'Taranan bilgiler silinsin mi?';

  @override
  String get scanReading => 'Fiş okunuyor…';

  @override
  String scanFoundCount(int count) {
    return '$count bilgi bulundu';
  }

  @override
  String get scanFromReceipt => 'Fişten';

  @override
  String get scanTapToEnter => '—  (girmek için dokunun)';

  @override
  String scanReceiptSays(String value) {
    return 'Fişte yazan: $value';
  }

  @override
  String get scanUseValue => 'Kullan';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'Geçen sefer $name için $duration girmiştiniz';
  }

  @override
  String get scanNothingRead =>
      'Fişteki metin okunamadı. Bilgileri elle girebilirsiniz; fotoğraf eklendi.';

  @override
  String get scanRetake => 'Yeniden çek';

  @override
  String get scanMoreDetails => 'Daha fazla ayrıntı';

  @override
  String get scanZoomReceipt => 'Fiş fotoğrafını yakınlaştır';

  @override
  String get quickAddScanCode => 'Kod tara';

  @override
  String get codeScanTitle => 'Kod tara';

  @override
  String get codeScanHint => 'Kamerayı bir barkoda veya QR koduna doğrultun';

  @override
  String get codeManual => 'Kodu elle gir';

  @override
  String get codeManualLabel => 'Kod';

  @override
  String get codeFlashTooltip => 'Flaş';

  @override
  String get codeCameraError =>
      'Kamera başlatılamadı. Kodu yine de elle girebilirsiniz.';

  @override
  String codeMatchTitle(String name) {
    return '$name zaten kayıtlı';
  }

  @override
  String get codeUseAsSerial => 'Seri numarası olarak kullanılsın mı?';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'Kod bir seri numarasına benziyor: $serial';
  }

  @override
  String get codeNotSerial => 'Hayır';

  @override
  String get codePrimerBody =>
      'Kod taramak için kamera erişimine izin verilsin mi? Hiçbir şey cihazınızdan ayrılmaz.';

  @override
  String get codeDeniedBody =>
      'Kamera erişimi verilmedi, bu yüzden kodlar taranamıyor.';

  @override
  String get codeBlockedBody =>
      'Kamera erişimi kapalı. Kod taramak için sistem ayarlarından açın.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => 'Ev eşyalarınız için tam koruma';

  @override
  String get benefitItems => 'Sınırsız eşya';

  @override
  String get benefitPdf => 'Sigorta için PDF raporları';

  @override
  String get benefitBackup => 'Fotoğraf ve fişlerle yedekleme';

  @override
  String get benefitAppLock => 'Uygulama kilidi';

  @override
  String get benefitOcr => 'Sınırsız fiş tarama';

  @override
  String get benefitAttachments => 'Eşya başına sınırsız dosya';

  @override
  String get benefitCsv => 'CSV dışa aktarma';

  @override
  String get planYearly => 'Yıllık plan';

  @override
  String get planMonthly => 'Aylık plan';

  @override
  String get planLifetime => 'Ömür boyu';

  @override
  String pricePerYear(String price) {
    return '$price/yıl';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/ay';
  }

  @override
  String paywallSave(int percent) {
    return '%$percent tasarruf';
  }

  @override
  String paywallTrialDays(int days) {
    return '$days gün ücretsiz deneme';
  }

  @override
  String get paywallTrialGeneric => 'Ücretsiz deneme';

  @override
  String paywallCtaTrialDays(int days) {
    return '$days gün ücretsiz dene';
  }

  @override
  String get paywallCtaTrial => 'Ücretsiz dene';

  @override
  String get paywallCtaBuy => 'Satın al';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return '$days günlük denemeden sonra iptal edene kadar $price ücretle otomatik olarak yenilenir. Google Play’den istediğiniz zaman iptal edebilirsiniz.';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'Ücretsiz denemeden sonra iptal edene kadar $price ücretle otomatik olarak yenilenir. Google Play’den istediğiniz zaman iptal edebilirsiniz.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. İptal edene kadar otomatik olarak yenilenir. Google Play’den istediğiniz zaman iptal edebilirsiniz.';
  }

  @override
  String get paywallLifetimeTerms =>
      'Tek seferlik ödeme, otomatik yenileme yok.';

  @override
  String get paywallClose => 'Kapat';

  @override
  String get paywallRestore => 'Satın alımları geri yükle';

  @override
  String get paywallTerms => 'Koşullar';

  @override
  String get paywallPrivacy => 'Gizlilik';

  @override
  String get paywallOfferingError => 'Planlar yüklenemedi.';

  @override
  String get paywallBuying => 'Satın alma işleniyor';

  @override
  String get paywallPending =>
      'Satın alma beklemede. Premium, tamamlandığında etkinleşir.';

  @override
  String get paywallFailed =>
      'Satın alma tamamlanamadı. Lütfen daha sonra tekrar deneyin.';

  @override
  String get paywallWelcomeTitle => 'Premium\'a hoş geldiniz';

  @override
  String get paywallContinue => 'Devam';

  @override
  String get restoreDone => 'Premium geri yüklendi.';

  @override
  String get restoreNone => 'Geri yüklenecek satın alma bulunamadı.';

  @override
  String get restoreFailed =>
      'Geri yükleme başarısız oldu. Verileriniz değişmedi.';

  @override
  String get purchaseRestoreFailed =>
      'Satın alımlar geri yüklenemedi. Bağlantını kontrol edip tekrar dene.';

  @override
  String get restoreBackupAction => 'Yedeği geri yükle';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Premium’u gör';

  @override
  String itemsLimitTitle(int limit) {
    return 'Ücretsiz eşya hakkınızın $limit/$limit kısmını kullandınız';
  }

  @override
  String get itemsLimitBody =>
      'İstediğiniz kadar eşya eklemek için Premium’a geçin. Mevcut eşyalarınız olduğu gibi kalır.';

  @override
  String get settingsSecuritySection => 'Güvenlik';

  @override
  String get lockSettingTitle => 'Uygulama kilidi';

  @override
  String get lockAutoLockTitle => 'Şu süre sonra kilitle';

  @override
  String get lockTimeoutImmediate => 'Hemen';

  @override
  String get lockTimeout1m => '1 dakika';

  @override
  String get lockTimeout5m => '5 dakika';

  @override
  String get lockScreenTitle => 'Smart Warranty kilitli';

  @override
  String get lockScreenBody =>
      'Açmak için parmak izinizi, yüzünüzü veya ekran kilidini kullanın. İçerik son uygulamalar ekranında gizlenir.';

  @override
  String get lockUnlock => 'Kilidi aç';

  @override
  String get lockAuthReasonUnlock => 'Smart Warranty kilidini aç';

  @override
  String get lockAuthReasonEnable => 'Uygulama kilidini açmak için onaylayın';

  @override
  String get lockAuthReasonDisable =>
      'Uygulama kilidini kapatmak için onaylayın';

  @override
  String get lockEnableTitle => 'Uygulama kilidini aç';

  @override
  String get lockEnableBody =>
      'Uygulama kilidi açıkken bildirimlerde eşya adları gösterilmez. Uygulama kilidi yalnızca başkalarının uygulamayı açmasını engeller; ek şifreleme sağlamaz.';

  @override
  String get lockEnableConfirm => 'Aç';

  @override
  String get lockNoScreenLockTitle => 'Önce bir ekran kilidi ayarlayın';

  @override
  String get lockNoScreenLockBody =>
      'Uygulama kilidi telefonunuzun ekran kilidini kullanır. Sistem ayarlarından bir tane ayarlayıp tekrar deneyin.';

  @override
  String get lockOpenSecuritySettings => 'Güvenlik ayarlarını aç';

  @override
  String get lockTurnedOffTitle => 'Uygulama kilidi kapatıldı';

  @override
  String get lockTurnedOffBody =>
      'Telefonunuzda artık ekran kilidi yok, bu yüzden uygulama kilidi kapatıldı. Bir ekran kilidi ayarlayın ve uygulama kilidini Ayarlar\'dan yeniden açın.';

  @override
  String get settingsUpgradeShort => 'Yükselt';

  @override
  String get settingsManageShort => 'Yönet';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '$used/$limit ücretsiz eşya kullanıldı';
  }

  @override
  String get backupLastToday => 'Bugün';

  @override
  String backupLastDaysAgo(int count) {
    return '$count gün önce';
  }

  @override
  String get backupLastNever => 'Hiç';

  @override
  String get settingsPremiumActive => 'Premium etkin';

  @override
  String get settingsPremiumLifetime => 'Ömür boyu';

  @override
  String settingsPremiumUntil(String date) {
    return 'Geçerlilik: $date';
  }

  @override
  String get settingsAppearanceSection => 'Görünüm';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get settingsComfortTitle => 'Rahat görünüm';

  @override
  String get settingsComfortHint =>
      'Daha büyük metin ve düğmeler, simgelerin altında etiketler, daha sade kartlar.';

  @override
  String get settingsDynamicColorTitle => 'Dinamik renk';

  @override
  String get settingsDynamicColorHint =>
      'Sistem vurgu rengini kullan. Android 12 veya üstü gerekir. Garanti durum renkleri değişmez.';

  @override
  String get comfortPreviewItemName => 'Çamaşır makinesi';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'Çamaşır odası';

  @override
  String get onboardingSkip => 'Atla';

  @override
  String get onboardingContinue => 'Devam';

  @override
  String get onboardingStart => 'Başlayın';

  @override
  String get onboardingStep1Title => 'Tüm fişleriniz tek yerde';

  @override
  String get onboardingStep1Body =>
      'Fişlerin ve garanti belgelerinin fotoğrafını çekin, 2 saniyede yeniden bulun';

  @override
  String get onboardingStep2Title => 'Garanti bitişini kaçırmayın';

  @override
  String get onboardingStep2Body =>
      '30 gün ve 7 gün önce ve bitiş gününde hatırlatma';

  @override
  String get onboardingStep3Title => 'Telefonunuzda gizli';

  @override
  String get onboardingStep3Body =>
      'Hesap gerekmez. Fişler, seri numaraları ve notlar şifrelenir ve yalnızca bu telefonda kalır';

  @override
  String onboardingPageOf(int current, int total) {
    return 'Adım $current / $total';
  }

  @override
  String get quickSetupTitle => 'Hızlı kurulum';

  @override
  String get quickSetupSubtitle => 'Bir para birimi ve görünüm stili seç.';

  @override
  String get quickSetupCurrencyHint =>
      'Yeni öğeler ve toplamlar için kullanılır. Dilinize göre seçildi.';

  @override
  String get onboardingStep1Note =>
      'Hesap gerekmez · veriler telefonunda kalır';

  @override
  String get onboardingStep2Note =>
      'Hatırlatma zamanlarını istediğin an Ayarlar’dan değiştirebilirsin';

  @override
  String get onboardingStep3Note => 'Uygulamayı parmak izi veya yüzle kilitle';

  @override
  String get quickSetupBadge => 'Son adım';

  @override
  String get quickSetupNote => 'Bunu daha sonra Ayarlar’dan değiştirebilirsin';

  @override
  String get quickSetupPreview => 'Önizleme';

  @override
  String get settingsCurrencyTitle => 'Para birimi';

  @override
  String get currencyPickerTitle => 'Para birimi seçin';

  @override
  String get currencySearchHint => 'Para birimi koduyla ara';

  @override
  String get settingsBackupSection => 'Yedekleme ve aktarım';

  @override
  String get settingsOrganizeSection => 'Düzenle';

  @override
  String get settingsBackupSub => 'Eşyalarınızı bir dosyaya kaydedin';

  @override
  String get settingsRestoreSub => 'Eşyaları bir yedekten geri getirin';

  @override
  String get settingsImportSub => 'Bir e-tablodan eşya ekleyin';

  @override
  String get settingsExportSub => 'Eşya listenizi e-tablo olarak kaydedin';

  @override
  String get backupTitle => 'Yedekle';

  @override
  String get restoreTitle => 'Geri yükle';

  @override
  String get backupStepContent => 'İçerik';

  @override
  String get backupStepPassword => 'Parola';

  @override
  String get backupStepSave => 'Kaydet';

  @override
  String backupFreeWarning(int files) {
    return 'Bu yedek $files fotoğraf ve fişi içermeyecek. Fişler, garanti talebinde kanıtınızdır. Premium her şeyi yedekler.';
  }

  @override
  String get backupThumbsOnly => 'Yalnızca küçük resimleri tut';

  @override
  String get backupTooLarge =>
      'Bu yedek 2 GB’tan büyük. Küçültmek için yalnızca küçük resimleri tutun.';

  @override
  String get backupTooLargeThumbs =>
      'Fişler ve belgeler orijinal kaldığı için bu yedek hâlâ 2 GB\'tan büyük.';

  @override
  String get backupContinue => 'Devam';

  @override
  String get backupPasswordLabel => 'Parola';

  @override
  String get backupPasswordConfirm => 'Parolayı onaylayın';

  @override
  String get backupPasswordShow => 'Parolayı göster';

  @override
  String get backupPasswordHide => 'Parolayı gizle';

  @override
  String get backupPasswordHelp => 'En az 8 karakter';

  @override
  String get backupPasswordTooShort => 'En az 8 karakter kullanın';

  @override
  String get backupPasswordMismatch => 'Parolalar eşleşmiyor';

  @override
  String get backupStrengthWeak => 'Zayıf';

  @override
  String get backupStrengthFair => 'Orta';

  @override
  String get backupStrengthStrong => 'Güçlü';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty bu parolayı kurtaramaz. Güvenli bir yerde saklayın.';

  @override
  String get backupPasswordSaved => 'Parolayı güvenli bir yerde sakladım';

  @override
  String get backupNotEstimated => 'Tahmin edilmedi';

  @override
  String get backupMissingLength => 'En az 8 karakterli bir parola girin.';

  @override
  String get backupMissingConfirm => 'Aynı parolayı tekrar girin.';

  @override
  String get backupMissingTick =>
      'Parolayı sakladıktan sonra kutuyu işaretleyin.';

  @override
  String get backupSaving => 'Yedek oluşturuluyor…';

  @override
  String backupProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get backupPicking => 'Dosyanın nereye kaydedileceğini seçin';

  @override
  String get backupNotSavedTitle => 'Henüz kaydedilmedi';

  @override
  String get backupNotSavedBody =>
      'Yedek hazır ancak nereye kaydedileceğini seçmediniz.';

  @override
  String get backupChooseLocation => 'Konum seç';

  @override
  String get backupLeave => 'Çık';

  @override
  String backupDoneTitle(int items) {
    return '$items eşya yedeklendi';
  }

  @override
  String get backupDoneTip =>
      'Dosyayı bu telefondan başka bir yerde, örneğin Google Drive’da veya bir bilgisayarda saklayın. Telefonu kaybetseniz de geri yükleyebilirsiniz.';

  @override
  String backupDoneSkippedFields(int count) {
    return '$count alan okunamadı ve boş bırakıldı';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    return '$count dosya okunamadı ve yedekte yok';
  }

  @override
  String get backupDone => 'Tamam';

  @override
  String get backupFailedStorage => 'Yedek için yeterli boş alan yok.';

  @override
  String get backupFailedGeneric => 'Yedek oluşturulamadı.';

  @override
  String get backupTryAgain => 'Tekrar dene';

  @override
  String get backupStopTitle => 'Yedekleme durdurulsun mu?';

  @override
  String get backupStopBody => 'Tamamlanmamış dosya silinecek.';

  @override
  String get backupStopConfirm => 'Durdur';

  @override
  String get backupKeepGoing => 'Devam et';

  @override
  String get backupContentHeading => 'Neler yedeklenecek?';

  @override
  String get backupStatItems => 'eşya';

  @override
  String get backupStatFiles => 'fotoğraf ve belge';

  @override
  String backupLastAt(String when) {
    return 'Son yedek: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'Daha küçük dosya, yaklaşık $size. Fişler tam boyutta kalır.';
  }

  @override
  String get backupEncryptedNote =>
      'Yedek dosyası, sonraki adımda belirleyeceğiniz parolayla şifrelenir.';

  @override
  String get backupPasswordHeading => 'Yedek için bir parola belirleyin';

  @override
  String get backupBack => 'Geri';

  @override
  String get backupDoneBody =>
      'Fotoğraflar ve fişler dosyada, parolanızla şifrelendi.';

  @override
  String get backupDoneBodyNoFiles =>
      'Bu dosyada fotoğraflar ve fişler yok. Dosya parolanızla şifrelendi.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items eşya · $files dosya · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items eşya · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'Geri yüklemek istediğiniz yedek dosyasını (.swbackup) seçin.';

  @override
  String get restoreChooseFile => 'Dosya seç';

  @override
  String restorePasswordPrompt(String name) {
    return '$name için parolayı girin';
  }

  @override
  String get restoreOpen => 'Aç';

  @override
  String get restoreWrongPassword => 'Yanlış parola';

  @override
  String get restoreErrCorrupted =>
      'Yedek dosyası hasarlı veya eksik. Bu telefondaki hiçbir şey değişmedi.';

  @override
  String get restoreErrNotBackup => 'Bu bir Smart Warranty yedeği değil.';

  @override
  String get restoreErrNewer =>
      'Bu yedek uygulamanın daha yeni bir sürümüyle oluşturulmuş. Uygulamayı güncelleyip tekrar deneyin.';

  @override
  String get restoreNoFiles => 'Bu yedekte fotoğraf veya fiş yok.';

  @override
  String get restoreThumbsOnly =>
      'Bu yedekteki bazı fotoğraflar yalnızca küçük resimdir.';

  @override
  String get restoreUpdateExisting =>
      'Yedek daha yeniyse mevcut eşyalarımı güncelle';

  @override
  String get restoreAction => 'Geri yükle';

  @override
  String get restoring => 'Geri yükleniyor…';

  @override
  String get restoreKeepOpenNote =>
      'Geri yükleme bitene kadar uygulamayı açık tutun.';

  @override
  String restoreDoneTitle(int added) {
    return '$added eşya geri yüklendi';
  }

  @override
  String restoreDoneSkipped(int count) {
    return 'Zaten var olan $count eşya atlandı';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '$count eşya güncellendi';
  }

  @override
  String restoreDoneFiles(int count) {
    return '$count dosya geri yüklenemedi';
  }

  @override
  String restoreDamaged(int count) {
    return '$count bozuk kayıt geri yüklenemez';
  }

  @override
  String get restoreFailedStorage =>
      'Geri yüklemek için yeterli boş alan yok. Bu telefonda yer açın ve tekrar deneyin. Verileriniz değişmedi.';

  @override
  String get restoreRetryNote =>
      'Son geri yükleme tamamlanmadı. Verileriniz değişmedi. Tekrar denemek için şifreyi girin.';

  @override
  String get restoreChooseOther => 'Başka dosya seç';

  @override
  String get backupBannerTitle => 'Eşyalarınızı yedekleyin';

  @override
  String get backupBannerBody =>
      '30 günden fazla oldu. Telefon kaybolursa fişleriniz de gitmesin diye bir yedek kaydedin.';

  @override
  String get backupBannerAction => 'Yedekle';

  @override
  String get backupBannerDismiss => 'Kapat';

  @override
  String get csvImportTitle => 'CSV içe aktar';

  @override
  String get csvExportTitle => 'CSV dışa aktar';

  @override
  String get csvPickPrompt =>
      'Bir CSV dosyası seçin. Sütunlar sizin için eşleştirilir, ardından düzenleyebilirsiniz.';

  @override
  String get csvPickAction => 'Dosya seç';

  @override
  String get csvErrTooLarge => 'Dosya 5 MB’tan büyük.';

  @override
  String get csvErrUnreadable => 'Dosya okunamadı.';

  @override
  String get csvErrEmpty => 'Dosyada veri satırı yok.';

  @override
  String csvFileSummary(int rows, int columns) {
    return '$rows satır · $columns sütun';
  }

  @override
  String get csvAutoDetected => 'otomatik algılandı';

  @override
  String get csvMapTitle => 'Sütunları Smart Warranty alanlarıyla eşleştirin';

  @override
  String get csvMapSkip => 'Atla';

  @override
  String get csvMapUnrecognized => 'Tanınmadı';

  @override
  String get csvMapFileColumn => 'Dosyadaki sütun';

  @override
  String get csvMapNameRequired =>
      'Devam etmek için bir sütunu Ad ile eşleştirin';

  @override
  String get csvPreviewTitle => 'İlk satırın önizlemesi';

  @override
  String csvPreviewRow(int row) {
    return 'Satır $row';
  }

  @override
  String csvImportRows(int count) {
    return '$count satırı içe aktar';
  }

  @override
  String get csvImportFailed => 'İçe aktarılamadı. Hiçbir şey eklenmedi.';

  @override
  String csvOverLimitTitle(int count) {
    return '$count eşya daha için Premium gerekli';
  }

  @override
  String get csvOverLimitBody =>
      'Ücretsiz plan 25 eşya alır. Kalanını eklemek için Premium’a geçin.';

  @override
  String get csvViewErrors => 'Hatalı satırları gör';

  @override
  String get csvErrorsTitle => 'Hatalı satırlar';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'Satır $row: $reasons';
  }

  @override
  String get csvShareErrors => 'Paylaş';

  @override
  String get csvDone => 'Tamam';

  @override
  String get csvRowDateInvalid => 'Tarih geçerli değil';

  @override
  String get csvRowPriceUnreadable => 'Fiyat okunamıyor';

  @override
  String get csvRowMonthsUnreadable => 'Garanti ayı okunamıyor';

  @override
  String get csvRowCategoryTooLong => 'Kategori adı çok uzun';

  @override
  String get csvRowRoomTooLong => 'Oda adı çok uzun';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => 'Ad';

  @override
  String get csvFieldCategory => 'Kategori';

  @override
  String get csvFieldRoom => 'Oda';

  @override
  String get csvFieldBrand => 'Marka';

  @override
  String get csvFieldModel => 'Model';

  @override
  String get csvFieldSerial => 'Seri numarası';

  @override
  String get csvFieldBarcode => 'Barkod';

  @override
  String get csvFieldPurchaseDate => 'Satın alma tarihi';

  @override
  String get csvFieldPrice => 'Fiyat';

  @override
  String get csvFieldCurrency => 'Para birimi';

  @override
  String get csvFieldRetailer => 'Satıcı';

  @override
  String get csvFieldInvoiceNo => 'Fatura numarası';

  @override
  String get csvFieldWarrantyMonths => 'Garanti ayı';

  @override
  String get csvFieldWarrantyEnd => 'Garanti bitişi';

  @override
  String get csvFieldStatus => 'Durum';

  @override
  String get csvFieldNotes => 'Notlar';

  @override
  String get csvExportDelimiter => 'Ayırıcı';

  @override
  String get csvDelimComma => 'Virgül ( , )';

  @override
  String get csvDelimSemicolon => 'Noktalı virgül ( ; )';

  @override
  String get csvExportHint =>
      'Tablonuz her şeyi tek sütunda açıyorsa noktalı virgül kullanın.';

  @override
  String get csvExportAction => 'Dışa aktar';

  @override
  String get csvExportFailed => 'Dosya dışa aktarılamadı.';

  @override
  String get settingsVersionTitle => 'Sürüm';

  @override
  String get diagnosticsTitle => 'Tanılama';

  @override
  String get diagnosticsScheduled => 'Zamanlanmış hatırlatıcılar';

  @override
  String get diagnosticsSchedulerError => 'Son zamanlayıcı hatası';

  @override
  String get diagnosticsAppError => 'Son uygulama hatası';

  @override
  String get diagnosticsNone => 'Yok';

  @override
  String get diagnosticsDataSize => 'Veri boyutu';

  @override
  String get galleryTitle => 'Tasarım galerisi';

  @override
  String get galleryItemFridge => 'Buzdolabı';

  @override
  String get galleryItemWasher => 'Çamaşır makinesi';

  @override
  String get galleryItemMicrowave => 'Mikrodalga fırın';

  @override
  String get galleryItemFan => 'Ayaklı vantilatör';

  @override
  String get galleryRoom => 'Mutfak';

  @override
  String get galleryPaywallTitle => '25 eşya sınırı';

  @override
  String get galleryPaywallBody =>
      'İstediğiniz kadar eklemek için Premium’a geçin.';

  @override
  String get galleryButtonSave => 'Kaydet';

  @override
  String get galleryButtonTonal => 'Tonal';

  @override
  String get galleryButtonCancel => 'İptal';

  @override
  String get galleryButtonText => 'Metin';

  @override
  String get galleryEmptyTitle => 'Henüz eşya yok';

  @override
  String get galleryEmptyBody =>
      'Garantisini takip etmek için ilk eşyanızı ekleyin.';

  @override
  String get galleryEmptyAction => 'Eşya ekle';

  @override
  String get settingsSupportSection => 'Destek';

  @override
  String get feedbackTitle => 'Geri bildirim gönder';

  @override
  String get feedbackSubtitle => 'Cihaz bilgilerinizle bize e-posta gönderin';

  @override
  String get feedbackPreviewTitle => 'E-posta önizlemesi';

  @override
  String get feedbackPreviewNote =>
      'E-postanız yalnızca bu bilgileri içerir. Eşyalarınız asla eklenmez.';

  @override
  String feedbackDevice(String value) {
    return 'Cihaz: $value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android: $value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'Uygulama sürümü: $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'Dil: $value';
  }

  @override
  String get feedbackSend => 'Gönder';

  @override
  String get feedbackSubject => 'Smart Warranty geri bildirimi';

  @override
  String feedbackNoMail(String email) {
    return 'E-posta uygulaması bulunamadı. Adres kopyalandı: $email';
  }

  @override
  String get rateTitle => 'Uygulamayı değerlendir';

  @override
  String get shareTitle => 'Bir arkadaşınıza anlatın';

  @override
  String shareText(String url) {
    return 'Garantilerimi Smart Warranty’de tutuyorum. Gizli ve çevrimdışı çalışıyor: $url';
  }

  @override
  String get settingsLegalSection => 'Yasal';

  @override
  String get privacyPolicyTitle => 'Gizlilik politikası';

  @override
  String get termsTitle => 'Hizmet şartları';

  @override
  String get licensesTitle => 'Açık kaynak lisansları';

  @override
  String get settingsDangerSection => 'Tehlikeli bölge';

  @override
  String get wipeTitle => 'Tüm verileri sil';

  @override
  String get wipeSubtitle =>
      'Bu cihazdaki tüm eşyaları, dosyaları ve ayarları sil';

  @override
  String get wipeDialogTitle => 'Tüm veriler silinsin mi?';

  @override
  String get wipeDialogBody =>
      'Bu cihazdaki tüm eşyalar, fotoğraflar, belgeler, hatırlatıcılar ve ayarlar silinecek ve geri getirilemez. Daha önce dışa aktardığınız yedek (.swbackup) ve CSV dosyaları kaydettiğiniz yerde kalır. Premium planınız Google Play hesabınıza bağlıdır ve etkilenmez.';

  @override
  String get wipeConfirmWord => 'SİL';

  @override
  String wipeTypePrompt(String word) {
    return 'Onaylamak için $word yazın';
  }

  @override
  String get wipeConfirmButton => 'Her şeyi sil';

  @override
  String get wipeRunning => 'Siliniyor…';

  @override
  String get wipeFailed => 'Her şey silinemedi. Lütfen tekrar deneyin.';

  @override
  String get wipeRetry => 'Tekrar dene';

  @override
  String get actionRetry => 'Tekrar dene';

  @override
  String get actionGoBack => 'Geri dön';

  @override
  String get unreadableTitle => 'Şifreleme anahtarı kayboldu';

  @override
  String get unreadableBody =>
      'Seri numaraları, fatura numaraları, notlar ve ekler artık okunamıyor. Geri kalan her şey korunabilir.';

  @override
  String get unreadableAction => 'Anahtarı sıfırla';

  @override
  String get keyResetDialogTitle => 'Şifreleme anahtarı sıfırlansın mı?';

  @override
  String get keyResetDialogLost =>
      'Silinecekler: seri numaraları, fatura numaraları, notlar, ekler ve taslaklar.';

  @override
  String get keyResetDialogKept =>
      'Korunacaklar: adlar, markalar, modeller, satın alma tarihleri, fiyatlar, garanti tarihleri, hatırlatıcılar, kategoriler ve odalar.';

  @override
  String get keyResetFailed => 'Anahtar sıfırlanamadı. Tekrar deneyin.';

  @override
  String get keyResetBannerTitle => 'Şifreleme anahtarı sıfırlandı';

  @override
  String get keyResetBannerBody =>
      'Yedeğiniz varsa seri numaralarını, notları ve ekleri geri almak için geri yükleyin.';

  @override
  String restoreDoneRepaired(int count) {
    return '$count eşyanın seri numaraları, notları ve dosyaları geri geldi';
  }

  @override
  String get dbUnavailableTitle => 'Verileriniz açılamıyor';

  @override
  String get dbUnavailableBody =>
      'Verileriniz hâlâ bu telefonda, ancak uygulama bunları açamadı. Tekrar denemek için uygulamayı yeniden başlatın.';

  @override
  String get dbUnavailableAction => 'Uygulamayı yeniden başlat';

  @override
  String get keystoreStuckBody =>
      'Uygulama şifreleme anahtarını hâlâ okuyamıyor. Telefonunuzu yeniden başlatıp tekrar deneyin. Bu işe yaramazsa anahtarı sıfırlayabilirsiniz: seri numaraları, notlar ve ekler silinir, geri kalan her şey korunur.';

  @override
  String get dbMigrationFailedBody =>
      'Bu güncelleme verilerinizi açamadı. Verileriniz bu telefonda hâlâ güvende. Düzeltme yayınlandığında uygulamayı yeniden güncelleyin.';

  @override
  String dbCorruptBody(String date) {
    return 'Veri dosyanız bozuk. Son güncellemeden önce oluşturulan $date tarihli bir kopya hâlâ bu telefonda.';
  }

  @override
  String get dbSnapshotRestoreAction => 'Önceki kopyayı geri yükle';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return '$date tarihli kopya geri yüklensin mi?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return '$date sonrasında eklenen öğeler ve dosyalar kaybolacak. Uygulama ardından yeniden başlar.';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'Geri yükle ve yeniden başlat';

  @override
  String get dbCorruptNoCopyBody =>
      'Veri dosyanız bozuk ve açılamıyor. Dosya bu telefonda kalır. Bir yedek dosyanız varsa, oradan geri yükleyebilirsiniz.';

  @override
  String get dbBackupRestoreAction => 'Yedekten geri yükle';

  @override
  String get dbBackupRestoreTitle => 'Yedekten geri yüklensin mi?';

  @override
  String get dbBackupRestoreBody =>
      'Bozuk veriler silinmez, bir kenara ayrılır. Uygulama boş verilerle yeniden başlar ve yalnızca yedeğinizdekileri geri getiren Geri Yükle ekranını açar. .swbackup dosyanızı ve şifresini hazır bulundurun. Dil, görünüm ve uygulama kilidi gibi ayarların yeniden yapılması gerekir. Geri Yükle ekranından çıkarsanız boş verilerle başlarsınız.';

  @override
  String get dbBackupRestoreConfirm => 'Devam et ve yeniden başlat';

  @override
  String get settingsLanguageTitle => 'Dil';

  @override
  String get settingsLanguageSystem => 'Sistem varsayılanı';

  @override
  String get supportTitle => 'Marka desteği';

  @override
  String get supportCall => 'Garanti için ara';

  @override
  String supportCallNumber(String phone) {
    return '$phone numarasını ara';
  }

  @override
  String get supportWebsite => 'Web sitesi';

  @override
  String get supportEmailAction => 'E-posta gönder';

  @override
  String supportVerifiedOn(String date) {
    return '$date tarihinde doğrulandı';
  }

  @override
  String supportSource(String date) {
    return 'Smart Warranty destek rehberi, $date tarihinde güncellendi';
  }

  @override
  String get supportStale =>
      'Daha yeni sürüm alınamadı. Kayıtlı veriler gösteriliyor.';

  @override
  String get supportNeedsBrand => 'Bu eşyanın henüz markası yok.';

  @override
  String supportNoBrand(String brand) {
    return '$brand için henüz destek bilgisi yok.';
  }

  @override
  String get supportNotPublished => 'Bu ülke için henüz destek rehberi yok.';

  @override
  String get supportOffline =>
      'Destek rehberi yüklenemedi. Bağlantını kontrol edip tekrar dene.';

  @override
  String get supportCountry => 'Ülke';

  @override
  String get supportCountryNeeded => 'Marka desteğini görmek için ülkeni seç.';

  @override
  String supportCountryChange(String country) {
    return '$country · Değiştir';
  }

  @override
  String get supportEditBrand => 'Markayı düzenle';

  @override
  String get supportCountrySearch => 'Ülke ara';

  @override
  String get supportChooseCountry => 'Ülke seç';

  @override
  String get restoreStepFile => 'Dosya';

  @override
  String get restoreStepReview => 'İnceleme';

  @override
  String get restorePreviewNew => 'Yeni eşyalar';

  @override
  String get restorePreviewExisting => 'Zaten var';

  @override
  String get restorePreviewMissing => 'Eksik veya bozuk dosyalar';

  @override
  String get restorePreviewKept => 'Olduğu gibi kalır';

  @override
  String get restorePreviewUpdated => 'Yedek daha yeniyse güncellenir';

  @override
  String get csvResultToAdd => 'Eklenecek';

  @override
  String get csvDiscardTitle => 'Kaydedilmemiş veriler silinsin mi?';

  @override
  String get csvResultAdded => 'Eklendi';

  @override
  String get csvResultDuplicates => 'Yinelenenler';

  @override
  String get csvResultErrors => 'Hatalar';

  @override
  String get csvExporting => 'Dışa aktarılıyor…';

  @override
  String get paywallLoading => 'Planlar yükleniyor…';

  @override
  String get lockTimeoutNeedsLock =>
      'Bu süreyi ayarlamak için uygulama kilidini açın';

  @override
  String get reportsEmptyTitle => 'Henüz rapor verisi yok';

  @override
  String get reportsEmptyBody =>
      'Toplam değeri ve garantilerin ne zaman biteceğini görmek için eşyaları fiyatlarıyla ekleyin.';

  @override
  String get csvPickHint =>
      'Ad sütunu zorunludur. Kaydetmeden önce bir önizleme görürsünüz.';

  @override
  String get wizardStepBasic => 'Temel bilgiler';

  @override
  String get wizardNext => 'İleri';

  @override
  String get wizardBasicHint => 'Kaydetmek için ad ve garanti yeterli.';

  @override
  String get wizardAttachHint =>
      'Fiş fotoğrafı garanti talebini kolaylaştırır.';

  @override
  String get wizardOptionalHint =>
      'İsteğe bağlı. Daha sonra doldurabilirsiniz.';

  @override
  String get detailSectionEmpty => 'Henüz bilgi yok';

  @override
  String get detailSectionAdd => 'Ekle';

  @override
  String get codeOpenExisting => 'Mevcut eşyayı aç';

  @override
  String get codeKeepCode => 'Yine de bu kodu kullan';

  @override
  String get noWarrantyTitle => 'Henüz garanti süresi yok';

  @override
  String get noWarrantyBody =>
      'Uygulama bu eşya için hatırlatma göndermeyecek.';

  @override
  String get noWarrantySave => 'Yine de kaydet';

  @override
  String get fieldResponsible => 'Sorumlu kişi';

  @override
  String get noResponsible => 'Kimse atanmadı';

  @override
  String get householdTitle => 'Hane üyeleri';

  @override
  String get householdLocalNote =>
      'Yalnızca bu telefonda saklanır, eşitlenmez.';

  @override
  String get householdEmpty => 'Henüz üye yok';

  @override
  String get householdEmptyBody =>
      'Her eşyadan kimin sorumlu olduğunu belirtmek için hane üyelerini ekleyin.';

  @override
  String get householdAdd => 'Üye ekle';

  @override
  String get newMemberTitle => 'Yeni üye';

  @override
  String get editMemberTitle => 'Üyeyi düzenle';

  @override
  String get memberRoleLabel => 'Rol (isteğe bağlı)';

  @override
  String get errRoleTooLong => 'Rol en fazla 40 karakter olabilir';

  @override
  String get csvRowMemberTooLong => 'Sorumlu kişinin adı çok uzun';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eşyanın sorumlusu kaldırılacak.',
      one: '1 eşyanın sorumlusu kaldırılacak.',
      zero: 'Hiçbir eşya etkilenmez.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'Uzatılmış garanti ekle';

  @override
  String get coverageAddReturn => 'İade süresi ekle';

  @override
  String get coverageKindExtended => 'Uzatılmış garanti';

  @override
  String get coverageKindReturn => 'İade süresi';

  @override
  String get coverageNameLabel => 'Ad (isteğe bağlı)';

  @override
  String get coverageStartLabel => 'Başlangıç tarihi';

  @override
  String get coverageEndLabel => 'Bitiş tarihi';

  @override
  String get coverageReturnEndLabel => 'Son iade tarihi';

  @override
  String get coverageProviderLabel => 'Sağlayıcı (isteğe bağlı)';

  @override
  String get coverageCostLabel => 'Ücret (isteğe bağlı)';

  @override
  String coverageDaysChip(int count) {
    return '$count gün';
  }

  @override
  String coverageMonthsChip(int count) {
    return '$count ay';
  }

  @override
  String coverageUntil(String date) {
    return '$date tarihine kadar';
  }

  @override
  String get coverageStateActive => 'Geçerli';

  @override
  String get coverageStateEnded => 'Sona erdi';

  @override
  String get coverageStateUpcoming => 'Henüz başlamadı';

  @override
  String get errCoverageEndRequired => 'Bitiş tarihi seçin';

  @override
  String get errCoverageEndBeforeStart =>
      'Bitiş tarihi başlangıç tarihinden önce';

  @override
  String errTooManyCoverages(int max) {
    return 'Öğe başına en fazla $max kapsam';
  }

  @override
  String get errReturnWindowDuplicate => 'Bu öğenin zaten bir iade süresi var';

  @override
  String get detailSectionCoverage => 'Diğer kapsamlar';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'İade için $days gün kaldı',
      zero: 'İade için son gün',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item, $date tarihine kadar iade edilebilir.';
  }

  @override
  String get notifHiddenReturnBody =>
      'Bir iade süresi yakında bitiyor. Görmek için uygulamayı açın.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'Paylaşılan dosyalar';

  @override
  String sharedCount(int count) {
    return 'Dosya sayısı: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'Atlanan dosyalar: $count.';
  }

  @override
  String get sharedLimits =>
      'Her paylaşımda en fazla 10 görsel veya PDF, her biri 25 MB.';

  @override
  String get sharedCreate => 'Yeni eşya oluştur';

  @override
  String get sharedAttach => 'Mevcut bir eşyaya ekle';

  @override
  String get sharedPickItem => 'Eşya seçin';

  @override
  String get sharedAttachAction => 'Ekle';

  @override
  String get sharedWaiting =>
      'Paylaşılan dosyalar bekliyor. Buradaki işiniz bitince gösterilecek.';

  @override
  String sharedAttached(String name, int count) {
    return '$name eşyasına eklenen dosyalar: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'Eklenen dosyalar: $saved/$total';
  }

  @override
  String get sweepTitle => 'Oda oda ekle';

  @override
  String get sweepHint => 'Evi dolaşın ve eşyaları tek tek fotoğraflayın';

  @override
  String get sweepPickRoom => 'Hangi odadasınız?';

  @override
  String get sweepNext => 'Sonraki eşya';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eşya eklendi',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count eşyanın henüz garantisi yok. Süresi dolmadan hatırlatma almak için ekleyin.',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => 'Ana sayfaya git';

  @override
  String get sweepAnotherRoom => 'Başka oda ekle';

  @override
  String get sameReceiptTitle => 'Bu fişten eşya ekle';

  @override
  String sameReceiptPriceOf(String name) {
    return '$name fiyatı';
  }

  @override
  String get sameReceiptPriceHint =>
      'Bu, fişin toplamı olabilir. Yalnızca bu eşyanın fiyatıyla değiştirin.';

  @override
  String get scanLabelAction => 'Cihaz etiketini tara';

  @override
  String get readAgainAction => 'Yeniden oku';

  @override
  String get readSheetTitle => 'Bulunan bilgiler';

  @override
  String get readCheckHint =>
      'Her kodu aslıyla karşılaştırın: 0 ile O, 1 ile I kolayca karışır.';

  @override
  String readCurrentValue(String value) {
    return 'Kayıtlı: $value';
  }

  @override
  String get readReceiptTotal => 'Fiş toplamı';

  @override
  String get readApply => 'Uygula';

  @override
  String get readNothing =>
      'Hiçbir bilgi okunamadı. Net ve yakından çekilmiş bir fotoğraf en iyi sonucu verir.';

  @override
  String get readNothingNew => 'Yeni bir şey yok: bu bilgiler zaten kayıtlı.';

  @override
  String get missingLabel => 'Eksik';

  @override
  String get missingWarranty => 'Garantisi yok';

  @override
  String get missingReceipt => 'Fişi yok';

  @override
  String get missingPhoto => 'Fotoğrafı yok';

  @override
  String get missingSerial => 'Seri numarası yok';

  @override
  String healthScore(int percent) {
    return 'Kayıtlar %$percent tamam';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eşyanın garantisi yok',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eşyanın fişi yok',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eşyanın fotoğrafı yok',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => 'Aylık özetiniz';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Önümüzdeki $days günde $count garanti bitiyor',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eşyanın bilgileri eksik',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => '30 günden uzun süredir yedek yok';

  @override
  String get setDigest => 'Aylık özet';

  @override
  String get setDigestHint => 'Ayın 1’inde; bildirilecek bir şey yoksa atlanır';

  @override
  String get checkupTitle => 'Garanti bitmeden kontrol edin';

  @override
  String get checkupOk => 'Sorun yok';

  @override
  String get checkupProblem => 'Sorun var';

  @override
  String get checkupAllGood => 'Her şey yolunda';

  @override
  String get checkupHint => 'Bitirmek için tüm maddeleri yanıtlayın.';

  @override
  String get checkupClaim => 'Garantiden yararlan';

  @override
  String get checkupContactSeller =>
      'Satın aldığınız mağazayla iletişime geçin ve elinizdeki satın alma belgelerini götürün.';

  @override
  String get checkupDisclaimer =>
      'Bunlar kendi kontrolünüz için önerilerdir. Teknisyenin veya üreticinin garanti koşullarının yerini tutmaz. Cihazın içini açmayın.';

  @override
  String get checkupAllGoodSnack => 'Her şey iyi görünüyor';

  @override
  String get notifActionCheck => 'Kontrol et';

  @override
  String get checkScreen => 'Ekranda ölü piksel, çizgi veya leke yok';

  @override
  String get checkTvSpeakers => 'Hoparlörler net, cızırtı yok';

  @override
  String get checkTvPorts => 'HDMI ve USB girişleri cihazları algılıyor';

  @override
  String get checkTvWifi => 'Wi-Fi bağlantısı kopmuyor';

  @override
  String get checkTvRemote => 'Kumanda ve düğmeler çalışıyor';

  @override
  String get checkTouch => 'Dokunmatik her köşede yanıt veriyor';

  @override
  String get checkBattery => 'Pil hızlı bitmiyor ve şişmemiş';

  @override
  String get checkCharging => 'Şarj düzgün ilerliyor';

  @override
  String get checkSoundAndCamera => 'Hoparlör, mikrofon ve kamera çalışıyor';

  @override
  String get checkKeyboard => 'Klavye ve dokunmatik yüzey çalışıyor';

  @override
  String get checkLaptopPorts => 'Şarj ve tüm bağlantı noktaları çalışıyor';

  @override
  String get checkLaptopHeat => 'Fan sessiz ve aşırı ısınma yok';

  @override
  String get checkCooling => 'Hızlı ve eşit soğutuyor';

  @override
  String get checkDripping => 'İç üniteden su damlamıyor';

  @override
  String get checkNoise => 'Olağan dışı ses veya titreşim yok';

  @override
  String get checkSmell => 'Olağan dışı koku yok';

  @override
  String get checkAcRemote => 'Kumanda ve tüm modlar çalışıyor';

  @override
  String get checkWashCycle =>
      'Yıkama, durulama ve sıkma sonuna kadar tamamlanıyor';

  @override
  String get checkWaterLeak => 'Su sızıntısı yok';

  @override
  String get checkDoorSeal => 'Kapı ve contası sıkıca kapanıyor';

  @override
  String get checkControls => 'Düğmeler ve kontrol paneli çalışıyor';

  @override
  String get checkFridgeCold => 'Buzdolabı ve dondurucu yeterince soğuk';

  @override
  String get checkFrost => 'Olağan dışı su birikmesi veya karlanma yok';

  @override
  String get checkLightAndPanel => 'Işık ve kontrol paneli çalışıyor';

  @override
  String get checkLikeNew => 'İlk günkü kadar iyi çalışıyor';

  @override
  String get checkDamage => 'Çatlak, gevşek veya eğilmiş parça yok';

  @override
  String get checkMovingParts =>
      'Düğmeler, kilitler ve hareketli parçalar çalışıyor';

  @override
  String get checkUnusualSigns => 'Olağan dışı ses, koku veya ısınma yok';

  @override
  String get checkAccessories => 'Birlikte gelen aksesuarlar hâlâ çalışıyor';

  @override
  String get claimTitle => 'Bir şey mi bozuldu?';

  @override
  String claimRow(String status) {
    return 'Garanti talebi: $status';
  }

  @override
  String get claimStatusDraft => 'Gönderilmedi';

  @override
  String get claimStatusSubmitted => 'Gönderildi';

  @override
  String get claimStatusResolved => 'Tamamlandı';

  @override
  String get claimStatusRejected => 'Reddedildi';

  @override
  String get claimCoverTitle => 'Garantisi sürüyor mu?';

  @override
  String get claimCoverOwn => 'Kendi garantisi kapsamında';

  @override
  String claimReturnOpen(String date) {
    return '$date tarihine kadar iade edilebilir';
  }

  @override
  String get claimPapersTitle => 'Belgeler';

  @override
  String get claimPaperHave => 'Var';

  @override
  String get claimPaperMissing => 'Eksik';

  @override
  String get claimContactTitle => 'İletişim';

  @override
  String claimContactSeller(String retailer) {
    return '$retailer mağazasından alındı';
  }

  @override
  String get claimFaultTitle => 'Sorun ne';

  @override
  String get claimFaultHint => 'Arızayı ve ne zaman olduğunu açıklayın';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'Arıza fotoğrafları ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'Fotoğraf ekle';

  @override
  String get kindFaultPhoto => 'Arıza fotoğrafı';

  @override
  String get claimRecordTitle => 'Talebi kaydet';

  @override
  String get claimFieldStatus => 'Durum';

  @override
  String get claimFieldDate => 'Gönderim tarihi';

  @override
  String get claimFieldReference => 'Kayıt numarası';

  @override
  String get claimFollowUp => 'Takip etmemi hatırlat';

  @override
  String get claimFollowUpDate => 'Hatırlatma tarihi';

  @override
  String get claimFollowUpTitle => 'Garanti talebini takip et';

  @override
  String get claimMarkSent => 'Gönderildi olarak işaretle';

  @override
  String get claimSaved => 'Kaydedildi';

  @override
  String get claimClosedSnack => 'Talep kapatıldı';

  @override
  String get claimDelete => 'Talebi sil';

  @override
  String get claimDeleteConfirm =>
      'Bu talep ve arıza fotoğrafları silinsin mi?';

  @override
  String claimCheckFailed(String text) {
    return 'Sorunlu: $text';
  }

  @override
  String get claimPackTitle => 'Garanti talebi dosyası';

  @override
  String get claimPackAction => 'Dosyayı dışa aktar';

  @override
  String get claimPackMainWarranty => 'Ana garanti';

  @override
  String get claimPackWarning =>
      'Bu dosyada seri numarası, fiş ve arıza fotoğraflarınız bulunur. Yalnızca üretici veya mağaza ile paylaşın.';

  @override
  String get claimPackSave => 'Cihaza kaydet';

  @override
  String get claimLookup => 'Garantiyi üreticinin sitesinde sorgula';

  @override
  String get claimLookupHint => 'Seri numaranız sizin için kopyalanır';

  @override
  String get serviceTitle => 'Servis geçmişi';

  @override
  String serviceRow(int count) {
    return 'Servis geçmişi ($count)';
  }

  @override
  String get serviceEmptyTitle => 'Henüz onarım yok';

  @override
  String get serviceEmptyBody =>
      'Tarihini, ücretini ve faturasını bu eşyayla birlikte saklamak için bir onarım kaydedin.';

  @override
  String get repairTitle => 'Onarım';

  @override
  String get repairAdd => 'Onarım ekle';

  @override
  String get repairFieldDate => 'Onarım tarihi';

  @override
  String get repairFieldDescription => 'Ne yapıldı';

  @override
  String get repairDescriptionHint => 'Örneğin: güç kartı değiştirildi';

  @override
  String get repairErrDescription => 'Ne yapıldığını yazın';

  @override
  String get repairMoreDetails => 'Ayrıntı ekle';

  @override
  String get repairFieldProvider => 'Onaran';

  @override
  String get repairFieldCost => 'Ücret';

  @override
  String get repairFieldWarrantyEnd => 'Onarım garantisi bitişi';

  @override
  String get repairErrWarrantyEnd => 'Onarım tarihinden önce olamaz';

  @override
  String repairWarrantyUntil(String date) {
    return 'Onarım garantisi bitişi: $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get repairAddBill => 'Fatura ekle';

  @override
  String get repairSaved => 'Onarım kaydedildi';

  @override
  String get repairDelete => 'Onarımı sil';

  @override
  String get repairDeleteConfirm => 'Bu onarım ve faturaları silinsin mi?';

  @override
  String get claimRecordRepairTitle => 'Onarım kaydedilsin mi?';

  @override
  String get claimRecordRepairBody =>
      'Bu onarımın tarihini, ücretini ve faturasını eşyayla birlikte saklayın.';

  @override
  String get claimRecordRepairSkip => 'Şimdi değil';

  @override
  String get notifRepairTitle => 'Onarım garantisi yakında bitiyor';

  @override
  String get notifRepairTitleToday => 'Onarım garantisi bugün bitiyor';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: onarım $date tarihine kadar garantili.';
  }

  @override
  String get repairRemindPro => 'Premium ile hatırlatma alın';

  @override
  String get benefitMaintenance => 'Sınırsız bakım planı';

  @override
  String get maintTitle => 'Bakım';

  @override
  String maintRow(int count) {
    return 'Bakım ($count)';
  }

  @override
  String get maintSuggestRow => 'Düzenli olarak gerekenleri görün';

  @override
  String get maintSuggestHint => 'Öneriler – değiştirebilirsiniz';

  @override
  String get maintAdd => 'Ekle';

  @override
  String get maintAddOwn => 'Başka bir iş ekle';

  @override
  String maintAdded(String title) {
    return '$title eklendi';
  }

  @override
  String get maintEmptyTitle => 'Planlanmış bakım yok';

  @override
  String get maintEmptyBody =>
      'Temizlik veya kontrol gibi tekrarlanan bir iş ekleyin.';

  @override
  String get maintRecordDate => 'Yapıldığı tarih';

  @override
  String get maintRecordPlace => 'Yapan';

  @override
  String get maintRecordDelete => 'Bakım kaydını sil';

  @override
  String get maintRecordDeleteConfirm =>
      'Bu bakım kaydı silinsin mi? Plan kalır.';

  @override
  String get taskAcFilter => 'Hava filtresini temizle';

  @override
  String get taskAcService => 'Klimanın tam bakımı';

  @override
  String get taskWaterFilter => 'Su filtresini değiştir';

  @override
  String get taskWaterTank => 'Su deposunu temizle';

  @override
  String get taskWasherDrum => 'Tamburu temizle';

  @override
  String get taskWasherFilter => 'Tahliye filtresini temizle';

  @override
  String get taskFridgeSeal => 'Kapı contasını temizle';

  @override
  String get taskFridgeCoil => 'Kondenseri temizle';

  @override
  String get taskTyres => 'Lastikleri kontrol et';

  @override
  String get taskVehicleService => 'Düzenli araç bakımı';

  @override
  String get taskLaptopVents => 'Havalandırma deliklerini temizle';

  @override
  String get calendarAdd => 'Takvime ekle';

  @override
  String calendarEventTitle(String item) {
    return '$item: garanti bitiyor';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle => 'Otomatik yedekleme çalışmıyor';

  @override
  String get notifAutoBackupBodyAction =>
      'Yedekleme klasörünü yeniden seçmek veya yedek parolasını girmek için uygulamayı açın.';

  @override
  String get notifAutoBackupBodyWaiting =>
      '3 gündür hiçbir yedek kaydedilemedi. Yedekleme klasörünü kontrol etmek için uygulamayı açın.';

  @override
  String get benefitAutoBackup =>
      'Otomatik yedekleme, birden çok sürüm saklanır';

  @override
  String get autoBackupTitle => 'Otomatik yedekleme';

  @override
  String get autoBackupRowOff =>
      'Yedekleri seçtiğiniz bir klasöre kendiliğinden kaydeder';

  @override
  String get autoBackupRowPaused => 'Duraklatıldı';

  @override
  String get autoBackupRowNotWorking => 'Çalışmıyor';

  @override
  String get autoBackupIntro =>
      'Smart Warranty, verileriniz değiştiğinde her gün veya her hafta seçtiğiniz bir klasöre şifreli bir yedek kaydeder. Parolanız olmadan dosyaları kimse açamaz.';

  @override
  String get autoBackupPausedTitle =>
      'Şifreleme anahtarı sıfırlandığı için duraklatıldı';

  @override
  String get autoBackupPausedBody =>
      'Klasördeki mevcut yedekler fotoğraflarınızı ve fişlerinizi hâlâ içeriyor. Onlara ihtiyacınız varsa önce birini geri yükleyin: yeni yedekler eskilerin yerini alacaktır.';

  @override
  String get autoBackupResume => 'Yedeklemeye devam et';

  @override
  String get autoBackupNoPremiumTitle =>
      'Premium sona erdiği için duraklatıldı';

  @override
  String get autoBackupNoPremiumBody =>
      'Klasörünüz, parolanız ve kaydedilen yedekler saklanır. Premium’u yenilediğinizde otomatik yedekleme yeniden başlar.';

  @override
  String get autoBackupFolderLostTitle => 'Yedekleme klasörüne ulaşılamıyor';

  @override
  String get autoBackupFolderLostBody =>
      'Uygulamanın klasöre erişimi kalmadı veya klasör kaldırıldı. Klasörü yeniden seçin. Parolanız aynı kalır.';

  @override
  String get autoBackupKeyLostTitle => 'Yedek parolasını yeniden belirleyin';

  @override
  String get autoBackupKeyLostBody =>
      'Bu telefonda otomatik yedeklerinizin anahtarı artık yok. Devam etmek için parolayı yeniden belirleyin.';

  @override
  String get autoBackupFailingBody =>
      'Birkaç gündür hiçbir yedek kaydedilemedi. Klasörün hâlâ var olduğunu ve boş alanı bulunduğunu kontrol edin, ardından şimdi yedekleyin.';

  @override
  String get autoBackupRetrying =>
      'Son yedek kaydedilemedi. Uygulama kendiliğinden yeniden deneyecek.';

  @override
  String get autoBackupOnDeviceTitle =>
      'Yedekler bu telefonun kendisinde duruyor';

  @override
  String get autoBackupOnDeviceBody =>
      'Telefon kaybolur veya bozulursa yedekler de onunla birlikte gider. Hafıza kartında bir klasör ya da başka bir uygulamanın buluta eşitlediği bir klasör seçin veya ara sıra başka bir yere yedek kaydedin.';

  @override
  String autoBackupVersions(int count) {
    return 'Klasörde $count yedek';
  }

  @override
  String get autoBackupNow => 'Şimdi yedekle';

  @override
  String get autoBackupRunning => 'Yedekleniyor…';

  @override
  String get autoBackupSaved => 'Yedek kaydedildi';

  @override
  String get autoBackupUpToDate => 'Zaten güncel';

  @override
  String get autoBackupBusy =>
      'Başka bir yedekleme veya geri yükleme sürüyor. Birazdan yeniden deneyin.';

  @override
  String get autoBackupFailed => 'Yedek kaydedilemedi';

  @override
  String get autoBackupOptions => 'Zamanlama ve içerik';

  @override
  String get autoBackupFrequency => 'Sıklık';

  @override
  String get autoBackupDaily => 'Her gün';

  @override
  String get autoBackupWeekly => 'Her hafta';

  @override
  String get autoBackupKeep => 'Saklanacak yedek sayısı';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'Yedek başına yaklaşık $size × $count';
  }

  @override
  String get autoBackupFolderSection => 'Klasör ve parola';

  @override
  String get autoBackupFolder => 'Klasör';

  @override
  String get autoBackupChangeFolderTitle => 'Klasör değiştirilsin mi?';

  @override
  String get autoBackupChangeFolderBody =>
      'Şimdiki klasördeki yedekler orada kalır. Uygulama yeni klasöre tam bir yedek kaydeder.';

  @override
  String get autoBackupChooseFolder => 'Klasör seç';

  @override
  String get autoBackupCheckPassword => 'Parolayı kontrol et';

  @override
  String get autoBackupCheckRight => 'Parola doğru';

  @override
  String get autoBackupCheckWrong => 'Bu, yedek parolası değil';

  @override
  String get autoBackupChangePassword => 'Parolayı değiştir';

  @override
  String get autoBackupChangePasswordNote =>
      'Yeni parola bundan sonra alınan yedekler için geçerlidir. Klasörde zaten bulunan yedekler eski parolayla açılmaya devam eder.';

  @override
  String get autoBackupPasswordChanged => 'Parola değiştirildi';

  @override
  String get autoBackupOffTitle => 'Otomatik yedekleme kapatılsın mı?';

  @override
  String get autoBackupOffBody =>
      'Kaydedilen yedekler klasörde kalır. Yeniden açmak için bir kez daha parola belirleyip klasör seçersiniz.';

  @override
  String get autoBackupOffConfirm => 'Kapat';

  @override
  String get autoBackupFolderHeading =>
      'Yedeklerin nereye kaydedileceğini seçin';

  @override
  String get autoBackupFolderHintOwn =>
      'Ayrı bir klasör oluşturun veya seçin, örneğin Documents/SmartWarranty.';

  @override
  String get autoBackupFolderHintSafe =>
      'Telefon kaybolursa güvende olmak için hafıza kartında bir klasör ya da başka bir uygulamanın buluta eşitlediği bir klasör seçin.';

  @override
  String get backupBannerBodyOnDevice =>
      'Otomatik yedekler bu telefona kaydediliyor. Başka bir yere bir yedek daha kaydedin.';

  @override
  String get autoBackupNoticeBody =>
      'Siz bakana kadar yeni yedek kaydedilmiyor.';

  @override
  String get autoBackupInvite => 'Otomatik yedeklemeyi aç';

  @override
  String get diagnosticsAutoBackupError => 'Otomatik yedekleme hatası';

  @override
  String get ownershipTitle => 'Sahip olma maliyeti';

  @override
  String get ownershipLocked =>
      'Eşyalarınızın gerçek maliyetini Premium ile görün';

  @override
  String get ownershipOpen => 'Ayrıntıları gör';

  @override
  String get ownershipSpent => 'Toplam harcama';

  @override
  String get ownershipPurchase => 'Satın alma';

  @override
  String ownershipPerYear(String amount) {
    return 'Yılda $amount';
  }

  @override
  String get ownershipByYear => 'Yıllara göre harcama';

  @override
  String get ownershipByCategory => 'Kategoriye göre harcama';

  @override
  String get ownershipNoDate => 'Tarihsiz';

  @override
  String ownershipCovered(String percent) {
    return 'Satın alma değerinin $percent kadarı hâlâ garantide';
  }

  @override
  String get ownershipItems => 'Yıllık maliyete göre eşyalar';

  @override
  String get ownershipEstimate => 'Tahmini güncel değer';

  @override
  String get ownershipEstimateNote =>
      'Fiyatı, kategorisinin kullanım ömrü boyunca eşit olarak düşüren bir tahmindir. Ekspertiz değildir.';

  @override
  String ownershipUndated(String items) {
    return 'Satın alma tarihi olmayan $items tahmin edilmedi';
  }

  @override
  String get ownershipLifetimes => 'Eşyaların kullanım ömrü';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yıl',
      one: '1 yıl',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'Onarımlar satın alma fiyatının $percent kadarını buldu. Yenisinin fiyatıyla karşılaştırın.';
  }

  @override
  String get benefitOwnership => 'Sahip olma maliyeti: onarım, bakım ve değer';
}
