// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeEmpty => 'No items yet';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get categoriesAndRooms => 'Categories & rooms';

  @override
  String get categoriesTab => 'Categories';

  @override
  String get roomsTab => 'Rooms';

  @override
  String get unnamedItem => 'Unnamed';

  @override
  String get uncategorized => 'Uncategorized';

  @override
  String get createNew => 'Create new';

  @override
  String get searchHint => 'Search';

  @override
  String get noResults => 'No matches';

  @override
  String get actionRename => 'Rename';

  @override
  String get actionHide => 'Hide';

  @override
  String get actionUnhide => 'Show';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get hiddenBadge => 'Hidden';

  @override
  String get newCategoryTitle => 'New category';

  @override
  String get newRoomTitle => 'New room';

  @override
  String get renameTitle => 'Rename';

  @override
  String get nameLabel => 'Name';

  @override
  String get errNameRequired => 'Name is required';

  @override
  String get errNameTooLong => 'Name must be 40 characters or fewer';

  @override
  String get errNameDuplicate => 'This name is already used';

  @override
  String get errGeneric => 'Something went wrong. Try again.';

  @override
  String deleteTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items will move to Uncategorized.',
      one: '1 item will move to Uncategorized.',
      zero: 'No items are affected.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'TV';

  @override
  String get catMobile => 'Phone';

  @override
  String get catLaptop => 'Computer';

  @override
  String get catAirConditioner => 'Air conditioner';

  @override
  String get catWashingMachine => 'Washing machine';

  @override
  String get catRefrigerator => 'Refrigerator';

  @override
  String get catWaterPurifier => 'Water purifier';

  @override
  String get catVehicle => 'Vehicle';

  @override
  String get catElectrical => 'Electrical / inverter';

  @override
  String get catFurniture => 'Furniture';

  @override
  String get catTools => 'Tools';

  @override
  String get catJewelry => 'Jewelry';

  @override
  String get catOther => 'Other';

  @override
  String get roomLiving => 'Living room';

  @override
  String get roomBedroom => 'Bedroom';

  @override
  String get roomKitchen => 'Kitchen';

  @override
  String get roomBathroom => 'Bathroom';

  @override
  String get roomOffice => 'Home office';

  @override
  String get roomGarage => 'Garage';

  @override
  String get roomBalcony => 'Balcony';

  @override
  String get itemFormNewTitle => 'Add item';

  @override
  String get itemFormEditTitle => 'Edit item';

  @override
  String get closeTooltip => 'Close';

  @override
  String get fieldName => 'Item name';

  @override
  String get requiredMark => 'required';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldRoom => 'Room';

  @override
  String get sectionPurchase => 'Purchase';

  @override
  String get fieldPurchaseDate => 'Purchase date';

  @override
  String get fieldPrice => 'Price';

  @override
  String get fieldCurrency => 'Currency';

  @override
  String get fieldRetailer => 'Retailer';

  @override
  String get sectionWarranty => 'Warranty';

  @override
  String get modeMonths => 'Months';

  @override
  String get modeUntil => 'Expiry date';

  @override
  String get fieldMonths => 'Months';

  @override
  String get monthsSuffix => 'months';

  @override
  String get fieldExpiryDate => 'Warranty expires on';

  @override
  String warrantyExpires(String date) {
    return 'Expires: $date';
  }

  @override
  String get sectionProduct => 'Product details';

  @override
  String get fieldBrand => 'Brand';

  @override
  String get fieldModel => 'Model';

  @override
  String get fieldSerial => 'Serial number';

  @override
  String get fieldBarcode => 'Barcode';

  @override
  String get fieldInvoiceNo => 'Invoice number';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get clearDate => 'Clear date';

  @override
  String get errItemNameTooLong => 'Name must be 160 characters or fewer';

  @override
  String get errPurchaseInFuture => 'Purchase date can\'t be in the future';

  @override
  String get errNeedPurchaseDate =>
      'Purchase date is needed to calculate expiry';

  @override
  String get errEndBeforePurchase =>
      'Expiry can\'t be before the purchase date';

  @override
  String get errPriceNegative => 'Price can\'t be negative';

  @override
  String get errPriceInvalid => 'Enter a valid amount';

  @override
  String get errMonthsRange => 'Enter 0 to 600 months';

  @override
  String errFieldTooLong(int max) {
    return 'Too long (max $max characters)';
  }

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discardKeepEditing => 'Keep editing';

  @override
  String get discardConfirm => 'Discard';

  @override
  String get draftFoundTitle => 'You have an unsaved draft';

  @override
  String get draftRestore => 'Restore';

  @override
  String get saveErrNotFound => 'This item no longer exists.';

  @override
  String get saveErrStale =>
      'This item was changed elsewhere. Go back and open it again.';

  @override
  String get saveErrCrypto => 'Couldn\'t protect or read the encrypted data.';

  @override
  String get saveErrStorage => 'Not enough storage space.';

  @override
  String get loadErrCrypto =>
      'Can\'t read the encrypted data. Restore from a backup.';

  @override
  String get loadErrNotFound => 'Item not found.';

  @override
  String get navReminders => 'Reminders';

  @override
  String get navReports => 'Reports';

  @override
  String get emptyHomeTitle => 'Start with your most expensive item';

  @override
  String get emptyHomeBody =>
      'Add your first item and Smart Warranty will track its warranty and remind you before it expires.';

  @override
  String get emptyHomeAction => 'Add item';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingNoon => 'Good noon';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'Add an item';

  @override
  String get quickAddScanReceipt => 'Scan a receipt';

  @override
  String get quickAddScanReceiptHint => 'Fills in name, date and price';

  @override
  String get quickAddManual => 'Enter manually';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count free scans left this month',
      one: '1 free scan left this month',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => 'No free scans left this month';

  @override
  String quickAddOcrBadge(int count) {
    return '$count left';
  }

  @override
  String get quickAddManualHint => 'Just type a name';

  @override
  String get quickAddPickPhoto => 'Photo';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr =>
      'File will be attached, not read automatically';

  @override
  String get receiptTip => 'Place the receipt on a dark surface in good light';

  @override
  String get cameraPrimerBody =>
      'Allow camera access to photograph the receipt? The photo stays on your device.';

  @override
  String get cameraDeniedBody =>
      'Camera access was not granted. You can still choose an existing photo.';

  @override
  String get cameraBlockedBody =>
      'Camera access is turned off. Turn it on in system Settings, or choose an existing photo.';

  @override
  String get cameraAllow => 'Allow';

  @override
  String get cameraChoosePhoto => 'Choose photo';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get actionClose => 'Close';

  @override
  String get fabAddItem => 'Add item';

  @override
  String itemDeleted(String name) {
    return 'Deleted $name';
  }

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionRestore => 'Restore';

  @override
  String get recentlyDeletedTitle => 'Recently deleted';

  @override
  String get recentlyDeletedEmpty => 'Nothing deleted';

  @override
  String get recentlyDeletedNote =>
      'Deleted items are kept for 30 days so you can restore them.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return 'Deleted $date · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return '$name restored';
  }

  @override
  String restoreItemSemantics(String name) {
    return 'Restore $name';
  }

  @override
  String get actionEdit => 'Edit';

  @override
  String menuActionsFor(String name) {
    return 'Actions for $name';
  }

  @override
  String get menuActions => 'Actions';

  @override
  String get statusActive => 'In warranty';

  @override
  String get statusExpiringSoon => 'Expiring soon';

  @override
  String get statusExpired => 'Expired';

  @override
  String get statusNone => 'No warranty info';

  @override
  String get remainingLastDay => 'Last day of warranty today';

  @override
  String get expiredYesterday => 'Expired yesterday';

  @override
  String get warrantyNoInfo => 'No warranty information yet';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return '$text left';
  }

  @override
  String expiredAgo(String text) {
    return 'Expired $text ago';
  }

  @override
  String get attachStripLabel => 'Attachments';

  @override
  String get attachAddPhoto => 'Photo';

  @override
  String get attachAddReceipt => 'Receipt';

  @override
  String get attachSheetTitle => 'Add a file';

  @override
  String get attachKindHeading => 'File type';

  @override
  String get kindPhoto => 'Photo';

  @override
  String get kindReceipt => 'Receipt';

  @override
  String get kindWarrantyCard => 'Warranty card';

  @override
  String get kindManual => 'Manual';

  @override
  String get kindServiceBill => 'Service bill';

  @override
  String get kindOther => 'Other';

  @override
  String get attachSourceCamera => 'Take a photo';

  @override
  String get attachSourceGallery => 'Choose a photo';

  @override
  String get attachSourcePdf => 'Choose a PDF';

  @override
  String get attachRemove => 'Remove file';

  @override
  String get attachProcessing => 'Processing file';

  @override
  String get actionProcessing => 'Processing';

  @override
  String get attachErrStorageFull =>
      'Storage is full. Free up some space and try again.';

  @override
  String get attachErrTooLarge => 'This file is too large (25 MB maximum).';

  @override
  String get attachErrUnsupported =>
      'Only JPEG, PNG, WebP and PDF files are supported.';

  @override
  String get attachErrCorrupt => 'This file could not be read.';

  @override
  String get attachErrNotFound => 'File not found.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Item saved, but $count files could not be attached.',
      one: 'Item saved, but 1 file could not be attached.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'Duplicate';

  @override
  String get actionShareInfo => 'Share info';

  @override
  String savedNamed(String name) {
    return 'Saved $name';
  }

  @override
  String get itemDuplicated => 'Item duplicated';

  @override
  String get openInvoice => 'Open receipt';

  @override
  String get addWarrantyInfo => 'Add warranty';

  @override
  String get detailSectionProduct => 'Product';

  @override
  String get serialShow => 'Show';

  @override
  String get serialHide => 'Hide';

  @override
  String get serialCopy => 'Copy';

  @override
  String get serialCopied => 'Serial number copied';

  @override
  String itemCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String attachGridTitle(int count) {
    return 'Photos & documents ($count)';
  }

  @override
  String get viewerActionShare => 'Share';

  @override
  String get viewerActionChangeKind => 'Change type';

  @override
  String get viewerChangeKindTitle => 'Change file type';

  @override
  String get viewerEncryptedNote =>
      'Files are encrypted on this device. When you share, a decrypted copy is sent.';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return 'Page $page';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return 'Page $page/$total';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'Showing the first $count pages only';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, file $index of $total';
  }

  @override
  String get homeSearchHint => 'Search items, brand, serial…';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get filterAll => 'All';

  @override
  String get sortLabel => 'Sort';

  @override
  String get sortExpiry => 'Expiring first';

  @override
  String get sortName => 'Name';

  @override
  String get sortPurchaseDate => 'Purchase date';

  @override
  String get sortPrice => 'Price';

  @override
  String get noMatchesTitle => 'No items found';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get settingsExpiringTitle => 'Threshold for \"Expiring soon\"';

  @override
  String get settingsExpiringHint =>
      'Items whose warranty ends within this many days count as expiring soon.';

  @override
  String get attentionTitle => 'Needs attention';

  @override
  String get overviewSubtitle => 'All your warranties in one place';

  @override
  String get ringCaption => 'in warranty';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '$percent% of dated items in warranty, $inWarranty of $tracked: $active with plenty of time left, $soon expiring soon, $expired expired';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    String _temp0 = intl.Intl.pluralLogic(
      tracked,
      locale: localeName,
      other: '$inWarranty of $tracked dated items in warranty',
      one: '$inWarranty of 1 dated item in warranty',
    );
    return '$_temp0';
  }

  @override
  String get overviewLegendActive => 'Plenty of time left';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count, tap to filter';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'Total value of purchased items';

  @override
  String get reportsAddPrice => 'Add a purchase price to see total value';

  @override
  String reportsActive(int count) {
    return '$count under warranty';
  }

  @override
  String get reportsTimelineTitle => 'Warranties ending in the next 12 months';

  @override
  String reportsTimelinePeak(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Peak: $month, $_temp0';
  }

  @override
  String get reportsTimelineNone => 'No warranties end in the next 12 months';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'Bar chart of warranty expiries over the next 12 months. The table below lists every month.';

  @override
  String get reportsTableToggle => 'View as table';

  @override
  String get reportsTableMonth => 'Month';

  @override
  String get reportsTableCount => 'Items expiring';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: $count items';
  }

  @override
  String get reportsBreakdownTitle => 'By room';

  @override
  String get benefitBreakdown => 'Value breakdown by room and category';

  @override
  String get reportsBreakdownByCategory => 'By category';

  @override
  String get reportsNoRoom => 'No room';

  @override
  String reportsBreakdownRest(int count) {
    return 'Other ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return '$items in other currencies not included';
  }

  @override
  String get reportsBreakdownLocked =>
      'See what each room is worth with Premium';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => 'Export insurance PDF report';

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
  String get reportExportTitle => 'Insurance PDF report';

  @override
  String get reportScopeTitle => 'What to include';

  @override
  String get reportScopeStatus => 'Status';

  @override
  String get reportScopePick => 'Choose…';

  @override
  String get reportOptPhotos => 'Include item photos';

  @override
  String get reportOptReceipts => 'Include receipts in the appendix';

  @override
  String get reportOptMask => 'Hide serial numbers';

  @override
  String get reportOptMaskHint => 'Only the last 4 characters are shown';

  @override
  String get reportOptOwner => 'Owner name (optional)';

  @override
  String get reportPreviewTitle => 'Preview of page 1';

  @override
  String get reportPreviewEmpty => 'No items in this scope';

  @override
  String get reportPreviewFailed => 'The preview could not be shown';

  @override
  String get reportExportAction => 'Export & share';

  @override
  String reportGenerating(int done, int total) {
    return 'Creating PDF… $done/$total items';
  }

  @override
  String get reportFontJapanese => 'Japanese';

  @override
  String get reportFontKorean => 'Korean';

  @override
  String get reportFontChineseSimplified => 'Simplified Chinese';

  @override
  String get reportFontChineseTraditional => 'Traditional Chinese';

  @override
  String get reportFontNeededTitle => 'Download a font?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'This report needs the $fonts font ($size) to show its text. It is downloaded once and kept on this device.';
  }

  @override
  String get reportFontDownload => 'Download';

  @override
  String reportFontDownloading(int percent) {
    return 'Downloading font… $percent%';
  }

  @override
  String get reportFontFailedTitle => 'Font not downloaded';

  @override
  String get reportFontFailedBody =>
      'You can export now, but some characters may show as boxes.';

  @override
  String get reportFontExportAnyway => 'Export anyway';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'The $fonts font ($size) will be downloaded when you export.';
  }

  @override
  String reportSkippedSnack(int count) {
    return '$count images could not be included in the report';
  }

  @override
  String get reportExportFailed => 'The PDF could not be created';

  @override
  String get notifChannelWarranty => 'Warranty reminders';

  @override
  String get notifChannelMaintenance => 'Maintenance';

  @override
  String get notifChannelCustom => 'Custom reminders';

  @override
  String get notifTitleLastDay => 'Last day of warranty today';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days of warranty left',
      one: '1 day of warranty left',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'Warranty ending soon';

  @override
  String notifBodyLastDay(String item) {
    return '$item: check it today';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: check it and claim the warranty if needed';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: warranty ends on $date ($days days left). Check it before then?';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count warranties ending soon';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: today';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: $days days left';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody =>
      'A warranty is ending soon. Open the app to view.';

  @override
  String get notifGroupHiddenBody => 'Open the app to view.';

  @override
  String get notifActionView => 'View';

  @override
  String get notifActionSnoozeSevenDays => 'Snooze 7 days';

  @override
  String get notifActionSnoozeToLastDay => 'Snooze to last day';

  @override
  String get notifActionDone => 'Done';

  @override
  String get notifActionMute => 'Stop reminding';

  @override
  String remSegUpcoming(int count) {
    return 'Upcoming ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'Overdue ($count)';
  }

  @override
  String get remSegDone => 'Done';

  @override
  String get remGroupToday => 'Today';

  @override
  String get remGroupThisWeek => 'This week';

  @override
  String get remGroupThisMonth => 'This month';

  @override
  String get remGroupLater => 'Later';

  @override
  String remNextDates(String dates) {
    return 'Later reminders: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'End date: $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'Next reminder: $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'Reminded: $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'Marked as done ($milestone)';
  }

  @override
  String get remActionDone => 'Done';

  @override
  String get remDoneSnack => 'Marked as done';

  @override
  String get remSnoozedSevenDays => 'Snoozed for 7 days';

  @override
  String get remSnoozedToLastDay => 'Snoozed to the last day';

  @override
  String get remEmptyUpcoming => 'No upcoming reminders';

  @override
  String get remEmptyUpcomingBody =>
      'Warranty and custom reminders appear here.';

  @override
  String get remEmptyOverdue => 'No overdue reminders';

  @override
  String get remEmptyOverdueBody =>
      'Reminders past their date that are not done appear here.';

  @override
  String get remEmptyDone => 'No completed reminders';

  @override
  String get remEmptyDoneBody => 'Reminders you mark as done appear here.';

  @override
  String remBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reminders need attention',
      one: '1 reminder needs attention',
    );
    return '$_temp0';
  }

  @override
  String get setRemSection => 'Reminders';

  @override
  String get setRemEnabled => 'Warranty reminders';

  @override
  String get setRemOffsets => 'Default reminder days';

  @override
  String get setRemTime => 'Reminder time';

  @override
  String remOffsetsValue(String days) {
    return '$days days before';
  }

  @override
  String get remOffsetsSheetHint =>
      'Choose when to be reminded before the warranty ends.';

  @override
  String get remOffsetOnDay => 'On the last day';

  @override
  String get remOffsetsUseDefault => 'Use default';

  @override
  String get remOffsetsNeedOne => 'Choose at least one';

  @override
  String get formRemSection => 'Reminders';

  @override
  String get formRemSwitch => 'Remind me about this warranty';

  @override
  String formRemOffsets(String value) {
    return 'Remind before: $value days';
  }

  @override
  String detailRemRow(int count) {
    return 'Reminders ($count upcoming)';
  }

  @override
  String get detailRemOff => 'Warranty reminders: off';

  @override
  String get remBannerOff => 'Notifications are off';

  @override
  String get remBannerEnable => 'Turn on';

  @override
  String get primerTitle => 'Get reminded in time';

  @override
  String get primerBody =>
      'Smart Warranty can notify you before a warranty ends. Reminders stay on this device.';

  @override
  String get primerBodyReminder =>
      'Smart Warranty can notify you when a reminder is due. Reminders stay on this device.';

  @override
  String get primerAllow => 'Allow';

  @override
  String get primerLater => 'Not now';

  @override
  String get notifHiddenCustomBody =>
      'You have a reminder. Open the app to view.';

  @override
  String get remAdd => 'Add reminder';

  @override
  String get remDeletedSnack => 'Reminder deleted';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: 'day',
    );
    return 'Repeats every $_temp0';
  }

  @override
  String get remFormNewTitle => 'New reminder';

  @override
  String get remFormEditTitle => 'Edit reminder';

  @override
  String get remFieldItem => 'Item';

  @override
  String get remFieldTitle => 'Title';

  @override
  String get remFieldDate => 'Date';

  @override
  String get remFieldTime => 'Time';

  @override
  String get remFieldRepeat => 'Repeat';

  @override
  String get remRepeatNone => 'Does not repeat';

  @override
  String get remRepeatEveryN => 'Every few days';

  @override
  String get remRepeatDaysField => 'Days between reminders';

  @override
  String get remErrItem => 'Choose an item';

  @override
  String get remNoItemsTitle => 'Add an item first';

  @override
  String get remNoItemsBody =>
      'A reminder belongs to an item. Add one, then set the reminder.';

  @override
  String get remErrTitle => 'Enter a title';

  @override
  String get remErrTitleLong => 'Use at most 80 characters';

  @override
  String get remErrDate => 'Choose a date';

  @override
  String get remErrPast => 'Choose today or a later date';

  @override
  String get remErrRepeat => 'Use a number from 1 to 365';

  @override
  String get scanReviewTitle => 'Review details';

  @override
  String get scanDiscardTitle => 'Discard scanned details?';

  @override
  String get scanReading => 'Reading the receipt…';

  @override
  String scanFoundCount(int count) {
    return 'Found $count details';
  }

  @override
  String get scanFromReceipt => 'From receipt';

  @override
  String get scanTapToEnter => '—  (tap to enter)';

  @override
  String scanReceiptSays(String value) {
    return 'Receipt says: $value';
  }

  @override
  String get scanUseValue => 'Use';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'Last time you entered $duration for $name';
  }

  @override
  String get scanNothingRead =>
      'Couldn\'t read any text on the receipt. You can still enter it by hand – the photo is attached.';

  @override
  String get scanRetake => 'Retake';

  @override
  String get scanMoreDetails => 'More details';

  @override
  String get scanZoomReceipt => 'Zoom the receipt photo';

  @override
  String get quickAddScanCode => 'Scan a code';

  @override
  String get codeScanTitle => 'Scan a code';

  @override
  String get codeScanHint => 'Point the camera at a barcode or QR code';

  @override
  String get codeManual => 'Enter code manually';

  @override
  String get codeManualLabel => 'Code';

  @override
  String get codeFlashTooltip => 'Flash';

  @override
  String get codeCameraError =>
      'The camera could not start. You can still enter the code by hand.';

  @override
  String codeMatchTitle(String name) {
    return 'You already saved $name';
  }

  @override
  String get codeUseAsSerial => 'Use as serial number?';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'The code looks like a serial number: $serial';
  }

  @override
  String get codeNotSerial => 'No';

  @override
  String get codePrimerBody =>
      'Allow camera access to scan codes? Nothing leaves your device.';

  @override
  String get codeDeniedBody =>
      'Camera access was not granted, so codes can\'t be scanned.';

  @override
  String get codeBlockedBody =>
      'Camera access is turned off. Turn it on in system Settings to scan codes.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => 'Full protection for your household belongings';

  @override
  String get benefitItems => 'Unlimited items';

  @override
  String get benefitPdf => 'PDF reports for insurance';

  @override
  String get benefitBackup => 'Backups with photos and receipts';

  @override
  String get benefitAppLock => 'App lock';

  @override
  String get benefitOcr => 'Unlimited receipt scanning';

  @override
  String get benefitAttachments => 'Unlimited files per item';

  @override
  String get benefitCsv => 'CSV export';

  @override
  String get planYearly => 'Yearly plan';

  @override
  String get planMonthly => 'Monthly plan';

  @override
  String get planLifetime => 'Lifetime';

  @override
  String pricePerYear(String price) {
    return '$price/year';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/month';
  }

  @override
  String paywallSave(int percent) {
    return 'Save $percent%';
  }

  @override
  String paywallTrialDays(int days) {
    return '$days-day free trial';
  }

  @override
  String get paywallTrialGeneric => 'Free trial';

  @override
  String paywallCtaTrialDays(int days) {
    return 'Try free for $days days';
  }

  @override
  String get paywallCtaTrial => 'Try free';

  @override
  String get paywallCtaBuy => 'Buy';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return 'After the $days-day trial, renews automatically at $price until you cancel. Cancel anytime on Google Play.';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'After the free trial, renews automatically at $price until you cancel. Cancel anytime on Google Play.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. Renews automatically until you cancel. Cancel anytime on Google Play.';
  }

  @override
  String get paywallLifetimeTerms => 'One-time payment, no automatic renewal.';

  @override
  String get paywallClose => 'Close';

  @override
  String get paywallRestore => 'Restore purchases';

  @override
  String get paywallTerms => 'Terms';

  @override
  String get paywallPrivacy => 'Privacy';

  @override
  String get paywallOfferingError => 'Couldn\'t load the plans.';

  @override
  String get paywallBuying => 'Processing your purchase';

  @override
  String get paywallPending =>
      'Your purchase is pending. Premium turns on once it completes.';

  @override
  String get paywallFailed =>
      'The purchase didn\'t go through. Try again later.';

  @override
  String get paywallWelcomeTitle => 'Welcome to Premium';

  @override
  String get paywallContinue => 'Continue';

  @override
  String get restoreDone => 'Premium restored.';

  @override
  String get restoreNone => 'No purchase found to restore.';

  @override
  String get restoreFailed => 'The restore failed. Your data was not changed.';

  @override
  String get purchaseRestoreFailed =>
      'Couldn\'t restore purchases. Check your connection and try again.';

  @override
  String get restoreBackupAction => 'Restore a backup';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'See Premium';

  @override
  String itemsLimitTitle(int limit) {
    return 'You\'ve used $limit/$limit free items';
  }

  @override
  String get itemsLimitBody =>
      'Go Premium to add as many items as you like. The ones you have stay as they are.';

  @override
  String get settingsSecuritySection => 'Security';

  @override
  String get lockSettingTitle => 'App Lock';

  @override
  String get lockAutoLockTitle => 'Lock after';

  @override
  String get lockTimeoutImmediate => 'Immediately';

  @override
  String get lockTimeout1m => '1 minute';

  @override
  String get lockTimeout5m => '5 minutes';

  @override
  String get lockScreenTitle => 'Smart Warranty is locked';

  @override
  String get lockScreenBody =>
      'Use your fingerprint, face or screen lock to open. Content is hidden from the recent apps screen.';

  @override
  String get lockUnlock => 'Unlock';

  @override
  String get lockAuthReasonUnlock => 'Unlock Smart Warranty';

  @override
  String get lockAuthReasonEnable => 'Confirm to turn on App Lock';

  @override
  String get lockAuthReasonDisable => 'Confirm to turn off App Lock';

  @override
  String get lockEnableTitle => 'Turn on App Lock';

  @override
  String get lockEnableBody =>
      'Notifications will not show item names while App Lock is on. App Lock only stops other people from opening the app; it adds no extra encryption.';

  @override
  String get lockEnableConfirm => 'Turn on';

  @override
  String get lockNoScreenLockTitle => 'Set a screen lock first';

  @override
  String get lockNoScreenLockBody =>
      'App Lock uses your phone\'s screen lock. Set one in the system settings, then try again.';

  @override
  String get lockOpenSecuritySettings => 'Open security settings';

  @override
  String get lockTurnedOffTitle => 'App Lock turned off';

  @override
  String get lockTurnedOffBody =>
      'Your phone no longer has a screen lock, so App Lock was turned off. Set a screen lock, then turn App Lock on again in Settings.';

  @override
  String get settingsUpgradeShort => 'Upgrade';

  @override
  String get settingsManageShort => 'Manage';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '$used/$limit free items used';
  }

  @override
  String get backupLastToday => 'Today';

  @override
  String backupLastDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get backupLastNever => 'Never';

  @override
  String get settingsPremiumActive => 'Premium is active';

  @override
  String get settingsPremiumLifetime => 'Lifetime';

  @override
  String settingsPremiumUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsComfortTitle => 'Comfort View';

  @override
  String get settingsComfortHint =>
      'Larger text and buttons, labels under icons, simpler cards.';

  @override
  String get settingsDynamicColorTitle => 'Dynamic color';

  @override
  String get settingsDynamicColorHint =>
      'Use the system accent color. Needs Android 12 or later. Warranty status colors stay the same.';

  @override
  String get comfortPreviewItemName => 'Washing machine';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'Laundry';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get onboardingStep1Title => 'All your receipts, one place';

  @override
  String get onboardingStep1Body =>
      'Snap receipts and warranty cards, find them again in 2 seconds';

  @override
  String get onboardingStep2Title => 'Never miss a warranty deadline';

  @override
  String get onboardingStep2Body =>
      'Reminders 30 days and 7 days before, and on the expiry day';

  @override
  String get onboardingStep3Title => 'Private on your phone';

  @override
  String get onboardingStep3Body =>
      'No account needed. Receipts, serial numbers and notes are encrypted and stay on this phone only';

  @override
  String onboardingPageOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get quickSetupTitle => 'Quick setup';

  @override
  String get quickSetupSubtitle => 'Choose a currency and display style.';

  @override
  String get quickSetupCurrencyHint =>
      'Used for new items and totals. Chosen from your language.';

  @override
  String get onboardingStep1Note =>
      'No account needed · data stays on your phone';

  @override
  String get onboardingStep2Note =>
      'You can change reminder times anytime in Settings';

  @override
  String get onboardingStep3Note => 'Lock the app with fingerprint or face';

  @override
  String get quickSetupBadge => 'Last step';

  @override
  String get quickSetupNote => 'You can change this later in Settings';

  @override
  String get quickSetupPreview => 'Preview';

  @override
  String get settingsCurrencyTitle => 'Currency';

  @override
  String get currencyPickerTitle => 'Choose currency';

  @override
  String get currencySearchHint => 'Search by currency code';

  @override
  String get settingsBackupSection => 'Backup & transfer';

  @override
  String get settingsOrganizeSection => 'Organize';

  @override
  String get settingsBackupSub => 'Save your items to a file';

  @override
  String get settingsRestoreSub => 'Bring items back from a backup';

  @override
  String get settingsImportSub => 'Add items from a spreadsheet';

  @override
  String get settingsExportSub => 'Save your item list as a spreadsheet';

  @override
  String get backupTitle => 'Back up';

  @override
  String get restoreTitle => 'Restore';

  @override
  String get backupStepContent => 'Contents';

  @override
  String get backupStepPassword => 'Password';

  @override
  String get backupStepSave => 'Save';

  @override
  String backupFreeWarning(int files) {
    return 'This backup will not include $files photos and receipts. Receipts are your proof when you claim a warranty. Premium backs up everything.';
  }

  @override
  String get backupThumbsOnly => 'Keep thumbnails only';

  @override
  String get backupTooLarge =>
      'This backup is over 2 GB. Keep thumbnails only to make it smaller.';

  @override
  String get backupTooLargeThumbs =>
      'This backup is still over 2 GB because receipts and documents keep their originals.';

  @override
  String get backupContinue => 'Continue';

  @override
  String get backupPasswordLabel => 'Password';

  @override
  String get backupPasswordConfirm => 'Confirm password';

  @override
  String get backupPasswordShow => 'Show password';

  @override
  String get backupPasswordHide => 'Hide password';

  @override
  String get backupPasswordHelp => 'At least 8 characters';

  @override
  String get backupPasswordTooShort => 'Use at least 8 characters';

  @override
  String get backupPasswordMismatch => 'Passwords do not match';

  @override
  String get backupStrengthWeak => 'Weak';

  @override
  String get backupStrengthFair => 'Fair';

  @override
  String get backupStrengthStrong => 'Strong';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty cannot recover this password. Keep it somewhere safe.';

  @override
  String get backupPasswordSaved => 'I have saved the password somewhere safe';

  @override
  String get backupNotEstimated => 'Not estimated';

  @override
  String get backupMissingLength =>
      'Enter a password of at least 8 characters.';

  @override
  String get backupMissingConfirm => 'Enter the same password again.';

  @override
  String get backupMissingTick =>
      'Tick the box once you have saved the password.';

  @override
  String get backupSaving => 'Making the backup…';

  @override
  String backupProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get backupPicking => 'Choose where to save the file';

  @override
  String get backupNotSavedTitle => 'Not saved yet';

  @override
  String get backupNotSavedBody =>
      'The backup is ready, but you have not chosen where to save it.';

  @override
  String get backupChooseLocation => 'Choose location';

  @override
  String get backupLeave => 'Leave';

  @override
  String backupDoneTitle(int items) {
    return 'Backed up $items items';
  }

  @override
  String get backupDoneTip =>
      'Keep the file somewhere other than this phone, such as Google Drive or a computer. If you lose the phone, you can still restore.';

  @override
  String backupDoneSkippedFields(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fields could not be read and were left empty',
      one: '1 field could not be read and was left empty',
    );
    return '$_temp0';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files could not be read and are not in the backup',
      one: '1 file could not be read and is not in the backup',
    );
    return '$_temp0';
  }

  @override
  String get backupDone => 'Done';

  @override
  String get backupFailedStorage => 'Not enough free space for the backup.';

  @override
  String get backupFailedGeneric => 'The backup could not be made.';

  @override
  String get backupTryAgain => 'Try again';

  @override
  String get backupStopTitle => 'Stop the backup?';

  @override
  String get backupStopBody => 'The unfinished file will be deleted.';

  @override
  String get backupStopConfirm => 'Stop';

  @override
  String get backupKeepGoing => 'Keep going';

  @override
  String get backupContentHeading => 'What will be backed up?';

  @override
  String get backupStatItems => 'items';

  @override
  String get backupStatFiles => 'photos & documents';

  @override
  String backupLastAt(String when) {
    return 'Last backup: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'Smaller file, about $size. Receipts stay in full.';
  }

  @override
  String get backupEncryptedNote =>
      'The backup file is encrypted with the password you set in the next step.';

  @override
  String get backupPasswordHeading => 'Set a password for the backup';

  @override
  String get backupBack => 'Back';

  @override
  String get backupDoneBody =>
      'Photos and receipts are in the file, encrypted with your password.';

  @override
  String get backupDoneBodyNoFiles =>
      'Photos and receipts are not in this file. It is encrypted with your password.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items items · $files files · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items items · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'Choose the backup file (.swbackup) you want to restore.';

  @override
  String get restoreChooseFile => 'Choose file';

  @override
  String restorePasswordPrompt(String name) {
    return 'Enter the password for $name';
  }

  @override
  String get restoreOpen => 'Open';

  @override
  String get restoreWrongPassword => 'Wrong password';

  @override
  String get restoreErrCorrupted =>
      'The backup file is damaged or incomplete. Nothing on this phone was changed.';

  @override
  String get restoreErrNotBackup => 'This is not a Smart Warranty backup.';

  @override
  String get restoreErrNewer =>
      'This backup was made by a newer version of the app. Update the app and try again.';

  @override
  String get restoreNoFiles => 'This backup has no photos or receipts.';

  @override
  String get restoreThumbsOnly =>
      'Some photos in this backup are thumbnails only.';

  @override
  String get restoreUpdateExisting =>
      'Update items I already have if the backup is newer';

  @override
  String get restoreAction => 'Restore';

  @override
  String get restoring => 'Restoring…';

  @override
  String get restoreKeepOpenNote =>
      'Keep the app open until the restore finishes.';

  @override
  String restoreDoneTitle(int added) {
    return 'Restored $added items';
  }

  @override
  String restoreDoneSkipped(int count) {
    return '$count items already here were skipped';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '$count items were updated';
  }

  @override
  String restoreDoneFiles(int count) {
    return '$count files could not be restored';
  }

  @override
  String restoreDamaged(int count) {
    return '$count damaged records cannot be restored';
  }

  @override
  String get restoreFailedStorage =>
      'Not enough free space to restore. Free up space on this phone, then try again. Your data was not changed.';

  @override
  String get restoreRetryNote =>
      'The last restore did not finish. Your data was not changed. Enter the password to try again.';

  @override
  String get restoreChooseOther => 'Choose another file';

  @override
  String get backupBannerTitle => 'Back up your items';

  @override
  String get backupBannerBody =>
      'It has been over 30 days. Save a backup so a lost phone does not take your receipts with it.';

  @override
  String get backupBannerAction => 'Back up';

  @override
  String get backupBannerDismiss => 'Dismiss';

  @override
  String get csvImportTitle => 'Import CSV';

  @override
  String get csvExportTitle => 'Export CSV';

  @override
  String get csvPickPrompt =>
      'Choose a CSV file. Columns are matched for you, and you can adjust them next.';

  @override
  String get csvPickAction => 'Choose file';

  @override
  String get csvErrTooLarge => 'The file is larger than 5 MB.';

  @override
  String get csvErrUnreadable => 'The file could not be read.';

  @override
  String get csvErrEmpty => 'The file has no data rows.';

  @override
  String csvFileSummary(int rows, int columns) {
    String _temp0 = intl.Intl.pluralLogic(
      rows,
      locale: localeName,
      other: '$rows rows',
      one: '1 row',
    );
    String _temp1 = intl.Intl.pluralLogic(
      columns,
      locale: localeName,
      other: '$columns columns',
      one: '1 column',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get csvAutoDetected => 'detected automatically';

  @override
  String get csvMapTitle => 'Match columns to Smart Warranty fields';

  @override
  String get csvMapSkip => 'Skip';

  @override
  String get csvMapUnrecognized => 'Not recognised';

  @override
  String get csvMapFileColumn => 'Column in file';

  @override
  String get csvMapNameRequired => 'Match a column to Name to continue';

  @override
  String get csvPreviewTitle => 'Preview of the first row';

  @override
  String csvPreviewRow(int row) {
    return 'Row $row';
  }

  @override
  String csvImportRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count rows',
      one: 'Import 1 row',
    );
    return '$_temp0';
  }

  @override
  String get csvImportFailed => 'Could not import. Nothing was added.';

  @override
  String csvOverLimitTitle(int count) {
    return '$count more items need Premium';
  }

  @override
  String get csvOverLimitBody =>
      'The Free plan holds 25 items. Upgrade to add the rest.';

  @override
  String get csvViewErrors => 'View error rows';

  @override
  String get csvErrorsTitle => 'Rows with errors';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'Row $row: $reasons';
  }

  @override
  String get csvShareErrors => 'Share';

  @override
  String get csvDone => 'Done';

  @override
  String get csvRowDateInvalid => 'Date is not valid';

  @override
  String get csvRowPriceUnreadable => 'Price cannot be read';

  @override
  String get csvRowMonthsUnreadable => 'Warranty months cannot be read';

  @override
  String get csvRowCategoryTooLong => 'Category name is too long';

  @override
  String get csvRowRoomTooLong => 'Room name is too long';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => 'Name';

  @override
  String get csvFieldCategory => 'Category';

  @override
  String get csvFieldRoom => 'Room';

  @override
  String get csvFieldBrand => 'Brand';

  @override
  String get csvFieldModel => 'Model';

  @override
  String get csvFieldSerial => 'Serial number';

  @override
  String get csvFieldBarcode => 'Barcode';

  @override
  String get csvFieldPurchaseDate => 'Purchase date';

  @override
  String get csvFieldPrice => 'Price';

  @override
  String get csvFieldCurrency => 'Currency';

  @override
  String get csvFieldRetailer => 'Retailer';

  @override
  String get csvFieldInvoiceNo => 'Invoice number';

  @override
  String get csvFieldWarrantyMonths => 'Warranty months';

  @override
  String get csvFieldWarrantyEnd => 'Warranty end';

  @override
  String get csvFieldStatus => 'Status';

  @override
  String get csvFieldNotes => 'Notes';

  @override
  String get csvExportDelimiter => 'Separator';

  @override
  String get csvDelimComma => 'Comma ( , )';

  @override
  String get csvDelimSemicolon => 'Semicolon ( ; )';

  @override
  String get csvExportHint =>
      'Use a semicolon if your spreadsheet opens everything in one column.';

  @override
  String get csvExportAction => 'Export';

  @override
  String get csvExportFailed => 'Could not export the file.';

  @override
  String get settingsVersionTitle => 'Version';

  @override
  String get diagnosticsTitle => 'Diagnostics';

  @override
  String get diagnosticsScheduled => 'Scheduled reminders';

  @override
  String get diagnosticsSchedulerError => 'Last scheduler error';

  @override
  String get diagnosticsAppError => 'Last app error';

  @override
  String get diagnosticsNone => 'None';

  @override
  String get diagnosticsDataSize => 'Data size';

  @override
  String get galleryTitle => 'Design gallery';

  @override
  String get galleryItemFridge => 'Fridge';

  @override
  String get galleryItemWasher => 'Washing machine';

  @override
  String get galleryItemMicrowave => 'Microwave';

  @override
  String get galleryItemFan => 'Standing fan';

  @override
  String get galleryRoom => 'Kitchen';

  @override
  String get galleryPaywallTitle => 'Limit of 25 items';

  @override
  String get galleryPaywallBody => 'Upgrade to add as many as you like.';

  @override
  String get galleryButtonSave => 'Save';

  @override
  String get galleryButtonTonal => 'Tonal';

  @override
  String get galleryButtonCancel => 'Cancel';

  @override
  String get galleryButtonText => 'Text';

  @override
  String get galleryEmptyTitle => 'No items yet';

  @override
  String get galleryEmptyBody => 'Add your first item to track its warranty.';

  @override
  String get galleryEmptyAction => 'Add item';

  @override
  String get settingsSupportSection => 'Support';

  @override
  String get feedbackTitle => 'Send feedback';

  @override
  String get feedbackSubtitle => 'Email us with your device details';

  @override
  String get feedbackPreviewTitle => 'Preview of your email';

  @override
  String get feedbackPreviewNote =>
      'Your email will include only this information. Your items are never included.';

  @override
  String feedbackDevice(String value) {
    return 'Device: $value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android: $value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'App version: $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'Language: $value';
  }

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackSubject => 'Smart Warranty feedback';

  @override
  String feedbackNoMail(String email) {
    return 'No email app found. Address copied: $email';
  }

  @override
  String get rateTitle => 'Rate the app';

  @override
  String get shareTitle => 'Tell a friend';

  @override
  String shareText(String url) {
    return 'I keep my warranties in Smart Warranty. It is private and works offline: $url';
  }

  @override
  String get settingsLegalSection => 'Legal';

  @override
  String get privacyPolicyTitle => 'Privacy policy';

  @override
  String get termsTitle => 'Terms of service';

  @override
  String get licensesTitle => 'Open-source licenses';

  @override
  String get settingsDangerSection => 'Danger zone';

  @override
  String get wipeTitle => 'Delete all data';

  @override
  String get wipeSubtitle =>
      'Erase every item, file and setting on this device';

  @override
  String get wipeDialogTitle => 'Delete all data?';

  @override
  String get wipeDialogBody =>
      'Every item, photo, document, reminder and setting on this device will be erased and cannot be recovered. Backup (.swbackup) and CSV files you already exported stay where you saved them. Your Premium plan belongs to your Google Play account and is not affected.';

  @override
  String get wipeConfirmWord => 'DELETE';

  @override
  String wipeTypePrompt(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get wipeConfirmButton => 'Delete everything';

  @override
  String get wipeRunning => 'Deleting…';

  @override
  String get wipeFailed => 'Could not erase everything. Try again.';

  @override
  String get wipeRetry => 'Try again';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionGoBack => 'Go back';

  @override
  String get unreadableTitle => 'Encryption key lost';

  @override
  String get unreadableBody =>
      'Serial numbers, invoice numbers, notes and attachments can no longer be read. Everything else can be kept.';

  @override
  String get unreadableAction => 'Reset key';

  @override
  String get keyResetDialogTitle => 'Reset the encryption key?';

  @override
  String get keyResetDialogLost =>
      'Removed: serial numbers, invoice numbers, notes, attachments and drafts.';

  @override
  String get keyResetDialogKept =>
      'Kept: names, brands, models, purchase dates, prices, warranty dates, reminders, categories and rooms.';

  @override
  String get keyResetFailed => 'Could not reset the key. Try again.';

  @override
  String get keyResetBannerTitle => 'Encryption key was reset';

  @override
  String get keyResetBannerBody =>
      'If you have a backup, restore it to get back serial numbers, notes and attachments.';

  @override
  String restoreDoneRepaired(int count) {
    return '$count items got their serial numbers, notes and files back';
  }

  @override
  String get dbUnavailableTitle => 'Can\'t open your data';

  @override
  String get dbUnavailableBody =>
      'Your data is still on this phone, but the app couldn\'t open it. Restart the app to try again.';

  @override
  String get dbUnavailableAction => 'Restart app';

  @override
  String get keystoreStuckBody =>
      'The app still can\'t read its encryption key. Restart your phone and try again. If that doesn\'t help, you can reset the key: serial numbers, notes and attachments are removed, everything else is kept.';

  @override
  String get dbMigrationFailedBody =>
      'This update couldn\'t open your data. Your data is still safe on this phone. Update the app again when a fix is available.';

  @override
  String dbCorruptBody(String date) {
    return 'Your data file is damaged. A copy from $date, made before the last update, is still on this phone.';
  }

  @override
  String get dbSnapshotRestoreAction => 'Restore earlier copy';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return 'Restore the copy from $date?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return 'Items and files added after $date will be lost. The app restarts afterwards.';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'Restore and restart';

  @override
  String get dbCorruptNoCopyBody =>
      'Your data file is damaged and can\'t be opened. It stays on this phone. If you have a backup file, you can restore from it.';

  @override
  String get dbBackupRestoreAction => 'Restore from a backup';

  @override
  String get dbBackupRestoreTitle => 'Restore from a backup?';

  @override
  String get dbBackupRestoreBody =>
      'The damaged data is set aside, not deleted. The app restarts with empty data and opens Restore, which brings back only what your backup holds. Have your .swbackup file and its password ready. Settings such as language, appearance and app lock need to be set again. If you leave Restore, you start with empty data.';

  @override
  String get dbBackupRestoreConfirm => 'Continue and restart';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get supportTitle => 'Brand support';

  @override
  String get supportCall => 'Call for warranty';

  @override
  String supportCallNumber(String phone) {
    return 'Call $phone';
  }

  @override
  String get supportWebsite => 'Website';

  @override
  String get supportEmailAction => 'Send email';

  @override
  String supportVerifiedOn(String date) {
    return 'Verified on $date';
  }

  @override
  String supportSource(String date) {
    return 'Smart Warranty support directory, updated $date';
  }

  @override
  String get supportStale =>
      'Couldn\'t get a newer version. Showing saved data.';

  @override
  String get supportNeedsBrand => 'This item has no brand yet.';

  @override
  String supportNoBrand(String brand) {
    return 'No support details for $brand yet.';
  }

  @override
  String get supportNotPublished =>
      'No support directory for this country yet.';

  @override
  String get supportOffline =>
      'Couldn\'t load the support directory. Check your connection and try again.';

  @override
  String get supportCountry => 'Country';

  @override
  String get supportCountryNeeded =>
      'Choose your country to see brand support.';

  @override
  String supportCountryChange(String country) {
    return '$country · Change';
  }

  @override
  String get supportEditBrand => 'Edit brand';

  @override
  String get supportCountrySearch => 'Search country';

  @override
  String get supportChooseCountry => 'Choose country';

  @override
  String get restoreStepFile => 'File';

  @override
  String get restoreStepReview => 'Review';

  @override
  String get restorePreviewNew => 'New items';

  @override
  String get restorePreviewExisting => 'Already here';

  @override
  String get restorePreviewMissing => 'Missing or damaged files';

  @override
  String get restorePreviewKept => 'Kept as they are';

  @override
  String get restorePreviewUpdated => 'Updated if the backup is newer';

  @override
  String get csvResultToAdd => 'To be added';

  @override
  String get csvDiscardTitle => 'Discard unsaved data?';

  @override
  String get csvResultAdded => 'Added';

  @override
  String get csvResultDuplicates => 'Duplicates';

  @override
  String get csvResultErrors => 'Errors';

  @override
  String get csvExporting => 'Exporting…';

  @override
  String get paywallLoading => 'Loading plans…';

  @override
  String get lockTimeoutNeedsLock => 'Turn on App Lock to set this time';

  @override
  String get reportsEmptyTitle => 'No report data yet';

  @override
  String get reportsEmptyBody =>
      'Add items and their prices to see total value and when warranties end.';

  @override
  String get csvPickHint =>
      'The name column is required. You will see a preview before anything is saved.';

  @override
  String get wizardStepBasic => 'Basics';

  @override
  String get wizardNext => 'Next';

  @override
  String get wizardBasicHint => 'A name and the warranty are enough to save.';

  @override
  String get wizardAttachHint =>
      'A photo of the receipt makes a warranty claim easier.';

  @override
  String get wizardOptionalHint => 'Optional. You can fill this in later.';

  @override
  String get detailSectionEmpty => 'No details yet';

  @override
  String get detailSectionAdd => 'Add';

  @override
  String get codeOpenExisting => 'Open existing item';

  @override
  String get codeKeepCode => 'Use this code anyway';

  @override
  String get noWarrantyTitle => 'No warranty period yet';

  @override
  String get noWarrantyBody => 'The app will not remind you about this item.';

  @override
  String get noWarrantySave => 'Save anyway';

  @override
  String get fieldResponsible => 'Responsible person';

  @override
  String get noResponsible => 'No one assigned';

  @override
  String get householdTitle => 'Household members';

  @override
  String get householdLocalNote => 'Stored only on this phone, not synced.';

  @override
  String get householdEmpty => 'No members yet';

  @override
  String get householdEmptyBody =>
      'Add the people in your household so you can say who looks after each item.';

  @override
  String get householdAdd => 'Add member';

  @override
  String get newMemberTitle => 'New member';

  @override
  String get editMemberTitle => 'Edit member';

  @override
  String get memberRoleLabel => 'Role (optional)';

  @override
  String get errRoleTooLong => 'Role must be 40 characters or fewer';

  @override
  String get csvRowMemberTooLong => 'Responsible person name is too long';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items will no longer have a responsible person.',
      one: '1 item will no longer have a responsible person.',
      zero: 'No items are affected.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'Add extended warranty';

  @override
  String get coverageAddReturn => 'Add return window';

  @override
  String get coverageKindExtended => 'Extended warranty';

  @override
  String get coverageKindReturn => 'Return window';

  @override
  String get coverageNameLabel => 'Name (optional)';

  @override
  String get coverageStartLabel => 'Starts on';

  @override
  String get coverageEndLabel => 'Ends on';

  @override
  String get coverageReturnEndLabel => 'Return by';

  @override
  String get coverageProviderLabel => 'Provider (optional)';

  @override
  String get coverageCostLabel => 'Cost (optional)';

  @override
  String coverageDaysChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String coverageMonthsChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String coverageUntil(String date) {
    return 'Until $date';
  }

  @override
  String get coverageStateActive => 'Active';

  @override
  String get coverageStateEnded => 'Ended';

  @override
  String get coverageStateUpcoming => 'Not started';

  @override
  String get errCoverageEndRequired => 'Pick an end date';

  @override
  String get errCoverageEndBeforeStart =>
      'The end date is before the start date';

  @override
  String errTooManyCoverages(int max) {
    return 'Up to $max coverages per item';
  }

  @override
  String get errReturnWindowDuplicate =>
      'This item already has a return window';

  @override
  String get detailSectionCoverage => 'Other coverage';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left to return',
      one: '1 day left to return',
      zero: 'Last day to return',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item can be returned until $date.';
  }

  @override
  String get notifHiddenReturnBody =>
      'A return window is closing soon. Open the app to view.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'Shared files';

  @override
  String sharedCount(int count) {
    return 'Files: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'Files left out: $count.';
  }

  @override
  String get sharedLimits => 'Up to 10 images or PDFs per share, 25 MB each.';

  @override
  String get sharedCreate => 'Create a new item';

  @override
  String get sharedAttach => 'Attach to an existing item';

  @override
  String get sharedPickItem => 'Choose an item';

  @override
  String get sharedAttachAction => 'Attach';

  @override
  String get sharedWaiting =>
      'Shared files are waiting. They will show once you finish here.';

  @override
  String sharedAttached(String name, int count) {
    return 'Files attached to $name: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'Files attached: $saved of $total';
  }

  @override
  String get sweepTitle => 'Add room by room';

  @override
  String get sweepHint => 'Walk around and snap one item after another';

  @override
  String get sweepPickRoom => 'Which room are you in?';

  @override
  String get sweepNext => 'Next item';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items added',
      one: '1 item added',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count items have no warranty yet. Add it to get a reminder before it expires.',
      one: '1 item has no warranty yet. Add it to get a reminder before it expires.',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => 'Go to Home';

  @override
  String get sweepAnotherRoom => 'Add another room';

  @override
  String get sameReceiptTitle => 'Add item from this receipt';

  @override
  String sameReceiptPriceOf(String name) {
    return 'Price of $name';
  }

  @override
  String get sameReceiptPriceHint =>
      'This may be the receipt total. Change it to the price of this item alone.';

  @override
  String get scanLabelAction => 'Scan device label';

  @override
  String get readAgainAction => 'Read again';

  @override
  String get readSheetTitle => 'Details found';

  @override
  String get readCheckHint =>
      'Compare each code with the label: 0 and O, 1 and I are easy to mix up.';

  @override
  String readCurrentValue(String value) {
    return 'Saved now: $value';
  }

  @override
  String get readReceiptTotal => 'Receipt total';

  @override
  String get readApply => 'Apply';

  @override
  String get readNothing =>
      'No details could be read. A sharp, close-up photo works best.';

  @override
  String get readNothingNew => 'Nothing new: these details are already saved.';

  @override
  String get missingLabel => 'Missing';

  @override
  String get missingWarranty => 'No warranty';

  @override
  String get missingReceipt => 'No receipt';

  @override
  String get missingPhoto => 'No photo';

  @override
  String get missingSerial => 'No serial number';

  @override
  String healthScore(int percent) {
    return 'Records $percent% complete';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items have no warranty',
      one: '1 item has no warranty',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items have no receipt',
      one: '1 item has no receipt',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items have no photo',
      one: '1 item has no photo',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => 'Your monthly summary';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warranties end in the next $days days',
      one: '1 warranty ends in the next $days days',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items have incomplete records',
      one: '1 item has incomplete records',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => 'No backup for more than 30 days';

  @override
  String get setDigest => 'Monthly summary';

  @override
  String get setDigestHint =>
      'On the 1st, skipped when there is nothing to report';

  @override
  String get checkupTitle => 'Check before the warranty ends';

  @override
  String get checkupOk => 'OK';

  @override
  String get checkupProblem => 'Problem';

  @override
  String get checkupAllGood => 'All good';

  @override
  String get checkupHint => 'Answer every point to finish.';

  @override
  String get checkupClaim => 'Claim the warranty';

  @override
  String get checkupContactSeller =>
      'Contact the shop where you bought it and bring any purchase papers you still have.';

  @override
  String get checkupDisclaimer =>
      'These are suggestions for your own check. They do not replace a technician or the maker\'s warranty terms. Do not open the device.';

  @override
  String get checkupAllGoodSnack => 'Everything looks good';

  @override
  String get notifActionCheck => 'Check';

  @override
  String get checkScreen => 'The screen has no dead pixels, lines or stains';

  @override
  String get checkTvSpeakers => 'The speakers are clear, without crackling';

  @override
  String get checkTvPorts => 'The HDMI and USB ports detect devices';

  @override
  String get checkTvWifi => 'Wi-Fi stays connected';

  @override
  String get checkTvRemote => 'The remote and buttons work';

  @override
  String get checkTouch => 'Touch responds in every corner';

  @override
  String get checkBattery => 'The battery does not drain fast or swell';

  @override
  String get checkCharging => 'It charges steadily';

  @override
  String get checkSoundAndCamera => 'The speaker, microphone and camera work';

  @override
  String get checkKeyboard => 'The keyboard and touchpad work';

  @override
  String get checkLaptopPorts => 'Charging and all ports work';

  @override
  String get checkLaptopHeat => 'The fan is quiet and it does not overheat';

  @override
  String get checkCooling => 'It cools quickly and evenly';

  @override
  String get checkDripping => 'The indoor unit does not drip water';

  @override
  String get checkNoise => 'There is no unusual noise or vibration';

  @override
  String get checkSmell => 'There is no unusual smell';

  @override
  String get checkAcRemote => 'The remote and all modes work';

  @override
  String get checkWashCycle => 'It washes, rinses and spins to the end';

  @override
  String get checkWaterLeak => 'There is no water leak';

  @override
  String get checkDoorSeal => 'The door and its seal close tightly';

  @override
  String get checkControls => 'The buttons and control panel work';

  @override
  String get checkFridgeCold => 'The fridge and freezer are cold enough';

  @override
  String get checkFrost => 'There is no unusual water or frost build-up';

  @override
  String get checkLightAndPanel => 'The light and control panel work';

  @override
  String get checkLikeNew => 'It works as well as when it was new';

  @override
  String get checkDamage => 'Nothing is cracked, loose or bent';

  @override
  String get checkMovingParts => 'Buttons, locks and moving parts work';

  @override
  String get checkUnusualSigns => 'There is no unusual noise, smell or heat';

  @override
  String get checkAccessories => 'The accessories that came with it still work';

  @override
  String get claimTitle => 'Something broke?';

  @override
  String claimRow(String status) {
    return 'Warranty claim: $status';
  }

  @override
  String get claimStatusDraft => 'Not sent';

  @override
  String get claimStatusSubmitted => 'Sent';

  @override
  String get claimStatusResolved => 'Done';

  @override
  String get claimStatusRejected => 'Rejected';

  @override
  String get claimCoverTitle => 'Is it still covered?';

  @override
  String get claimCoverOwn => 'Covered by its own warranty';

  @override
  String claimReturnOpen(String date) {
    return 'Can still be returned until $date';
  }

  @override
  String get claimPapersTitle => 'Papers';

  @override
  String get claimPaperHave => 'Ready';

  @override
  String get claimPaperMissing => 'Missing';

  @override
  String get claimContactTitle => 'Contact';

  @override
  String claimContactSeller(String retailer) {
    return 'Bought at $retailer';
  }

  @override
  String get claimFaultTitle => 'What is wrong';

  @override
  String get claimFaultHint => 'Describe the fault and when it happens';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'Fault photos ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'Add a photo';

  @override
  String get kindFaultPhoto => 'Fault photo';

  @override
  String get claimRecordTitle => 'Record the claim';

  @override
  String get claimFieldStatus => 'Status';

  @override
  String get claimFieldDate => 'Date sent';

  @override
  String get claimFieldReference => 'Ticket number';

  @override
  String get claimFollowUp => 'Remind me to follow up';

  @override
  String get claimFollowUpDate => 'Reminder date';

  @override
  String get claimFollowUpTitle => 'Follow up on the warranty claim';

  @override
  String get claimMarkSent => 'Mark as sent';

  @override
  String get claimSaved => 'Saved';

  @override
  String get claimClosedSnack => 'Claim closed';

  @override
  String get claimDelete => 'Delete claim';

  @override
  String get claimDeleteConfirm => 'Delete this claim and its fault photos?';

  @override
  String claimCheckFailed(String text) {
    return 'Not OK: $text';
  }

  @override
  String get claimPackTitle => 'Warranty claim file';

  @override
  String get claimPackAction => 'Export claim file';

  @override
  String get claimPackMainWarranty => 'Main warranty';

  @override
  String get claimPackWarning =>
      'This file contains the serial number, the receipt and your fault photos. Share it only with the maker or the shop.';

  @override
  String get claimPackSave => 'Save to device';

  @override
  String get claimLookup => 'Check the warranty on the maker\'s site';

  @override
  String get claimLookupHint => 'Your serial number is copied for you';

  @override
  String get serviceTitle => 'Service history';

  @override
  String serviceRow(int count) {
    return 'Service history ($count)';
  }

  @override
  String get serviceEmptyTitle => 'No repairs yet';

  @override
  String get serviceEmptyBody =>
      'Record a repair to keep its date, cost and bill with this item.';

  @override
  String get repairTitle => 'Repair';

  @override
  String get repairAdd => 'Add a repair';

  @override
  String get repairFieldDate => 'Repair date';

  @override
  String get repairFieldDescription => 'What was done';

  @override
  String get repairDescriptionHint => 'For example: replaced the power board';

  @override
  String get repairErrDescription => 'Describe what was done';

  @override
  String get repairMoreDetails => 'Add details';

  @override
  String get repairFieldProvider => 'Repaired by';

  @override
  String get repairFieldCost => 'Cost';

  @override
  String get repairFieldWarrantyEnd => 'Repair warranty until';

  @override
  String get repairErrWarrantyEnd => 'Must be on or after the repair date';

  @override
  String repairWarrantyUntil(String date) {
    return 'Repair warranty until $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count of $max';
  }

  @override
  String get repairAddBill => 'Add a bill';

  @override
  String get repairSaved => 'Repair saved';

  @override
  String get repairDelete => 'Delete repair';

  @override
  String get repairDeleteConfirm => 'Delete this repair and its bills?';

  @override
  String get claimRecordRepairTitle => 'Record the repair?';

  @override
  String get claimRecordRepairBody =>
      'Keep the date, the cost and the bill of this repair with the item.';

  @override
  String get claimRecordRepairSkip => 'Not now';

  @override
  String get notifRepairTitle => 'Repair warranty ends soon';

  @override
  String get notifRepairTitleToday => 'Repair warranty ends today';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: the repair is covered until $date.';
  }

  @override
  String get repairRemindPro => 'Get reminded with Premium';

  @override
  String get benefitMaintenance => 'Unlimited maintenance plans';

  @override
  String get maintTitle => 'Maintenance';

  @override
  String maintRow(int count) {
    return 'Maintenance ($count)';
  }

  @override
  String get maintSuggestRow => 'See what this item needs regularly';

  @override
  String get maintSuggestHint => 'Suggestions – you can change them';

  @override
  String get maintAdd => 'Add';

  @override
  String get maintAddOwn => 'Add another task';

  @override
  String maintAdded(String title) {
    return 'Added $title';
  }

  @override
  String get maintEmptyTitle => 'No maintenance planned';

  @override
  String get maintEmptyBody =>
      'Add a task that comes back, such as cleaning or a check.';

  @override
  String get maintRecordDate => 'Date done';

  @override
  String get maintRecordPlace => 'Done by';

  @override
  String get maintRecordDelete => 'Delete maintenance record';

  @override
  String get maintRecordDeleteConfirm =>
      'Delete this maintenance record? The plan stays.';

  @override
  String get taskAcFilter => 'Clean the air filter';

  @override
  String get taskAcService => 'Full air conditioner service';

  @override
  String get taskWaterFilter => 'Replace the water filter';

  @override
  String get taskWaterTank => 'Clean the water tank';

  @override
  String get taskWasherDrum => 'Clean the drum';

  @override
  String get taskWasherFilter => 'Clean the drain filter';

  @override
  String get taskFridgeSeal => 'Clean the door seal';

  @override
  String get taskFridgeCoil => 'Clean the condenser coils';

  @override
  String get taskTyres => 'Check the tyres';

  @override
  String get taskVehicleService => 'Regular vehicle service';

  @override
  String get taskLaptopVents => 'Clean the cooling vents';

  @override
  String get calendarAdd => 'Add to calendar';

  @override
  String calendarEventTitle(String item) {
    return '$item: warranty ends';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle => 'Automatic backup is not working';

  @override
  String get notifAutoBackupBodyAction =>
      'Open the app to choose the backup folder again or enter the backup password.';

  @override
  String get notifAutoBackupBodyWaiting =>
      'No backup could be saved for 3 days. Open the app to check the backup folder.';

  @override
  String get benefitAutoBackup => 'Automatic backups, several versions kept';

  @override
  String get autoBackupTitle => 'Automatic backup';

  @override
  String get autoBackupRowOff =>
      'Saves backups by itself to a folder you choose';

  @override
  String get autoBackupRowPaused => 'Paused';

  @override
  String get autoBackupRowNotWorking => 'Not working';

  @override
  String get autoBackupIntro =>
      'Smart Warranty saves an encrypted backup to a folder you choose, daily or weekly, when your data has changed. Nobody can open the files without your password.';

  @override
  String get autoBackupPausedTitle =>
      'Paused after the encryption key was reset';

  @override
  String get autoBackupPausedBody =>
      'The backups already in the folder still hold your photos and receipts. Restore one first if you need them: new backups will push the old ones out.';

  @override
  String get autoBackupResume => 'Continue backing up';

  @override
  String get autoBackupNoPremiumTitle => 'Paused because Premium has ended';

  @override
  String get autoBackupNoPremiumBody =>
      'Your folder, your password and the saved backups are kept. Automatic backups start again when you renew Premium.';

  @override
  String get autoBackupFolderLostTitle => 'The backup folder cannot be reached';

  @override
  String get autoBackupFolderLostBody =>
      'The app no longer has access to the folder, or the folder was removed. Choose a folder again. Your password stays the same.';

  @override
  String get autoBackupKeyLostTitle => 'Set the backup password again';

  @override
  String get autoBackupKeyLostBody =>
      'This phone no longer holds the key of your automatic backups. Set the password again to go on.';

  @override
  String get autoBackupFailingBody =>
      'No backup could be saved for several days. Check that the folder still exists and has free space, then back up now.';

  @override
  String get autoBackupRetrying =>
      'The last backup could not be saved. The app will try again by itself.';

  @override
  String get autoBackupOnDeviceTitle => 'The backups are on this phone itself';

  @override
  String get autoBackupOnDeviceBody =>
      'If the phone is lost or breaks, they are lost with it. Choose a folder on a memory card, or one that another app syncs to the cloud, or save a backup somewhere else from time to time.';

  @override
  String autoBackupVersions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count backups in the folder',
      one: '1 backup in the folder',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupNow => 'Back up now';

  @override
  String get autoBackupRunning => 'Backing up…';

  @override
  String get autoBackupSaved => 'Backup saved';

  @override
  String get autoBackupUpToDate => 'Already up to date';

  @override
  String get autoBackupBusy =>
      'Another backup or restore is running. Try again in a moment.';

  @override
  String get autoBackupFailed => 'The backup could not be saved';

  @override
  String get autoBackupOptions => 'Schedule and content';

  @override
  String get autoBackupFrequency => 'How often';

  @override
  String get autoBackupDaily => 'Daily';

  @override
  String get autoBackupWeekly => 'Weekly';

  @override
  String get autoBackupKeep => 'Backups to keep';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'About $size each × $count';
  }

  @override
  String get autoBackupFolderSection => 'Folder and password';

  @override
  String get autoBackupFolder => 'Folder';

  @override
  String get autoBackupChangeFolderTitle => 'Change the folder?';

  @override
  String get autoBackupChangeFolderBody =>
      'The backups in the current folder stay there. The app saves a full backup to the new folder.';

  @override
  String get autoBackupChooseFolder => 'Choose a folder';

  @override
  String get autoBackupCheckPassword => 'Check the password';

  @override
  String get autoBackupCheckRight => 'The password is right';

  @override
  String get autoBackupCheckWrong => 'This is not the backup password';

  @override
  String get autoBackupChangePassword => 'Change the password';

  @override
  String get autoBackupChangePasswordNote =>
      'The new password is for the backups made from now on. Those already in the folder still open with the old password.';

  @override
  String get autoBackupPasswordChanged => 'Password changed';

  @override
  String get autoBackupOffTitle => 'Turn off automatic backup?';

  @override
  String get autoBackupOffBody =>
      'The saved backups stay in the folder. To turn it on again, you set a password and choose a folder once more.';

  @override
  String get autoBackupOffConfirm => 'Turn off';

  @override
  String get autoBackupFolderHeading => 'Choose where the backups go';

  @override
  String get autoBackupFolderHintOwn =>
      'Create or choose a folder of its own, for example Documents/SmartWarranty.';

  @override
  String get autoBackupFolderHintSafe =>
      'To stay safe if the phone is lost, choose a folder on a memory card, or one that another app syncs to the cloud.';

  @override
  String get backupBannerBodyOnDevice =>
      'Automatic backups are saved on this phone. Save one more backup somewhere else.';

  @override
  String get autoBackupNoticeBody =>
      'No new backups are being saved until you take a look.';

  @override
  String get autoBackupInvite => 'Turn on automatic backup';

  @override
  String get diagnosticsAutoBackupError => 'Automatic backup error';

  @override
  String get ownershipTitle => 'Cost of ownership';

  @override
  String get ownershipLocked => 'See what your things really cost with Premium';

  @override
  String get ownershipOpen => 'See details';

  @override
  String get ownershipSpent => 'Total spent';

  @override
  String get ownershipPurchase => 'Purchase';

  @override
  String ownershipPerYear(String amount) {
    return '$amount per year';
  }

  @override
  String get ownershipByYear => 'Spending by year';

  @override
  String get ownershipByCategory => 'Spending by category';

  @override
  String get ownershipNoDate => 'No date';

  @override
  String ownershipCovered(String percent) {
    return '$percent of the purchase value is still under warranty';
  }

  @override
  String get ownershipItems => 'Items by cost per year';

  @override
  String get ownershipEstimate => 'Estimated current value';

  @override
  String get ownershipEstimateNote =>
      'An estimate that lowers each price evenly over the lifetime of its category. It is not a valuation.';

  @override
  String ownershipUndated(String items) {
    return '$items without a purchase date not estimated';
  }

  @override
  String get ownershipLifetimes => 'Item lifetimes';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'Repairs have cost $percent of the purchase price. Compare with the price of a new one.';
  }

  @override
  String get benefitOwnership =>
      'Cost of ownership: repairs, maintenance and value';
}
