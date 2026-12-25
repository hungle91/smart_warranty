// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get homeEmpty => 'لا توجد أغراض بعد';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get categoriesAndRooms => 'الفئات والغرف';

  @override
  String get categoriesTab => 'الفئات';

  @override
  String get roomsTab => 'الغرف';

  @override
  String get unnamedItem => 'بلا اسم';

  @override
  String get uncategorized => 'بدون فئة';

  @override
  String get createNew => 'إنشاء جديد';

  @override
  String get searchHint => 'بحث';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get actionRename => 'إعادة التسمية';

  @override
  String get actionHide => 'إخفاء';

  @override
  String get actionUnhide => 'إظهار';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionSave => 'حفظ';

  @override
  String get hiddenBadge => 'مخفي';

  @override
  String get newCategoryTitle => 'فئة جديدة';

  @override
  String get newRoomTitle => 'غرفة جديدة';

  @override
  String get renameTitle => 'إعادة التسمية';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get errNameRequired => 'الاسم مطلوب';

  @override
  String get errNameTooLong => 'يجب ألا يزيد الاسم على 40 حرفًا';

  @override
  String get errNameDuplicate => 'هذا الاسم مستخدم بالفعل';

  @override
  String get errGeneric => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String deleteTitle(String name) {
    return 'حذف \"$name\"؟';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيُنقل $count غرض إلى «بدون فئة».',
      many: 'سيُنقل $count غرضًا إلى «بدون فئة».',
      few: 'ستُنقل $count أغراض إلى «بدون فئة».',
      two: 'سيُنقل غرضان إلى «بدون فئة».',
      one: 'سيُنقل غرض واحد إلى «بدون فئة».',
      zero: 'لن يتأثر أي غرض.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'تلفزيون';

  @override
  String get catMobile => 'هاتف';

  @override
  String get catLaptop => 'كمبيوتر';

  @override
  String get catAirConditioner => 'مكيف هواء';

  @override
  String get catWashingMachine => 'غسالة';

  @override
  String get catRefrigerator => 'ثلاجة';

  @override
  String get catWaterPurifier => 'منقي مياه';

  @override
  String get catVehicle => 'مركبة';

  @override
  String get catElectrical => 'كهربائيات / مولد';

  @override
  String get catFurniture => 'أثاث';

  @override
  String get catTools => 'أدوات';

  @override
  String get catJewelry => 'مجوهرات';

  @override
  String get catOther => 'أخرى';

  @override
  String get roomLiving => 'غرفة المعيشة';

  @override
  String get roomBedroom => 'غرفة النوم';

  @override
  String get roomKitchen => 'المطبخ';

  @override
  String get roomBathroom => 'الحمام';

  @override
  String get roomOffice => 'مكتب منزلي';

  @override
  String get roomGarage => 'المرآب';

  @override
  String get roomBalcony => 'الشرفة';

  @override
  String get itemFormNewTitle => 'إضافة غرض';

  @override
  String get itemFormEditTitle => 'تعديل الغرض';

  @override
  String get closeTooltip => 'إغلاق';

  @override
  String get fieldName => 'اسم الغرض';

  @override
  String get requiredMark => 'مطلوب';

  @override
  String get fieldCategory => 'الفئة';

  @override
  String get fieldRoom => 'الغرفة';

  @override
  String get sectionPurchase => 'الشراء';

  @override
  String get fieldPurchaseDate => 'تاريخ الشراء';

  @override
  String get fieldPrice => 'السعر';

  @override
  String get fieldCurrency => 'العملة';

  @override
  String get fieldRetailer => 'البائع';

  @override
  String get sectionWarranty => 'الضمان';

  @override
  String get modeMonths => 'أشهر';

  @override
  String get modeUntil => 'تاريخ الانتهاء';

  @override
  String get fieldMonths => 'الأشهر';

  @override
  String get monthsSuffix => 'أشهر';

  @override
  String get fieldExpiryDate => 'ينتهي الضمان في';

  @override
  String warrantyExpires(String date) {
    return 'ينتهي في: $date';
  }

  @override
  String get sectionProduct => 'تفاصيل المنتج';

  @override
  String get fieldBrand => 'العلامة التجارية';

  @override
  String get fieldModel => 'الطراز';

  @override
  String get fieldSerial => 'الرقم التسلسلي';

  @override
  String get fieldBarcode => 'الباركود';

  @override
  String get fieldInvoiceNo => 'رقم الفاتورة';

  @override
  String get fieldNotes => 'ملاحظات';

  @override
  String get clearDate => 'مسح التاريخ';

  @override
  String get errItemNameTooLong => 'يجب ألا يزيد الاسم على 160 حرفًا';

  @override
  String get errPurchaseInFuture => 'لا يمكن أن يكون تاريخ الشراء في المستقبل';

  @override
  String get errNeedPurchaseDate => 'تاريخ الشراء مطلوب لحساب تاريخ الانتهاء';

  @override
  String get errEndBeforePurchase =>
      'لا يمكن أن يسبق تاريخ الانتهاء تاريخ الشراء';

  @override
  String get errPriceNegative => 'لا يمكن أن يكون السعر سالبًا';

  @override
  String get errPriceInvalid => 'أدخل مبلغًا صالحًا';

  @override
  String get errMonthsRange => 'أدخل من 0 إلى 600 شهر';

  @override
  String errFieldTooLong(int max) {
    return 'النص طويل جدًا (الحد الأقصى $max حرفًا)';
  }

  @override
  String get discardTitle => 'تجاهل التغييرات؟';

  @override
  String get discardKeepEditing => 'متابعة التعديل';

  @override
  String get discardConfirm => 'تجاهل';

  @override
  String get draftFoundTitle => 'لديك مسودة غير محفوظة';

  @override
  String get draftRestore => 'استعادة';

  @override
  String get saveErrNotFound => 'هذا الغرض لم يعد موجودًا.';

  @override
  String get saveErrStale =>
      'تم تغيير هذا الغرض من مكان آخر. ارجع وافتحه مرة أخرى.';

  @override
  String get saveErrCrypto => 'تعذّرت حماية البيانات المشفرة أو قراءتها.';

  @override
  String get saveErrStorage => 'مساحة التخزين غير كافية.';

  @override
  String get loadErrCrypto =>
      'تعذّرت قراءة البيانات المشفرة. استعدها من نسخة احتياطية.';

  @override
  String get loadErrNotFound => 'لم يتم العثور على الغرض.';

  @override
  String get navReminders => 'التذكيرات';

  @override
  String get navReports => 'التقارير';

  @override
  String get emptyHomeTitle => 'ابدأ بأغلى أغراضك ثمنًا';

  @override
  String get emptyHomeBody =>
      'أضف أول غرض وسيتتبع Smart Warranty ضمانه ويذكّرك قبل انتهائه.';

  @override
  String get emptyHomeAction => 'إضافة غرض';

  @override
  String get homeGreetingMorning => 'صباح الخير';

  @override
  String get homeGreetingNoon => 'طاب يومك';

  @override
  String get homeGreetingAfternoon => 'مساء الخير';

  @override
  String get homeGreetingEvening => 'مساء الخير';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday، $date';
  }

  @override
  String get quickAddTitle => 'إضافة غرض';

  @override
  String get quickAddScanReceipt => 'مسح إيصال';

  @override
  String get quickAddScanReceiptHint => 'يملأ الاسم والتاريخ والسعر';

  @override
  String get quickAddManual => 'إدخال يدوي';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تبقّت $count عملية مسح مجانية هذا الشهر',
      many: 'تبقّت $count عملية مسح مجانية هذا الشهر',
      few: 'تبقّت $count عمليات مسح مجانية هذا الشهر',
      two: 'تبقّت عمليتا مسح مجانيتان هذا الشهر',
      one: 'تبقّت عملية مسح مجانية واحدة هذا الشهر',
      zero: 'لا توجد عمليات مسح مجانية متبقية هذا الشهر',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => 'لا توجد عمليات مسح مجانية متبقية هذا الشهر';

  @override
  String quickAddOcrBadge(int count) {
    return 'متبقٍ $count';
  }

  @override
  String get quickAddManualHint => 'اكتب الاسم فقط';

  @override
  String get quickAddPickPhoto => 'صورة';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr => 'سيُرفق الملف ولن يُقرأ تلقائيًا';

  @override
  String get receiptTip => 'ضع الإيصال على سطح داكن في إضاءة جيدة';

  @override
  String get cameraPrimerBody =>
      'هل تسمح بالوصول إلى الكاميرا لتصوير الإيصال؟ تبقى الصورة على جهازك.';

  @override
  String get cameraDeniedBody =>
      'لم يتم منح الإذن بالوصول إلى الكاميرا. لا يزال بإمكانك اختيار صورة موجودة.';

  @override
  String get cameraBlockedBody =>
      'الوصول إلى الكاميرا متوقف. فعّله من إعدادات النظام أو اختر صورة موجودة.';

  @override
  String get cameraAllow => 'سماح';

  @override
  String get cameraChoosePhoto => 'اختيار صورة';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get actionClose => 'إغلاق';

  @override
  String get fabAddItem => 'إضافة غرض';

  @override
  String itemDeleted(String name) {
    return 'تم حذف $name';
  }

  @override
  String get actionUndo => 'تراجع';

  @override
  String get actionRestore => 'استعادة';

  @override
  String get recentlyDeletedTitle => 'المحذوفات الأخيرة';

  @override
  String get recentlyDeletedEmpty => 'لا شيء محذوف';

  @override
  String get recentlyDeletedNote =>
      'تُحفظ الأغراض المحذوفة 30 يومًا لتتمكن من استعادتها.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يتبقى $count يوم',
      many: 'يتبقى $count يومًا',
      few: 'تتبقى $count أيام',
      two: 'يتبقى يومان',
      one: 'يتبقى يوم واحد',
      zero: 'انتهت المهلة',
    );
    return 'حُذف في $date · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return 'تمت استعادة $name';
  }

  @override
  String restoreItemSemantics(String name) {
    return 'استعادة $name';
  }

  @override
  String get actionEdit => 'تعديل';

  @override
  String menuActionsFor(String name) {
    return 'إجراءات $name';
  }

  @override
  String get menuActions => 'إجراءات';

  @override
  String get statusActive => 'ضمن الضمان';

  @override
  String get statusExpiringSoon => 'ينتهي قريبًا';

  @override
  String get statusExpired => 'منتهي';

  @override
  String get statusNone => 'لا توجد معلومات ضمان';

  @override
  String get remainingLastDay => 'اليوم آخر يوم في الضمان';

  @override
  String get expiredYesterday => 'انتهى أمس';

  @override
  String get warrantyNoInfo => 'لا توجد معلومات ضمان بعد';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شهر',
      many: '$count شهرًا',
      few: '$count أشهر',
      two: 'شهران',
      one: 'شهر واحد',
      zero: '0 شهر',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سنة',
      many: '$count سنة',
      few: '$count سنوات',
      two: 'سنتان',
      one: 'سنة واحدة',
      zero: '0 سنة',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return 'المتبقي $text';
  }

  @override
  String expiredAgo(String text) {
    return 'انتهى منذ $text';
  }

  @override
  String get attachStripLabel => 'المرفقات';

  @override
  String get attachAddPhoto => 'صورة';

  @override
  String get attachAddReceipt => 'إيصال';

  @override
  String get attachSheetTitle => 'إضافة ملف';

  @override
  String get attachKindHeading => 'نوع الملف';

  @override
  String get kindPhoto => 'صورة';

  @override
  String get kindReceipt => 'إيصال';

  @override
  String get kindWarrantyCard => 'بطاقة الضمان';

  @override
  String get kindManual => 'دليل الاستخدام';

  @override
  String get kindServiceBill => 'فاتورة الخدمة';

  @override
  String get kindOther => 'أخرى';

  @override
  String get attachSourceCamera => 'التقاط صورة';

  @override
  String get attachSourceGallery => 'اختيار صورة';

  @override
  String get attachSourcePdf => 'اختيار ملف PDF';

  @override
  String get attachRemove => 'إزالة الملف';

  @override
  String get attachProcessing => 'جارٍ معالجة الملف';

  @override
  String get actionProcessing => 'جارٍ المعالجة';

  @override
  String get attachErrStorageFull =>
      'مساحة التخزين ممتلئة. أفرغ بعض المساحة وحاول مرة أخرى.';

  @override
  String get attachErrTooLarge =>
      'هذا الملف كبير جدًا (الحد الأقصى 25 ميغابايت).';

  @override
  String get attachErrUnsupported =>
      'الملفات المدعومة هي JPEG وPNG وWebP وPDF فقط.';

  @override
  String get attachErrCorrupt => 'تعذّرت قراءة هذا الملف.';

  @override
  String get attachErrNotFound => 'لم يتم العثور على الملف.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم حفظ الغرض، لكن تعذّر إرفاق $count ملف.',
      many: 'تم حفظ الغرض، لكن تعذّر إرفاق $count ملفًا.',
      few: 'تم حفظ الغرض، لكن تعذّر إرفاق $count ملفات.',
      two: 'تم حفظ الغرض، لكن تعذّر إرفاق ملفين.',
      one: 'تم حفظ الغرض، لكن تعذّر إرفاق ملف واحد.',
      zero: 'تم حفظ الغرض.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'تكرار';

  @override
  String get actionShareInfo => 'مشاركة المعلومات';

  @override
  String savedNamed(String name) {
    return 'تم حفظ $name';
  }

  @override
  String get itemDuplicated => 'تم تكرار الغرض';

  @override
  String get openInvoice => 'فتح الإيصال';

  @override
  String get addWarrantyInfo => 'إضافة ضمان';

  @override
  String get detailSectionProduct => 'المنتج';

  @override
  String get serialShow => 'إظهار';

  @override
  String get serialHide => 'إخفاء';

  @override
  String get serialCopy => 'نسخ';

  @override
  String get serialCopied => 'تم نسخ الرقم التسلسلي';

  @override
  String itemCopyName(String name) {
    return '$name (نسخة)';
  }

  @override
  String attachGridTitle(int count) {
    return 'الصور والمستندات ($count)';
  }

  @override
  String get viewerActionShare => 'مشاركة';

  @override
  String get viewerActionChangeKind => 'تغيير النوع';

  @override
  String get viewerChangeKindTitle => 'تغيير نوع الملف';

  @override
  String get viewerEncryptedNote =>
      'الملفات مشفرة على هذا الجهاز. عند المشاركة تُرسل نسخة غير مشفرة.';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return 'الصفحة $page';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return 'الصفحة $page/$total';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return 'الصفحة $page من $total';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'عرض أول $count صفحات فقط';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind، $name، الملف $index من $total';
  }

  @override
  String get homeSearchHint => 'ابحث عن الأغراض أو العلامة أو الرقم التسلسلي…';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get filterAll => 'الكل';

  @override
  String get sortLabel => 'ترتيب';

  @override
  String get sortExpiry => 'الأقرب انتهاءً أولًا';

  @override
  String get sortName => 'الاسم';

  @override
  String get sortPurchaseDate => 'تاريخ الشراء';

  @override
  String get sortPrice => 'السعر';

  @override
  String get noMatchesTitle => 'لم يتم العثور على أغراض';

  @override
  String get clearFilters => 'مسح عوامل التصفية';

  @override
  String get settingsExpiringTitle => 'حد \"ينتهي قريبًا\"';

  @override
  String get settingsExpiringHint =>
      'تُعدّ الأغراض التي ينتهي ضمانها خلال هذا العدد من الأيام منتهية قريبًا.';

  @override
  String get attentionTitle => 'تحتاج إلى انتباه';

  @override
  String get overviewSubtitle => 'كل ضماناتك في مكان واحد';

  @override
  String get ringCaption => 'ضمان ساري';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '$percent٪ من العناصر ذات التاريخ ضمانها ساري، $inWarranty من $tracked: $active أمامه وقت طويل، $soon ينتهي قريبًا، $expired منتهٍ';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return 'ضمانها ساري: $inWarranty من $tracked ذات تاريخ';
  }

  @override
  String get overviewLegendActive => 'أمامه وقت طويل';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count، اضغط للتصفية';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count غرض',
      many: '$count غرضًا',
      few: '$count أغراض',
      two: 'غرضان',
      one: 'غرض واحد',
      zero: 'لا أغراض',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'إجمالي قيمة المشتريات';

  @override
  String get reportsAddPrice => 'أضف سعر الشراء لعرض القيمة الإجمالية';

  @override
  String reportsActive(int count) {
    return '$count ضمن الضمان';
  }

  @override
  String get reportsTimelineTitle =>
      'الضمانات التي تنتهي خلال 12 شهرًا القادمة';

  @override
  String reportsTimelinePeak(String month, int count) {
    return 'الأعلى: $month، العدد: $count';
  }

  @override
  String get reportsTimelineNone => 'لا تنتهي أي ضمانات خلال 12 شهرًا القادمة';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'مخطط شريطي لانتهاء الضمانات خلال الأشهر الـ12 القادمة. يعرض الجدول أدناه كل شهر.';

  @override
  String get reportsTableToggle => 'عرض كجدول';

  @override
  String get reportsTableMonth => 'الشهر';

  @override
  String get reportsTableCount => 'الأغراض المنتهية';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: $count أغراض';
  }

  @override
  String get reportsBreakdownTitle => 'حسب الغرفة';

  @override
  String get benefitBreakdown => 'توزيع القيمة حسب الغرفة والفئة';

  @override
  String get reportsBreakdownByCategory => 'حسب الفئة';

  @override
  String get reportsNoRoom => 'بدون غرفة';

  @override
  String reportsBreakdownRest(int count) {
    return 'أخرى ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return 'لا يشمل $items بعملات أخرى';
  }

  @override
  String get reportsBreakdownLocked => 'اعرف قيمة كل غرفة مع Premium';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount، $items';
  }

  @override
  String get reportsExportPdf => 'تصدير تقرير PDF للتأمين';

  @override
  String get reportPdfTitle => 'تقرير الضمان للتأمين';

  @override
  String reportPdfGenerated(String date) {
    return 'تاريخ الإنشاء: $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'المالك: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'الأغراض: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'ضمن الضمان: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'القيمة الإجمالية: $amount';
  }

  @override
  String get reportPdfColumnItem => 'الغرض';

  @override
  String get reportPdfColumnBrandModel => 'العلامة / الطراز';

  @override
  String get reportPdfColumnSerial => 'الرقم التسلسلي';

  @override
  String get reportPdfColumnPurchased => 'الشراء';

  @override
  String get reportPdfColumnPrice => 'السعر';

  @override
  String get reportPdfColumnStatus => 'الضمان';

  @override
  String get reportPdfAppendix => 'ملحق: الإيصالات';

  @override
  String reportPdfReceiptOf(String name) {
    return 'الإيصال: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return 'تعذّر تضمين $count صور في هذا التقرير';
  }

  @override
  String get reportPdfFooter => 'الأسعار كما سجّلها المالك';

  @override
  String reportPdfPage(String page, String total) {
    return 'الصفحة $page / $total';
  }

  @override
  String get reportExportTitle => 'تقرير PDF للتأمين';

  @override
  String get reportScopeTitle => 'ما يتم تضمينه';

  @override
  String get reportScopeStatus => 'الحالة';

  @override
  String get reportScopePick => 'اختر…';

  @override
  String get reportOptPhotos => 'تضمين صور الأغراض';

  @override
  String get reportOptReceipts => 'تضمين الإيصالات في الملحق';

  @override
  String get reportOptMask => 'إخفاء الأرقام التسلسلية';

  @override
  String get reportOptMaskHint => 'تظهر آخر 4 أحرف فقط';

  @override
  String get reportOptOwner => 'اسم المالك (اختياري)';

  @override
  String get reportPreviewTitle => 'معاينة الصفحة 1';

  @override
  String get reportPreviewEmpty => 'لا توجد أغراض في هذا النطاق';

  @override
  String get reportPreviewFailed => 'تعذّر عرض المعاينة';

  @override
  String get reportExportAction => 'تصدير ومشاركة';

  @override
  String reportGenerating(int done, int total) {
    return 'جارٍ إنشاء PDF… $done/$total أغراض';
  }

  @override
  String get reportFontJapanese => 'اليابانية';

  @override
  String get reportFontKorean => 'الكورية';

  @override
  String get reportFontChineseSimplified => 'الصينية المبسطة';

  @override
  String get reportFontChineseTraditional => 'الصينية التقليدية';

  @override
  String get reportFontNeededTitle => 'هل تريد تنزيل خط؟';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'يحتاج هذا التقرير إلى خط $fonts ($size) لعرض نصه. يتم تنزيله مرة واحدة ويُحفظ على هذا الجهاز.';
  }

  @override
  String get reportFontDownload => 'تنزيل';

  @override
  String reportFontDownloading(int percent) {
    return 'جارٍ تنزيل الخط… $percent%';
  }

  @override
  String get reportFontFailedTitle => 'لم يتم تنزيل الخط';

  @override
  String get reportFontFailedBody =>
      'يمكنك التصدير الآن، لكن قد تظهر بعض الأحرف كمربعات.';

  @override
  String get reportFontExportAnyway => 'التصدير على أي حال';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'سيتم تنزيل خط $fonts ($size) عند التصدير.';
  }

  @override
  String reportSkippedSnack(int count) {
    return 'تعذّر تضمين $count صور في التقرير';
  }

  @override
  String get reportExportFailed => 'تعذّر إنشاء ملف PDF';

  @override
  String get notifChannelWarranty => 'تذكيرات الضمان';

  @override
  String get notifChannelMaintenance => 'الصيانة';

  @override
  String get notifChannelCustom => 'تذكيرات مخصصة';

  @override
  String get notifTitleLastDay => 'اليوم آخر يوم في الضمان';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'يتبقى $days يوم على انتهاء الضمان',
      many: 'يتبقى $days يومًا على انتهاء الضمان',
      few: 'تتبقى $days أيام على انتهاء الضمان',
      two: 'يتبقى يومان على انتهاء الضمان',
      one: 'يتبقى يوم واحد على انتهاء الضمان',
      zero: 'اليوم آخر يوم في الضمان',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'الضمان على وشك الانتهاء';

  @override
  String notifBodyLastDay(String item) {
    return '$item: افحصه اليوم';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: افحصه وطالب بالضمان إذا لزم الأمر';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: ينتهي الضمان في $date (يتبقى $days يوم). هل تريد فحصه قبل ذلك؟';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count ضمانات تنتهي قريبًا';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: اليوم';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: يتبقى $days يوم';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody => 'ضمان على وشك الانتهاء. افتح التطبيق للاطلاع.';

  @override
  String get notifGroupHiddenBody => 'افتح التطبيق للاطلاع.';

  @override
  String get notifActionView => 'عرض';

  @override
  String get notifActionSnoozeSevenDays => 'تأجيل 7 أيام';

  @override
  String get notifActionSnoozeToLastDay => 'تأجيل إلى آخر يوم';

  @override
  String get notifActionDone => 'تم';

  @override
  String get notifActionMute => 'إيقاف التذكير';

  @override
  String remSegUpcoming(int count) {
    return 'القادمة ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'المتأخرة ($count)';
  }

  @override
  String get remSegDone => 'المنجزة';

  @override
  String get remGroupToday => 'اليوم';

  @override
  String get remGroupThisWeek => 'هذا الأسبوع';

  @override
  String get remGroupThisMonth => 'هذا الشهر';

  @override
  String get remGroupLater => 'لاحقًا';

  @override
  String remNextDates(String dates) {
    return 'التذكيرات اللاحقة: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'تاريخ الانتهاء: $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'التذكير التالي: $date، $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'آخر تذكير: $date، $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'تم وضع علامة كمكتمل ($milestone)';
  }

  @override
  String get remActionDone => 'تم';

  @override
  String get remDoneSnack => 'تم وضع علامة الإنجاز';

  @override
  String get remSnoozedSevenDays => 'تم التأجيل 7 أيام';

  @override
  String get remSnoozedToLastDay => 'تم التأجيل إلى آخر يوم';

  @override
  String get remEmptyUpcoming => 'لا توجد تذكيرات قادمة';

  @override
  String get remEmptyUpcomingBody =>
      'تظهر هنا تذكيرات الضمان والتذكيرات المخصصة.';

  @override
  String get remEmptyOverdue => 'لا توجد تذكيرات متأخرة';

  @override
  String get remEmptyOverdueBody =>
      'تظهر هنا التذكيرات التي فات موعدها ولم تكتمل.';

  @override
  String get remEmptyDone => 'لا توجد تذكيرات مكتملة';

  @override
  String get remEmptyDoneBody => 'تظهر هنا التذكيرات التي تحددها كمنجزة.';

  @override
  String remBadgeLabel(int count) {
    return '$count تذكيرات تحتاج إلى انتباه';
  }

  @override
  String get setRemSection => 'التذكيرات';

  @override
  String get setRemEnabled => 'تذكيرات الضمان';

  @override
  String get setRemOffsets => 'أيام التذكير الافتراضية';

  @override
  String get setRemTime => 'وقت التذكير';

  @override
  String remOffsetsValue(String days) {
    return 'قبل $days يومًا';
  }

  @override
  String get remOffsetsSheetHint =>
      'اختر متى تريد أن تُذكَّر قبل انتهاء الضمان.';

  @override
  String get remOffsetOnDay => 'في اليوم الأخير';

  @override
  String get remOffsetsUseDefault => 'استخدام الافتراضي';

  @override
  String get remOffsetsNeedOne => 'اختر خيارًا واحدًا على الأقل';

  @override
  String get formRemSection => 'التذكيرات';

  @override
  String get formRemSwitch => 'ذكّرني بهذا الضمان';

  @override
  String formRemOffsets(String value) {
    return 'التذكير قبل: $value يومًا';
  }

  @override
  String detailRemRow(int count) {
    return 'التذكيرات ($count قادمة)';
  }

  @override
  String get detailRemOff => 'تذكيرات الضمان: متوقفة';

  @override
  String get remBannerOff => 'الإشعارات متوقفة';

  @override
  String get remBannerEnable => 'تفعيل';

  @override
  String get primerTitle => 'احصل على التذكير في الوقت المناسب';

  @override
  String get primerBody =>
      'يمكن لـ Smart Warranty إشعارك قبل انتهاء الضمان. تبقى التذكيرات على هذا الجهاز.';

  @override
  String get primerBodyReminder =>
      'يمكن لـ Smart Warranty إشعارك عندما يحين موعد التذكير. تبقى التذكيرات على هذا الجهاز.';

  @override
  String get primerAllow => 'سماح';

  @override
  String get primerLater => 'ليس الآن';

  @override
  String get notifHiddenCustomBody => 'لديك تذكير. افتح التطبيق للاطلاع.';

  @override
  String get remAdd => 'إضافة تذكير';

  @override
  String get remDeletedSnack => 'تم حذف التذكير';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوم',
      zero: '0 يوم',
    );
    return 'يتكرر كل $_temp0';
  }

  @override
  String get remFormNewTitle => 'تذكير جديد';

  @override
  String get remFormEditTitle => 'تعديل التذكير';

  @override
  String get remFieldItem => 'الغرض';

  @override
  String get remFieldTitle => 'العنوان';

  @override
  String get remFieldDate => 'التاريخ';

  @override
  String get remFieldTime => 'الوقت';

  @override
  String get remFieldRepeat => 'التكرار';

  @override
  String get remRepeatNone => 'بدون تكرار';

  @override
  String get remRepeatEveryN => 'بعدد الأيام';

  @override
  String get remRepeatDaysField => 'الأيام بين التذكيرات';

  @override
  String get remErrItem => 'اختر غرضًا';

  @override
  String get remNoItemsTitle => 'أضف عنصرًا أولًا';

  @override
  String get remNoItemsBody =>
      'التذكير يتبع عنصرًا. أضف عنصرًا ثم اضبط التذكير.';

  @override
  String get remErrTitle => 'أدخل عنوانًا';

  @override
  String get remErrTitleLong => 'استخدم 80 حرفًا على الأكثر';

  @override
  String get remErrDate => 'اختر تاريخًا';

  @override
  String get remErrPast => 'اختر اليوم أو تاريخًا لاحقًا';

  @override
  String get remErrRepeat => 'استخدم رقمًا من 1 إلى 365';

  @override
  String get scanReviewTitle => 'مراجعة التفاصيل';

  @override
  String get scanDiscardTitle => 'تجاهل البيانات الممسوحة؟';

  @override
  String get scanReading => 'جارٍ قراءة الإيصال…';

  @override
  String scanFoundCount(int count) {
    return 'تم العثور على $count تفاصيل';
  }

  @override
  String get scanFromReceipt => 'من الإيصال';

  @override
  String get scanTapToEnter => '—  (اضغط للإدخال)';

  @override
  String scanReceiptSays(String value) {
    return 'الإيصال يذكر: $value';
  }

  @override
  String get scanUseValue => 'استخدام';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'في المرة السابقة أدخلت $duration لـ $name';
  }

  @override
  String get scanNothingRead =>
      'تعذّرت قراءة أي نص على الإيصال. لا يزال بإمكانك إدخاله يدويًا – الصورة مرفقة.';

  @override
  String get scanRetake => 'إعادة التصوير';

  @override
  String get scanMoreDetails => 'المزيد من التفاصيل';

  @override
  String get scanZoomReceipt => 'تكبير صورة الإيصال';

  @override
  String get quickAddScanCode => 'مسح رمز';

  @override
  String get codeScanTitle => 'مسح رمز';

  @override
  String get codeScanHint => 'وجّه الكاميرا نحو باركود أو رمز QR';

  @override
  String get codeManual => 'إدخال الرمز يدويًا';

  @override
  String get codeManualLabel => 'الرمز';

  @override
  String get codeFlashTooltip => 'الفلاش';

  @override
  String get codeCameraError =>
      'تعذّر تشغيل الكاميرا. لا يزال بإمكانك إدخال الرمز يدويًا.';

  @override
  String codeMatchTitle(String name) {
    return 'لقد حفظت $name من قبل';
  }

  @override
  String get codeUseAsSerial => 'استخدامه كرقم تسلسلي؟';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'يبدو الرمز كرقم تسلسلي: $serial';
  }

  @override
  String get codeNotSerial => 'لا';

  @override
  String get codePrimerBody =>
      'هل تسمح بالوصول إلى الكاميرا لمسح الرموز؟ لا يغادر أي شيء جهازك.';

  @override
  String get codeDeniedBody =>
      'لم يتم منح الإذن بالوصول إلى الكاميرا، لذا لا يمكن مسح الرموز.';

  @override
  String get codeBlockedBody =>
      'الوصول إلى الكاميرا متوقف. فعّله من إعدادات النظام لمسح الرموز.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => 'حماية كاملة لمقتنيات منزلك';

  @override
  String get benefitItems => 'أغراض غير محدودة';

  @override
  String get benefitPdf => 'تقارير PDF للتأمين';

  @override
  String get benefitBackup => 'نسخ احتياطية مع الصور والإيصالات';

  @override
  String get benefitAppLock => 'قفل التطبيق';

  @override
  String get benefitOcr => 'مسح غير محدود للإيصالات';

  @override
  String get benefitAttachments => 'ملفات غير محدودة لكل غرض';

  @override
  String get benefitCsv => 'تصدير CSV';

  @override
  String get planYearly => 'الخطة السنوية';

  @override
  String get planMonthly => 'الخطة الشهرية';

  @override
  String get planLifetime => 'مدى الحياة';

  @override
  String pricePerYear(String price) {
    return '$price/سنة';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/شهر';
  }

  @override
  String paywallSave(int percent) {
    return 'وفّر $percent%';
  }

  @override
  String paywallTrialDays(int days) {
    return 'تجربة مجانية لمدة $days يومًا';
  }

  @override
  String get paywallTrialGeneric => 'تجربة مجانية';

  @override
  String paywallCtaTrialDays(int days) {
    return 'جرّب مجانًا لمدة $days يومًا';
  }

  @override
  String get paywallCtaTrial => 'جرّب مجانًا';

  @override
  String get paywallCtaBuy => 'شراء';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return 'بعد $days يومًا من التجربة، يتجدد الاشتراك تلقائيًا بسعر $price حتى تلغيه. يمكنك الإلغاء في أي وقت على Google Play.';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'بعد التجربة المجانية، يتجدد الاشتراك تلقائيًا بسعر $price حتى تلغيه. يمكنك الإلغاء في أي وقت على Google Play.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. يتجدد تلقائيًا حتى تلغيه. يمكنك الإلغاء في أي وقت على Google Play.';
  }

  @override
  String get paywallLifetimeTerms => 'دفعة واحدة، بدون تجديد تلقائي.';

  @override
  String get paywallClose => 'إغلاق';

  @override
  String get paywallRestore => 'استعادة المشتريات';

  @override
  String get paywallTerms => 'الشروط';

  @override
  String get paywallPrivacy => 'الخصوصية';

  @override
  String get paywallOfferingError => 'تعذّر تحميل الخطط.';

  @override
  String get paywallBuying => 'جارٍ معالجة عملية الشراء';

  @override
  String get paywallPending =>
      'عملية الشراء قيد الانتظار. سيُفعَّل Premium عند اكتمالها.';

  @override
  String get paywallFailed => 'لم تتم عملية الشراء. حاول مرة أخرى لاحقًا.';

  @override
  String get paywallWelcomeTitle => 'مرحبًا بك في Premium';

  @override
  String get paywallContinue => 'متابعة';

  @override
  String get restoreDone => 'تمت استعادة Premium.';

  @override
  String get restoreNone => 'لم يتم العثور على عملية شراء لاستعادتها.';

  @override
  String get restoreFailed => 'فشلت الاستعادة. لم تتغير بياناتك.';

  @override
  String get purchaseRestoreFailed =>
      'تعذّرت استعادة المشتريات. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get restoreBackupAction => 'استعادة نسخة احتياطية';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'عرض Premium';

  @override
  String itemsLimitTitle(int limit) {
    return 'استخدمت $limit/$limit من الأغراض المجانية';
  }

  @override
  String get itemsLimitBody =>
      'اشترك في Premium لإضافة أي عدد من الأغراض. الأغراض الحالية تبقى كما هي.';

  @override
  String get settingsSecuritySection => 'الأمان';

  @override
  String get lockSettingTitle => 'قفل التطبيق';

  @override
  String get lockAutoLockTitle => 'القفل بعد';

  @override
  String get lockTimeoutImmediate => 'فورًا';

  @override
  String get lockTimeout1m => 'دقيقة واحدة';

  @override
  String get lockTimeout5m => '5 دقائق';

  @override
  String get lockScreenTitle => 'Smart Warranty مقفل';

  @override
  String get lockScreenBody =>
      'استخدم بصمة الإصبع أو الوجه أو قفل الشاشة للفتح. يُخفى المحتوى من شاشة التطبيقات الأخيرة.';

  @override
  String get lockUnlock => 'إلغاء القفل';

  @override
  String get lockAuthReasonUnlock => 'إلغاء قفل Smart Warranty';

  @override
  String get lockAuthReasonEnable => 'أكّد لتفعيل قفل التطبيق';

  @override
  String get lockAuthReasonDisable => 'أكّد لإيقاف قفل التطبيق';

  @override
  String get lockEnableTitle => 'تفعيل قفل التطبيق';

  @override
  String get lockEnableBody =>
      'لن تعرض الإشعارات أسماء الأغراض أثناء تفعيل قفل التطبيق. يمنع قفل التطبيق الآخرين من فتحه فقط، ولا يضيف تشفيرًا إضافيًا.';

  @override
  String get lockEnableConfirm => 'تفعيل';

  @override
  String get lockNoScreenLockTitle => 'عيّن قفل الشاشة أولًا';

  @override
  String get lockNoScreenLockBody =>
      'يستخدم قفل التطبيق قفل شاشة هاتفك. عيّن واحدًا من إعدادات النظام ثم حاول مرة أخرى.';

  @override
  String get lockOpenSecuritySettings => 'فتح إعدادات الأمان';

  @override
  String get lockTurnedOffTitle => 'تم إيقاف قفل التطبيق';

  @override
  String get lockTurnedOffBody =>
      'لم يعد لهاتفك قفل شاشة، لذا تم إيقاف قفل التطبيق. عيّن قفل الشاشة ثم شغّل قفل التطبيق مجددًا من الإعدادات.';

  @override
  String get settingsUpgradeShort => 'ترقية';

  @override
  String get settingsManageShort => 'إدارة';

  @override
  String settingsFreeUsage(int used, int limit) {
    return 'تم استخدام $used/$limit من العناصر المجانية';
  }

  @override
  String get backupLastToday => 'اليوم';

  @override
  String backupLastDaysAgo(int count) {
    return 'منذ $count يوم';
  }

  @override
  String get backupLastNever => 'أبدًا';

  @override
  String get settingsPremiumActive => 'Premium مفعّل';

  @override
  String get settingsPremiumLifetime => 'مدى الحياة';

  @override
  String settingsPremiumUntil(String date) {
    return 'صالح حتى $date';
  }

  @override
  String get settingsAppearanceSection => 'المظهر';

  @override
  String get settingsThemeTitle => 'السمة';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsComfortTitle => 'العرض المريح';

  @override
  String get settingsComfortHint =>
      'نص وأزرار أكبر، وتسميات تحت الأيقونات، وبطاقات أبسط.';

  @override
  String get settingsDynamicColorTitle => 'اللون الديناميكي';

  @override
  String get settingsDynamicColorHint =>
      'استخدم لون التمييز الخاص بالنظام. يتطلب Android 12 أو أحدث. تبقى ألوان حالة الضمان كما هي.';

  @override
  String get comfortPreviewItemName => 'غسالة';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'غرفة الغسيل';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get onboardingStart => 'ابدأ';

  @override
  String get onboardingStep1Title => 'كل إيصالاتك في مكان واحد';

  @override
  String get onboardingStep1Body =>
      'صوّر الإيصالات وبطاقات الضمان واعثر عليها مجددًا في ثانيتين';

  @override
  String get onboardingStep2Title => 'لا تفوّت موعد انتهاء الضمان';

  @override
  String get onboardingStep2Body =>
      'تذكيرات قبل 30 يومًا و7 أيام، وفي يوم الانتهاء';

  @override
  String get onboardingStep3Title => 'خصوصية على هاتفك';

  @override
  String get onboardingStep3Body =>
      'لا حاجة إلى حساب. الإيصالات والأرقام التسلسلية والملاحظات مشفرة وتبقى على هذا الهاتف فقط';

  @override
  String onboardingPageOf(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get quickSetupTitle => 'إعداد سريع';

  @override
  String get quickSetupSubtitle => 'اختر عملة وأسلوب العرض.';

  @override
  String get quickSetupCurrencyHint =>
      'تُستخدم للعناصر الجديدة والإجماليات. تم اختيارها حسب لغتك.';

  @override
  String get onboardingStep1Note =>
      'لا حاجة إلى حساب · تبقى البيانات على هاتفك';

  @override
  String get onboardingStep2Note =>
      'يمكنك تغيير مواعيد التذكير في أي وقت من الإعدادات';

  @override
  String get onboardingStep3Note => 'اقفل التطبيق ببصمة الإصبع أو الوجه';

  @override
  String get quickSetupBadge => 'الخطوة الأخيرة';

  @override
  String get quickSetupNote => 'يمكنك تغيير هذا لاحقًا من الإعدادات';

  @override
  String get quickSetupPreview => 'معاينة';

  @override
  String get settingsCurrencyTitle => 'العملة';

  @override
  String get currencyPickerTitle => 'اختيار العملة';

  @override
  String get currencySearchHint => 'البحث برمز العملة';

  @override
  String get settingsBackupSection => 'النسخ الاحتياطي والنقل';

  @override
  String get settingsOrganizeSection => 'التنظيم';

  @override
  String get settingsBackupSub => 'احفظ عناصرك في ملف';

  @override
  String get settingsRestoreSub => 'استعد العناصر من نسخة احتياطية';

  @override
  String get settingsImportSub => 'أضف عناصر من جدول بيانات';

  @override
  String get settingsExportSub => 'احفظ قائمة عناصرك كجدول بيانات';

  @override
  String get backupTitle => 'نسخ احتياطي';

  @override
  String get restoreTitle => 'استعادة';

  @override
  String get backupStepContent => 'المحتوى';

  @override
  String get backupStepPassword => 'كلمة المرور';

  @override
  String get backupStepSave => 'حفظ';

  @override
  String backupFreeWarning(int files) {
    return 'لن تتضمن هذه النسخة الاحتياطية $files من الصور والإيصالات. الإيصالات هي إثباتك عند المطالبة بالضمان. يحفظ Premium كل شيء.';
  }

  @override
  String get backupThumbsOnly => 'الاحتفاظ بالصور المصغرة فقط';

  @override
  String get backupTooLarge =>
      'تتجاوز هذه النسخة الاحتياطية 2 غيغابايت. احتفظ بالصور المصغرة فقط لتقليل حجمها.';

  @override
  String get backupTooLargeThumbs =>
      'لا تزال هذه النسخة الاحتياطية أكبر من 2 غيغابايت لأن الإيصالات والمستندات تحتفظ بأصولها.';

  @override
  String get backupContinue => 'متابعة';

  @override
  String get backupPasswordLabel => 'كلمة المرور';

  @override
  String get backupPasswordConfirm => 'تأكيد كلمة المرور';

  @override
  String get backupPasswordShow => 'إظهار كلمة المرور';

  @override
  String get backupPasswordHide => 'إخفاء كلمة المرور';

  @override
  String get backupPasswordHelp => '8 حرفًا على الأقل';

  @override
  String get backupPasswordTooShort => 'استخدم 8 حرفًا على الأقل';

  @override
  String get backupPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get backupStrengthWeak => 'ضعيفة';

  @override
  String get backupStrengthFair => 'مقبولة';

  @override
  String get backupStrengthStrong => 'قوية';

  @override
  String get backupPasswordWarning =>
      'لا يستطيع Smart Warranty استرداد كلمة المرور هذه. احتفظ بها في مكان آمن.';

  @override
  String get backupPasswordSaved => 'لقد حفظت كلمة المرور في مكان آمن';

  @override
  String get backupNotEstimated => 'لم يُقدَّر';

  @override
  String get backupMissingLength => 'أدخل كلمة مرور من 8 أحرف على الأقل.';

  @override
  String get backupMissingConfirm => 'أدخل كلمة المرور نفسها مرة أخرى.';

  @override
  String get backupMissingTick => 'حدد المربع بعد حفظ كلمة المرور.';

  @override
  String get backupSaving => 'جارٍ إنشاء النسخة الاحتياطية…';

  @override
  String backupProgress(int done, int total) {
    return '$done من $total';
  }

  @override
  String get backupPicking => 'اختر مكان حفظ الملف';

  @override
  String get backupNotSavedTitle => 'لم يتم الحفظ بعد';

  @override
  String get backupNotSavedBody =>
      'النسخة الاحتياطية جاهزة، لكنك لم تختر مكان حفظها.';

  @override
  String get backupChooseLocation => 'اختيار الموقع';

  @override
  String get backupLeave => 'مغادرة';

  @override
  String backupDoneTitle(int items) {
    return 'تم نسخ $items أغراض احتياطيًا';
  }

  @override
  String get backupDoneTip =>
      'احفظ الملف في مكان غير هذا الهاتف، مثل Google Drive أو جهاز كمبيوتر. إذا فقدت الهاتف، يمكنك الاستعادة.';

  @override
  String backupDoneSkippedFields(int count) {
    return 'تعذّرت قراءة $count حقول فتُركت فارغة';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    return 'تعذّرت قراءة $count ملفات وهي غير موجودة في النسخة الاحتياطية';
  }

  @override
  String get backupDone => 'تم';

  @override
  String get backupFailedStorage =>
      'مساحة التخزين غير كافية للنسخة الاحتياطية.';

  @override
  String get backupFailedGeneric => 'تعذّر إنشاء النسخة الاحتياطية.';

  @override
  String get backupTryAgain => 'حاول مرة أخرى';

  @override
  String get backupStopTitle => 'إيقاف النسخ الاحتياطي؟';

  @override
  String get backupStopBody => 'سيتم حذف الملف غير المكتمل.';

  @override
  String get backupStopConfirm => 'إيقاف';

  @override
  String get backupKeepGoing => 'متابعة';

  @override
  String get backupContentHeading => 'ما الذي سيُنسخ احتياطيًا؟';

  @override
  String get backupStatItems => 'أغراض';

  @override
  String get backupStatFiles => 'صور ومستندات';

  @override
  String backupLastAt(String when) {
    return 'آخر نسخة احتياطية: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'ملف أصغر، حوالي $size. تبقى الإيصالات بحجمها الكامل.';
  }

  @override
  String get backupEncryptedNote =>
      'يُشفَّر ملف النسخة الاحتياطية بكلمة المرور التي تعيّنها في الخطوة التالية.';

  @override
  String get backupPasswordHeading => 'عيّن كلمة مرور للنسخة الاحتياطية';

  @override
  String get backupBack => 'رجوع';

  @override
  String get backupDoneBody =>
      'الصور والإيصالات موجودة في الملف، ومشفّرة بكلمة المرور الخاصة بك.';

  @override
  String get backupDoneBodyNoFiles =>
      'هذا الملف لا يتضمن الصور والإيصالات. وهو مشفّر بكلمة المرور الخاصة بك.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items أغراض · $files ملفات · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items أغراض · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'اختر ملف النسخة الاحتياطية (.swbackup) الذي تريد استعادته.';

  @override
  String get restoreChooseFile => 'اختيار ملف';

  @override
  String restorePasswordPrompt(String name) {
    return 'أدخل كلمة المرور الخاصة بـ $name';
  }

  @override
  String get restoreOpen => 'فتح';

  @override
  String get restoreWrongPassword => 'كلمة المرور خاطئة';

  @override
  String get restoreErrCorrupted =>
      'ملف النسخة الاحتياطية تالف أو غير مكتمل. لم يتغير أي شيء على هذا الهاتف.';

  @override
  String get restoreErrNotBackup =>
      'هذا ليس ملف نسخة احتياطية من Smart Warranty.';

  @override
  String get restoreErrNewer =>
      'أُنشئت هذه النسخة الاحتياطية بإصدار أحدث من التطبيق. حدّث التطبيق وحاول مرة أخرى.';

  @override
  String get restoreNoFiles =>
      'لا تحتوي هذه النسخة الاحتياطية على صور أو إيصالات.';

  @override
  String get restoreThumbsOnly =>
      'بعض الصور في هذه النسخة الاحتياطية مصغّرة فقط.';

  @override
  String get restoreUpdateExisting =>
      'حدّث الأغراض الموجودة لديّ إذا كانت النسخة الاحتياطية أحدث';

  @override
  String get restoreAction => 'استعادة';

  @override
  String get restoring => 'جارٍ الاستعادة…';

  @override
  String get restoreKeepOpenNote => 'أبقِ التطبيق مفتوحًا حتى تنتهي الاستعادة.';

  @override
  String restoreDoneTitle(int added) {
    return 'تمت استعادة $added أغراض';
  }

  @override
  String restoreDoneSkipped(int count) {
    return 'تم تخطي $count أغراض موجودة بالفعل';
  }

  @override
  String restoreDoneReplaced(int count) {
    return 'تم تحديث $count أغراض';
  }

  @override
  String restoreDoneFiles(int count) {
    return 'تعذّرت استعادة $count ملفات';
  }

  @override
  String restoreDamaged(int count) {
    return 'تعذّرت استعادة $count سجلات تالفة';
  }

  @override
  String get restoreFailedStorage =>
      'مساحة التخزين غير كافية للاستعادة. أفرغ مساحة على هذا الهاتف ثم حاول مرة أخرى. لم تتغير بياناتك.';

  @override
  String get restoreRetryNote =>
      'لم تكتمل الاستعادة السابقة. لم تتغير بياناتك. أدخل كلمة المرور للمحاولة مرة أخرى.';

  @override
  String get restoreChooseOther => 'اختيار ملف آخر';

  @override
  String get backupBannerTitle => 'انسخ أغراضك احتياطيًا';

  @override
  String get backupBannerBody =>
      'مرّ أكثر من 30 يومًا. احفظ نسخة احتياطية حتى لا يضيع إيصالاتك مع هاتف مفقود.';

  @override
  String get backupBannerAction => 'نسخ احتياطي';

  @override
  String get backupBannerDismiss => 'إغلاق';

  @override
  String get csvImportTitle => 'استيراد CSV';

  @override
  String get csvExportTitle => 'تصدير CSV';

  @override
  String get csvPickPrompt =>
      'اختر ملف CSV. تتم مطابقة الأعمدة تلقائيًا ويمكنك تعديلها في الخطوة التالية.';

  @override
  String get csvPickAction => 'اختيار ملف';

  @override
  String get csvErrTooLarge => 'حجم الملف أكبر من 5 ميغابايت.';

  @override
  String get csvErrUnreadable => 'تعذّرت قراءة الملف.';

  @override
  String get csvErrEmpty => 'لا يحتوي الملف على صفوف بيانات.';

  @override
  String csvFileSummary(int rows, int columns) {
    return '$rows صفوف · $columns أعمدة';
  }

  @override
  String get csvAutoDetected => 'تم التعرّف تلقائيًا';

  @override
  String get csvMapTitle => 'طابق الأعمدة مع حقول Smart Warranty';

  @override
  String get csvMapSkip => 'تخطي';

  @override
  String get csvMapUnrecognized => 'غير معروف';

  @override
  String get csvMapFileColumn => 'العمود في الملف';

  @override
  String get csvMapNameRequired => 'طابق عمودًا مع الاسم للمتابعة';

  @override
  String get csvPreviewTitle => 'معاينة الصف الأول';

  @override
  String csvPreviewRow(int row) {
    return 'الصف $row';
  }

  @override
  String csvImportRows(int count) {
    return 'استيراد الصفوف ($count)';
  }

  @override
  String get csvImportFailed => 'تعذّر الاستيراد. لم تتم إضافة أي شيء.';

  @override
  String csvOverLimitTitle(int count) {
    return '$count أغراض أخرى تحتاج إلى Premium';
  }

  @override
  String get csvOverLimitBody =>
      'تتسع الخطة المجانية لـ 25 غرضًا. قم بالترقية لإضافة الباقي.';

  @override
  String get csvViewErrors => 'عرض الصفوف الخاطئة';

  @override
  String get csvErrorsTitle => 'الصفوف التي بها أخطاء';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'الصف $row: $reasons';
  }

  @override
  String get csvShareErrors => 'مشاركة';

  @override
  String get csvDone => 'تم';

  @override
  String get csvRowDateInvalid => 'التاريخ غير صالح';

  @override
  String get csvRowPriceUnreadable => 'تعذّرت قراءة السعر';

  @override
  String get csvRowMonthsUnreadable => 'تعذّرت قراءة أشهر الضمان';

  @override
  String get csvRowCategoryTooLong => 'اسم الفئة طويل جدًا';

  @override
  String get csvRowRoomTooLong => 'اسم الغرفة طويل جدًا';

  @override
  String get csvFieldId => 'المعرّف';

  @override
  String get csvFieldName => 'الاسم';

  @override
  String get csvFieldCategory => 'الفئة';

  @override
  String get csvFieldRoom => 'الغرفة';

  @override
  String get csvFieldBrand => 'العلامة التجارية';

  @override
  String get csvFieldModel => 'الطراز';

  @override
  String get csvFieldSerial => 'الرقم التسلسلي';

  @override
  String get csvFieldBarcode => 'الباركود';

  @override
  String get csvFieldPurchaseDate => 'تاريخ الشراء';

  @override
  String get csvFieldPrice => 'السعر';

  @override
  String get csvFieldCurrency => 'العملة';

  @override
  String get csvFieldRetailer => 'البائع';

  @override
  String get csvFieldInvoiceNo => 'رقم الفاتورة';

  @override
  String get csvFieldWarrantyMonths => 'أشهر الضمان';

  @override
  String get csvFieldWarrantyEnd => 'انتهاء الضمان';

  @override
  String get csvFieldStatus => 'الحالة';

  @override
  String get csvFieldNotes => 'ملاحظات';

  @override
  String get csvExportDelimiter => 'الفاصل';

  @override
  String get csvDelimComma => 'فاصلة ( , )';

  @override
  String get csvDelimSemicolon => 'فاصلة منقوطة ( ; )';

  @override
  String get csvExportHint =>
      'استخدم الفاصلة المنقوطة إذا كان جدول البيانات يعرض كل شيء في عمود واحد.';

  @override
  String get csvExportAction => 'تصدير';

  @override
  String get csvExportFailed => 'تعذّر تصدير الملف.';

  @override
  String get settingsVersionTitle => 'الإصدار';

  @override
  String get diagnosticsTitle => 'التشخيص';

  @override
  String get diagnosticsScheduled => 'التذكيرات المجدولة';

  @override
  String get diagnosticsSchedulerError => 'آخر خطأ في المجدول';

  @override
  String get diagnosticsAppError => 'آخر خطأ في التطبيق';

  @override
  String get diagnosticsNone => 'لا شيء';

  @override
  String get diagnosticsDataSize => 'حجم البيانات';

  @override
  String get galleryTitle => 'معرض التصميم';

  @override
  String get galleryItemFridge => 'ثلاجة';

  @override
  String get galleryItemWasher => 'غسالة';

  @override
  String get galleryItemMicrowave => 'ميكروويف';

  @override
  String get galleryItemFan => 'مروحة قائمة';

  @override
  String get galleryRoom => 'المطبخ';

  @override
  String get galleryPaywallTitle => 'الحد الأقصى 25 غرضًا';

  @override
  String get galleryPaywallBody => 'قم بالترقية لإضافة أي عدد تريده.';

  @override
  String get galleryButtonSave => 'حفظ';

  @override
  String get galleryButtonTonal => 'لوني';

  @override
  String get galleryButtonCancel => 'إلغاء';

  @override
  String get galleryButtonText => 'نصي';

  @override
  String get galleryEmptyTitle => 'لا توجد أغراض بعد';

  @override
  String get galleryEmptyBody => 'أضف أول غرض لتتبع ضمانه.';

  @override
  String get galleryEmptyAction => 'إضافة غرض';

  @override
  String get settingsSupportSection => 'الدعم';

  @override
  String get feedbackTitle => 'إرسال ملاحظات';

  @override
  String get feedbackSubtitle => 'راسلنا عبر البريد مع تفاصيل جهازك';

  @override
  String get feedbackPreviewTitle => 'معاينة رسالتك';

  @override
  String get feedbackPreviewNote =>
      'ستتضمن رسالتك هذه المعلومات فقط. لا تُرسل أغراضك أبدًا.';

  @override
  String feedbackDevice(String value) {
    return 'الجهاز: $value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android: $value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'إصدار التطبيق: $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'اللغة: $value';
  }

  @override
  String get feedbackSend => 'إرسال';

  @override
  String get feedbackSubject => 'ملاحظات حول Smart Warranty';

  @override
  String feedbackNoMail(String email) {
    return 'لم يتم العثور على تطبيق بريد. تم نسخ العنوان: $email';
  }

  @override
  String get rateTitle => 'قيّم التطبيق';

  @override
  String get shareTitle => 'أخبر صديقًا';

  @override
  String shareText(String url) {
    return 'أحتفظ بضماناتي في Smart Warranty. إنه خاص ويعمل دون اتصال: $url';
  }

  @override
  String get settingsLegalSection => 'القانونية';

  @override
  String get privacyPolicyTitle => 'سياسة الخصوصية';

  @override
  String get termsTitle => 'شروط الخدمة';

  @override
  String get licensesTitle => 'تراخيص المصادر المفتوحة';

  @override
  String get settingsDangerSection => 'منطقة الخطر';

  @override
  String get wipeTitle => 'حذف كل البيانات';

  @override
  String get wipeSubtitle =>
      'مسح كل الأغراض والملفات والإعدادات على هذا الجهاز';

  @override
  String get wipeDialogTitle => 'حذف كل البيانات؟';

  @override
  String get wipeDialogBody =>
      'سيتم مسح كل الأغراض والصور والمستندات والتذكيرات والإعدادات على هذا الجهاز ولا يمكن استرجاعها. تبقى ملفات النسخ الاحتياطي (.swbackup) وملفات CSV التي صدّرتها سابقًا في أماكن حفظها. اشتراك Premium مرتبط بحسابك على Google Play ولا يتأثر.';

  @override
  String get wipeConfirmWord => 'حذف';

  @override
  String wipeTypePrompt(String word) {
    return 'اكتب $word للتأكيد';
  }

  @override
  String get wipeConfirmButton => 'حذف كل شيء';

  @override
  String get wipeRunning => 'جارٍ الحذف…';

  @override
  String get wipeFailed => 'تعذّر مسح كل شيء. حاول مرة أخرى.';

  @override
  String get wipeRetry => 'حاول مرة أخرى';

  @override
  String get actionRetry => 'حاول مرة أخرى';

  @override
  String get actionGoBack => 'رجوع';

  @override
  String get unreadableTitle => 'فُقد مفتاح التشفير';

  @override
  String get unreadableBody =>
      'لم يعد بالإمكان قراءة الأرقام التسلسلية وأرقام الفواتير والملاحظات والمرفقات. يمكن الاحتفاظ بكل ما عدا ذلك.';

  @override
  String get unreadableAction => 'إعادة تعيين المفتاح';

  @override
  String get keyResetDialogTitle => 'إعادة تعيين مفتاح التشفير؟';

  @override
  String get keyResetDialogLost =>
      'سيُحذف: الأرقام التسلسلية وأرقام الفواتير والملاحظات والمرفقات والمسودات.';

  @override
  String get keyResetDialogKept =>
      'سيُحتفظ بـ: الأسماء والعلامات التجارية والطرازات وتواريخ الشراء والأسعار وتواريخ الضمان والتذكيرات والفئات والغرف.';

  @override
  String get keyResetFailed => 'تعذّرت إعادة تعيين المفتاح. حاول مرة أخرى.';

  @override
  String get keyResetBannerTitle => 'تمت إعادة تعيين مفتاح التشفير';

  @override
  String get keyResetBannerBody =>
      'إذا كانت لديك نسخة احتياطية، فاستعدها لاسترجاع الأرقام التسلسلية والملاحظات والمرفقات.';

  @override
  String restoreDoneRepaired(int count) {
    return 'استرجع $count أغراض أرقامها التسلسلية وملاحظاتها وملفاتها';
  }

  @override
  String get dbUnavailableTitle => 'تعذّر فتح بياناتك';

  @override
  String get dbUnavailableBody =>
      'لا تزال بياناتك على هذا الهاتف، لكن التطبيق لم يتمكن من فتحها. أعد تشغيل التطبيق للمحاولة مرة أخرى.';

  @override
  String get dbUnavailableAction => 'إعادة تشغيل التطبيق';

  @override
  String get keystoreStuckBody =>
      'لا يزال التطبيق غير قادر على قراءة مفتاح التشفير. أعد تشغيل هاتفك ثم حاول مرة أخرى. إذا لم ينجح ذلك، يمكنك إعادة تعيين المفتاح: ستُحذف الأرقام التسلسلية والملاحظات والمرفقات، ويُحتفظ بكل شيء آخر.';

  @override
  String get dbMigrationFailedBody =>
      'تعذّر على هذا التحديث فتح بياناتك. بياناتك لا تزال آمنة على هذا الهاتف. حدّث التطبيق مرة أخرى عند توفر إصلاح.';

  @override
  String dbCorruptBody(String date) {
    return 'ملف بياناتك تالف. لا تزال نسخة من $date، أُنشئت قبل آخر تحديث، على هذا الهاتف.';
  }

  @override
  String get dbSnapshotRestoreAction => 'استعادة النسخة السابقة';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return 'استعادة النسخة من $date؟';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return 'ستُفقد العناصر والملفات المضافة بعد $date. سيُعاد تشغيل التطبيق بعد ذلك.';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'استعادة وإعادة التشغيل';

  @override
  String get dbCorruptNoCopyBody =>
      'ملف بياناتك تالف ولا يمكن فتحه. يبقى الملف على هذا الهاتف. إذا كان لديك ملف نسخة احتياطية، يمكنك الاستعادة منه.';

  @override
  String get dbBackupRestoreAction => 'الاستعادة من نسخة احتياطية';

  @override
  String get dbBackupRestoreTitle => 'هل تريد الاستعادة من نسخة احتياطية؟';

  @override
  String get dbBackupRestoreBody =>
      'تُنقل البيانات التالفة جانبًا ولا تُحذف. يُعاد تشغيل التطبيق ببيانات فارغة ويفتح شاشة الاستعادة، التي لا تُرجع إلا ما في نسختك الاحتياطية. جهّز ملف .swbackup وكلمة المرور الخاصة به. يجب ضبط الإعدادات مثل اللغة والمظهر وقفل التطبيق من جديد. إذا غادرت شاشة الاستعادة، فستبدأ ببيانات فارغة.';

  @override
  String get dbBackupRestoreConfirm => 'متابعة وإعادة التشغيل';

  @override
  String get settingsLanguageTitle => 'اللغة';

  @override
  String get settingsLanguageSystem => 'افتراضي النظام';

  @override
  String get supportTitle => 'دعم العلامة التجارية';

  @override
  String get supportCall => 'اتصل بشأن الضمان';

  @override
  String supportCallNumber(String phone) {
    return 'اتصل بـ $phone';
  }

  @override
  String get supportWebsite => 'الموقع الإلكتروني';

  @override
  String get supportEmailAction => 'إرسال بريد إلكتروني';

  @override
  String supportVerifiedOn(String date) {
    return 'تم التحقق في $date';
  }

  @override
  String supportSource(String date) {
    return 'دليل دعم Smart Warranty، تم التحديث في $date';
  }

  @override
  String get supportStale =>
      'تعذر الحصول على إصدار أحدث. يتم عرض البيانات المحفوظة.';

  @override
  String get supportNeedsBrand => 'لا توجد علامة تجارية لهذا الغرض بعد.';

  @override
  String supportNoBrand(String brand) {
    return 'لا توجد تفاصيل دعم لـ $brand حتى الآن.';
  }

  @override
  String get supportNotPublished => 'لا يوجد دليل دعم لهذا البلد حتى الآن.';

  @override
  String get supportOffline =>
      'تعذر تحميل دليل الدعم. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get supportCountry => 'البلد';

  @override
  String get supportCountryNeeded => 'اختر بلدك لعرض دعم العلامة التجارية.';

  @override
  String supportCountryChange(String country) {
    return '$country · تغيير';
  }

  @override
  String get supportEditBrand => 'تعديل العلامة التجارية';

  @override
  String get supportCountrySearch => 'ابحث عن بلد';

  @override
  String get supportChooseCountry => 'اختر البلد';

  @override
  String get restoreStepFile => 'الملف';

  @override
  String get restoreStepReview => 'المراجعة';

  @override
  String get restorePreviewNew => 'أغراض جديدة';

  @override
  String get restorePreviewExisting => 'موجودة بالفعل';

  @override
  String get restorePreviewMissing => 'ملفات مفقودة أو تالفة';

  @override
  String get restorePreviewKept => 'تبقى كما هي';

  @override
  String get restorePreviewUpdated => 'تُحدَّث إذا كانت النسخة الاحتياطية أحدث';

  @override
  String get csvResultToAdd => 'ستتم إضافتها';

  @override
  String get csvDiscardTitle => 'تجاهل البيانات غير المحفوظة؟';

  @override
  String get csvResultAdded => 'تمت إضافتها';

  @override
  String get csvResultDuplicates => 'مكررة';

  @override
  String get csvResultErrors => 'أخطاء';

  @override
  String get csvExporting => 'جارٍ التصدير…';

  @override
  String get paywallLoading => 'جارٍ تحميل الخطط…';

  @override
  String get lockTimeoutNeedsLock => 'فعّل قفل التطبيق لتحديد هذا الوقت';

  @override
  String get reportsEmptyTitle => 'لا توجد بيانات للتقارير بعد';

  @override
  String get reportsEmptyBody =>
      'أضف الأغراض وأسعارها لعرض القيمة الإجمالية ومواعيد انتهاء الضمان.';

  @override
  String get csvPickHint => 'عمود الاسم مطلوب. ستظهر لك معاينة قبل حفظ أي شيء.';

  @override
  String get wizardStepBasic => 'الأساسيات';

  @override
  String get wizardNext => 'التالي';

  @override
  String get wizardBasicHint => 'الاسم والضمان يكفيان للحفظ.';

  @override
  String get wizardAttachHint => 'صورة الإيصال تسهّل طلب الضمان.';

  @override
  String get wizardOptionalHint => 'اختياري. يمكنك تعبئته لاحقًا.';

  @override
  String get detailSectionEmpty => 'لا توجد تفاصيل بعد';

  @override
  String get detailSectionAdd => 'إضافة';

  @override
  String get codeOpenExisting => 'فتح الغرض الموجود';

  @override
  String get codeKeepCode => 'استخدام هذا الرمز على أي حال';

  @override
  String get noWarrantyTitle => 'لا توجد مدة ضمان بعد';

  @override
  String get noWarrantyBody => 'لن يذكّرك التطبيق بهذا الغرض.';

  @override
  String get noWarrantySave => 'احفظ على أي حال';

  @override
  String get fieldResponsible => 'الشخص المسؤول';

  @override
  String get noResponsible => 'لم يُعيَّن أحد';

  @override
  String get householdTitle => 'أفراد الأسرة';

  @override
  String get householdLocalNote => 'محفوظ على هذا الهاتف فقط، دون مزامنة.';

  @override
  String get householdEmpty => 'لا يوجد أفراد بعد';

  @override
  String get householdEmptyBody => 'أضف أفراد أسرتك لتحدد من يتولى كل عنصر.';

  @override
  String get householdAdd => 'إضافة فرد';

  @override
  String get newMemberTitle => 'فرد جديد';

  @override
  String get editMemberTitle => 'تعديل الفرد';

  @override
  String get memberRoleLabel => 'الدور (اختياري)';

  @override
  String get errRoleTooLong => 'يجب ألا يزيد الدور على 40 حرفًا';

  @override
  String get csvRowMemberTooLong => 'اسم الشخص المسؤول طويل جدًا';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيبقى $count غرض دون مسؤول.',
      many: 'سيبقى $count غرضًا دون مسؤول.',
      few: 'ستبقى $count أغراض دون مسؤول.',
      two: 'سيبقى غرضان دون مسؤول.',
      one: 'سيبقى غرض واحد دون مسؤول.',
      zero: 'لن يتأثر أي غرض.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'إضافة ضمان ممتد';

  @override
  String get coverageAddReturn => 'إضافة مهلة الإرجاع';

  @override
  String get coverageKindExtended => 'ضمان ممتد';

  @override
  String get coverageKindReturn => 'مهلة الإرجاع';

  @override
  String get coverageNameLabel => 'الاسم (اختياري)';

  @override
  String get coverageStartLabel => 'تاريخ البدء';

  @override
  String get coverageEndLabel => 'تاريخ الانتهاء';

  @override
  String get coverageReturnEndLabel => 'الإرجاع حتى';

  @override
  String get coverageProviderLabel => 'المزوّد (اختياري)';

  @override
  String get coverageCostLabel => 'التكلفة (اختياري)';

  @override
  String coverageDaysChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String coverageMonthsChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شهر',
      many: '$count شهرًا',
      few: '$count أشهر',
      two: 'شهران',
      one: 'شهر واحد',
    );
    return '$_temp0';
  }

  @override
  String coverageUntil(String date) {
    return 'حتى $date';
  }

  @override
  String get coverageStateActive => 'سارٍ';

  @override
  String get coverageStateEnded => 'انتهى';

  @override
  String get coverageStateUpcoming => 'لم يبدأ بعد';

  @override
  String get errCoverageEndRequired => 'اختر تاريخ الانتهاء';

  @override
  String get errCoverageEndBeforeStart => 'تاريخ الانتهاء قبل تاريخ البدء';

  @override
  String errTooManyCoverages(int max) {
    return '$max تغطيات كحد أقصى لكل غرض';
  }

  @override
  String get errReturnWindowDuplicate => 'لهذا الغرض مهلة إرجاع بالفعل';

  @override
  String get detailSectionCoverage => 'تغطيات أخرى';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'بقي $days يوم للإرجاع',
      many: 'بقي $days يومًا للإرجاع',
      few: 'بقيت $days أيام للإرجاع',
      two: 'بقي يومان للإرجاع',
      one: 'بقي يوم واحد للإرجاع',
      zero: 'اليوم آخر يوم للإرجاع',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return 'يمكن إرجاع $item حتى $date.';
  }

  @override
  String get notifHiddenReturnBody =>
      'مهلة إرجاع على وشك الانتهاء. افتح التطبيق للاطلاع.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'الملفات المشارَكة';

  @override
  String sharedCount(int count) {
    return 'عدد الملفات: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'الملفات المستبعدة: $count.';
  }

  @override
  String get sharedLimits =>
      'الحد الأقصى 10 صور أو ملفات PDF في كل مرة، 25 ميغابايت لكل ملف.';

  @override
  String get sharedCreate => 'إنشاء غرض جديد';

  @override
  String get sharedAttach => 'إرفاق بغرض موجود';

  @override
  String get sharedPickItem => 'اختيار غرض';

  @override
  String get sharedAttachAction => 'إرفاق';

  @override
  String get sharedWaiting =>
      'هناك ملفات مشارَكة في الانتظار. ستظهر عند الانتهاء هنا.';

  @override
  String sharedAttached(String name, int count) {
    return 'الملفات المرفقة بـ $name: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'الملفات المرفقة: $saved من $total';
  }

  @override
  String get sweepTitle => 'إضافة غرفة تلو الأخرى';

  @override
  String get sweepHint => 'تجوّل في المنزل وصوّر الأغراض واحدًا تلو الآخر';

  @override
  String get sweepPickRoom => 'في أي غرفة أنت؟';

  @override
  String get sweepNext => 'الغرض التالي';

  @override
  String sweepAdded(int count) {
    return 'عدد الأغراض المضافة: $count';
  }

  @override
  String sweepMissing(int count) {
    return 'أغراض بلا ضمان: $count. أضِف الضمان ليصلك تذكير قبل انتهائه.';
  }

  @override
  String get sweepHome => 'الانتقال إلى الرئيسية';

  @override
  String get sweepAnotherRoom => 'إضافة غرفة أخرى';

  @override
  String get sameReceiptTitle => 'إضافة غرض من هذا الإيصال';

  @override
  String sameReceiptPriceOf(String name) {
    return 'سعر $name';
  }

  @override
  String get sameReceiptPriceHint =>
      'قد يكون هذا إجمالي الإيصال. غيِّره إلى سعر هذا الغرض وحده.';

  @override
  String get scanLabelAction => 'مسح ملصق الجهاز';

  @override
  String get readAgainAction => 'القراءة مجددًا';

  @override
  String get readSheetTitle => 'التفاصيل التي عُثر عليها';

  @override
  String get readCheckHint =>
      'قارن كل رمز بالأصل: من السهل الخلط بين 0 وO وبين 1 وI.';

  @override
  String readCurrentValue(String value) {
    return 'المحفوظ حاليًا: $value';
  }

  @override
  String get readReceiptTotal => 'إجمالي الإيصال';

  @override
  String get readApply => 'تطبيق';

  @override
  String get readNothing =>
      'تعذّرت قراءة أي تفاصيل. الصورة الواضحة والقريبة تعطي أفضل نتيجة.';

  @override
  String get readNothingNew => 'لا جديد: هذه التفاصيل محفوظة بالفعل.';

  @override
  String get missingLabel => 'الناقص';

  @override
  String get missingWarranty => 'بلا ضمان';

  @override
  String get missingReceipt => 'بلا إيصال';

  @override
  String get missingPhoto => 'بلا صورة';

  @override
  String get missingSerial => 'بلا رقم تسلسلي';

  @override
  String healthScore(int percent) {
    return 'اكتمال البيانات $percent%';
  }

  @override
  String healthNoWarranty(int count) {
    return 'أغراض بلا ضمان: $count';
  }

  @override
  String healthNoReceipt(int count) {
    return 'أغراض بلا إيصال: $count';
  }

  @override
  String healthNoPhoto(int count) {
    return 'أغراض بلا صورة: $count';
  }

  @override
  String get digestTitle => 'ملخصك الشهري';

  @override
  String digestExpiring(int count, int days) {
    return 'ضمانات تنتهي خلال $days يومًا القادمة: $count';
  }

  @override
  String digestIncomplete(int count) {
    return 'أغراض بياناتها ناقصة: $count';
  }

  @override
  String get digestBackup => 'لا توجد نسخة احتياطية منذ أكثر من 30 يومًا';

  @override
  String get setDigest => 'الملخص الشهري';

  @override
  String get setDigestHint =>
      'في اليوم الأول من الشهر، ولا يُرسل إن لم يوجد ما يستدعي';

  @override
  String get checkupTitle => 'الفحص قبل انتهاء الضمان';

  @override
  String get checkupOk => 'سليم';

  @override
  String get checkupProblem => 'توجد مشكلة';

  @override
  String get checkupAllGood => 'كل شيء سليم';

  @override
  String get checkupHint => 'أجب عن جميع النقاط للإنهاء.';

  @override
  String get checkupClaim => 'المطالبة بالضمان';

  @override
  String get checkupContactSeller =>
      'تواصل مع المتجر الذي اشتريت منه وأحضر ما لديك من أوراق الشراء.';

  @override
  String get checkupDisclaimer =>
      'هذه اقتراحات لفحصك الشخصي، ولا تغني عن الفني أو شروط ضمان الشركة المصنّعة. لا تفتح الجهاز.';

  @override
  String get checkupAllGoodSnack => 'يبدو كل شيء سليمًا';

  @override
  String get notifActionCheck => 'فحص';

  @override
  String get checkScreen => 'الشاشة خالية من البكسلات الميتة والخطوط والبقع';

  @override
  String get checkTvSpeakers => 'صوت السماعات واضح دون تشويش';

  @override
  String get checkTvPorts => 'منافذ HDMI وUSB تتعرف على الأجهزة';

  @override
  String get checkTvWifi => 'يبقى اتصال Wi-Fi مستقرًا';

  @override
  String get checkTvRemote => 'جهاز التحكم والأزرار تعمل';

  @override
  String get checkTouch => 'اللمس يستجيب في كل الزوايا';

  @override
  String get checkBattery => 'البطارية لا تنفد بسرعة وليست منتفخة';

  @override
  String get checkCharging => 'الشحن مستقر';

  @override
  String get checkSoundAndCamera => 'السماعة والميكروفون والكاميرا تعمل';

  @override
  String get checkKeyboard => 'لوحة المفاتيح ولوحة اللمس تعملان';

  @override
  String get checkLaptopPorts => 'الشحن وجميع المنافذ تعمل';

  @override
  String get checkLaptopHeat => 'المروحة هادئة ولا توجد سخونة زائدة';

  @override
  String get checkCooling => 'يبرّد بسرعة وبشكل متساوٍ';

  @override
  String get checkDripping => 'الوحدة الداخلية لا يقطر منها ماء';

  @override
  String get checkNoise => 'لا يوجد صوت أو اهتزاز غير معتاد';

  @override
  String get checkSmell => 'لا توجد رائحة غير معتادة';

  @override
  String get checkAcRemote => 'جهاز التحكم وجميع الأوضاع تعمل';

  @override
  String get checkWashCycle => 'الغسل والشطف والعصر تكتمل حتى النهاية';

  @override
  String get checkWaterLeak => 'لا يوجد تسرب للماء';

  @override
  String get checkDoorSeal => 'الباب والحشية المطاطية يُغلقان بإحكام';

  @override
  String get checkControls => 'الأزرار ولوحة التحكم تعمل';

  @override
  String get checkFridgeCold => 'الثلاجة والمجمّد باردان بما يكفي';

  @override
  String get checkFrost => 'لا يوجد تجمع غير معتاد للماء أو الصقيع';

  @override
  String get checkLightAndPanel => 'الإضاءة ولوحة التحكم تعملان';

  @override
  String get checkLikeNew => 'يعمل بكفاءة كما كان جديدًا';

  @override
  String get checkDamage => 'لا يوجد شيء متشقق أو مرتخٍ أو منثنٍ';

  @override
  String get checkMovingParts => 'الأزرار والأقفال والأجزاء المتحركة تعمل';

  @override
  String get checkUnusualSigns => 'لا يوجد صوت أو رائحة أو سخونة غير معتادة';

  @override
  String get checkAccessories => 'الملحقات المرفقة ما زالت تعمل';

  @override
  String get claimTitle => 'هل تعطّل شيء؟';

  @override
  String claimRow(String status) {
    return 'مطالبة الضمان: $status';
  }

  @override
  String get claimStatusDraft => 'لم تُرسل';

  @override
  String get claimStatusSubmitted => 'أُرسلت';

  @override
  String get claimStatusResolved => 'انتهت';

  @override
  String get claimStatusRejected => 'مرفوضة';

  @override
  String get claimCoverTitle => 'هل ما زال الضمان ساريًا؟';

  @override
  String get claimCoverOwn => 'مشمول بضمانه الأصلي';

  @override
  String claimReturnOpen(String date) {
    return 'يمكن إرجاعه حتى $date';
  }

  @override
  String get claimPapersTitle => 'المستندات';

  @override
  String get claimPaperHave => 'متوفر';

  @override
  String get claimPaperMissing => 'ناقص';

  @override
  String get claimContactTitle => 'التواصل';

  @override
  String claimContactSeller(String retailer) {
    return 'تم الشراء من $retailer';
  }

  @override
  String get claimFaultTitle => 'ما العطل';

  @override
  String get claimFaultHint => 'صف العطل ومتى يحدث';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'صور العطل ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'إضافة صورة';

  @override
  String get kindFaultPhoto => 'صورة العطل';

  @override
  String get claimRecordTitle => 'تسجيل المطالبة';

  @override
  String get claimFieldStatus => 'الحالة';

  @override
  String get claimFieldDate => 'تاريخ الإرسال';

  @override
  String get claimFieldReference => 'رقم الطلب';

  @override
  String get claimFollowUp => 'ذكّرني بالمتابعة';

  @override
  String get claimFollowUpDate => 'تاريخ التذكير';

  @override
  String get claimFollowUpTitle => 'متابعة مطالبة الضمان';

  @override
  String get claimMarkSent => 'وضع علامة «أُرسلت»';

  @override
  String get claimSaved => 'تم الحفظ';

  @override
  String get claimClosedSnack => 'أُغلقت المطالبة';

  @override
  String get claimDelete => 'حذف المطالبة';

  @override
  String get claimDeleteConfirm => 'هل تريد حذف هذه المطالبة وصور العطل؟';

  @override
  String claimCheckFailed(String text) {
    return 'غير سليم: $text';
  }

  @override
  String get claimPackTitle => 'ملف مطالبة الضمان';

  @override
  String get claimPackAction => 'تصدير الملف';

  @override
  String get claimPackMainWarranty => 'الضمان الأساسي';

  @override
  String get claimPackWarning =>
      'يحتوي هذا الملف على الرقم التسلسلي والإيصال وصور العطل. شاركه مع الشركة المصنّعة أو المتجر فقط.';

  @override
  String get claimPackSave => 'حفظ على الجهاز';

  @override
  String get claimLookup => 'التحقق من الضمان على موقع الشركة المصنّعة';

  @override
  String get claimLookupHint => 'سيُنسخ رقمك التسلسلي تلقائيًا';

  @override
  String get serviceTitle => 'سجل الصيانة';

  @override
  String serviceRow(int count) {
    return 'سجل الصيانة ($count)';
  }

  @override
  String get serviceEmptyTitle => 'لا توجد إصلاحات بعد';

  @override
  String get serviceEmptyBody =>
      'سجّل إصلاحًا لحفظ تاريخه وتكلفته وفاتورته مع هذا الغرض.';

  @override
  String get repairTitle => 'إصلاح';

  @override
  String get repairAdd => 'إضافة إصلاح';

  @override
  String get repairFieldDate => 'تاريخ الإصلاح';

  @override
  String get repairFieldDescription => 'ما الذي تم';

  @override
  String get repairDescriptionHint => 'مثال: تم تبديل لوحة الطاقة';

  @override
  String get repairErrDescription => 'صف ما تم عمله';

  @override
  String get repairMoreDetails => 'إضافة تفاصيل';

  @override
  String get repairFieldProvider => 'جهة الإصلاح';

  @override
  String get repairFieldCost => 'التكلفة';

  @override
  String get repairFieldWarrantyEnd => 'ضمان الإصلاح حتى';

  @override
  String get repairErrWarrantyEnd => 'يجب ألا يسبق تاريخ الإصلاح';

  @override
  String repairWarrantyUntil(String date) {
    return 'ضمان الإصلاح حتى $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count من $max';
  }

  @override
  String get repairAddBill => 'إضافة فاتورة';

  @override
  String get repairSaved => 'تم حفظ الإصلاح';

  @override
  String get repairDelete => 'حذف الإصلاح';

  @override
  String get repairDeleteConfirm => 'هل تريد حذف هذا الإصلاح وفواتيره؟';

  @override
  String get claimRecordRepairTitle => 'هل تريد تسجيل الإصلاح؟';

  @override
  String get claimRecordRepairBody =>
      'احفظ تاريخ هذا الإصلاح وتكلفته وفاتورته مع الغرض.';

  @override
  String get claimRecordRepairSkip => 'ليس الآن';

  @override
  String get notifRepairTitle => 'ضمان الإصلاح ينتهي قريبًا';

  @override
  String get notifRepairTitleToday => 'ضمان الإصلاح ينتهي اليوم';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: الإصلاح مشمول بالضمان حتى $date.';
  }

  @override
  String get repairRemindPro => 'احصل على تذكير مع Premium';

  @override
  String get benefitMaintenance => 'خطط صيانة غير محدودة';

  @override
  String get maintTitle => 'الصيانة';

  @override
  String maintRow(int count) {
    return 'الصيانة ($count)';
  }

  @override
  String get maintSuggestRow => 'عرض ما يحتاجه هذا الغرض بانتظام';

  @override
  String get maintSuggestHint => 'اقتراحات – يمكنك تغييرها';

  @override
  String get maintAdd => 'إضافة';

  @override
  String get maintAddOwn => 'إضافة مهمة أخرى';

  @override
  String maintAdded(String title) {
    return 'تمت إضافة $title';
  }

  @override
  String get maintEmptyTitle => 'لا توجد صيانة مخططة';

  @override
  String get maintEmptyBody => 'أضف مهمة متكررة، مثل التنظيف أو الفحص.';

  @override
  String get maintRecordDate => 'تاريخ التنفيذ';

  @override
  String get maintRecordPlace => 'نُفذت بواسطة';

  @override
  String get maintRecordDelete => 'حذف سجل الصيانة';

  @override
  String get maintRecordDeleteConfirm =>
      'هل تريد حذف سجل الصيانة هذا؟ ستبقى الخطة.';

  @override
  String get taskAcFilter => 'تنظيف فلتر الهواء';

  @override
  String get taskAcService => 'صيانة كاملة للمكيف';

  @override
  String get taskWaterFilter => 'استبدال فلتر الماء';

  @override
  String get taskWaterTank => 'تنظيف خزان الماء';

  @override
  String get taskWasherDrum => 'تنظيف حوض الغسالة';

  @override
  String get taskWasherFilter => 'تنظيف فلتر التصريف';

  @override
  String get taskFridgeSeal => 'تنظيف مطاط الباب';

  @override
  String get taskFridgeCoil => 'تنظيف المكثف';

  @override
  String get taskTyres => 'فحص الإطارات';

  @override
  String get taskVehicleService => 'الصيانة الدورية للمركبة';

  @override
  String get taskLaptopVents => 'تنظيف فتحات التهوية';

  @override
  String get calendarAdd => 'إضافة إلى التقويم';

  @override
  String calendarEventTitle(String item) {
    return '$item: انتهاء الضمان';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle => 'النسخ الاحتياطي التلقائي لا يعمل';

  @override
  String get notifAutoBackupBodyAction =>
      'افتح التطبيق لاختيار مجلد النسخ الاحتياطي من جديد أو لإدخال كلمة مرور النسخ الاحتياطي.';

  @override
  String get notifAutoBackupBodyWaiting =>
      'لم يُحفظ أي نسخ احتياطي منذ 3 أيام. افتح التطبيق للتحقق من مجلد النسخ الاحتياطي.';

  @override
  String get benefitAutoBackup => 'نسخ احتياطي تلقائي مع الاحتفاظ بعدة إصدارات';

  @override
  String get autoBackupTitle => 'النسخ الاحتياطي التلقائي';

  @override
  String get autoBackupRowOff =>
      'يحفظ النسخ الاحتياطية تلقائيًا في مجلد تختاره';

  @override
  String get autoBackupRowPaused => 'متوقف مؤقتًا';

  @override
  String get autoBackupRowNotWorking => 'لا يعمل';

  @override
  String get autoBackupIntro =>
      'يحفظ Smart Warranty نسخة احتياطية مشفّرة في مجلد تختاره، يوميًا أو أسبوعيًا، كلما تغيّرت بياناتك. لا يستطيع أحد فتح الملفات بدون كلمة مرورك.';

  @override
  String get autoBackupPausedTitle =>
      'متوقف مؤقتًا بعد إعادة تعيين مفتاح التشفير';

  @override
  String get autoBackupPausedBody =>
      'النسخ الاحتياطية الموجودة في المجلد ما زالت تحتفظ بصورك وإيصالاتك. استعد إحداها أولًا إن احتجت إليها، فالنسخ الجديدة ستحلّ تدريجيًا محل القديمة.';

  @override
  String get autoBackupResume => 'متابعة النسخ الاحتياطي';

  @override
  String get autoBackupNoPremiumTitle => 'متوقف مؤقتًا لأن Premium انتهى';

  @override
  String get autoBackupNoPremiumBody =>
      'يبقى مجلدك وكلمة مرورك والنسخ المحفوظة كما هي. يعود النسخ الاحتياطي التلقائي إلى العمل عند تجديد Premium.';

  @override
  String get autoBackupFolderLostTitle =>
      'تعذّر الوصول إلى مجلد النسخ الاحتياطي';

  @override
  String get autoBackupFolderLostBody =>
      'لم يعد للتطبيق إذن بالوصول إلى المجلد، أو أن المجلد أُزيل. اختر مجلدًا من جديد. كلمة مرورك تبقى كما هي.';

  @override
  String get autoBackupKeyLostTitle => 'عيّن كلمة مرور النسخ الاحتياطي من جديد';

  @override
  String get autoBackupKeyLostBody =>
      'لم يعد هذا الهاتف يحتفظ بمفتاح نسخك الاحتياطية التلقائية. عيّن كلمة المرور من جديد للمتابعة.';

  @override
  String get autoBackupFailingBody =>
      'تعذّر حفظ أي نسخة احتياطية منذ عدة أيام. تأكد من أن المجلد ما زال موجودًا وفيه مساحة فارغة، ثم انسخ احتياطيًا الآن.';

  @override
  String get autoBackupRetrying =>
      'تعذّر حفظ آخر نسخة احتياطية. سيحاول التطبيق مجددًا من تلقاء نفسه.';

  @override
  String get autoBackupOnDeviceTitle =>
      'النسخ الاحتياطية موجودة على هذا الهاتف نفسه';

  @override
  String get autoBackupOnDeviceBody =>
      'إذا فُقد الهاتف أو تعطّل، ضاعت النسخ معه. اختر مجلدًا على بطاقة ذاكرة، أو مجلدًا يزامنه تطبيق آخر مع السحابة، أو احفظ نسخة احتياطية في مكان آخر من حين لآخر.';

  @override
  String autoBackupVersions(int count) {
    return 'عدد النسخ الاحتياطية في المجلد: $count';
  }

  @override
  String get autoBackupNow => 'انسخ احتياطيًا الآن';

  @override
  String get autoBackupRunning => 'جارٍ النسخ الاحتياطي…';

  @override
  String get autoBackupSaved => 'تم حفظ النسخة الاحتياطية';

  @override
  String get autoBackupUpToDate => 'محدّثة بالفعل';

  @override
  String get autoBackupBusy =>
      'هناك عملية نسخ احتياطي أو استعادة أخرى قيد التنفيذ. حاول مجددًا بعد قليل.';

  @override
  String get autoBackupFailed => 'تعذّر حفظ النسخة الاحتياطية';

  @override
  String get autoBackupOptions => 'الجدول والمحتوى';

  @override
  String get autoBackupFrequency => 'التكرار';

  @override
  String get autoBackupDaily => 'يوميًا';

  @override
  String get autoBackupWeekly => 'أسبوعيًا';

  @override
  String get autoBackupKeep => 'عدد النسخ المحتفَظ بها';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'نحو $size لكل نسخة × $count';
  }

  @override
  String get autoBackupFolderSection => 'المجلد وكلمة المرور';

  @override
  String get autoBackupFolder => 'المجلد';

  @override
  String get autoBackupChangeFolderTitle => 'تغيير المجلد؟';

  @override
  String get autoBackupChangeFolderBody =>
      'تبقى النسخ الاحتياطية في المجلد الحالي كما هي. يحفظ التطبيق نسخة كاملة في المجلد الجديد.';

  @override
  String get autoBackupChooseFolder => 'اختيار مجلد';

  @override
  String get autoBackupCheckPassword => 'التحقق من كلمة المرور';

  @override
  String get autoBackupCheckRight => 'كلمة المرور صحيحة';

  @override
  String get autoBackupCheckWrong => 'هذه ليست كلمة مرور النسخ الاحتياطي';

  @override
  String get autoBackupChangePassword => 'تغيير كلمة المرور';

  @override
  String get autoBackupChangePasswordNote =>
      'كلمة المرور الجديدة تُستخدم للنسخ التي تُنشأ من الآن فصاعدًا. أما النسخ الموجودة في المجلد فتُفتح بكلمة المرور القديمة.';

  @override
  String get autoBackupPasswordChanged => 'تم تغيير كلمة المرور';

  @override
  String get autoBackupOffTitle => 'إيقاف النسخ الاحتياطي التلقائي؟';

  @override
  String get autoBackupOffBody =>
      'تبقى النسخ المحفوظة في المجلد. لتشغيله مجددًا ستعيّن كلمة مرور وتختار مجلدًا مرة أخرى.';

  @override
  String get autoBackupOffConfirm => 'إيقاف';

  @override
  String get autoBackupFolderHeading => 'اختر مكان حفظ النسخ الاحتياطية';

  @override
  String get autoBackupFolderHintOwn =>
      'أنشئ مجلدًا خاصًا أو اختره، مثل Documents/SmartWarranty.';

  @override
  String get autoBackupFolderHintSafe =>
      'لتبقى في أمان إذا فُقد الهاتف، اختر مجلدًا على بطاقة ذاكرة، أو مجلدًا يزامنه تطبيق آخر مع السحابة.';

  @override
  String get backupBannerBodyOnDevice =>
      'النسخ الاحتياطية التلقائية محفوظة على هذا الهاتف. احفظ نسخة أخرى في مكان آخر.';

  @override
  String get autoBackupNoticeBody =>
      'لن تُحفظ نسخ احتياطية جديدة حتى تراجع الأمر.';

  @override
  String get autoBackupInvite => 'تشغيل النسخ الاحتياطي التلقائي';

  @override
  String get diagnosticsAutoBackupError => 'خطأ النسخ الاحتياطي التلقائي';

  @override
  String get ownershipTitle => 'تكلفة الملكية';

  @override
  String get ownershipLocked => 'اعرف التكلفة الحقيقية لأغراضك مع Premium';

  @override
  String get ownershipOpen => 'عرض التفاصيل';

  @override
  String get ownershipSpent => 'إجمالي الإنفاق';

  @override
  String get ownershipPurchase => 'الشراء';

  @override
  String ownershipPerYear(String amount) {
    return '$amount سنويًا';
  }

  @override
  String get ownershipByYear => 'الإنفاق حسب السنة';

  @override
  String get ownershipByCategory => 'الإنفاق حسب الفئة';

  @override
  String get ownershipNoDate => 'بدون تاريخ';

  @override
  String ownershipCovered(String percent) {
    return '$percent من قيمة الشراء لا تزال تحت الضمان';
  }

  @override
  String get ownershipItems => 'الأغراض حسب التكلفة السنوية';

  @override
  String get ownershipEstimate => 'القيمة الحالية التقديرية';

  @override
  String get ownershipEstimateNote =>
      'تقدير يخفّض سعر الشراء بالتساوي على مدى العمر الافتراضي للفئة. وليس تقييمًا رسميًا.';

  @override
  String ownershipUndated(String items) {
    return 'لم يتم تقدير $items بدون تاريخ شراء';
  }

  @override
  String get ownershipLifetimes => 'العمر الافتراضي للأغراض';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سنة',
      many: '$count سنة',
      few: '$count سنوات',
      two: 'سنتان',
      one: 'سنة واحدة',
      zero: '$count سنة',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'كلّفت الإصلاحات $percent من سعر الشراء. قارن ذلك بسعر غرض جديد.';
  }

  @override
  String get benefitOwnership => 'تكلفة الملكية: الإصلاحات والصيانة والقيمة';
}
