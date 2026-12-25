// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'होम';

  @override
  String get homeEmpty => 'अभी कोई सामान नहीं है';

  @override
  String get settingsTitle => 'सेटिंग';

  @override
  String get categoriesAndRooms => 'श्रेणियां और कमरे';

  @override
  String get categoriesTab => 'श्रेणियां';

  @override
  String get roomsTab => 'कमरे';

  @override
  String get unnamedItem => 'बिना नाम';

  @override
  String get uncategorized => 'श्रेणी रहित';

  @override
  String get createNew => 'नया बनाएं';

  @override
  String get searchHint => 'खोजें';

  @override
  String get noResults => 'कोई परिणाम नहीं मिला';

  @override
  String get actionRename => 'नाम बदलें';

  @override
  String get actionHide => 'छिपाएं';

  @override
  String get actionUnhide => 'दिखाएं';

  @override
  String get actionDelete => 'हटाएं';

  @override
  String get actionCancel => 'रद्द करें';

  @override
  String get actionSave => 'सहेजें';

  @override
  String get hiddenBadge => 'छिपा हुआ';

  @override
  String get newCategoryTitle => 'नई श्रेणी';

  @override
  String get newRoomTitle => 'नया कमरा';

  @override
  String get renameTitle => 'नाम बदलें';

  @override
  String get nameLabel => 'नाम';

  @override
  String get errNameRequired => 'नाम आवश्यक है';

  @override
  String get errNameTooLong => 'नाम 40 अक्षरों से अधिक नहीं होना चाहिए';

  @override
  String get errNameDuplicate => 'यह नाम पहले से उपयोग में है';

  @override
  String get errGeneric => 'कुछ गड़बड़ हो गई। फिर से कोशिश करें।';

  @override
  String deleteTitle(String name) {
    return '\"$name\" हटाएं?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सामान \"श्रेणी रहित\" में चले जाएंगे।',
      one: '1 सामान \"श्रेणी रहित\" में चला जाएगा।',
      zero: 'किसी सामान पर असर नहीं पड़ेगा।',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'टीवी';

  @override
  String get catMobile => 'फ़ोन';

  @override
  String get catLaptop => 'कंप्यूटर';

  @override
  String get catAirConditioner => 'एयर कंडीशनर';

  @override
  String get catWashingMachine => 'वॉशिंग मशीन';

  @override
  String get catRefrigerator => 'रेफ्रिजरेटर';

  @override
  String get catWaterPurifier => 'वॉटर प्यूरीफायर';

  @override
  String get catVehicle => 'वाहन';

  @override
  String get catElectrical => 'बिजली उपकरण / इन्वर्टर';

  @override
  String get catFurniture => 'फ़र्नीचर';

  @override
  String get catTools => 'औज़ार';

  @override
  String get catJewelry => 'आभूषण';

  @override
  String get catOther => 'अन्य';

  @override
  String get roomLiving => 'बैठक';

  @override
  String get roomBedroom => 'शयनकक्ष';

  @override
  String get roomKitchen => 'रसोई';

  @override
  String get roomBathroom => 'बाथरूम';

  @override
  String get roomOffice => 'होम ऑफ़िस';

  @override
  String get roomGarage => 'गैराज';

  @override
  String get roomBalcony => 'बालकनी';

  @override
  String get itemFormNewTitle => 'सामान जोड़ें';

  @override
  String get itemFormEditTitle => 'सामान संपादित करें';

  @override
  String get closeTooltip => 'बंद करें';

  @override
  String get fieldName => 'सामान का नाम';

  @override
  String get requiredMark => 'आवश्यक';

  @override
  String get fieldCategory => 'श्रेणी';

  @override
  String get fieldRoom => 'कमरा';

  @override
  String get sectionPurchase => 'खरीद';

  @override
  String get fieldPurchaseDate => 'खरीद की तारीख';

  @override
  String get fieldPrice => 'कीमत';

  @override
  String get fieldCurrency => 'मुद्रा';

  @override
  String get fieldRetailer => 'विक्रेता';

  @override
  String get sectionWarranty => 'वारंटी';

  @override
  String get modeMonths => 'महीने';

  @override
  String get modeUntil => 'समाप्ति की तारीख';

  @override
  String get fieldMonths => 'महीने';

  @override
  String get monthsSuffix => 'महीने';

  @override
  String get fieldExpiryDate => 'वारंटी इस तारीख को समाप्त होगी';

  @override
  String warrantyExpires(String date) {
    return 'समाप्ति: $date';
  }

  @override
  String get sectionProduct => 'उत्पाद का विवरण';

  @override
  String get fieldBrand => 'ब्रांड';

  @override
  String get fieldModel => 'मॉडल';

  @override
  String get fieldSerial => 'सीरियल नंबर';

  @override
  String get fieldBarcode => 'बारकोड';

  @override
  String get fieldInvoiceNo => 'बिल नंबर';

  @override
  String get fieldNotes => 'नोट';

  @override
  String get clearDate => 'तारीख हटाएं';

  @override
  String get errItemNameTooLong => 'नाम 160 अक्षरों से अधिक नहीं होना चाहिए';

  @override
  String get errPurchaseInFuture => 'खरीद की तारीख भविष्य में नहीं हो सकती';

  @override
  String get errNeedPurchaseDate =>
      'समाप्ति की गणना के लिए खरीद की तारीख चाहिए';

  @override
  String get errEndBeforePurchase =>
      'समाप्ति की तारीख खरीद की तारीख से पहले नहीं हो सकती';

  @override
  String get errPriceNegative => 'कीमत ऋणात्मक नहीं हो सकती';

  @override
  String get errPriceInvalid => 'सही राशि दर्ज करें';

  @override
  String get errMonthsRange => '0 से 600 महीने दर्ज करें';

  @override
  String errFieldTooLong(int max) {
    return 'बहुत लंबा है (अधिकतम $max अक्षर)';
  }

  @override
  String get discardTitle => 'बदलाव छोड़ें?';

  @override
  String get discardKeepEditing => 'संपादन जारी रखें';

  @override
  String get discardConfirm => 'छोड़ें';

  @override
  String get draftFoundTitle => 'आपका एक ड्राफ़्ट सहेजा नहीं गया है';

  @override
  String get draftRestore => 'पुनर्स्थापित करें';

  @override
  String get saveErrNotFound => 'यह सामान अब मौजूद नहीं है।';

  @override
  String get saveErrStale =>
      'इस सामान को कहीं और बदल दिया गया है। वापस जाकर इसे फिर से खोलें।';

  @override
  String get saveErrCrypto =>
      'एन्क्रिप्ट किए गए डेटा को सुरक्षित या पढ़ा नहीं जा सका।';

  @override
  String get saveErrStorage => 'स्टोरेज में पर्याप्त जगह नहीं है।';

  @override
  String get loadErrCrypto =>
      'एन्क्रिप्ट किया गया डेटा पढ़ा नहीं जा सकता। बैकअप से पुनर्स्थापित करें।';

  @override
  String get loadErrNotFound => 'सामान नहीं मिला।';

  @override
  String get navReminders => 'रिमाइंडर';

  @override
  String get navReports => 'रिपोर्ट';

  @override
  String get emptyHomeTitle => 'अपने सबसे महंगे सामान से शुरू करें';

  @override
  String get emptyHomeBody =>
      'अपना पहला सामान जोड़ें। Smart Warranty उसकी वारंटी पर नज़र रखेगा और समाप्त होने से पहले आपको याद दिलाएगा।';

  @override
  String get emptyHomeAction => 'सामान जोड़ें';

  @override
  String get homeGreetingMorning => 'सुप्रभात';

  @override
  String get homeGreetingNoon => 'नमस्कार';

  @override
  String get homeGreetingAfternoon => 'शुभ दोपहर';

  @override
  String get homeGreetingEvening => 'शुभ संध्या';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'सामान जोड़ें';

  @override
  String get quickAddScanReceipt => 'रसीद स्कैन करें';

  @override
  String get quickAddScanReceiptHint => 'नाम, तारीख और कीमत अपने आप भरेगी';

  @override
  String get quickAddManual => 'हाथ से दर्ज करें';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इस महीने $count मुफ़्त स्कैन बाकी हैं',
      one: 'इस महीने 1 मुफ़्त स्कैन बाकी है',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => 'इस महीने कोई मुफ़्त स्कैन बाकी नहीं है';

  @override
  String quickAddOcrBadge(int count) {
    return '$count बाकी';
  }

  @override
  String get quickAddManualHint => 'बस नाम लिखें';

  @override
  String get quickAddPickPhoto => 'फ़ोटो';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr => 'फ़ाइल संलग्न होगी, अपने-आप नहीं पढ़ी जाएगी';

  @override
  String get receiptTip =>
      'रसीद को अच्छी रोशनी में किसी गहरे रंग की सतह पर रखें';

  @override
  String get cameraPrimerBody =>
      'रसीद की फ़ोटो लेने के लिए कैमरा इस्तेमाल करने दें? फ़ोटो आपके डिवाइस पर ही रहती है।';

  @override
  String get cameraDeniedBody =>
      'कैमरा इस्तेमाल करने की अनुमति नहीं दी गई। आप पहले से मौजूद फ़ोटो फिर भी चुन सकते हैं।';

  @override
  String get cameraBlockedBody =>
      'कैमरा बंद है। इसे सिस्टम सेटिंग में चालू करें या पहले से मौजूद फ़ोटो चुनें।';

  @override
  String get cameraAllow => 'अनुमति दें';

  @override
  String get cameraChoosePhoto => 'फ़ोटो चुनें';

  @override
  String get openSettings => 'सेटिंग खोलें';

  @override
  String get actionClose => 'बंद करें';

  @override
  String get fabAddItem => 'सामान जोड़ें';

  @override
  String itemDeleted(String name) {
    return '$name हटाया गया';
  }

  @override
  String get actionUndo => 'पूर्ववत करें';

  @override
  String get actionRestore => 'पुनर्स्थापित करें';

  @override
  String get recentlyDeletedTitle => 'हाल में हटाए गए';

  @override
  String get recentlyDeletedEmpty => 'कुछ भी हटाया नहीं गया';

  @override
  String get recentlyDeletedNote =>
      'हटाए गए सामान 30 दिन तक रखे जाते हैं ताकि आप उन्हें पुनर्स्थापित कर सकें।';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन बाकी',
      one: '1 दिन बाकी',
    );
    return 'हटाया गया $date · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return '$name पुनर्स्थापित किया गया';
  }

  @override
  String restoreItemSemantics(String name) {
    return '$name पुनर्स्थापित करें';
  }

  @override
  String get actionEdit => 'संपादित करें';

  @override
  String menuActionsFor(String name) {
    return '$name के लिए विकल्प';
  }

  @override
  String get menuActions => 'विकल्प';

  @override
  String get statusActive => 'वारंटी में';

  @override
  String get statusExpiringSoon => 'जल्द समाप्त होगी';

  @override
  String get statusExpired => 'समाप्त';

  @override
  String get statusNone => 'वारंटी की जानकारी नहीं है';

  @override
  String get remainingLastDay => 'आज वारंटी का आखिरी दिन है';

  @override
  String get expiredYesterday => 'कल समाप्त हुई';

  @override
  String get warrantyNoInfo => 'अभी वारंटी की जानकारी नहीं है';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count महीने',
      one: '1 महीना',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count साल',
      one: '1 साल',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return '$text बाकी';
  }

  @override
  String expiredAgo(String text) {
    return '$text पहले समाप्त हुई';
  }

  @override
  String get attachStripLabel => 'अटैचमेंट';

  @override
  String get attachAddPhoto => 'फ़ोटो';

  @override
  String get attachAddReceipt => 'रसीद';

  @override
  String get attachSheetTitle => 'फ़ाइल जोड़ें';

  @override
  String get attachKindHeading => 'फ़ाइल का प्रकार';

  @override
  String get kindPhoto => 'फ़ोटो';

  @override
  String get kindReceipt => 'रसीद';

  @override
  String get kindWarrantyCard => 'वारंटी कार्ड';

  @override
  String get kindManual => 'मैनुअल';

  @override
  String get kindServiceBill => 'सर्विस बिल';

  @override
  String get kindOther => 'अन्य';

  @override
  String get attachSourceCamera => 'फ़ोटो खींचें';

  @override
  String get attachSourceGallery => 'फ़ोटो चुनें';

  @override
  String get attachSourcePdf => 'PDF चुनें';

  @override
  String get attachRemove => 'फ़ाइल हटाएं';

  @override
  String get attachProcessing => 'फ़ाइल प्रोसेस हो रही है';

  @override
  String get actionProcessing => 'प्रोसेस हो रहा है';

  @override
  String get attachErrStorageFull =>
      'स्टोरेज भर गया है। जगह खाली करके फिर से कोशिश करें।';

  @override
  String get attachErrTooLarge => 'यह फ़ाइल बहुत बड़ी है (अधिकतम 25 MB)।';

  @override
  String get attachErrUnsupported =>
      'केवल JPEG, PNG, WebP और PDF फ़ाइलें समर्थित हैं।';

  @override
  String get attachErrCorrupt => 'यह फ़ाइल पढ़ी नहीं जा सकी।';

  @override
  String get attachErrNotFound => 'फ़ाइल नहीं मिली।';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सामान सहेज लिया गया, लेकिन $count फ़ाइलें अटैच नहीं हो सकीं।',
      one: 'सामान सहेज लिया गया, लेकिन 1 फ़ाइल अटैच नहीं हो सकी।',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'डुप्लिकेट करें';

  @override
  String get actionShareInfo => 'जानकारी शेयर करें';

  @override
  String savedNamed(String name) {
    return '$name सहेजा गया';
  }

  @override
  String get itemDuplicated => 'सामान डुप्लिकेट किया गया';

  @override
  String get openInvoice => 'रसीद खोलें';

  @override
  String get addWarrantyInfo => 'वारंटी जोड़ें';

  @override
  String get detailSectionProduct => 'उत्पाद';

  @override
  String get serialShow => 'दिखाएं';

  @override
  String get serialHide => 'छिपाएं';

  @override
  String get serialCopy => 'कॉपी करें';

  @override
  String get serialCopied => 'सीरियल नंबर कॉपी किया गया';

  @override
  String itemCopyName(String name) {
    return '$name (कॉपी)';
  }

  @override
  String attachGridTitle(int count) {
    return 'फ़ोटो और दस्तावेज़ ($count)';
  }

  @override
  String get viewerActionShare => 'शेयर करें';

  @override
  String get viewerActionChangeKind => 'प्रकार बदलें';

  @override
  String get viewerChangeKindTitle => 'फ़ाइल का प्रकार बदलें';

  @override
  String get viewerEncryptedNote =>
      'फ़ाइलें इस डिवाइस पर एन्क्रिप्ट रहती हैं। शेयर करने पर डिक्रिप्ट की हुई कॉपी भेजी जाती है।';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return 'पृष्ठ $page';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return 'पृष्ठ $page/$total';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return '$total में से पृष्ठ $page';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'केवल पहले $count पृष्ठ दिखाए जा रहे हैं';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, $total में से फ़ाइल $index';
  }

  @override
  String get homeSearchHint => 'सामान, ब्रांड, सीरियल खोजें…';

  @override
  String get clearSearch => 'खोज हटाएं';

  @override
  String get filterAll => 'सभी';

  @override
  String get sortLabel => 'क्रम';

  @override
  String get sortExpiry => 'जल्द समाप्त होने वाले पहले';

  @override
  String get sortName => 'नाम';

  @override
  String get sortPurchaseDate => 'खरीद की तारीख';

  @override
  String get sortPrice => 'कीमत';

  @override
  String get noMatchesTitle => 'कोई सामान नहीं मिला';

  @override
  String get clearFilters => 'फ़िल्टर हटाएं';

  @override
  String get settingsExpiringTitle => '\"जल्द समाप्त होगी\" की सीमा';

  @override
  String get settingsExpiringHint =>
      'जिन सामान की वारंटी इतने दिनों के भीतर समाप्त होती है, उन्हें जल्द समाप्त होने वाला माना जाता है।';

  @override
  String get attentionTitle => 'ध्यान देने योग्य';

  @override
  String get overviewSubtitle => 'आपकी सभी वारंटी एक ही जगह';

  @override
  String get ringCaption => 'वारंटी में';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return 'तारीख वाली वस्तुओं में से $percent% वारंटी में, $tracked में से $inWarranty: $active में काफ़ी समय बाकी, $soon जल्द समाप्त, $expired समाप्त';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return 'वारंटी में: तारीख वाली $tracked में से $inWarranty';
  }

  @override
  String get overviewLegendActive => 'काफ़ी समय बाकी';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count, फ़िल्टर करने के लिए टैप करें';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सामान',
      one: '1 सामान',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'खरीदी गई चीज़ों का कुल मूल्य';

  @override
  String get reportsAddPrice => 'कुल मूल्य देखने के लिए खरीद की कीमत जोड़ें';

  @override
  String reportsActive(int count) {
    return '$count वारंटी में';
  }

  @override
  String get reportsTimelineTitle => 'अगले 12 महीनों में खत्म होने वाली वारंटी';

  @override
  String reportsTimelinePeak(String month, int count) {
    return 'सबसे ज़्यादा: $month, $count चीज़ें';
  }

  @override
  String get reportsTimelineNone =>
      'अगले 12 महीनों में कोई वारंटी खत्म नहीं हो रही';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'अगले 12 महीनों में वारंटी समाप्ति का बार चार्ट। नीचे दी गई तालिका में हर महीना दिखता है।';

  @override
  String get reportsTableToggle => 'तालिका के रूप में देखें';

  @override
  String get reportsTableMonth => 'महीना';

  @override
  String get reportsTableCount => 'समाप्त होने वाले सामान';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: $count सामान';
  }

  @override
  String get reportsBreakdownTitle => 'कमरे के अनुसार';

  @override
  String get benefitBreakdown => 'कमरे और श्रेणी के अनुसार मूल्य का बँटवारा';

  @override
  String get reportsBreakdownByCategory => 'श्रेणी के अनुसार';

  @override
  String get reportsNoRoom => 'बिना कमरा';

  @override
  String reportsBreakdownRest(int count) {
    return 'अन्य ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return 'अन्य मुद्राओं वाले $items शामिल नहीं';
  }

  @override
  String get reportsBreakdownLocked =>
      'Premium के साथ देखें कि हर कमरे की कीमत कितनी है';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => 'बीमा के लिए PDF रिपोर्ट एक्सपोर्ट करें';

  @override
  String get reportPdfTitle => 'बीमा के लिए वारंटी रिपोर्ट';

  @override
  String reportPdfGenerated(String date) {
    return 'बनाने की तारीख: $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'मालिक: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'सामान: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'वारंटी में: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'कुल मूल्य: $amount';
  }

  @override
  String get reportPdfColumnItem => 'सामान';

  @override
  String get reportPdfColumnBrandModel => 'ब्रांड / मॉडल';

  @override
  String get reportPdfColumnSerial => 'सीरियल';

  @override
  String get reportPdfColumnPurchased => 'खरीद';

  @override
  String get reportPdfColumnPrice => 'कीमत';

  @override
  String get reportPdfColumnStatus => 'वारंटी';

  @override
  String get reportPdfAppendix => 'परिशिष्ट: रसीदें';

  @override
  String reportPdfReceiptOf(String name) {
    return 'रसीद: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return '$count चित्र इस रिपोर्ट में शामिल नहीं किए जा सके';
  }

  @override
  String get reportPdfFooter => 'कीमतें मालिक द्वारा दर्ज की गई हैं';

  @override
  String reportPdfPage(String page, String total) {
    return 'पृष्ठ $page / $total';
  }

  @override
  String get reportExportTitle => 'बीमा के लिए PDF रिपोर्ट';

  @override
  String get reportScopeTitle => 'क्या शामिल करें';

  @override
  String get reportScopeStatus => 'स्थिति';

  @override
  String get reportScopePick => 'चुनें…';

  @override
  String get reportOptPhotos => 'सामान की फ़ोटो शामिल करें';

  @override
  String get reportOptReceipts => 'परिशिष्ट में रसीदें शामिल करें';

  @override
  String get reportOptMask => 'सीरियल नंबर छिपाएं';

  @override
  String get reportOptMaskHint => 'केवल आखिरी 4 अक्षर दिखेंगे';

  @override
  String get reportOptOwner => 'मालिक का नाम (वैकल्पिक)';

  @override
  String get reportPreviewTitle => 'पृष्ठ 1 का पूर्वावलोकन';

  @override
  String get reportPreviewEmpty => 'इस दायरे में कोई सामान नहीं है';

  @override
  String get reportPreviewFailed => 'पूर्वावलोकन नहीं दिखाया जा सका';

  @override
  String get reportExportAction => 'एक्सपोर्ट और शेयर करें';

  @override
  String reportGenerating(int done, int total) {
    return 'PDF बन रही है… $done/$total सामान';
  }

  @override
  String get reportFontJapanese => 'जापानी';

  @override
  String get reportFontKorean => 'कोरियाई';

  @override
  String get reportFontChineseSimplified => 'सरलीकृत चीनी';

  @override
  String get reportFontChineseTraditional => 'पारंपरिक चीनी';

  @override
  String get reportFontNeededTitle => 'फ़ॉन्ट डाउनलोड करें?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'इस रिपोर्ट का टेक्स्ट दिखाने के लिए $fonts फ़ॉन्ट ($size) चाहिए। यह एक बार डाउनलोड होकर इसी डिवाइस पर रहता है।';
  }

  @override
  String get reportFontDownload => 'डाउनलोड करें';

  @override
  String reportFontDownloading(int percent) {
    return 'फ़ॉन्ट डाउनलोड हो रहा है… $percent%';
  }

  @override
  String get reportFontFailedTitle => 'फ़ॉन्ट डाउनलोड नहीं हुआ';

  @override
  String get reportFontFailedBody =>
      'आप अभी एक्सपोर्ट कर सकते हैं, लेकिन कुछ अक्षर बॉक्स के रूप में दिख सकते हैं।';

  @override
  String get reportFontExportAnyway => 'फिर भी एक्सपोर्ट करें';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'एक्सपोर्ट करते समय $fonts फ़ॉन्ट ($size) डाउनलोड होगा।';
  }

  @override
  String reportSkippedSnack(int count) {
    return '$count चित्र रिपोर्ट में शामिल नहीं किए जा सके';
  }

  @override
  String get reportExportFailed => 'PDF नहीं बनाई जा सकी';

  @override
  String get notifChannelWarranty => 'वारंटी रिमाइंडर';

  @override
  String get notifChannelMaintenance => 'रखरखाव';

  @override
  String get notifChannelCustom => 'कस्टम रिमाइंडर';

  @override
  String get notifTitleLastDay => 'आज वारंटी का आखिरी दिन है';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'वारंटी के $days दिन बाकी',
      one: 'वारंटी का 1 दिन बाकी',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'वारंटी जल्द समाप्त होगी';

  @override
  String notifBodyLastDay(String item) {
    return '$item: आज ही जांचें';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: इसकी जांच करें और ज़रूरत हो तो वारंटी का दावा करें';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: वारंटी $date को समाप्त होगी ($days दिन बाकी)। उससे पहले जांच लें?';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count वारंटी जल्द समाप्त होंगी';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: आज';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: $days दिन बाकी';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody =>
      'एक वारंटी जल्द समाप्त होगी। देखने के लिए ऐप खोलें।';

  @override
  String get notifGroupHiddenBody => 'देखने के लिए ऐप खोलें।';

  @override
  String get notifActionView => 'देखें';

  @override
  String get notifActionSnoozeSevenDays => '7 दिन के लिए टालें';

  @override
  String get notifActionSnoozeToLastDay => 'आखिरी दिन तक टालें';

  @override
  String get notifActionDone => 'हो गया';

  @override
  String get notifActionMute => 'याद दिलाना बंद करें';

  @override
  String remSegUpcoming(int count) {
    return 'आगामी ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'बीते हुए ($count)';
  }

  @override
  String get remSegDone => 'पूरे हुए';

  @override
  String get remGroupToday => 'आज';

  @override
  String get remGroupThisWeek => 'इस सप्ताह';

  @override
  String get remGroupThisMonth => 'इस महीने';

  @override
  String get remGroupLater => 'बाद में';

  @override
  String remNextDates(String dates) {
    return 'बाद के रिमाइंडर: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'समाप्ति $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'अगला रिमाइंडर: $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'रिमाइंडर भेजा गया: $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'पूरा हुआ चिह्नित किया ($milestone)';
  }

  @override
  String get remActionDone => 'हो गया';

  @override
  String get remDoneSnack => 'पूरा हुआ चिह्नित किया गया';

  @override
  String get remSnoozedSevenDays => '7 दिन के लिए टाला गया';

  @override
  String get remSnoozedToLastDay => 'आखिरी दिन तक टाला गया';

  @override
  String get remEmptyUpcoming => 'कोई आगामी रिमाइंडर नहीं';

  @override
  String get remEmptyUpcomingBody =>
      'वारंटी और आपके बनाए रिमाइंडर यहाँ दिखेंगे।';

  @override
  String get remEmptyOverdue => 'कोई बीता हुआ रिमाइंडर नहीं';

  @override
  String get remEmptyOverdueBody =>
      'तारीख निकल चुके अधूरे रिमाइंडर यहाँ दिखेंगे।';

  @override
  String get remEmptyDone => 'कोई पूरा हुआ रिमाइंडर नहीं';

  @override
  String get remEmptyDoneBody => 'पूरा चिह्नित किए गए रिमाइंडर यहाँ दिखेंगे।';

  @override
  String remBadgeLabel(int count) {
    return '$count रिमाइंडर पर ध्यान देना है';
  }

  @override
  String get setRemSection => 'रिमाइंडर';

  @override
  String get setRemEnabled => 'वारंटी रिमाइंडर';

  @override
  String get setRemOffsets => 'रिमाइंडर के डिफ़ॉल्ट दिन';

  @override
  String get setRemTime => 'रिमाइंडर का समय';

  @override
  String remOffsetsValue(String days) {
    return '$days दिन पहले';
  }

  @override
  String get remOffsetsSheetHint =>
      'चुनें कि वारंटी समाप्त होने से कितने पहले याद दिलाया जाए।';

  @override
  String get remOffsetOnDay => 'आखिरी दिन';

  @override
  String get remOffsetsUseDefault => 'डिफ़ॉल्ट उपयोग करें';

  @override
  String get remOffsetsNeedOne => 'कम से कम एक चुनें';

  @override
  String get formRemSection => 'रिमाइंडर';

  @override
  String get formRemSwitch => 'इस वारंटी के बारे में याद दिलाएं';

  @override
  String formRemOffsets(String value) {
    return 'पहले याद दिलाएं: $value दिन';
  }

  @override
  String detailRemRow(int count) {
    return 'रिमाइंडर ($count आगामी)';
  }

  @override
  String get detailRemOff => 'वारंटी रिमाइंडर: बंद';

  @override
  String get remBannerOff => 'सूचनाएं बंद हैं';

  @override
  String get remBannerEnable => 'चालू करें';

  @override
  String get primerTitle => 'समय पर याद दिलवाएं';

  @override
  String get primerBody =>
      'वारंटी समाप्त होने से पहले Smart Warranty आपको सूचना भेज सकता है। रिमाइंडर इसी डिवाइस पर रहते हैं।';

  @override
  String get primerBodyReminder =>
      'रिमाइंडर का समय आने पर Smart Warranty आपको सूचना भेज सकता है। रिमाइंडर इसी डिवाइस पर रहते हैं।';

  @override
  String get primerAllow => 'अनुमति दें';

  @override
  String get primerLater => 'अभी नहीं';

  @override
  String get notifHiddenCustomBody =>
      'आपका एक रिमाइंडर है। देखने के लिए ऐप खोलें।';

  @override
  String get remAdd => 'रिमाइंडर जोड़ें';

  @override
  String get remDeletedSnack => 'रिमाइंडर हटाया गया';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन',
      one: 'दिन',
    );
    return 'हर $_temp0 दोहराएं';
  }

  @override
  String get remFormNewTitle => 'नया रिमाइंडर';

  @override
  String get remFormEditTitle => 'रिमाइंडर संपादित करें';

  @override
  String get remFieldItem => 'सामान';

  @override
  String get remFieldTitle => 'शीर्षक';

  @override
  String get remFieldDate => 'तारीख';

  @override
  String get remFieldTime => 'समय';

  @override
  String get remFieldRepeat => 'दोहराव';

  @override
  String get remRepeatNone => 'दोहराएं नहीं';

  @override
  String get remRepeatEveryN => 'दिनों के अनुसार';

  @override
  String get remRepeatDaysField => 'रिमाइंडर के बीच के दिन';

  @override
  String get remErrItem => 'एक सामान चुनें';

  @override
  String get remNoItemsTitle => 'पहले एक सामान जोड़ें';

  @override
  String get remNoItemsBody =>
      'रिमाइंडर किसी सामान से जुड़ा होता है। पहले सामान जोड़ें, फिर रिमाइंडर सेट करें।';

  @override
  String get remErrTitle => 'शीर्षक दर्ज करें';

  @override
  String get remErrTitleLong => 'अधिकतम 80 अक्षर रखें';

  @override
  String get remErrDate => 'तारीख चुनें';

  @override
  String get remErrPast => 'आज या उसके बाद की तारीख चुनें';

  @override
  String get remErrRepeat => '1 से 365 के बीच की संख्या दर्ज करें';

  @override
  String get scanReviewTitle => 'विवरण जांचें';

  @override
  String get scanDiscardTitle => 'स्कैन की गई जानकारी छोड़ें?';

  @override
  String get scanReading => 'रसीद पढ़ी जा रही है…';

  @override
  String scanFoundCount(int count) {
    return '$count विवरण मिले';
  }

  @override
  String get scanFromReceipt => 'रसीद से';

  @override
  String get scanTapToEnter => '—  (दर्ज करने के लिए टैप करें)';

  @override
  String scanReceiptSays(String value) {
    return 'रसीद में लिखा है: $value';
  }

  @override
  String get scanUseValue => 'उपयोग करें';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'पिछली बार आपने $name के लिए $duration दर्ज किया था';
  }

  @override
  String get scanNothingRead =>
      'रसीद पर कोई टेक्स्ट नहीं पढ़ा जा सका। आप हाथ से दर्ज कर सकते हैं – फ़ोटो अटैच है।';

  @override
  String get scanRetake => 'दोबारा खींचें';

  @override
  String get scanMoreDetails => 'और विवरण';

  @override
  String get scanZoomReceipt => 'रसीद की फ़ोटो ज़ूम करें';

  @override
  String get quickAddScanCode => 'कोड स्कैन करें';

  @override
  String get codeScanTitle => 'कोड स्कैन करें';

  @override
  String get codeScanHint => 'कैमरे को बारकोड या QR कोड की ओर रखें';

  @override
  String get codeManual => 'कोड हाथ से दर्ज करें';

  @override
  String get codeManualLabel => 'कोड';

  @override
  String get codeFlashTooltip => 'फ़्लैश';

  @override
  String get codeCameraError =>
      'कैमरा शुरू नहीं हो सका। आप कोड हाथ से दर्ज कर सकते हैं।';

  @override
  String codeMatchTitle(String name) {
    return 'आपने $name पहले ही सहेजा है';
  }

  @override
  String get codeUseAsSerial => 'सीरियल नंबर के रूप में उपयोग करें?';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'यह कोड सीरियल नंबर जैसा दिखता है: $serial';
  }

  @override
  String get codeNotSerial => 'नहीं';

  @override
  String get codePrimerBody =>
      'कोड स्कैन करने के लिए कैमरा इस्तेमाल करने दें? कुछ भी आपके डिवाइस से बाहर नहीं जाता।';

  @override
  String get codeDeniedBody =>
      'कैमरा इस्तेमाल करने की अनुमति नहीं दी गई, इसलिए कोड स्कैन नहीं हो सकते।';

  @override
  String get codeBlockedBody =>
      'कैमरा बंद है। कोड स्कैन करने के लिए इसे सिस्टम सेटिंग में चालू करें।';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => 'आपके घर के सामान की पूरी सुरक्षा';

  @override
  String get benefitItems => 'असीमित सामान';

  @override
  String get benefitPdf => 'बीमा के लिए PDF रिपोर्ट';

  @override
  String get benefitBackup => 'फ़ोटो और रसीदों के साथ बैकअप';

  @override
  String get benefitAppLock => 'ऐप लॉक';

  @override
  String get benefitOcr => 'असीमित रसीद स्कैन';

  @override
  String get benefitAttachments => 'हर सामान के लिए असीमित फ़ाइलें';

  @override
  String get benefitCsv => 'CSV एक्सपोर्ट';

  @override
  String get planYearly => 'वार्षिक प्लान';

  @override
  String get planMonthly => 'मासिक प्लान';

  @override
  String get planLifetime => 'आजीवन';

  @override
  String pricePerYear(String price) {
    return '$price/साल';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/महीना';
  }

  @override
  String paywallSave(int percent) {
    return '$percent% बचाएं';
  }

  @override
  String paywallTrialDays(int days) {
    return '$days दिन का मुफ़्त ट्रायल';
  }

  @override
  String get paywallTrialGeneric => 'मुफ़्त ट्रायल';

  @override
  String paywallCtaTrialDays(int days) {
    return '$days दिन मुफ़्त आज़माएं';
  }

  @override
  String get paywallCtaTrial => 'मुफ़्त आज़माएं';

  @override
  String get paywallCtaBuy => 'खरीदें';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return '$days दिन के ट्रायल के बाद, रद्द करने तक $price पर अपने-आप रिन्यू होगा। Google Play पर कभी भी रद्द करें।';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'मुफ़्त ट्रायल के बाद, रद्द करने तक $price पर अपने-आप रिन्यू होगा। Google Play पर कभी भी रद्द करें।';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price। रद्द करने तक अपने-आप रिन्यू होगा। Google Play पर कभी भी रद्द करें।';
  }

  @override
  String get paywallLifetimeTerms =>
      'एक बार का भुगतान, अपने-आप रिन्यू नहीं होगा।';

  @override
  String get paywallClose => 'बंद करें';

  @override
  String get paywallRestore => 'खरीदारी पुनर्स्थापित करें';

  @override
  String get paywallTerms => 'शर्तें';

  @override
  String get paywallPrivacy => 'गोपनीयता';

  @override
  String get paywallOfferingError => 'प्लान लोड नहीं हो सके।';

  @override
  String get paywallBuying => 'आपकी खरीदारी प्रोसेस हो रही है';

  @override
  String get paywallPending =>
      'आपकी खरीदारी लंबित है। पूरी होते ही Premium चालू हो जाएगा।';

  @override
  String get paywallFailed =>
      'खरीदारी पूरी नहीं हुई। बाद में फिर से कोशिश करें।';

  @override
  String get paywallWelcomeTitle => 'Premium में आपका स्वागत है';

  @override
  String get paywallContinue => 'आगे बढ़ें';

  @override
  String get restoreDone => 'Premium पुनर्स्थापित हो गया।';

  @override
  String get restoreNone => 'पुनर्स्थापित करने के लिए कोई खरीदारी नहीं मिली।';

  @override
  String get restoreFailed => 'पुनर्स्थापना विफल रही। आपका डेटा नहीं बदला।';

  @override
  String get purchaseRestoreFailed =>
      'खरीदारी पुनर्स्थापित नहीं हो सकी। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get restoreBackupAction => 'बैकअप पुनर्स्थापित करें';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Premium देखें';

  @override
  String itemsLimitTitle(int limit) {
    return 'आपने $limit/$limit मुफ़्त सामान इस्तेमाल कर लिए हैं';
  }

  @override
  String get itemsLimitBody =>
      'जितने चाहें उतने सामान जोड़ने के लिए Premium लें। आपके मौजूदा सामान जैसे हैं वैसे ही रहेंगे।';

  @override
  String get settingsSecuritySection => 'सुरक्षा';

  @override
  String get lockSettingTitle => 'ऐप लॉक';

  @override
  String get lockAutoLockTitle => 'इसके बाद लॉक करें';

  @override
  String get lockTimeoutImmediate => 'तुरंत';

  @override
  String get lockTimeout1m => '1 मिनट';

  @override
  String get lockTimeout5m => '5 मिनट';

  @override
  String get lockScreenTitle => 'Smart Warranty लॉक है';

  @override
  String get lockScreenBody =>
      'खोलने के लिए फ़िंगरप्रिंट, चेहरा या स्क्रीन लॉक इस्तेमाल करें। हाल के ऐप्स वाली स्क्रीन में सामग्री छिपी रहती है।';

  @override
  String get lockUnlock => 'अनलॉक करें';

  @override
  String get lockAuthReasonUnlock => 'Smart Warranty अनलॉक करें';

  @override
  String get lockAuthReasonEnable => 'ऐप लॉक चालू करने के लिए पुष्टि करें';

  @override
  String get lockAuthReasonDisable => 'ऐप लॉक बंद करने के लिए पुष्टि करें';

  @override
  String get lockEnableTitle => 'ऐप लॉक चालू करें';

  @override
  String get lockEnableBody =>
      'ऐप लॉक चालू रहने पर सूचनाओं में सामान के नाम नहीं दिखेंगे। ऐप लॉक केवल दूसरों को ऐप खोलने से रोकता है, यह अतिरिक्त एन्क्रिप्शन नहीं जोड़ता।';

  @override
  String get lockEnableConfirm => 'चालू करें';

  @override
  String get lockNoScreenLockTitle => 'पहले स्क्रीन लॉक सेट करें';

  @override
  String get lockNoScreenLockBody =>
      'ऐप लॉक आपके फ़ोन के स्क्रीन लॉक का उपयोग करता है। सिस्टम सेटिंग में एक सेट करें, फिर दोबारा कोशिश करें।';

  @override
  String get lockOpenSecuritySettings => 'सुरक्षा सेटिंग खोलें';

  @override
  String get lockTurnedOffTitle => 'ऐप लॉक बंद हो गया';

  @override
  String get lockTurnedOffBody =>
      'आपके फ़ोन में अब स्क्रीन लॉक नहीं है, इसलिए ऐप लॉक बंद कर दिया गया। स्क्रीन लॉक सेट करें, फिर सेटिंग में ऐप लॉक दोबारा चालू करें।';

  @override
  String get settingsUpgradeShort => 'अपग्रेड करें';

  @override
  String get settingsManageShort => 'प्रबंधित करें';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '$used/$limit मुफ़्त चीज़ें इस्तेमाल हुईं';
  }

  @override
  String get backupLastToday => 'आज';

  @override
  String backupLastDaysAgo(int count) {
    return '$count दिन पहले';
  }

  @override
  String get backupLastNever => 'कभी नहीं';

  @override
  String get settingsPremiumActive => 'Premium चालू है';

  @override
  String get settingsPremiumLifetime => 'आजीवन';

  @override
  String settingsPremiumUntil(String date) {
    return '$date तक मान्य';
  }

  @override
  String get settingsAppearanceSection => 'दिखावट';

  @override
  String get settingsThemeTitle => 'थीम';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get settingsComfortTitle => 'आरामदायक व्यू';

  @override
  String get settingsComfortHint =>
      'बड़ा टेक्स्ट और बटन, आइकन के नीचे लेबल, सरल कार्ड।';

  @override
  String get settingsDynamicColorTitle => 'डायनेमिक रंग';

  @override
  String get settingsDynamicColorHint =>
      'सिस्टम का एक्सेंट रंग उपयोग करें। Android 12 या उसके बाद का संस्करण चाहिए। वारंटी स्थिति के रंग वही रहते हैं।';

  @override
  String get comfortPreviewItemName => 'वॉशिंग मशीन';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'लॉन्ड्री';

  @override
  String get onboardingSkip => 'छोड़ें';

  @override
  String get onboardingContinue => 'आगे बढ़ें';

  @override
  String get onboardingStart => 'शुरू करें';

  @override
  String get onboardingStep1Title => 'आपकी सारी रसीदें, एक जगह';

  @override
  String get onboardingStep1Body =>
      'रसीदों और वारंटी कार्ड की फ़ोटो लें और 2 सेकंड में दोबारा ढूंढें';

  @override
  String get onboardingStep2Title => 'वारंटी की आखिरी तारीख कभी न चूकें';

  @override
  String get onboardingStep2Body =>
      'समाप्ति से 30 दिन और 7 दिन पहले तथा समाप्ति के दिन रिमाइंडर';

  @override
  String get onboardingStep3Title => 'आपके फ़ोन पर निजी';

  @override
  String get onboardingStep3Body =>
      'खाते की ज़रूरत नहीं। रसीदें, सीरियल नंबर और नोट एन्क्रिप्ट रहते हैं और केवल इसी फ़ोन पर रहते हैं';

  @override
  String onboardingPageOf(int current, int total) {
    return 'चरण $current/$total';
  }

  @override
  String get quickSetupTitle => 'त्वरित सेटअप';

  @override
  String get quickSetupSubtitle => 'मुद्रा और डिस्प्ले शैली चुनें।';

  @override
  String get quickSetupCurrencyHint =>
      'नए आइटम और कुल मूल्य के लिए। आपकी भाषा के अनुसार चुनी गई।';

  @override
  String get onboardingStep1Note =>
      'खाता ज़रूरी नहीं · डेटा आपके फ़ोन पर ही रहता है';

  @override
  String get onboardingStep2Note =>
      'रिमाइंडर का समय आप कभी भी सेटिंग्स में बदल सकते हैं';

  @override
  String get onboardingStep3Note => 'फ़िंगरप्रिंट या चेहरे से ऐप लॉक करें';

  @override
  String get quickSetupBadge => 'आखिरी चरण';

  @override
  String get quickSetupNote => 'आप इसे बाद में सेटिंग्स में बदल सकते हैं';

  @override
  String get quickSetupPreview => 'पूर्वावलोकन';

  @override
  String get settingsCurrencyTitle => 'मुद्रा';

  @override
  String get currencyPickerTitle => 'मुद्रा चुनें';

  @override
  String get currencySearchHint => 'मुद्रा कोड से खोजें';

  @override
  String get settingsBackupSection => 'बैकअप और स्थानांतरण';

  @override
  String get settingsOrganizeSection => 'व्यवस्थित करें';

  @override
  String get settingsBackupSub => 'अपने सामान को एक फ़ाइल में सहेजें';

  @override
  String get settingsRestoreSub => 'बैकअप से सामान वापस लाएँ';

  @override
  String get settingsImportSub => 'स्प्रेडशीट से सामान जोड़ें';

  @override
  String get settingsExportSub =>
      'अपनी सामान सूची को स्प्रेडशीट के रूप में सहेजें';

  @override
  String get backupTitle => 'बैकअप';

  @override
  String get restoreTitle => 'पुनर्स्थापित करें';

  @override
  String get backupStepContent => 'सामग्री';

  @override
  String get backupStepPassword => 'पासवर्ड';

  @override
  String get backupStepSave => 'सहेजें';

  @override
  String backupFreeWarning(int files) {
    return 'इस बैकअप में $files फ़ोटो और रसीदें शामिल नहीं होंगी। वारंटी का दावा करते समय रसीदें आपका प्रमाण होती हैं। Premium सब कुछ बैकअप करता है।';
  }

  @override
  String get backupThumbsOnly => 'सिर्फ़ थंबनेल रखें';

  @override
  String get backupTooLarge =>
      'यह बैकअप 2 GB से बड़ा है। इसे छोटा करने के लिए केवल थंबनेल रखें।';

  @override
  String get backupTooLargeThumbs =>
      'यह बैकअप अब भी 2 GB से बड़ा है, क्योंकि रसीदें और दस्तावेज़ मूल रूप में रहते हैं।';

  @override
  String get backupContinue => 'आगे बढ़ें';

  @override
  String get backupPasswordLabel => 'पासवर्ड';

  @override
  String get backupPasswordConfirm => 'पासवर्ड की पुष्टि करें';

  @override
  String get backupPasswordShow => 'पासवर्ड दिखाएं';

  @override
  String get backupPasswordHide => 'पासवर्ड छिपाएं';

  @override
  String get backupPasswordHelp => 'कम से कम 8 अक्षर';

  @override
  String get backupPasswordTooShort => 'कम से कम 8 अक्षर रखें';

  @override
  String get backupPasswordMismatch => 'पासवर्ड मेल नहीं खाते';

  @override
  String get backupStrengthWeak => 'कमज़ोर';

  @override
  String get backupStrengthFair => 'ठीक-ठाक';

  @override
  String get backupStrengthStrong => 'मज़बूत';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty यह पासवर्ड वापस नहीं पा सकता। इसे किसी सुरक्षित जगह रखें।';

  @override
  String get backupPasswordSaved => 'मैंने पासवर्ड सुरक्षित जगह पर रख लिया है';

  @override
  String get backupNotEstimated => 'अनुमान नहीं';

  @override
  String get backupMissingLength => 'कम से कम 8 अक्षरों का पासवर्ड डालें।';

  @override
  String get backupMissingConfirm => 'वही पासवर्ड दोबारा डालें।';

  @override
  String get backupMissingTick =>
      'पासवर्ड सहेज लेने के बाद बॉक्स पर निशान लगाएं।';

  @override
  String get backupSaving => 'बैकअप बन रहा है…';

  @override
  String backupProgress(int done, int total) {
    return '$total में से $done';
  }

  @override
  String get backupPicking => 'फ़ाइल सहेजने की जगह चुनें';

  @override
  String get backupNotSavedTitle => 'अभी सहेजा नहीं गया';

  @override
  String get backupNotSavedBody =>
      'बैकअप तैयार है, लेकिन आपने उसे सहेजने की जगह नहीं चुनी है।';

  @override
  String get backupChooseLocation => 'जगह चुनें';

  @override
  String get backupLeave => 'छोड़ दें';

  @override
  String backupDoneTitle(int items) {
    return '$items सामान का बैकअप हो गया';
  }

  @override
  String get backupDoneTip =>
      'फ़ाइल को इस फ़ोन के अलावा कहीं और रखें, जैसे Google Drive या कंप्यूटर। फ़ोन खो जाने पर भी आप पुनर्स्थापित कर सकेंगे।';

  @override
  String backupDoneSkippedFields(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ील्ड पढ़े नहीं जा सके और खाली छोड़े गए',
      one: '1 फ़ील्ड पढ़ा नहीं जा सका और खाली छोड़ा गया',
    );
    return '$_temp0';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ाइलें पढ़ी नहीं जा सकीं और बैकअप में नहीं हैं',
      one: '1 फ़ाइल पढ़ी नहीं जा सकी और बैकअप में नहीं है',
    );
    return '$_temp0';
  }

  @override
  String get backupDone => 'हो गया';

  @override
  String get backupFailedStorage => 'बैकअप के लिए पर्याप्त खाली जगह नहीं है।';

  @override
  String get backupFailedGeneric => 'बैकअप नहीं बन सका।';

  @override
  String get backupTryAgain => 'फिर से कोशिश करें';

  @override
  String get backupStopTitle => 'बैकअप रोकें?';

  @override
  String get backupStopBody => 'अधूरी फ़ाइल हटा दी जाएगी।';

  @override
  String get backupStopConfirm => 'रोकें';

  @override
  String get backupKeepGoing => 'जारी रखें';

  @override
  String get backupContentHeading => 'किसका बैकअप होगा?';

  @override
  String get backupStatItems => 'सामान';

  @override
  String get backupStatFiles => 'फ़ोटो और दस्तावेज़';

  @override
  String backupLastAt(String when) {
    return 'पिछला बैकअप: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'छोटी फ़ाइल, लगभग $size। रसीदें पूरी गुणवत्ता में रहती हैं।';
  }

  @override
  String get backupEncryptedNote =>
      'बैकअप फ़ाइल अगले चरण में आपके द्वारा सेट किए गए पासवर्ड से एन्क्रिप्ट होती है।';

  @override
  String get backupPasswordHeading => 'बैकअप के लिए पासवर्ड सेट करें';

  @override
  String get backupBack => 'वापस';

  @override
  String get backupDoneBody =>
      'फ़ोटो और रसीदें फ़ाइल में हैं, आपके पासवर्ड से एन्क्रिप्ट की गई हैं।';

  @override
  String get backupDoneBodyNoFiles =>
      'इस फ़ाइल में फ़ोटो और रसीदें नहीं हैं। यह आपके पासवर्ड से एन्क्रिप्ट है।';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items सामान · $files फ़ाइलें · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items सामान · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'वह बैकअप फ़ाइल (.swbackup) चुनें जिसे आप पुनर्स्थापित करना चाहते हैं।';

  @override
  String get restoreChooseFile => 'फ़ाइल चुनें';

  @override
  String restorePasswordPrompt(String name) {
    return '$name का पासवर्ड दर्ज करें';
  }

  @override
  String get restoreOpen => 'खोलें';

  @override
  String get restoreWrongPassword => 'गलत पासवर्ड';

  @override
  String get restoreErrCorrupted =>
      'बैकअप फ़ाइल खराब या अधूरी है। इस फ़ोन पर कुछ भी नहीं बदला।';

  @override
  String get restoreErrNotBackup => 'यह Smart Warranty का बैकअप नहीं है।';

  @override
  String get restoreErrNewer =>
      'यह बैकअप ऐप के नए संस्करण से बनाया गया था। ऐप अपडेट करके फिर से कोशिश करें।';

  @override
  String get restoreNoFiles => 'इस बैकअप में कोई फ़ोटो या रसीद नहीं है।';

  @override
  String get restoreThumbsOnly => 'इस बैकअप की कुछ फ़ोटो केवल थंबनेल हैं।';

  @override
  String get restoreUpdateExisting =>
      'बैकअप नया होने पर मेरे मौजूदा सामान अपडेट करें';

  @override
  String get restoreAction => 'पुनर्स्थापित करें';

  @override
  String get restoring => 'पुनर्स्थापित हो रहा है…';

  @override
  String get restoreKeepOpenNote => 'पुनर्स्थापना पूरी होने तक ऐप खुला रखें।';

  @override
  String restoreDoneTitle(int added) {
    return '$added सामान पुनर्स्थापित हुए';
  }

  @override
  String restoreDoneSkipped(int count) {
    return 'पहले से मौजूद $count सामान छोड़े गए';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '$count सामान अपडेट किए गए';
  }

  @override
  String restoreDoneFiles(int count) {
    return '$count फ़ाइलें पुनर्स्थापित नहीं हो सकीं';
  }

  @override
  String restoreDamaged(int count) {
    return '$count क्षतिग्रस्त रिकॉर्ड पुनर्स्थापित नहीं हो सकते';
  }

  @override
  String get restoreFailedStorage =>
      'पुनर्स्थापित करने के लिए पर्याप्त खाली जगह नहीं है। इस फ़ोन पर जगह खाली करें, फिर दोबारा कोशिश करें। आपका डेटा नहीं बदला।';

  @override
  String get restoreRetryNote =>
      'पिछली पुनर्स्थापना पूरी नहीं हुई। आपका डेटा नहीं बदला। दोबारा कोशिश करने के लिए पासवर्ड दर्ज करें।';

  @override
  String get restoreChooseOther => 'दूसरी फ़ाइल चुनें';

  @override
  String get backupBannerTitle => 'अपने सामान का बैकअप लें';

  @override
  String get backupBannerBody =>
      '30 दिन से ज़्यादा हो गए हैं। बैकअप सहेजें ताकि फ़ोन खोने पर आपकी रसीदें भी न खोएं।';

  @override
  String get backupBannerAction => 'बैकअप लें';

  @override
  String get backupBannerDismiss => 'हटाएं';

  @override
  String get csvImportTitle => 'CSV इम्पोर्ट करें';

  @override
  String get csvExportTitle => 'CSV एक्सपोर्ट करें';

  @override
  String get csvPickPrompt =>
      'CSV फ़ाइल चुनें। कॉलम अपने आप मिलाए जाते हैं और आप अगले चरण में उन्हें बदल सकते हैं।';

  @override
  String get csvPickAction => 'फ़ाइल चुनें';

  @override
  String get csvErrTooLarge => 'फ़ाइल 5 MB से बड़ी है।';

  @override
  String get csvErrUnreadable => 'फ़ाइल पढ़ी नहीं जा सकी।';

  @override
  String get csvErrEmpty => 'फ़ाइल में डेटा की कोई पंक्ति नहीं है।';

  @override
  String csvFileSummary(int rows, int columns) {
    return '$rows पंक्तियां · $columns कॉलम';
  }

  @override
  String get csvAutoDetected => 'अपने आप पहचाना गया';

  @override
  String get csvMapTitle => 'कॉलम को Smart Warranty के फ़ील्ड से मिलाएं';

  @override
  String get csvMapSkip => 'छोड़ें';

  @override
  String get csvMapUnrecognized => 'पहचाना नहीं गया';

  @override
  String get csvMapFileColumn => 'फ़ाइल में कॉलम';

  @override
  String get csvMapNameRequired =>
      'आगे बढ़ने के लिए किसी कॉलम को नाम से मिलाएं';

  @override
  String get csvPreviewTitle => 'पहली पंक्ति का पूर्वावलोकन';

  @override
  String csvPreviewRow(int row) {
    return 'पंक्ति $row';
  }

  @override
  String csvImportRows(int count) {
    return '$count पंक्तियाँ आयात करें';
  }

  @override
  String get csvImportFailed => 'इम्पोर्ट नहीं हो सका। कुछ भी नहीं जोड़ा गया।';

  @override
  String csvOverLimitTitle(int count) {
    return '$count और सामान के लिए Premium चाहिए';
  }

  @override
  String get csvOverLimitBody =>
      'मुफ़्त प्लान में 25 सामान रखे जा सकते हैं। बाकी जोड़ने के लिए अपग्रेड करें।';

  @override
  String get csvViewErrors => 'त्रुटि वाली पंक्तियां देखें';

  @override
  String get csvErrorsTitle => 'त्रुटि वाली पंक्तियां';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'पंक्ति $row: $reasons';
  }

  @override
  String get csvShareErrors => 'शेयर करें';

  @override
  String get csvDone => 'हो गया';

  @override
  String get csvRowDateInvalid => 'तारीख सही नहीं है';

  @override
  String get csvRowPriceUnreadable => 'कीमत पढ़ी नहीं जा सकती';

  @override
  String get csvRowMonthsUnreadable => 'वारंटी के महीने पढ़े नहीं जा सकते';

  @override
  String get csvRowCategoryTooLong => 'श्रेणी का नाम बहुत लंबा है';

  @override
  String get csvRowRoomTooLong => 'कमरे का नाम बहुत लंबा है';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => 'नाम';

  @override
  String get csvFieldCategory => 'श्रेणी';

  @override
  String get csvFieldRoom => 'कमरा';

  @override
  String get csvFieldBrand => 'ब्रांड';

  @override
  String get csvFieldModel => 'मॉडल';

  @override
  String get csvFieldSerial => 'सीरियल नंबर';

  @override
  String get csvFieldBarcode => 'बारकोड';

  @override
  String get csvFieldPurchaseDate => 'खरीद की तारीख';

  @override
  String get csvFieldPrice => 'कीमत';

  @override
  String get csvFieldCurrency => 'मुद्रा';

  @override
  String get csvFieldRetailer => 'विक्रेता';

  @override
  String get csvFieldInvoiceNo => 'बिल नंबर';

  @override
  String get csvFieldWarrantyMonths => 'वारंटी के महीने';

  @override
  String get csvFieldWarrantyEnd => 'वारंटी समाप्ति';

  @override
  String get csvFieldStatus => 'स्थिति';

  @override
  String get csvFieldNotes => 'नोट';

  @override
  String get csvExportDelimiter => 'विभाजक';

  @override
  String get csvDelimComma => 'कॉमा ( , )';

  @override
  String get csvDelimSemicolon => 'सेमीकोलन ( ; )';

  @override
  String get csvExportHint =>
      'अगर आपकी स्प्रेडशीट सब कुछ एक ही कॉलम में खोलती है तो सेमीकोलन चुनें।';

  @override
  String get csvExportAction => 'एक्सपोर्ट करें';

  @override
  String get csvExportFailed => 'फ़ाइल एक्सपोर्ट नहीं हो सकी।';

  @override
  String get settingsVersionTitle => 'संस्करण';

  @override
  String get diagnosticsTitle => 'डायग्नोस्टिक्स';

  @override
  String get diagnosticsScheduled => 'निर्धारित रिमाइंडर';

  @override
  String get diagnosticsSchedulerError => 'शेड्यूलर की आखिरी त्रुटि';

  @override
  String get diagnosticsAppError => 'ऐप की आखिरी त्रुटि';

  @override
  String get diagnosticsNone => 'कोई नहीं';

  @override
  String get diagnosticsDataSize => 'डेटा का आकार';

  @override
  String get galleryTitle => 'डिज़ाइन गैलरी';

  @override
  String get galleryItemFridge => 'फ़्रिज';

  @override
  String get galleryItemWasher => 'वॉशिंग मशीन';

  @override
  String get galleryItemMicrowave => 'माइक्रोवेव';

  @override
  String get galleryItemFan => 'स्टैंडिंग पंखा';

  @override
  String get galleryRoom => 'रसोई';

  @override
  String get galleryPaywallTitle => '25 सामान की सीमा';

  @override
  String get galleryPaywallBody =>
      'जितने चाहें उतने जोड़ने के लिए अपग्रेड करें।';

  @override
  String get galleryButtonSave => 'सहेजें';

  @override
  String get galleryButtonTonal => 'टोनल';

  @override
  String get galleryButtonCancel => 'रद्द करें';

  @override
  String get galleryButtonText => 'टेक्स्ट';

  @override
  String get galleryEmptyTitle => 'अभी कोई सामान नहीं है';

  @override
  String get galleryEmptyBody =>
      'वारंटी पर नज़र रखने के लिए अपना पहला सामान जोड़ें।';

  @override
  String get galleryEmptyAction => 'सामान जोड़ें';

  @override
  String get settingsSupportSection => 'सहायता';

  @override
  String get feedbackTitle => 'प्रतिक्रिया भेजें';

  @override
  String get feedbackSubtitle => 'डिवाइस की जानकारी के साथ हमें ईमेल करें';

  @override
  String get feedbackPreviewTitle => 'आपके ईमेल का पूर्वावलोकन';

  @override
  String get feedbackPreviewNote =>
      'आपके ईमेल में केवल यही जानकारी होगी। आपके सामान कभी शामिल नहीं किए जाते।';

  @override
  String feedbackDevice(String value) {
    return 'डिवाइस: $value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android: $value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'ऐप संस्करण: $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'भाषा: $value';
  }

  @override
  String get feedbackSend => 'भेजें';

  @override
  String get feedbackSubject => 'Smart Warranty पर प्रतिक्रिया';

  @override
  String feedbackNoMail(String email) {
    return 'कोई ईमेल ऐप नहीं मिला। पता कॉपी किया गया: $email';
  }

  @override
  String get rateTitle => 'ऐप को रेटिंग दें';

  @override
  String get shareTitle => 'दोस्त को बताएं';

  @override
  String shareText(String url) {
    return 'मैं अपनी वारंटी Smart Warranty में रखता हूं। यह निजी है और ऑफ़लाइन चलता है: $url';
  }

  @override
  String get settingsLegalSection => 'कानूनी';

  @override
  String get privacyPolicyTitle => 'गोपनीयता नीति';

  @override
  String get termsTitle => 'सेवा की शर्तें';

  @override
  String get licensesTitle => 'ओपन-सोर्स लाइसेंस';

  @override
  String get settingsDangerSection => 'खतरे का क्षेत्र';

  @override
  String get wipeTitle => 'सारा डेटा हटाएं';

  @override
  String get wipeSubtitle => 'इस डिवाइस से हर सामान, फ़ाइल और सेटिंग मिटाएं';

  @override
  String get wipeDialogTitle => 'सारा डेटा हटाएं?';

  @override
  String get wipeDialogBody =>
      'इस डिवाइस के हर सामान, फ़ोटो, दस्तावेज़, रिमाइंडर और सेटिंग को मिटा दिया जाएगा और उन्हें वापस नहीं पाया जा सकेगा। आपके पहले से एक्सपोर्ट किए गए बैकअप (.swbackup) और CSV फ़ाइलें वहीं रहेंगी जहां आपने उन्हें सहेजा था। आपका Premium प्लान आपके Google Play खाते से जुड़ा है और उस पर कोई असर नहीं पड़ेगा।';

  @override
  String get wipeConfirmWord => 'हटाएं';

  @override
  String wipeTypePrompt(String word) {
    return 'पुष्टि के लिए $word टाइप करें';
  }

  @override
  String get wipeConfirmButton => 'सब कुछ हटाएं';

  @override
  String get wipeRunning => 'हटाया जा रहा है…';

  @override
  String get wipeFailed => 'सब कुछ मिटाया नहीं जा सका। फिर से कोशिश करें।';

  @override
  String get wipeRetry => 'फिर से कोशिश करें';

  @override
  String get actionRetry => 'फिर से कोशिश करें';

  @override
  String get actionGoBack => 'वापस जाएं';

  @override
  String get unreadableTitle => 'एन्क्रिप्शन कुंजी खो गई';

  @override
  String get unreadableBody =>
      'सीरियल नंबर, इनवॉइस नंबर, नोट्स और अटैचमेंट अब पढ़े नहीं जा सकते। बाकी सब कुछ रखा जा सकता है।';

  @override
  String get unreadableAction => 'कुंजी रीसेट करें';

  @override
  String get keyResetDialogTitle => 'एन्क्रिप्शन कुंजी रीसेट करें?';

  @override
  String get keyResetDialogLost =>
      'हटाए जाएंगे: सीरियल नंबर, इनवॉइस नंबर, नोट्स, अटैचमेंट और ड्राफ़्ट।';

  @override
  String get keyResetDialogKept =>
      'रखे जाएंगे: नाम, ब्रांड, मॉडल, खरीद की तारीखें, कीमतें, वारंटी की तारीखें, रिमाइंडर, श्रेणियां और कमरे।';

  @override
  String get keyResetFailed => 'कुंजी रीसेट नहीं हो सकी। फिर से कोशिश करें।';

  @override
  String get keyResetBannerTitle => 'एन्क्रिप्शन कुंजी रीसेट हो गई';

  @override
  String get keyResetBannerBody =>
      'अगर आपके पास बैकअप है, तो सीरियल नंबर, नोट्स और अटैचमेंट वापस पाने के लिए उसे पुनर्स्थापित करें।';

  @override
  String restoreDoneRepaired(int count) {
    return '$count सामानों के सीरियल नंबर, नोट्स और फ़ाइलें वापस आ गईं';
  }

  @override
  String get dbUnavailableTitle => 'आपका डेटा नहीं खुल सका';

  @override
  String get dbUnavailableBody =>
      'आपका डेटा अभी भी इस फ़ोन पर है, लेकिन ऐप उसे खोल नहीं सका। फिर से कोशिश करने के लिए ऐप को रीस्टार्ट करें।';

  @override
  String get dbUnavailableAction => 'ऐप रीस्टार्ट करें';

  @override
  String get keystoreStuckBody =>
      'ऐप अब भी अपनी एन्क्रिप्शन कुंजी नहीं पढ़ पा रहा है। अपना फ़ोन रीस्टार्ट करें और फिर से कोशिश करें। अगर इससे मदद न मिले, तो आप कुंजी रीसेट कर सकते हैं: सीरियल नंबर, नोट्स और अटैचमेंट हटा दिए जाएंगे, बाकी सब कुछ रखा जाएगा।';

  @override
  String get dbMigrationFailedBody =>
      'यह अपडेट आपका डेटा नहीं खोल सका। आपका डेटा इस फ़ोन पर अब भी सुरक्षित है। सुधार उपलब्ध होने पर ऐप को फिर से अपडेट करें।';

  @override
  String dbCorruptBody(String date) {
    return 'आपकी डेटा फ़ाइल खराब हो गई है। पिछले अपडेट से पहले बनी $date की एक कॉपी अब भी इस फ़ोन पर है।';
  }

  @override
  String get dbSnapshotRestoreAction => 'पिछली कॉपी पुनर्स्थापित करें';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return '$date की कॉपी पुनर्स्थापित करें?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return '$date के बाद जोड़े गए आइटम और फ़ाइलें खो जाएँगी। इसके बाद ऐप फिर से शुरू होगा।';
  }

  @override
  String get dbSnapshotRestoreConfirm =>
      'पुनर्स्थापित करें और फिर से शुरू करें';

  @override
  String get dbCorruptNoCopyBody =>
      'आपकी डेटा फ़ाइल खराब हो गई है और खुल नहीं रही। फ़ाइल इसी फ़ोन पर रहती है। अगर आपके पास बैकअप फ़ाइल है, तो आप उससे पुनर्स्थापित कर सकते हैं।';

  @override
  String get dbBackupRestoreAction => 'बैकअप से पुनर्स्थापित करें';

  @override
  String get dbBackupRestoreTitle => 'बैकअप से पुनर्स्थापित करें?';

  @override
  String get dbBackupRestoreBody =>
      'खराब डेटा अलग रखा जाता है, हटाया नहीं जाता। ऐप खाली डेटा के साथ फिर से शुरू होगा और पुनर्स्थापना खोलेगा, जो सिर्फ़ वही वापस लाता है जो आपके बैकअप में है। अपनी .swbackup फ़ाइल और उसका पासवर्ड तैयार रखें। भाषा, रूप-रंग और ऐप लॉक जैसी सेटिंग फिर से करनी होंगी। अगर आप पुनर्स्थापना छोड़ देते हैं, तो आप खाली डेटा से शुरू करेंगे।';

  @override
  String get dbBackupRestoreConfirm => 'जारी रखें और फिर से शुरू करें';

  @override
  String get settingsLanguageTitle => 'भाषा';

  @override
  String get settingsLanguageSystem => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get supportTitle => 'ब्रांड सहायता';

  @override
  String get supportCall => 'वारंटी के लिए कॉल करें';

  @override
  String supportCallNumber(String phone) {
    return '$phone पर कॉल करें';
  }

  @override
  String get supportWebsite => 'वेबसाइट';

  @override
  String get supportEmailAction => 'ईमेल भेजें';

  @override
  String supportVerifiedOn(String date) {
    return '$date को सत्यापित';
  }

  @override
  String supportSource(String date) {
    return 'Smart Warranty सहायता निर्देशिका, $date को अपडेट की गई';
  }

  @override
  String get supportStale =>
      'नया संस्करण नहीं मिल सका। सहेजा गया डेटा दिखाया जा रहा है।';

  @override
  String get supportNeedsBrand => 'इस सामान का ब्रांड अभी नहीं भरा गया है।';

  @override
  String supportNoBrand(String brand) {
    return '$brand के लिए अभी कोई सहायता जानकारी नहीं है।';
  }

  @override
  String get supportNotPublished =>
      'इस देश के लिए अभी कोई सहायता निर्देशिका नहीं है।';

  @override
  String get supportOffline =>
      'सहायता निर्देशिका लोड नहीं हो सकी। कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get supportCountry => 'देश';

  @override
  String get supportCountryNeeded =>
      'ब्रांड सहायता देखने के लिए अपना देश चुनें।';

  @override
  String supportCountryChange(String country) {
    return '$country · बदलें';
  }

  @override
  String get supportEditBrand => 'ब्रांड संपादित करें';

  @override
  String get supportCountrySearch => 'देश खोजें';

  @override
  String get supportChooseCountry => 'देश चुनें';

  @override
  String get restoreStepFile => 'फ़ाइल';

  @override
  String get restoreStepReview => 'जाँच';

  @override
  String get restorePreviewNew => 'नए सामान';

  @override
  String get restorePreviewExisting => 'पहले से मौजूद';

  @override
  String get restorePreviewMissing => 'गायब या खराब फ़ाइलें';

  @override
  String get restorePreviewKept => 'जैसे हैं वैसे रहेंगे';

  @override
  String get restorePreviewUpdated => 'बैकअप नया होने पर अपडेट होंगे';

  @override
  String get csvResultToAdd => 'जोड़े जाएँगे';

  @override
  String get csvDiscardTitle => 'बिना सेव किया डेटा हटाएँ?';

  @override
  String get csvResultAdded => 'जोड़े गए';

  @override
  String get csvResultDuplicates => 'डुप्लिकेट';

  @override
  String get csvResultErrors => 'त्रुटियाँ';

  @override
  String get csvExporting => 'एक्सपोर्ट हो रहा है…';

  @override
  String get paywallLoading => 'प्लान लोड हो रहे हैं…';

  @override
  String get lockTimeoutNeedsLock => 'यह समय चुनने के लिए ऐप लॉक चालू करें';

  @override
  String get reportsEmptyTitle => 'अभी रिपोर्ट का कोई डेटा नहीं';

  @override
  String get reportsEmptyBody =>
      'कुल मूल्य और वारंटी खत्म होने का समय देखने के लिए सामान और उनकी कीमत जोड़ें।';

  @override
  String get csvPickHint =>
      'नाम वाला कॉलम ज़रूरी है। कुछ भी सेव होने से पहले आपको पूर्वावलोकन दिखेगा।';

  @override
  String get wizardStepBasic => 'मूल जानकारी';

  @override
  String get wizardNext => 'आगे';

  @override
  String get wizardBasicHint => 'सहेजने के लिए नाम और वारंटी काफ़ी हैं।';

  @override
  String get wizardAttachHint =>
      'रसीद की फ़ोटो से वारंटी का दावा आसान होता है।';

  @override
  String get wizardOptionalHint => 'वैकल्पिक। आप इसे बाद में भर सकते हैं।';

  @override
  String get detailSectionEmpty => 'अभी कोई जानकारी नहीं';

  @override
  String get detailSectionAdd => 'जोड़ें';

  @override
  String get codeOpenExisting => 'मौजूदा वस्तु खोलें';

  @override
  String get codeKeepCode => 'फिर भी यह कोड इस्तेमाल करें';

  @override
  String get noWarrantyTitle => 'अभी वारंटी अवधि नहीं है';

  @override
  String get noWarrantyBody => 'ऐप इस वस्तु के लिए आपको याद नहीं दिलाएगा।';

  @override
  String get noWarrantySave => 'फिर भी सहेजें';

  @override
  String get fieldResponsible => 'ज़िम्मेदार व्यक्ति';

  @override
  String get noResponsible => 'किसी को नहीं सौंपा';

  @override
  String get householdTitle => 'घर के सदस्य';

  @override
  String get householdLocalNote => 'केवल इस फ़ोन पर सहेजा गया, सिंक नहीं होता।';

  @override
  String get householdEmpty => 'अभी कोई सदस्य नहीं';

  @override
  String get householdEmptyBody =>
      'अपने घर के लोगों को जोड़ें ताकि बता सकें कि हर सामान की ज़िम्मेदारी किसकी है।';

  @override
  String get householdAdd => 'सदस्य जोड़ें';

  @override
  String get newMemberTitle => 'नया सदस्य';

  @override
  String get editMemberTitle => 'सदस्य संपादित करें';

  @override
  String get memberRoleLabel => 'भूमिका (वैकल्पिक)';

  @override
  String get errRoleTooLong => 'भूमिका अधिकतम 40 अक्षरों की हो';

  @override
  String get csvRowMemberTooLong => 'ज़िम्मेदार व्यक्ति का नाम बहुत लंबा है';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सामान का कोई ज़िम्मेदार व्यक्ति नहीं रहेगा।',
      one: '1 सामान का कोई ज़िम्मेदार व्यक्ति नहीं रहेगा।',
      zero: 'किसी सामान पर असर नहीं पड़ेगा।',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'विस्तारित वारंटी जोड़ें';

  @override
  String get coverageAddReturn => 'वापसी की अवधि जोड़ें';

  @override
  String get coverageKindExtended => 'विस्तारित वारंटी';

  @override
  String get coverageKindReturn => 'वापसी की अवधि';

  @override
  String get coverageNameLabel => 'नाम (वैकल्पिक)';

  @override
  String get coverageStartLabel => 'शुरू होने की तारीख';

  @override
  String get coverageEndLabel => 'समाप्ति की तारीख';

  @override
  String get coverageReturnEndLabel => 'इस तारीख तक वापसी';

  @override
  String get coverageProviderLabel => 'प्रदाता (वैकल्पिक)';

  @override
  String get coverageCostLabel => 'लागत (वैकल्पिक)';

  @override
  String coverageDaysChip(int count) {
    return '$count दिन';
  }

  @override
  String coverageMonthsChip(int count) {
    return '$count महीने';
  }

  @override
  String coverageUntil(String date) {
    return '$date तक';
  }

  @override
  String get coverageStateActive => 'सक्रिय';

  @override
  String get coverageStateEnded => 'समाप्त';

  @override
  String get coverageStateUpcoming => 'शुरू नहीं हुआ';

  @override
  String get errCoverageEndRequired => 'समाप्ति की तारीख चुनें';

  @override
  String get errCoverageEndBeforeStart =>
      'समाप्ति की तारीख शुरू होने की तारीख से पहले है';

  @override
  String errTooManyCoverages(int max) {
    return 'हर वस्तु के लिए अधिकतम $max कवरेज';
  }

  @override
  String get errReturnWindowDuplicate => 'इस वस्तु की वापसी की अवधि पहले से है';

  @override
  String get detailSectionCoverage => 'अन्य कवरेज';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'वापसी के लिए $days दिन बाकी',
      zero: 'वापसी का आज आख़िरी दिन',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item को $date तक वापस किया जा सकता है।';
  }

  @override
  String get notifHiddenReturnBody =>
      'वापसी की एक अवधि जल्द समाप्त होगी। देखने के लिए ऐप खोलें।';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'साझा की गई फ़ाइलें';

  @override
  String sharedCount(int count) {
    return 'फ़ाइलें: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'छोड़ी गई फ़ाइलें: $count।';
  }

  @override
  String get sharedLimits =>
      'एक बार में अधिकतम 10 इमेज या PDF, प्रत्येक 25 MB तक।';

  @override
  String get sharedCreate => 'नया सामान जोड़ें';

  @override
  String get sharedAttach => 'मौजूदा सामान में अटैच करें';

  @override
  String get sharedPickItem => 'सामान चुनें';

  @override
  String get sharedAttachAction => 'अटैच करें';

  @override
  String get sharedWaiting =>
      'साझा की गई फ़ाइलें इंतज़ार में हैं। यहाँ का काम पूरा होने पर वे दिखेंगी।';

  @override
  String sharedAttached(String name, int count) {
    return '$name में अटैच की गई फ़ाइलें: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'अटैच की गई फ़ाइलें: $total में से $saved';
  }

  @override
  String get sweepTitle => 'कमरे के हिसाब से जोड़ें';

  @override
  String get sweepHint => 'घर में घूमें और एक-एक करके सामान की फ़ोटो लें';

  @override
  String get sweepPickRoom => 'आप किस कमरे में हैं?';

  @override
  String get sweepNext => 'अगला सामान';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सामान जोड़े गए',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count सामान की वारंटी अभी दर्ज नहीं है। खत्म होने से पहले याद दिलाने के लिए इसे जोड़ें।',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => 'होम पर जाएँ';

  @override
  String get sweepAnotherRoom => 'दूसरा कमरा जोड़ें';

  @override
  String get sameReceiptTitle => 'इसी रसीद का सामान जोड़ें';

  @override
  String sameReceiptPriceOf(String name) {
    return '$name की कीमत';
  }

  @override
  String get sameReceiptPriceHint =>
      'यह रसीद का कुल योग हो सकता है। इसे बदलकर सिर्फ़ इस सामान की कीमत डालें।';

  @override
  String get scanLabelAction => 'डिवाइस का लेबल स्कैन करें';

  @override
  String get readAgainAction => 'फिर से पढ़ें';

  @override
  String get readSheetTitle => 'मिली जानकारी';

  @override
  String get readCheckHint =>
      'हर कोड को मूल से मिलाएँ: 0 और O, 1 और I में आसानी से भ्रम होता है।';

  @override
  String readCurrentValue(String value) {
    return 'सहेजा गया: $value';
  }

  @override
  String get readReceiptTotal => 'रसीद का कुल';

  @override
  String get readApply => 'लागू करें';

  @override
  String get readNothing =>
      'कोई जानकारी पढ़ी नहीं जा सकी। पास से ली गई साफ़ फ़ोटो सबसे अच्छी रहती है।';

  @override
  String get readNothingNew => 'कुछ नया नहीं: यह जानकारी पहले से सहेजी हुई है।';

  @override
  String get missingLabel => 'क्या बाकी है';

  @override
  String get missingWarranty => 'वारंटी नहीं';

  @override
  String get missingReceipt => 'रसीद नहीं';

  @override
  String get missingPhoto => 'फ़ोटो नहीं';

  @override
  String get missingSerial => 'सीरियल नंबर नहीं';

  @override
  String healthScore(int percent) {
    return 'जानकारी $percent% पूरी';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सामान की वारंटी नहीं है',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सामान की रसीद नहीं है',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सामान की फ़ोटो नहीं है',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => 'आपका मासिक सारांश';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'अगले $days दिनों में $count वारंटी समाप्त होंगी',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सामान की जानकारी अधूरी है',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => '30 दिन से ज़्यादा समय से बैकअप नहीं';

  @override
  String get setDigest => 'मासिक सारांश';

  @override
  String get setDigestHint =>
      'महीने की 1 तारीख को, बताने लायक कुछ न हो तो नहीं';

  @override
  String get checkupTitle => 'वारंटी खत्म होने से पहले जांचें';

  @override
  String get checkupOk => 'ठीक है';

  @override
  String get checkupProblem => 'समस्या है';

  @override
  String get checkupAllGood => 'सब ठीक है';

  @override
  String get checkupHint => 'पूरा करने के लिए सभी बिंदुओं का जवाब दें।';

  @override
  String get checkupClaim => 'वारंटी का दावा करें';

  @override
  String get checkupContactSeller =>
      'जिस दुकान से खरीदा था उससे संपर्क करें और खरीद के जो कागज़ात आपके पास हों, उन्हें साथ ले जाएं।';

  @override
  String get checkupDisclaimer =>
      'ये सुझाव आपकी अपनी जांच के लिए हैं। ये तकनीशियन या निर्माता की वारंटी शर्तों की जगह नहीं लेते। उपकरण को न खोलें।';

  @override
  String get checkupAllGoodSnack => 'सब कुछ ठीक लग रहा है';

  @override
  String get notifActionCheck => 'जांचें';

  @override
  String get checkScreen => 'स्क्रीन पर खराब पिक्सेल, लाइनें या दाग नहीं हैं';

  @override
  String get checkTvSpeakers => 'स्पीकर की आवाज़ साफ़ है, खरखराहट नहीं है';

  @override
  String get checkTvPorts => 'HDMI और USB पोर्ट डिवाइस को पहचानते हैं';

  @override
  String get checkTvWifi => 'वाई-फ़ाई जुड़ा रहता है';

  @override
  String get checkTvRemote => 'रिमोट और बटन काम करते हैं';

  @override
  String get checkTouch => 'टच हर कोने में काम करता है';

  @override
  String get checkBattery => 'बैटरी जल्दी खत्म नहीं होती और फूली नहीं है';

  @override
  String get checkCharging => 'चार्जिंग लगातार होती है';

  @override
  String get checkSoundAndCamera => 'स्पीकर, माइक्रोफ़ोन और कैमरा काम करते हैं';

  @override
  String get checkKeyboard => 'कीबोर्ड और टचपैड काम करते हैं';

  @override
  String get checkLaptopPorts => 'चार्जिंग और सभी पोर्ट काम करते हैं';

  @override
  String get checkLaptopHeat => 'पंखा शोर नहीं करता और ज़्यादा गर्मी नहीं होती';

  @override
  String get checkCooling => 'जल्दी और समान रूप से ठंडा करता है';

  @override
  String get checkDripping => 'इनडोर यूनिट से पानी नहीं टपकता';

  @override
  String get checkNoise => 'कोई असामान्य आवाज़ या कंपन नहीं है';

  @override
  String get checkSmell => 'कोई असामान्य गंध नहीं है';

  @override
  String get checkAcRemote => 'रिमोट और सभी मोड काम करते हैं';

  @override
  String get checkWashCycle => 'धुलाई, खंगालना और स्पिन अंत तक पूरे होते हैं';

  @override
  String get checkWaterLeak => 'पानी का रिसाव नहीं है';

  @override
  String get checkDoorSeal => 'दरवाज़ा और उसकी सील कसकर बंद होते हैं';

  @override
  String get checkControls => 'बटन और कंट्रोल पैनल काम करते हैं';

  @override
  String get checkFridgeCold => 'फ्रिज और फ़्रीज़र पर्याप्त ठंडे हैं';

  @override
  String get checkFrost => 'असामान्य रूप से पानी या बर्फ़ जमा नहीं है';

  @override
  String get checkLightAndPanel => 'लाइट और कंट्रोल पैनल काम करते हैं';

  @override
  String get checkLikeNew => 'नए जैसा ही अच्छा काम करता है';

  @override
  String get checkDamage => 'कुछ भी टूटा, ढीला या मुड़ा हुआ नहीं है';

  @override
  String get checkMovingParts => 'बटन, ताले और हिलने वाले हिस्से काम करते हैं';

  @override
  String get checkUnusualSigns => 'कोई असामान्य आवाज़, गंध या गर्मी नहीं है';

  @override
  String get checkAccessories => 'साथ मिली एक्सेसरी अब भी काम करती हैं';

  @override
  String get claimTitle => 'कुछ खराब हो गया?';

  @override
  String claimRow(String status) {
    return 'वारंटी दावा: $status';
  }

  @override
  String get claimStatusDraft => 'भेजा नहीं गया';

  @override
  String get claimStatusSubmitted => 'भेजा गया';

  @override
  String get claimStatusResolved => 'पूरा हुआ';

  @override
  String get claimStatusRejected => 'अस्वीकृत';

  @override
  String get claimCoverTitle => 'क्या वारंटी अभी बाकी है?';

  @override
  String get claimCoverOwn => 'इसकी अपनी वारंटी में शामिल';

  @override
  String claimReturnOpen(String date) {
    return '$date तक वापस किया जा सकता है';
  }

  @override
  String get claimPapersTitle => 'कागज़ात';

  @override
  String get claimPaperHave => 'मौजूद';

  @override
  String get claimPaperMissing => 'नहीं है';

  @override
  String get claimContactTitle => 'संपर्क';

  @override
  String claimContactSeller(String retailer) {
    return '$retailer से खरीदा';
  }

  @override
  String get claimFaultTitle => 'क्या खराबी है';

  @override
  String get claimFaultHint => 'खराबी और वह कब होती है, बताएं';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'खराबी की फ़ोटो ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'फ़ोटो जोड़ें';

  @override
  String get kindFaultPhoto => 'खराबी की फ़ोटो';

  @override
  String get claimRecordTitle => 'दावा दर्ज करें';

  @override
  String get claimFieldStatus => 'स्थिति';

  @override
  String get claimFieldDate => 'भेजने की तारीख';

  @override
  String get claimFieldReference => 'टिकट नंबर';

  @override
  String get claimFollowUp => 'मुझे फ़ॉलो-अप की याद दिलाएं';

  @override
  String get claimFollowUpDate => 'रिमाइंडर की तारीख';

  @override
  String get claimFollowUpTitle => 'वारंटी दावे का फ़ॉलो-अप करें';

  @override
  String get claimMarkSent => 'भेजा गया के रूप में चिह्नित करें';

  @override
  String get claimSaved => 'सहेजा गया';

  @override
  String get claimClosedSnack => 'दावा बंद किया गया';

  @override
  String get claimDelete => 'दावा हटाएं';

  @override
  String get claimDeleteConfirm => 'यह दावा और इसकी खराबी की फ़ोटो हटाएं?';

  @override
  String claimCheckFailed(String text) {
    return 'ठीक नहीं: $text';
  }

  @override
  String get claimPackTitle => 'वारंटी दावे की फ़ाइल';

  @override
  String get claimPackAction => 'फ़ाइल एक्सपोर्ट करें';

  @override
  String get claimPackMainWarranty => 'मुख्य वारंटी';

  @override
  String get claimPackWarning =>
      'इस फ़ाइल में सीरियल नंबर, रसीद और खराबी की फ़ोटो हैं। इसे केवल निर्माता या दुकान के साथ साझा करें।';

  @override
  String get claimPackSave => 'डिवाइस में सहेजें';

  @override
  String get claimLookup => 'निर्माता की साइट पर वारंटी जांचें';

  @override
  String get claimLookupHint => 'आपका सीरियल नंबर अपने आप कॉपी हो जाएगा';

  @override
  String get serviceTitle => 'सर्विस इतिहास';

  @override
  String serviceRow(int count) {
    return 'सर्विस इतिहास ($count)';
  }

  @override
  String get serviceEmptyTitle => 'अभी कोई मरम्मत नहीं';

  @override
  String get serviceEmptyBody =>
      'मरम्मत दर्ज करें ताकि उसकी तारीख, खर्च और बिल इस सामान के साथ रहे।';

  @override
  String get repairTitle => 'मरम्मत';

  @override
  String get repairAdd => 'मरम्मत जोड़ें';

  @override
  String get repairFieldDate => 'मरम्मत की तारीख';

  @override
  String get repairFieldDescription => 'क्या किया गया';

  @override
  String get repairDescriptionHint => 'उदाहरण: पावर बोर्ड बदला गया';

  @override
  String get repairErrDescription => 'बताएं कि क्या किया गया';

  @override
  String get repairMoreDetails => 'विवरण जोड़ें';

  @override
  String get repairFieldProvider => 'किसने मरम्मत की';

  @override
  String get repairFieldCost => 'खर्च';

  @override
  String get repairFieldWarrantyEnd => 'मरम्मत की वारंटी कब तक';

  @override
  String get repairErrWarrantyEnd => 'मरम्मत की तारीख से पहले नहीं हो सकती';

  @override
  String repairWarrantyUntil(String date) {
    return 'मरम्मत की वारंटी $date तक';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$max में से $count';
  }

  @override
  String get repairAddBill => 'बिल जोड़ें';

  @override
  String get repairSaved => 'मरम्मत सहेजी गई';

  @override
  String get repairDelete => 'मरम्मत हटाएं';

  @override
  String get repairDeleteConfirm => 'यह मरम्मत और इसके बिल हटाएं?';

  @override
  String get claimRecordRepairTitle => 'मरम्मत दर्ज करें?';

  @override
  String get claimRecordRepairBody =>
      'इस मरम्मत की तारीख, खर्च और बिल सामान के साथ रखें।';

  @override
  String get claimRecordRepairSkip => 'अभी नहीं';

  @override
  String get notifRepairTitle => 'मरम्मत की वारंटी जल्द खत्म होगी';

  @override
  String get notifRepairTitleToday => 'मरम्मत की वारंटी आज खत्म हो रही है';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: मरम्मत $date तक वारंटी में है।';
  }

  @override
  String get repairRemindPro => 'Premium के साथ रिमाइंडर पाएं';

  @override
  String get benefitMaintenance => 'असीमित रखरखाव योजनाएँ';

  @override
  String get maintTitle => 'रखरखाव';

  @override
  String maintRow(int count) {
    return 'रखरखाव ($count)';
  }

  @override
  String get maintSuggestRow => 'देखें इसे नियमित रूप से क्या चाहिए';

  @override
  String get maintSuggestHint => 'सुझाव – आप इन्हें बदल सकते हैं';

  @override
  String get maintAdd => 'जोड़ें';

  @override
  String get maintAddOwn => 'दूसरा काम जोड़ें';

  @override
  String maintAdded(String title) {
    return '$title जोड़ा गया';
  }

  @override
  String get maintEmptyTitle => 'कोई रखरखाव तय नहीं';

  @override
  String get maintEmptyBody =>
      'बार-बार होने वाला काम जोड़ें, जैसे सफ़ाई या जाँच।';

  @override
  String get maintRecordDate => 'करने की तारीख';

  @override
  String get maintRecordPlace => 'किसने किया';

  @override
  String get maintRecordDelete => 'रखरखाव रिकॉर्ड हटाएँ';

  @override
  String get maintRecordDeleteConfirm =>
      'यह रखरखाव रिकॉर्ड हटाएँ? योजना बनी रहेगी।';

  @override
  String get taskAcFilter => 'एयर फ़िल्टर साफ़ करें';

  @override
  String get taskAcService => 'एसी की पूरी सर्विस';

  @override
  String get taskWaterFilter => 'पानी का फ़िल्टर बदलें';

  @override
  String get taskWaterTank => 'पानी की टंकी साफ़ करें';

  @override
  String get taskWasherDrum => 'ड्रम साफ़ करें';

  @override
  String get taskWasherFilter => 'ड्रेन फ़िल्टर साफ़ करें';

  @override
  String get taskFridgeSeal => 'दरवाज़े की सील साफ़ करें';

  @override
  String get taskFridgeCoil => 'कंडेनसर कॉइल साफ़ करें';

  @override
  String get taskTyres => 'टायर जाँचें';

  @override
  String get taskVehicleService => 'वाहन की नियमित सर्विस';

  @override
  String get taskLaptopVents => 'हवा के छेद साफ़ करें';

  @override
  String get calendarAdd => 'कैलेंडर में जोड़ें';

  @override
  String calendarEventTitle(String item) {
    return '$item: वारंटी समाप्त';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle => 'स्वचालित बैकअप काम नहीं कर रहा है';

  @override
  String get notifAutoBackupBodyAction =>
      'बैकअप फ़ोल्डर फिर से चुनने या बैकअप पासवर्ड डालने के लिए ऐप खोलें।';

  @override
  String get notifAutoBackupBodyWaiting =>
      '3 दिनों से कोई बैकअप सहेजा नहीं जा सका। बैकअप फ़ोल्डर जाँचने के लिए ऐप खोलें।';

  @override
  String get benefitAutoBackup => 'स्वचालित बैकअप, कई संस्करण सुरक्षित';

  @override
  String get autoBackupTitle => 'स्वचालित बैकअप';

  @override
  String get autoBackupRowOff =>
      'आपके चुने हुए फ़ोल्डर में बैकअप अपने आप सहेजता है';

  @override
  String get autoBackupRowPaused => 'रुका हुआ है';

  @override
  String get autoBackupRowNotWorking => 'काम नहीं कर रहा';

  @override
  String get autoBackupIntro =>
      'जब आपका डेटा बदलता है, तो Smart Warranty हर दिन या हर हफ़्ते आपके चुने हुए फ़ोल्डर में एक एन्क्रिप्टेड बैकअप सहेजता है। आपके पासवर्ड के बिना कोई भी ये फ़ाइलें नहीं खोल सकता।';

  @override
  String get autoBackupPausedTitle =>
      'एन्क्रिप्शन कुंजी रीसेट होने के बाद रुका हुआ है';

  @override
  String get autoBackupPausedBody =>
      'फ़ोल्डर में पहले से मौजूद बैकअप में आपकी फ़ोटो और रसीदें अब भी हैं। ज़रूरत हो तो पहले उनमें से एक पुनर्स्थापित करें: नए बैकअप धीरे-धीरे पुराने बैकअप की जगह ले लेंगे।';

  @override
  String get autoBackupResume => 'बैकअप जारी रखें';

  @override
  String get autoBackupNoPremiumTitle =>
      'Premium समाप्त होने के कारण रुका हुआ है';

  @override
  String get autoBackupNoPremiumBody =>
      'आपका फ़ोल्डर, पासवर्ड और सहेजे गए बैकअप सुरक्षित रहते हैं। Premium का नवीनीकरण करने पर स्वचालित बैकअप फिर शुरू हो जाएगा।';

  @override
  String get autoBackupFolderLostTitle =>
      'बैकअप फ़ोल्डर तक पहुँच नहीं हो पा रही';

  @override
  String get autoBackupFolderLostBody =>
      'ऐप के पास अब फ़ोल्डर की पहुँच नहीं है, या फ़ोल्डर हटा दिया गया है। फ़ोल्डर फिर से चुनें। आपका पासवर्ड वही रहेगा।';

  @override
  String get autoBackupKeyLostTitle => 'बैकअप पासवर्ड फिर से सेट करें';

  @override
  String get autoBackupKeyLostBody =>
      'इस फ़ोन में अब आपके स्वचालित बैकअप की कुंजी नहीं है। जारी रखने के लिए पासवर्ड फिर से सेट करें।';

  @override
  String get autoBackupFailingBody =>
      'कई दिनों से कोई बैकअप सहेजा नहीं जा सका। जाँचें कि फ़ोल्डर अब भी मौजूद है और उसमें खाली जगह है, फिर अभी बैकअप लें।';

  @override
  String get autoBackupRetrying =>
      'पिछला बैकअप सहेजा नहीं जा सका। ऐप अपने आप फिर से कोशिश करेगा।';

  @override
  String get autoBackupOnDeviceTitle => 'बैकअप इसी फ़ोन पर रखे हैं';

  @override
  String get autoBackupOnDeviceBody =>
      'अगर फ़ोन खो जाए या ख़राब हो जाए, तो ये भी उसके साथ खो जाएँगे। मेमोरी कार्ड का कोई फ़ोल्डर चुनें, या ऐसा फ़ोल्डर जिसे कोई दूसरा ऐप क्लाउड से सिंक करता हो, या समय-समय पर एक बैकअप कहीं और भी सहेजें।';

  @override
  String autoBackupVersions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'फ़ोल्डर में $count बैकअप',
      one: 'फ़ोल्डर में 1 बैकअप',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupNow => 'अभी बैकअप लें';

  @override
  String get autoBackupRunning => 'बैकअप लिया जा रहा है…';

  @override
  String get autoBackupSaved => 'बैकअप सहेजा गया';

  @override
  String get autoBackupUpToDate => 'पहले से अद्यतित है';

  @override
  String get autoBackupBusy =>
      'कोई दूसरा बैकअप या पुनर्स्थापन चल रहा है। थोड़ी देर में फिर कोशिश करें।';

  @override
  String get autoBackupFailed => 'बैकअप सहेजा नहीं जा सका';

  @override
  String get autoBackupOptions => 'समय-सारणी और सामग्री';

  @override
  String get autoBackupFrequency => 'कितनी बार';

  @override
  String get autoBackupDaily => 'हर दिन';

  @override
  String get autoBackupWeekly => 'हर हफ़्ते';

  @override
  String get autoBackupKeep => 'कितने बैकअप रखने हैं';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'हर बैकअप लगभग $size × $count';
  }

  @override
  String get autoBackupFolderSection => 'फ़ोल्डर और पासवर्ड';

  @override
  String get autoBackupFolder => 'फ़ोल्डर';

  @override
  String get autoBackupChangeFolderTitle => 'फ़ोल्डर बदलें?';

  @override
  String get autoBackupChangeFolderBody =>
      'मौजूदा फ़ोल्डर के बैकअप वहीं रहेंगे। ऐप नए फ़ोल्डर में एक पूरा बैकअप सहेजेगा।';

  @override
  String get autoBackupChooseFolder => 'फ़ोल्डर चुनें';

  @override
  String get autoBackupCheckPassword => 'पासवर्ड जाँचें';

  @override
  String get autoBackupCheckRight => 'पासवर्ड सही है';

  @override
  String get autoBackupCheckWrong => 'यह बैकअप पासवर्ड नहीं है';

  @override
  String get autoBackupChangePassword => 'पासवर्ड बदलें';

  @override
  String get autoBackupChangePasswordNote =>
      'नया पासवर्ड अब से बनने वाले बैकअप के लिए है। फ़ोल्डर में पहले से मौजूद बैकअप पुराने पासवर्ड से ही खुलेंगे।';

  @override
  String get autoBackupPasswordChanged => 'पासवर्ड बदल दिया गया';

  @override
  String get autoBackupOffTitle => 'स्वचालित बैकअप बंद करें?';

  @override
  String get autoBackupOffBody =>
      'सहेजे गए बैकअप फ़ोल्डर में ही रहेंगे। इसे फिर से चालू करने के लिए आपको दोबारा पासवर्ड सेट करना और फ़ोल्डर चुनना होगा।';

  @override
  String get autoBackupOffConfirm => 'बंद करें';

  @override
  String get autoBackupFolderHeading => 'चुनें कि बैकअप कहाँ सहेजे जाएँ';

  @override
  String get autoBackupFolderHintOwn =>
      'एक अलग फ़ोल्डर बनाएँ या चुनें, जैसे Documents/SmartWarranty।';

  @override
  String get autoBackupFolderHintSafe =>
      'फ़ोन खो जाने पर भी सुरक्षित रहने के लिए मेमोरी कार्ड का कोई फ़ोल्डर चुनें, या ऐसा फ़ोल्डर जिसे कोई दूसरा ऐप क्लाउड से सिंक करता हो।';

  @override
  String get backupBannerBodyOnDevice =>
      'स्वचालित बैकअप इसी फ़ोन पर सहेजे जा रहे हैं। एक और बैकअप कहीं और सहेजें।';

  @override
  String get autoBackupNoticeBody =>
      'जब तक आप देख नहीं लेते, कोई नया बैकअप सहेजा नहीं जाएगा।';

  @override
  String get autoBackupInvite => 'स्वचालित बैकअप चालू करें';

  @override
  String get diagnosticsAutoBackupError => 'स्वचालित बैकअप की त्रुटि';

  @override
  String get ownershipTitle => 'स्वामित्व की लागत';

  @override
  String get ownershipLocked =>
      'Premium के साथ देखें कि आपका सामान असल में कितना महँगा पड़ता है';

  @override
  String get ownershipOpen => 'विवरण देखें';

  @override
  String get ownershipSpent => 'कुल खर्च';

  @override
  String get ownershipPurchase => 'खरीद';

  @override
  String ownershipPerYear(String amount) {
    return '$amount प्रति वर्ष';
  }

  @override
  String get ownershipByYear => 'साल के अनुसार खर्च';

  @override
  String get ownershipByCategory => 'श्रेणी के अनुसार खर्च';

  @override
  String get ownershipNoDate => 'बिना तारीख';

  @override
  String ownershipCovered(String percent) {
    return 'खरीद मूल्य का $percent अभी वारंटी में है';
  }

  @override
  String get ownershipItems => 'प्रति वर्ष लागत के अनुसार सामान';

  @override
  String get ownershipEstimate => 'अनुमानित मौजूदा मूल्य';

  @override
  String get ownershipEstimateNote =>
      'यह अनुमान श्रेणी की उपयोगी आयु में कीमत को बराबर घटाता है। यह औपचारिक मूल्यांकन नहीं है।';

  @override
  String ownershipUndated(String items) {
    return 'खरीद की तारीख न होने से $items का अनुमान नहीं लगाया गया';
  }

  @override
  String get ownershipLifetimes => 'सामान की उपयोगी आयु';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count साल',
      one: '1 साल',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'मरम्मत पर खरीद मूल्य का $percent खर्च हो चुका है। नए सामान की कीमत से तुलना करें।';
  }

  @override
  String get benefitOwnership => 'स्वामित्व की लागत: मरम्मत, रखरखाव और मूल्य';
}
