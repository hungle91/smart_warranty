import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_ms.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_th.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('ms'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('th'),
    Locale('tr'),
    Locale('vi'),
    Locale('zh'),
    Locale('zh', 'TW'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Warranty'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get homeEmpty;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @categoriesAndRooms.
  ///
  /// In en, this message translates to:
  /// **'Categories & rooms'**
  String get categoriesAndRooms;

  /// No description provided for @categoriesTab.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTab;

  /// No description provided for @roomsTab.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get roomsTab;

  /// No description provided for @unnamedItem.
  ///
  /// In en, this message translates to:
  /// **'Unnamed'**
  String get unnamedItem;

  /// No description provided for @uncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get uncategorized;

  /// No description provided for @createNew.
  ///
  /// In en, this message translates to:
  /// **'Create new'**
  String get createNew;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noResults;

  /// No description provided for @actionRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get actionRename;

  /// No description provided for @actionHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get actionHide;

  /// No description provided for @actionUnhide.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get actionUnhide;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @hiddenBadge.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hiddenBadge;

  /// No description provided for @newCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategoryTitle;

  /// No description provided for @newRoomTitle.
  ///
  /// In en, this message translates to:
  /// **'New room'**
  String get newRoomTitle;

  /// No description provided for @renameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameTitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @errNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get errNameRequired;

  /// No description provided for @errNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be 40 characters or fewer'**
  String get errNameTooLong;

  /// No description provided for @errNameDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This name is already used'**
  String get errNameDuplicate;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errGeneric;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteTitle(String name);

  /// No description provided for @deleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items are affected.} =1{1 item will move to Uncategorized.} other{{count} items will move to Uncategorized.}}'**
  String deleteConfirmBody(int count);

  /// No description provided for @catTelevision.
  ///
  /// In en, this message translates to:
  /// **'TV'**
  String get catTelevision;

  /// No description provided for @catMobile.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get catMobile;

  /// No description provided for @catLaptop.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get catLaptop;

  /// No description provided for @catAirConditioner.
  ///
  /// In en, this message translates to:
  /// **'Air conditioner'**
  String get catAirConditioner;

  /// No description provided for @catWashingMachine.
  ///
  /// In en, this message translates to:
  /// **'Washing machine'**
  String get catWashingMachine;

  /// No description provided for @catRefrigerator.
  ///
  /// In en, this message translates to:
  /// **'Refrigerator'**
  String get catRefrigerator;

  /// No description provided for @catWaterPurifier.
  ///
  /// In en, this message translates to:
  /// **'Water purifier'**
  String get catWaterPurifier;

  /// No description provided for @catVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get catVehicle;

  /// No description provided for @catElectrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical / inverter'**
  String get catElectrical;

  /// No description provided for @catFurniture.
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get catFurniture;

  /// No description provided for @catTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get catTools;

  /// No description provided for @catJewelry.
  ///
  /// In en, this message translates to:
  /// **'Jewelry'**
  String get catJewelry;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @roomLiving.
  ///
  /// In en, this message translates to:
  /// **'Living room'**
  String get roomLiving;

  /// No description provided for @roomBedroom.
  ///
  /// In en, this message translates to:
  /// **'Bedroom'**
  String get roomBedroom;

  /// No description provided for @roomKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get roomKitchen;

  /// No description provided for @roomBathroom.
  ///
  /// In en, this message translates to:
  /// **'Bathroom'**
  String get roomBathroom;

  /// No description provided for @roomOffice.
  ///
  /// In en, this message translates to:
  /// **'Home office'**
  String get roomOffice;

  /// No description provided for @roomGarage.
  ///
  /// In en, this message translates to:
  /// **'Garage'**
  String get roomGarage;

  /// No description provided for @roomBalcony.
  ///
  /// In en, this message translates to:
  /// **'Balcony'**
  String get roomBalcony;

  /// No description provided for @itemFormNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get itemFormNewTitle;

  /// No description provided for @itemFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get itemFormEditTitle;

  /// No description provided for @closeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeTooltip;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get fieldName;

  /// No description provided for @requiredMark.
  ///
  /// In en, this message translates to:
  /// **'required'**
  String get requiredMark;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get fieldRoom;

  /// No description provided for @sectionPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get sectionPurchase;

  /// No description provided for @fieldPurchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Purchase date'**
  String get fieldPurchaseDate;

  /// No description provided for @fieldPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get fieldPrice;

  /// No description provided for @fieldCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get fieldCurrency;

  /// No description provided for @fieldRetailer.
  ///
  /// In en, this message translates to:
  /// **'Retailer'**
  String get fieldRetailer;

  /// No description provided for @sectionWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get sectionWarranty;

  /// No description provided for @modeMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get modeMonths;

  /// No description provided for @modeUntil.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get modeUntil;

  /// No description provided for @fieldMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get fieldMonths;

  /// No description provided for @monthsSuffix.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get monthsSuffix;

  /// No description provided for @fieldExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Warranty expires on'**
  String get fieldExpiryDate;

  /// No description provided for @warrantyExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires: {date}'**
  String warrantyExpires(String date);

  /// No description provided for @sectionProduct.
  ///
  /// In en, this message translates to:
  /// **'Product details'**
  String get sectionProduct;

  /// No description provided for @fieldBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get fieldBrand;

  /// No description provided for @fieldModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get fieldModel;

  /// No description provided for @fieldSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get fieldSerial;

  /// No description provided for @fieldBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get fieldBarcode;

  /// No description provided for @fieldInvoiceNo.
  ///
  /// In en, this message translates to:
  /// **'Invoice number'**
  String get fieldInvoiceNo;

  /// No description provided for @fieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get fieldNotes;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @errItemNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be 160 characters or fewer'**
  String get errItemNameTooLong;

  /// No description provided for @errPurchaseInFuture.
  ///
  /// In en, this message translates to:
  /// **'Purchase date can\'t be in the future'**
  String get errPurchaseInFuture;

  /// No description provided for @errNeedPurchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Purchase date is needed to calculate expiry'**
  String get errNeedPurchaseDate;

  /// No description provided for @errEndBeforePurchase.
  ///
  /// In en, this message translates to:
  /// **'Expiry can\'t be before the purchase date'**
  String get errEndBeforePurchase;

  /// No description provided for @errPriceNegative.
  ///
  /// In en, this message translates to:
  /// **'Price can\'t be negative'**
  String get errPriceNegative;

  /// No description provided for @errPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get errPriceInvalid;

  /// No description provided for @errMonthsRange.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 to 600 months'**
  String get errMonthsRange;

  /// No description provided for @errFieldTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long (max {max} characters)'**
  String errFieldTooLong(int max);

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardTitle;

  /// No description provided for @discardKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get discardKeepEditing;

  /// No description provided for @discardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardConfirm;

  /// No description provided for @draftFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'You have an unsaved draft'**
  String get draftFoundTitle;

  /// No description provided for @draftRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get draftRestore;

  /// No description provided for @saveErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get saveErrNotFound;

  /// No description provided for @saveErrStale.
  ///
  /// In en, this message translates to:
  /// **'This item was changed elsewhere. Go back and open it again.'**
  String get saveErrStale;

  /// No description provided for @saveErrCrypto.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t protect or read the encrypted data.'**
  String get saveErrCrypto;

  /// No description provided for @saveErrStorage.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage space.'**
  String get saveErrStorage;

  /// No description provided for @loadErrCrypto.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read the encrypted data. Restore from a backup.'**
  String get loadErrCrypto;

  /// No description provided for @loadErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'Item not found.'**
  String get loadErrNotFound;

  /// No description provided for @navReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get navReminders;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @emptyHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with your most expensive item'**
  String get emptyHomeTitle;

  /// No description provided for @emptyHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first item and Smart Warranty will track its warranty and remind you before it expires.'**
  String get emptyHomeBody;

  /// No description provided for @emptyHomeAction.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get emptyHomeAction;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingNoon.
  ///
  /// In en, this message translates to:
  /// **'Good noon'**
  String get homeGreetingNoon;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// No description provided for @homeDate.
  ///
  /// In en, this message translates to:
  /// **'{weekday}, {date}'**
  String homeDate(String weekday, String date);

  /// No description provided for @quickAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add an item'**
  String get quickAddTitle;

  /// No description provided for @quickAddScanReceipt.
  ///
  /// In en, this message translates to:
  /// **'Scan a receipt'**
  String get quickAddScanReceipt;

  /// No description provided for @quickAddScanReceiptHint.
  ///
  /// In en, this message translates to:
  /// **'Fills in name, date and price'**
  String get quickAddScanReceiptHint;

  /// No description provided for @quickAddManual.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get quickAddManual;

  /// No description provided for @quickAddOcrLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 free scan left this month} other{{count} free scans left this month}}'**
  String quickAddOcrLeft(int count);

  /// No description provided for @quickAddOcrNone.
  ///
  /// In en, this message translates to:
  /// **'No free scans left this month'**
  String get quickAddOcrNone;

  /// No description provided for @quickAddOcrBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String quickAddOcrBadge(int count);

  /// No description provided for @quickAddManualHint.
  ///
  /// In en, this message translates to:
  /// **'Just type a name'**
  String get quickAddManualHint;

  /// No description provided for @quickAddPickPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get quickAddPickPhoto;

  /// No description provided for @quickAddPickPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get quickAddPickPdf;

  /// No description provided for @quickAddPickNoOcr.
  ///
  /// In en, this message translates to:
  /// **'File will be attached, not read automatically'**
  String get quickAddPickNoOcr;

  /// No description provided for @receiptTip.
  ///
  /// In en, this message translates to:
  /// **'Place the receipt on a dark surface in good light'**
  String get receiptTip;

  /// No description provided for @cameraPrimerBody.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access to photograph the receipt? The photo stays on your device.'**
  String get cameraPrimerBody;

  /// No description provided for @cameraDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Camera access was not granted. You can still choose an existing photo.'**
  String get cameraDeniedBody;

  /// No description provided for @cameraBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Camera access is turned off. Turn it on in system Settings, or choose an existing photo.'**
  String get cameraBlockedBody;

  /// No description provided for @cameraAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get cameraAllow;

  /// No description provided for @cameraChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get cameraChoosePhoto;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @fabAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get fabAddItem;

  /// No description provided for @itemDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted {name}'**
  String itemDeleted(String name);

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get actionRestore;

  /// No description provided for @recentlyDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently deleted'**
  String get recentlyDeletedTitle;

  /// No description provided for @recentlyDeletedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing deleted'**
  String get recentlyDeletedEmpty;

  /// No description provided for @recentlyDeletedNote.
  ///
  /// In en, this message translates to:
  /// **'Deleted items are kept for 30 days so you can restore them.'**
  String get recentlyDeletedNote;

  /// No description provided for @deletedMeta.
  ///
  /// In en, this message translates to:
  /// **'Deleted {date} · {count, plural, =1{1 day left} other{{count} days left}}'**
  String deletedMeta(String date, int count);

  /// No description provided for @itemRestored.
  ///
  /// In en, this message translates to:
  /// **'{name} restored'**
  String itemRestored(String name);

  /// No description provided for @restoreItemSemantics.
  ///
  /// In en, this message translates to:
  /// **'Restore {name}'**
  String restoreItemSemantics(String name);

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @menuActionsFor.
  ///
  /// In en, this message translates to:
  /// **'Actions for {name}'**
  String menuActionsFor(String name);

  /// Short label under the more-actions icon in Comfort View. Must be a word that menuActionsFor contains, so the spoken name includes the visible text.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get menuActions;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'In warranty'**
  String get statusActive;

  /// No description provided for @statusExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get statusExpiringSoon;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @statusNone.
  ///
  /// In en, this message translates to:
  /// **'No warranty info'**
  String get statusNone;

  /// No description provided for @remainingLastDay.
  ///
  /// In en, this message translates to:
  /// **'Last day of warranty today'**
  String get remainingLastDay;

  /// No description provided for @expiredYesterday.
  ///
  /// In en, this message translates to:
  /// **'Expired yesterday'**
  String get expiredYesterday;

  /// No description provided for @warrantyNoInfo.
  ///
  /// In en, this message translates to:
  /// **'No warranty information yet'**
  String get warrantyNoInfo;

  /// No description provided for @unitDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String unitDays(int count);

  /// No description provided for @unitMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String unitMonths(int count);

  /// No description provided for @unitYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String unitYears(int count);

  /// No description provided for @remainingLeft.
  ///
  /// In en, this message translates to:
  /// **'{text} left'**
  String remainingLeft(String text);

  /// No description provided for @expiredAgo.
  ///
  /// In en, this message translates to:
  /// **'Expired {text} ago'**
  String expiredAgo(String text);

  /// No description provided for @attachStripLabel.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachStripLabel;

  /// No description provided for @attachAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get attachAddPhoto;

  /// No description provided for @attachAddReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get attachAddReceipt;

  /// No description provided for @attachSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a file'**
  String get attachSheetTitle;

  /// No description provided for @attachKindHeading.
  ///
  /// In en, this message translates to:
  /// **'File type'**
  String get attachKindHeading;

  /// No description provided for @kindPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get kindPhoto;

  /// No description provided for @kindReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get kindReceipt;

  /// No description provided for @kindWarrantyCard.
  ///
  /// In en, this message translates to:
  /// **'Warranty card'**
  String get kindWarrantyCard;

  /// No description provided for @kindManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get kindManual;

  /// No description provided for @kindServiceBill.
  ///
  /// In en, this message translates to:
  /// **'Service bill'**
  String get kindServiceBill;

  /// No description provided for @kindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get kindOther;

  /// No description provided for @attachSourceCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get attachSourceCamera;

  /// No description provided for @attachSourceGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get attachSourceGallery;

  /// No description provided for @attachSourcePdf.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF'**
  String get attachSourcePdf;

  /// No description provided for @attachRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get attachRemove;

  /// No description provided for @attachProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing file'**
  String get attachProcessing;

  /// No description provided for @actionProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get actionProcessing;

  /// No description provided for @attachErrStorageFull.
  ///
  /// In en, this message translates to:
  /// **'Storage is full. Free up some space and try again.'**
  String get attachErrStorageFull;

  /// No description provided for @attachErrTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large (25 MB maximum).'**
  String get attachErrTooLarge;

  /// No description provided for @attachErrUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Only JPEG, PNG, WebP and PDF files are supported.'**
  String get attachErrUnsupported;

  /// No description provided for @attachErrCorrupt.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read.'**
  String get attachErrCorrupt;

  /// No description provided for @attachErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'File not found.'**
  String get attachErrNotFound;

  /// No description provided for @attachPartialFail.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Item saved, but 1 file could not be attached.} other{Item saved, but {count} files could not be attached.}}'**
  String attachPartialFail(int count);

  /// No description provided for @actionDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get actionDuplicate;

  /// No description provided for @actionShareInfo.
  ///
  /// In en, this message translates to:
  /// **'Share info'**
  String get actionShareInfo;

  /// No description provided for @savedNamed.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}'**
  String savedNamed(String name);

  /// No description provided for @itemDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Item duplicated'**
  String get itemDuplicated;

  /// No description provided for @openInvoice.
  ///
  /// In en, this message translates to:
  /// **'Open receipt'**
  String get openInvoice;

  /// No description provided for @addWarrantyInfo.
  ///
  /// In en, this message translates to:
  /// **'Add warranty'**
  String get addWarrantyInfo;

  /// No description provided for @detailSectionProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get detailSectionProduct;

  /// No description provided for @serialShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get serialShow;

  /// No description provided for @serialHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get serialHide;

  /// No description provided for @serialCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get serialCopy;

  /// No description provided for @serialCopied.
  ///
  /// In en, this message translates to:
  /// **'Serial number copied'**
  String get serialCopied;

  /// No description provided for @itemCopyName.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String itemCopyName(String name);

  /// No description provided for @attachGridTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos & documents ({count})'**
  String attachGridTitle(int count);

  /// No description provided for @viewerActionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get viewerActionShare;

  /// No description provided for @viewerActionChangeKind.
  ///
  /// In en, this message translates to:
  /// **'Change type'**
  String get viewerActionChangeKind;

  /// No description provided for @viewerChangeKindTitle.
  ///
  /// In en, this message translates to:
  /// **'Change file type'**
  String get viewerChangeKindTitle;

  /// No description provided for @viewerEncryptedNote.
  ///
  /// In en, this message translates to:
  /// **'Files are encrypted on this device. When you share, a decrypted copy is sent.'**
  String get viewerEncryptedNote;

  /// No description provided for @viewerCounter.
  ///
  /// In en, this message translates to:
  /// **'{index}/{total} · {name}'**
  String viewerCounter(int index, int total, String name);

  /// No description provided for @viewerPdfPageOpen.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String viewerPdfPageOpen(int page);

  /// No description provided for @viewerPdfPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page}/{total}'**
  String viewerPdfPageOf(int page, int total);

  /// No description provided for @viewerPdfPageSemantics.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String viewerPdfPageSemantics(int page, int total);

  /// No description provided for @viewerPdfTruncated.
  ///
  /// In en, this message translates to:
  /// **'Showing the first {count} pages only'**
  String viewerPdfTruncated(int count);

  /// No description provided for @viewerPageSemantics.
  ///
  /// In en, this message translates to:
  /// **'{kind}, {name}, file {index} of {total}'**
  String viewerPageSemantics(String kind, String name, int index, int total);

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search items, brand, serial…'**
  String get homeSearchHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @sortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortLabel;

  /// No description provided for @sortExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiring first'**
  String get sortExpiry;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortPurchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Purchase date'**
  String get sortPurchaseDate;

  /// No description provided for @sortPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get sortPrice;

  /// No description provided for @noMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get noMatchesTitle;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @settingsExpiringTitle.
  ///
  /// In en, this message translates to:
  /// **'Threshold for \"Expiring soon\"'**
  String get settingsExpiringTitle;

  /// No description provided for @settingsExpiringHint.
  ///
  /// In en, this message translates to:
  /// **'Items whose warranty ends within this many days count as expiring soon.'**
  String get settingsExpiringHint;

  /// No description provided for @attentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get attentionTitle;

  /// No description provided for @overviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All your warranties in one place'**
  String get overviewSubtitle;

  /// No description provided for @ringCaption.
  ///
  /// In en, this message translates to:
  /// **'in warranty'**
  String get ringCaption;

  /// No description provided for @overviewRingSemantics.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of dated items in warranty, {inWarranty} of {tracked}: {active} with plenty of time left, {soon} expiring soon, {expired} expired'**
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  );

  /// No description provided for @overviewScope.
  ///
  /// In en, this message translates to:
  /// **'{tracked, plural, =1{{inWarranty} of 1 dated item in warranty} other{{inWarranty} of {tracked} dated items in warranty}}'**
  String overviewScope(int inWarranty, int tracked);

  /// No description provided for @overviewLegendActive.
  ///
  /// In en, this message translates to:
  /// **'Plenty of time left'**
  String get overviewLegendActive;

  /// No description provided for @overviewRowSemantics.
  ///
  /// In en, this message translates to:
  /// **'{status}: {count}, tap to filter'**
  String overviewRowSemantics(String status, int count);

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

  /// No description provided for @tileItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String tileItems(int count);

  /// No description provided for @reportsTotalTitle.
  ///
  /// In en, this message translates to:
  /// **'Total value of purchased items'**
  String get reportsTotalTitle;

  /// No description provided for @reportsAddPrice.
  ///
  /// In en, this message translates to:
  /// **'Add a purchase price to see total value'**
  String get reportsAddPrice;

  /// No description provided for @reportsActive.
  ///
  /// In en, this message translates to:
  /// **'{count} under warranty'**
  String reportsActive(int count);

  /// No description provided for @reportsTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranties ending in the next 12 months'**
  String get reportsTimelineTitle;

  /// No description provided for @reportsTimelinePeak.
  ///
  /// In en, this message translates to:
  /// **'Peak: {month}, {count, plural, =1{1 item} other{{count} items}}'**
  String reportsTimelinePeak(String month, int count);

  /// No description provided for @reportsTimelineNone.
  ///
  /// In en, this message translates to:
  /// **'No warranties end in the next 12 months'**
  String get reportsTimelineNone;

  /// intl DateFormat pattern for the short month under each chart bar. Keep it about 3 characters wide.
  ///
  /// In en, this message translates to:
  /// **'MMM'**
  String get reportsMonthAxisPattern;

  /// No description provided for @reportsChartSemantics.
  ///
  /// In en, this message translates to:
  /// **'Bar chart of warranty expiries over the next 12 months. The table below lists every month.'**
  String get reportsChartSemantics;

  /// No description provided for @reportsTableToggle.
  ///
  /// In en, this message translates to:
  /// **'View as table'**
  String get reportsTableToggle;

  /// No description provided for @reportsTableMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get reportsTableMonth;

  /// No description provided for @reportsTableCount.
  ///
  /// In en, this message translates to:
  /// **'Items expiring'**
  String get reportsTableCount;

  /// No description provided for @reportsMonthItems.
  ///
  /// In en, this message translates to:
  /// **'{month}: {count} items'**
  String reportsMonthItems(String month, int count);

  /// No description provided for @reportsBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'By room'**
  String get reportsBreakdownTitle;

  /// No description provided for @benefitBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Value breakdown by room and category'**
  String get benefitBreakdown;

  /// No description provided for @reportsBreakdownByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get reportsBreakdownByCategory;

  /// No description provided for @reportsNoRoom.
  ///
  /// In en, this message translates to:
  /// **'No room'**
  String get reportsNoRoom;

  /// No description provided for @reportsBreakdownRest.
  ///
  /// In en, this message translates to:
  /// **'Other ({count})'**
  String reportsBreakdownRest(int count);

  /// items is tileItems, e.g. "3 items".
  ///
  /// In en, this message translates to:
  /// **'{items} in other currencies not included'**
  String reportsBreakdownOtherCurrency(String items);

  /// No description provided for @reportsBreakdownLocked.
  ///
  /// In en, this message translates to:
  /// **'See what each room is worth with Premium'**
  String get reportsBreakdownLocked;

  /// TalkBack label of one bar. amount is the full price, items is tileItems.
  ///
  /// In en, this message translates to:
  /// **'{name}: {amount}, {items}'**
  String reportsBreakdownRow(String name, String amount, String items);

  /// No description provided for @reportsExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export insurance PDF report'**
  String get reportsExportPdf;

  /// No description provided for @reportPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranty report for insurance'**
  String get reportPdfTitle;

  /// No description provided for @reportPdfGenerated.
  ///
  /// In en, this message translates to:
  /// **'Generated on {date}'**
  String reportPdfGenerated(String date);

  /// No description provided for @reportPdfOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner: {name}'**
  String reportPdfOwner(String name);

  /// No description provided for @reportPdfSummaryItems.
  ///
  /// In en, this message translates to:
  /// **'Items: {count}'**
  String reportPdfSummaryItems(String count);

  /// No description provided for @reportPdfSummaryActive.
  ///
  /// In en, this message translates to:
  /// **'Under warranty: {count}'**
  String reportPdfSummaryActive(String count);

  /// No description provided for @reportPdfSummaryValue.
  ///
  /// In en, this message translates to:
  /// **'Total value: {amount}'**
  String reportPdfSummaryValue(String amount);

  /// No description provided for @reportPdfColumnItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get reportPdfColumnItem;

  /// No description provided for @reportPdfColumnBrandModel.
  ///
  /// In en, this message translates to:
  /// **'Brand / model'**
  String get reportPdfColumnBrandModel;

  /// No description provided for @reportPdfColumnSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial'**
  String get reportPdfColumnSerial;

  /// No description provided for @reportPdfColumnPurchased.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get reportPdfColumnPurchased;

  /// No description provided for @reportPdfColumnPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get reportPdfColumnPrice;

  /// No description provided for @reportPdfColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get reportPdfColumnStatus;

  /// No description provided for @reportPdfAppendix.
  ///
  /// In en, this message translates to:
  /// **'Appendix: receipts'**
  String get reportPdfAppendix;

  /// No description provided for @reportPdfReceiptOf.
  ///
  /// In en, this message translates to:
  /// **'Receipt: {name}'**
  String reportPdfReceiptOf(String name);

  /// No description provided for @reportPdfSkippedImages.
  ///
  /// In en, this message translates to:
  /// **'{count} images could not be included in this report'**
  String reportPdfSkippedImages(String count);

  /// No description provided for @reportPdfFooter.
  ///
  /// In en, this message translates to:
  /// **'Prices as recorded by the owner'**
  String get reportPdfFooter;

  /// No description provided for @reportPdfPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} / {total}'**
  String reportPdfPage(String page, String total);

  /// No description provided for @reportExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Insurance PDF report'**
  String get reportExportTitle;

  /// No description provided for @reportScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'What to include'**
  String get reportScopeTitle;

  /// No description provided for @reportScopeStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get reportScopeStatus;

  /// No description provided for @reportScopePick.
  ///
  /// In en, this message translates to:
  /// **'Choose…'**
  String get reportScopePick;

  /// No description provided for @reportOptPhotos.
  ///
  /// In en, this message translates to:
  /// **'Include item photos'**
  String get reportOptPhotos;

  /// No description provided for @reportOptReceipts.
  ///
  /// In en, this message translates to:
  /// **'Include receipts in the appendix'**
  String get reportOptReceipts;

  /// No description provided for @reportOptMask.
  ///
  /// In en, this message translates to:
  /// **'Hide serial numbers'**
  String get reportOptMask;

  /// No description provided for @reportOptMaskHint.
  ///
  /// In en, this message translates to:
  /// **'Only the last 4 characters are shown'**
  String get reportOptMaskHint;

  /// No description provided for @reportOptOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner name (optional)'**
  String get reportOptOwner;

  /// No description provided for @reportPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview of page 1'**
  String get reportPreviewTitle;

  /// No description provided for @reportPreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items in this scope'**
  String get reportPreviewEmpty;

  /// No description provided for @reportPreviewFailed.
  ///
  /// In en, this message translates to:
  /// **'The preview could not be shown'**
  String get reportPreviewFailed;

  /// No description provided for @reportExportAction.
  ///
  /// In en, this message translates to:
  /// **'Export & share'**
  String get reportExportAction;

  /// No description provided for @reportGenerating.
  ///
  /// In en, this message translates to:
  /// **'Creating PDF… {done}/{total} items'**
  String reportGenerating(int done, int total);

  /// No description provided for @reportFontJapanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get reportFontJapanese;

  /// No description provided for @reportFontKorean.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get reportFontKorean;

  /// No description provided for @reportFontChineseSimplified.
  ///
  /// In en, this message translates to:
  /// **'Simplified Chinese'**
  String get reportFontChineseSimplified;

  /// No description provided for @reportFontChineseTraditional.
  ///
  /// In en, this message translates to:
  /// **'Traditional Chinese'**
  String get reportFontChineseTraditional;

  /// No description provided for @reportFontNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Download a font?'**
  String get reportFontNeededTitle;

  /// No description provided for @reportFontNeededBody.
  ///
  /// In en, this message translates to:
  /// **'This report needs the {fonts} font ({size}) to show its text. It is downloaded once and kept on this device.'**
  String reportFontNeededBody(String fonts, String size);

  /// No description provided for @reportFontDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get reportFontDownload;

  /// No description provided for @reportFontDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading font… {percent}%'**
  String reportFontDownloading(int percent);

  /// No description provided for @reportFontFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Font not downloaded'**
  String get reportFontFailedTitle;

  /// No description provided for @reportFontFailedBody.
  ///
  /// In en, this message translates to:
  /// **'You can export now, but some characters may show as boxes.'**
  String get reportFontFailedBody;

  /// No description provided for @reportFontExportAnyway.
  ///
  /// In en, this message translates to:
  /// **'Export anyway'**
  String get reportFontExportAnyway;

  /// No description provided for @reportFontPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'The {fonts} font ({size}) will be downloaded when you export.'**
  String reportFontPreviewNote(String fonts, String size);

  /// No description provided for @reportSkippedSnack.
  ///
  /// In en, this message translates to:
  /// **'{count} images could not be included in the report'**
  String reportSkippedSnack(int count);

  /// No description provided for @reportExportFailed.
  ///
  /// In en, this message translates to:
  /// **'The PDF could not be created'**
  String get reportExportFailed;

  /// No description provided for @notifChannelWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty reminders'**
  String get notifChannelWarranty;

  /// No description provided for @notifChannelMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get notifChannelMaintenance;

  /// No description provided for @notifChannelCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom reminders'**
  String get notifChannelCustom;

  /// No description provided for @notifTitleLastDay.
  ///
  /// In en, this message translates to:
  /// **'Last day of warranty today'**
  String get notifTitleLastDay;

  /// No description provided for @notifTitleDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day of warranty left} other{{days} days of warranty left}}'**
  String notifTitleDaysLeft(int days);

  /// No description provided for @notifTitleSoon.
  ///
  /// In en, this message translates to:
  /// **'Warranty ending soon'**
  String get notifTitleSoon;

  /// No description provided for @notifBodyLastDay.
  ///
  /// In en, this message translates to:
  /// **'{item}: check it today'**
  String notifBodyLastDay(String item);

  /// No description provided for @notifBodyCheck.
  ///
  /// In en, this message translates to:
  /// **'{item}: check it and claim the warranty if needed'**
  String notifBodyCheck(String item);

  /// No description provided for @notifBodySoon.
  ///
  /// In en, this message translates to:
  /// **'{item}: warranty ends on {date} ({days} days left). Check it before then?'**
  String notifBodySoon(String item, String date, int days);

  /// No description provided for @notifGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} warranties ending soon'**
  String notifGroupTitle(int count);

  /// No description provided for @notifGroupLineToday.
  ///
  /// In en, this message translates to:
  /// **'{item}: today'**
  String notifGroupLineToday(String item);

  /// No description provided for @notifGroupLineDays.
  ///
  /// In en, this message translates to:
  /// **'{item}: {days} days left'**
  String notifGroupLineDays(String item, int days);

  /// No description provided for @notifHiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Warranty'**
  String get notifHiddenTitle;

  /// No description provided for @notifHiddenBody.
  ///
  /// In en, this message translates to:
  /// **'A warranty is ending soon. Open the app to view.'**
  String get notifHiddenBody;

  /// No description provided for @notifGroupHiddenBody.
  ///
  /// In en, this message translates to:
  /// **'Open the app to view.'**
  String get notifGroupHiddenBody;

  /// No description provided for @notifActionView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get notifActionView;

  /// No description provided for @notifActionSnoozeSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Snooze 7 days'**
  String get notifActionSnoozeSevenDays;

  /// No description provided for @notifActionSnoozeToLastDay.
  ///
  /// In en, this message translates to:
  /// **'Snooze to last day'**
  String get notifActionSnoozeToLastDay;

  /// No description provided for @notifActionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get notifActionDone;

  /// No description provided for @notifActionMute.
  ///
  /// In en, this message translates to:
  /// **'Stop reminding'**
  String get notifActionMute;

  /// No description provided for @remSegUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming ({count})'**
  String remSegUpcoming(int count);

  /// No description provided for @remSegOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue ({count})'**
  String remSegOverdue(int count);

  /// No description provided for @remSegDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get remSegDone;

  /// No description provided for @remGroupToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get remGroupToday;

  /// No description provided for @remGroupThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get remGroupThisWeek;

  /// No description provided for @remGroupThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get remGroupThisMonth;

  /// No description provided for @remGroupLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get remGroupLater;

  /// No description provided for @remNextDates.
  ///
  /// In en, this message translates to:
  /// **'Later reminders: {dates}'**
  String remNextDates(String dates);

  /// No description provided for @remExpiresOn.
  ///
  /// In en, this message translates to:
  /// **'End date: {date}'**
  String remExpiresOn(String date);

  /// No description provided for @remNextAt.
  ///
  /// In en, this message translates to:
  /// **'Next reminder: {date}, {time}'**
  String remNextAt(String date, String time);

  /// No description provided for @remLastAt.
  ///
  /// In en, this message translates to:
  /// **'Reminded: {date}, {time}'**
  String remLastAt(String date, String time);

  /// No description provided for @remDoneMilestoneSnack.
  ///
  /// In en, this message translates to:
  /// **'Marked as done ({milestone})'**
  String remDoneMilestoneSnack(String milestone);

  /// No description provided for @remActionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get remActionDone;

  /// No description provided for @remDoneSnack.
  ///
  /// In en, this message translates to:
  /// **'Marked as done'**
  String get remDoneSnack;

  /// No description provided for @remSnoozedSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Snoozed for 7 days'**
  String get remSnoozedSevenDays;

  /// No description provided for @remSnoozedToLastDay.
  ///
  /// In en, this message translates to:
  /// **'Snoozed to the last day'**
  String get remSnoozedToLastDay;

  /// No description provided for @remEmptyUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming reminders'**
  String get remEmptyUpcoming;

  /// No description provided for @remEmptyUpcomingBody.
  ///
  /// In en, this message translates to:
  /// **'Warranty and custom reminders appear here.'**
  String get remEmptyUpcomingBody;

  /// No description provided for @remEmptyOverdue.
  ///
  /// In en, this message translates to:
  /// **'No overdue reminders'**
  String get remEmptyOverdue;

  /// No description provided for @remEmptyOverdueBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders past their date that are not done appear here.'**
  String get remEmptyOverdueBody;

  /// No description provided for @remEmptyDone.
  ///
  /// In en, this message translates to:
  /// **'No completed reminders'**
  String get remEmptyDone;

  /// No description provided for @remEmptyDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders you mark as done appear here.'**
  String get remEmptyDoneBody;

  /// No description provided for @remBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 reminder needs attention} other{{count} reminders need attention}}'**
  String remBadgeLabel(int count);

  /// No description provided for @setRemSection.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get setRemSection;

  /// No description provided for @setRemEnabled.
  ///
  /// In en, this message translates to:
  /// **'Warranty reminders'**
  String get setRemEnabled;

  /// No description provided for @setRemOffsets.
  ///
  /// In en, this message translates to:
  /// **'Default reminder days'**
  String get setRemOffsets;

  /// No description provided for @setRemTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get setRemTime;

  /// No description provided for @remOffsetsValue.
  ///
  /// In en, this message translates to:
  /// **'{days} days before'**
  String remOffsetsValue(String days);

  /// No description provided for @remOffsetsSheetHint.
  ///
  /// In en, this message translates to:
  /// **'Choose when to be reminded before the warranty ends.'**
  String get remOffsetsSheetHint;

  /// No description provided for @remOffsetOnDay.
  ///
  /// In en, this message translates to:
  /// **'On the last day'**
  String get remOffsetOnDay;

  /// No description provided for @remOffsetsUseDefault.
  ///
  /// In en, this message translates to:
  /// **'Use default'**
  String get remOffsetsUseDefault;

  /// No description provided for @remOffsetsNeedOne.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one'**
  String get remOffsetsNeedOne;

  /// No description provided for @formRemSection.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get formRemSection;

  /// No description provided for @formRemSwitch.
  ///
  /// In en, this message translates to:
  /// **'Remind me about this warranty'**
  String get formRemSwitch;

  /// No description provided for @formRemOffsets.
  ///
  /// In en, this message translates to:
  /// **'Remind before: {value} days'**
  String formRemOffsets(String value);

  /// No description provided for @detailRemRow.
  ///
  /// In en, this message translates to:
  /// **'Reminders ({count} upcoming)'**
  String detailRemRow(int count);

  /// No description provided for @detailRemOff.
  ///
  /// In en, this message translates to:
  /// **'Warranty reminders: off'**
  String get detailRemOff;

  /// No description provided for @remBannerOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get remBannerOff;

  /// No description provided for @remBannerEnable.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get remBannerEnable;

  /// No description provided for @primerTitle.
  ///
  /// In en, this message translates to:
  /// **'Get reminded in time'**
  String get primerTitle;

  /// No description provided for @primerBody.
  ///
  /// In en, this message translates to:
  /// **'Smart Warranty can notify you before a warranty ends. Reminders stay on this device.'**
  String get primerBody;

  /// No description provided for @primerBodyReminder.
  ///
  /// In en, this message translates to:
  /// **'Smart Warranty can notify you when a reminder is due. Reminders stay on this device.'**
  String get primerBodyReminder;

  /// No description provided for @primerAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get primerAllow;

  /// No description provided for @primerLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get primerLater;

  /// No description provided for @notifHiddenCustomBody.
  ///
  /// In en, this message translates to:
  /// **'You have a reminder. Open the app to view.'**
  String get notifHiddenCustomBody;

  /// No description provided for @remAdd.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get remAdd;

  /// No description provided for @remDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Reminder deleted'**
  String get remDeletedSnack;

  /// No description provided for @remRepeatsEvery.
  ///
  /// In en, this message translates to:
  /// **'Repeats every {days, plural, =1{day} other{{days} days}}'**
  String remRepeatsEvery(int days);

  /// No description provided for @remFormNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New reminder'**
  String get remFormNewTitle;

  /// No description provided for @remFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get remFormEditTitle;

  /// No description provided for @remFieldItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get remFieldItem;

  /// No description provided for @remFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get remFieldTitle;

  /// No description provided for @remFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get remFieldDate;

  /// No description provided for @remFieldTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get remFieldTime;

  /// No description provided for @remFieldRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get remFieldRepeat;

  /// No description provided for @remRepeatNone.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get remRepeatNone;

  /// No description provided for @remRepeatEveryN.
  ///
  /// In en, this message translates to:
  /// **'Every few days'**
  String get remRepeatEveryN;

  /// No description provided for @remRepeatDaysField.
  ///
  /// In en, this message translates to:
  /// **'Days between reminders'**
  String get remRepeatDaysField;

  /// No description provided for @remErrItem.
  ///
  /// In en, this message translates to:
  /// **'Choose an item'**
  String get remErrItem;

  /// No description provided for @remNoItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add an item first'**
  String get remNoItemsTitle;

  /// No description provided for @remNoItemsBody.
  ///
  /// In en, this message translates to:
  /// **'A reminder belongs to an item. Add one, then set the reminder.'**
  String get remNoItemsBody;

  /// No description provided for @remErrTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get remErrTitle;

  /// No description provided for @remErrTitleLong.
  ///
  /// In en, this message translates to:
  /// **'Use at most 80 characters'**
  String get remErrTitleLong;

  /// No description provided for @remErrDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get remErrDate;

  /// No description provided for @remErrPast.
  ///
  /// In en, this message translates to:
  /// **'Choose today or a later date'**
  String get remErrPast;

  /// No description provided for @remErrRepeat.
  ///
  /// In en, this message translates to:
  /// **'Use a number from 1 to 365'**
  String get remErrRepeat;

  /// No description provided for @scanReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review details'**
  String get scanReviewTitle;

  /// No description provided for @scanDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard scanned details?'**
  String get scanDiscardTitle;

  /// No description provided for @scanReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the receipt…'**
  String get scanReading;

  /// No description provided for @scanFoundCount.
  ///
  /// In en, this message translates to:
  /// **'Found {count} details'**
  String scanFoundCount(int count);

  /// No description provided for @scanFromReceipt.
  ///
  /// In en, this message translates to:
  /// **'From receipt'**
  String get scanFromReceipt;

  /// No description provided for @scanTapToEnter.
  ///
  /// In en, this message translates to:
  /// **'—  (tap to enter)'**
  String get scanTapToEnter;

  /// No description provided for @scanReceiptSays.
  ///
  /// In en, this message translates to:
  /// **'Receipt says: {value}'**
  String scanReceiptSays(String value);

  /// No description provided for @scanUseValue.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get scanUseValue;

  /// No description provided for @scanWarrantyLastTime.
  ///
  /// In en, this message translates to:
  /// **'Last time you entered {duration} for {name}'**
  String scanWarrantyLastTime(String duration, String name);

  /// No description provided for @scanNothingRead.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read any text on the receipt. You can still enter it by hand – the photo is attached.'**
  String get scanNothingRead;

  /// No description provided for @scanRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get scanRetake;

  /// No description provided for @scanMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get scanMoreDetails;

  /// No description provided for @scanZoomReceipt.
  ///
  /// In en, this message translates to:
  /// **'Zoom the receipt photo'**
  String get scanZoomReceipt;

  /// No description provided for @quickAddScanCode.
  ///
  /// In en, this message translates to:
  /// **'Scan a code'**
  String get quickAddScanCode;

  /// No description provided for @codeScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a code'**
  String get codeScanTitle;

  /// No description provided for @codeScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a barcode or QR code'**
  String get codeScanHint;

  /// No description provided for @codeManual.
  ///
  /// In en, this message translates to:
  /// **'Enter code manually'**
  String get codeManual;

  /// No description provided for @codeManualLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get codeManualLabel;

  /// No description provided for @codeFlashTooltip.
  ///
  /// In en, this message translates to:
  /// **'Flash'**
  String get codeFlashTooltip;

  /// No description provided for @codeCameraError.
  ///
  /// In en, this message translates to:
  /// **'The camera could not start. You can still enter the code by hand.'**
  String get codeCameraError;

  /// No description provided for @codeMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'You already saved {name}'**
  String codeMatchTitle(String name);

  /// No description provided for @codeUseAsSerial.
  ///
  /// In en, this message translates to:
  /// **'Use as serial number?'**
  String get codeUseAsSerial;

  /// No description provided for @codeUseAsSerialBody.
  ///
  /// In en, this message translates to:
  /// **'The code looks like a serial number: {serial}'**
  String codeUseAsSerialBody(String serial);

  /// No description provided for @codeNotSerial.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get codeNotSerial;

  /// No description provided for @codePrimerBody.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access to scan codes? Nothing leaves your device.'**
  String get codePrimerBody;

  /// No description provided for @codeDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Camera access was not granted, so codes can\'t be scanned.'**
  String get codeDeniedBody;

  /// No description provided for @codeBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Camera access is turned off. Turn it on in system Settings to scan codes.'**
  String get codeBlockedBody;

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Warranty Premium'**
  String get paywallTitle;

  /// No description provided for @paywallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Full protection for your household belongings'**
  String get paywallSubtitle;

  /// No description provided for @benefitItems.
  ///
  /// In en, this message translates to:
  /// **'Unlimited items'**
  String get benefitItems;

  /// No description provided for @benefitPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF reports for insurance'**
  String get benefitPdf;

  /// No description provided for @benefitBackup.
  ///
  /// In en, this message translates to:
  /// **'Backups with photos and receipts'**
  String get benefitBackup;

  /// No description provided for @benefitAppLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get benefitAppLock;

  /// No description provided for @benefitOcr.
  ///
  /// In en, this message translates to:
  /// **'Unlimited receipt scanning'**
  String get benefitOcr;

  /// No description provided for @benefitAttachments.
  ///
  /// In en, this message translates to:
  /// **'Unlimited files per item'**
  String get benefitAttachments;

  /// No description provided for @benefitCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV export'**
  String get benefitCsv;

  /// No description provided for @planYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly plan'**
  String get planYearly;

  /// No description provided for @planMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly plan'**
  String get planMonthly;

  /// No description provided for @planLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get planLifetime;

  /// No description provided for @pricePerYear.
  ///
  /// In en, this message translates to:
  /// **'{price}/year'**
  String pricePerYear(String price);

  /// No description provided for @pricePerMonth.
  ///
  /// In en, this message translates to:
  /// **'{price}/month'**
  String pricePerMonth(String price);

  /// No description provided for @paywallSave.
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String paywallSave(int percent);

  /// No description provided for @paywallTrialDays.
  ///
  /// In en, this message translates to:
  /// **'{days}-day free trial'**
  String paywallTrialDays(int days);

  /// No description provided for @paywallTrialGeneric.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get paywallTrialGeneric;

  /// No description provided for @paywallCtaTrialDays.
  ///
  /// In en, this message translates to:
  /// **'Try free for {days} days'**
  String paywallCtaTrialDays(int days);

  /// No description provided for @paywallCtaTrial.
  ///
  /// In en, this message translates to:
  /// **'Try free'**
  String get paywallCtaTrial;

  /// No description provided for @paywallCtaBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get paywallCtaBuy;

  /// No description provided for @paywallTrialTermsDays.
  ///
  /// In en, this message translates to:
  /// **'After the {days}-day trial, renews automatically at {price} until you cancel. Cancel anytime on Google Play.'**
  String paywallTrialTermsDays(int days, String price);

  /// No description provided for @paywallTrialTerms.
  ///
  /// In en, this message translates to:
  /// **'After the free trial, renews automatically at {price} until you cancel. Cancel anytime on Google Play.'**
  String paywallTrialTerms(String price);

  /// No description provided for @paywallRenewTerms.
  ///
  /// In en, this message translates to:
  /// **'{price}. Renews automatically until you cancel. Cancel anytime on Google Play.'**
  String paywallRenewTerms(String price);

  /// No description provided for @paywallLifetimeTerms.
  ///
  /// In en, this message translates to:
  /// **'One-time payment, no automatic renewal.'**
  String get paywallLifetimeTerms;

  /// No description provided for @paywallClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get paywallClose;

  /// No description provided for @paywallRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get paywallRestore;

  /// No description provided for @paywallTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get paywallTerms;

  /// No description provided for @paywallPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get paywallPrivacy;

  /// No description provided for @paywallOfferingError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the plans.'**
  String get paywallOfferingError;

  /// No description provided for @paywallBuying.
  ///
  /// In en, this message translates to:
  /// **'Processing your purchase'**
  String get paywallBuying;

  /// No description provided for @paywallPending.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is pending. Premium turns on once it completes.'**
  String get paywallPending;

  /// No description provided for @paywallFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase didn\'t go through. Try again later.'**
  String get paywallFailed;

  /// No description provided for @paywallWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Premium'**
  String get paywallWelcomeTitle;

  /// No description provided for @paywallContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get paywallContinue;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Premium restored.'**
  String get restoreDone;

  /// No description provided for @restoreNone.
  ///
  /// In en, this message translates to:
  /// **'No purchase found to restore.'**
  String get restoreNone;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'The restore failed. Your data was not changed.'**
  String get restoreFailed;

  /// No description provided for @purchaseRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore purchases. Check your connection and try again.'**
  String get purchaseRestoreFailed;

  /// No description provided for @restoreBackupAction.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get restoreBackupAction;

  /// No description provided for @premiumLabel.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumLabel;

  /// No description provided for @paywallCardAction.
  ///
  /// In en, this message translates to:
  /// **'See Premium'**
  String get paywallCardAction;

  /// No description provided for @itemsLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used {limit}/{limit} free items'**
  String itemsLimitTitle(int limit);

  /// No description provided for @itemsLimitBody.
  ///
  /// In en, this message translates to:
  /// **'Go Premium to add as many items as you like. The ones you have stay as they are.'**
  String get itemsLimitBody;

  /// No description provided for @settingsSecuritySection.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecuritySection;

  /// No description provided for @lockSettingTitle.
  ///
  /// In en, this message translates to:
  /// **'App Lock'**
  String get lockSettingTitle;

  /// No description provided for @lockAutoLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get lockAutoLockTitle;

  /// No description provided for @lockTimeoutImmediate.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get lockTimeoutImmediate;

  /// No description provided for @lockTimeout1m.
  ///
  /// In en, this message translates to:
  /// **'1 minute'**
  String get lockTimeout1m;

  /// No description provided for @lockTimeout5m.
  ///
  /// In en, this message translates to:
  /// **'5 minutes'**
  String get lockTimeout5m;

  /// No description provided for @lockScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Warranty is locked'**
  String get lockScreenTitle;

  /// No description provided for @lockScreenBody.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint, face or screen lock to open. Content is hidden from the recent apps screen.'**
  String get lockScreenBody;

  /// No description provided for @lockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get lockUnlock;

  /// No description provided for @lockAuthReasonUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock Smart Warranty'**
  String get lockAuthReasonUnlock;

  /// No description provided for @lockAuthReasonEnable.
  ///
  /// In en, this message translates to:
  /// **'Confirm to turn on App Lock'**
  String get lockAuthReasonEnable;

  /// No description provided for @lockAuthReasonDisable.
  ///
  /// In en, this message translates to:
  /// **'Confirm to turn off App Lock'**
  String get lockAuthReasonDisable;

  /// No description provided for @lockEnableTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on App Lock'**
  String get lockEnableTitle;

  /// No description provided for @lockEnableBody.
  ///
  /// In en, this message translates to:
  /// **'Notifications will not show item names while App Lock is on. App Lock only stops other people from opening the app; it adds no extra encryption.'**
  String get lockEnableBody;

  /// No description provided for @lockEnableConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get lockEnableConfirm;

  /// No description provided for @lockNoScreenLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a screen lock first'**
  String get lockNoScreenLockTitle;

  /// No description provided for @lockNoScreenLockBody.
  ///
  /// In en, this message translates to:
  /// **'App Lock uses your phone\'s screen lock. Set one in the system settings, then try again.'**
  String get lockNoScreenLockBody;

  /// No description provided for @lockOpenSecuritySettings.
  ///
  /// In en, this message translates to:
  /// **'Open security settings'**
  String get lockOpenSecuritySettings;

  /// No description provided for @lockTurnedOffTitle.
  ///
  /// In en, this message translates to:
  /// **'App Lock turned off'**
  String get lockTurnedOffTitle;

  /// No description provided for @lockTurnedOffBody.
  ///
  /// In en, this message translates to:
  /// **'Your phone no longer has a screen lock, so App Lock was turned off. Set a screen lock, then turn App Lock on again in Settings.'**
  String get lockTurnedOffBody;

  /// No description provided for @settingsUpgradeShort.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get settingsUpgradeShort;

  /// No description provided for @settingsManageShort.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get settingsManageShort;

  /// No description provided for @settingsFreeUsage.
  ///
  /// In en, this message translates to:
  /// **'{used}/{limit} free items used'**
  String settingsFreeUsage(int used, int limit);

  /// No description provided for @backupLastToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get backupLastToday;

  /// No description provided for @backupLastDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String backupLastDaysAgo(int count);

  /// No description provided for @backupLastNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get backupLastNever;

  /// No description provided for @settingsPremiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium is active'**
  String get settingsPremiumActive;

  /// No description provided for @settingsPremiumLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get settingsPremiumLifetime;

  /// No description provided for @settingsPremiumUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String settingsPremiumUntil(String date);

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsComfortTitle.
  ///
  /// In en, this message translates to:
  /// **'Comfort View'**
  String get settingsComfortTitle;

  /// No description provided for @settingsComfortHint.
  ///
  /// In en, this message translates to:
  /// **'Larger text and buttons, labels under icons, simpler cards.'**
  String get settingsComfortHint;

  /// No description provided for @settingsDynamicColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Dynamic color'**
  String get settingsDynamicColorTitle;

  /// No description provided for @settingsDynamicColorHint.
  ///
  /// In en, this message translates to:
  /// **'Use the system accent color. Needs Android 12 or later. Warranty status colors stay the same.'**
  String get settingsDynamicColorHint;

  /// No description provided for @comfortPreviewItemName.
  ///
  /// In en, this message translates to:
  /// **'Washing machine'**
  String get comfortPreviewItemName;

  /// No description provided for @comfortPreviewBrand.
  ///
  /// In en, this message translates to:
  /// **'Samsung'**
  String get comfortPreviewBrand;

  /// No description provided for @comfortPreviewRoom.
  ///
  /// In en, this message translates to:
  /// **'Laundry'**
  String get comfortPreviewRoom;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// No description provided for @onboardingStep1Title.
  ///
  /// In en, this message translates to:
  /// **'All your receipts, one place'**
  String get onboardingStep1Title;

  /// No description provided for @onboardingStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Snap receipts and warranty cards, find them again in 2 seconds'**
  String get onboardingStep1Body;

  /// No description provided for @onboardingStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Never miss a warranty deadline'**
  String get onboardingStep2Title;

  /// No description provided for @onboardingStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Reminders 30 days and 7 days before, and on the expiry day'**
  String get onboardingStep2Body;

  /// No description provided for @onboardingStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Private on your phone'**
  String get onboardingStep3Title;

  /// No description provided for @onboardingStep3Body.
  ///
  /// In en, this message translates to:
  /// **'No account needed. Receipts, serial numbers and notes are encrypted and stay on this phone only'**
  String get onboardingStep3Body;

  /// No description provided for @onboardingPageOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingPageOf(int current, int total);

  /// No description provided for @quickSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick setup'**
  String get quickSetupTitle;

  /// No description provided for @quickSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a currency and display style.'**
  String get quickSetupSubtitle;

  /// No description provided for @quickSetupCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'Used for new items and totals. Chosen from your language.'**
  String get quickSetupCurrencyHint;

  /// No description provided for @onboardingStep1Note.
  ///
  /// In en, this message translates to:
  /// **'No account needed · data stays on your phone'**
  String get onboardingStep1Note;

  /// No description provided for @onboardingStep2Note.
  ///
  /// In en, this message translates to:
  /// **'You can change reminder times anytime in Settings'**
  String get onboardingStep2Note;

  /// No description provided for @onboardingStep3Note.
  ///
  /// In en, this message translates to:
  /// **'Lock the app with fingerprint or face'**
  String get onboardingStep3Note;

  /// No description provided for @quickSetupBadge.
  ///
  /// In en, this message translates to:
  /// **'Last step'**
  String get quickSetupBadge;

  /// No description provided for @quickSetupNote.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings'**
  String get quickSetupNote;

  /// No description provided for @quickSetupPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get quickSetupPreview;

  /// No description provided for @settingsCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrencyTitle;

  /// No description provided for @currencyPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose currency'**
  String get currencyPickerTitle;

  /// No description provided for @currencySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by currency code'**
  String get currencySearchHint;

  /// No description provided for @settingsBackupSection.
  ///
  /// In en, this message translates to:
  /// **'Backup & transfer'**
  String get settingsBackupSection;

  /// No description provided for @settingsOrganizeSection.
  ///
  /// In en, this message translates to:
  /// **'Organize'**
  String get settingsOrganizeSection;

  /// No description provided for @settingsBackupSub.
  ///
  /// In en, this message translates to:
  /// **'Save your items to a file'**
  String get settingsBackupSub;

  /// No description provided for @settingsRestoreSub.
  ///
  /// In en, this message translates to:
  /// **'Bring items back from a backup'**
  String get settingsRestoreSub;

  /// No description provided for @settingsImportSub.
  ///
  /// In en, this message translates to:
  /// **'Add items from a spreadsheet'**
  String get settingsImportSub;

  /// No description provided for @settingsExportSub.
  ///
  /// In en, this message translates to:
  /// **'Save your item list as a spreadsheet'**
  String get settingsExportSub;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backupTitle;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreTitle;

  /// No description provided for @backupStepContent.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get backupStepContent;

  /// No description provided for @backupStepPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backupStepPassword;

  /// No description provided for @backupStepSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get backupStepSave;

  /// No description provided for @backupFreeWarning.
  ///
  /// In en, this message translates to:
  /// **'This backup will not include {files} photos and receipts. Receipts are your proof when you claim a warranty. Premium backs up everything.'**
  String backupFreeWarning(int files);

  /// No description provided for @backupThumbsOnly.
  ///
  /// In en, this message translates to:
  /// **'Keep thumbnails only'**
  String get backupThumbsOnly;

  /// No description provided for @backupTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This backup is over 2 GB. Keep thumbnails only to make it smaller.'**
  String get backupTooLarge;

  /// No description provided for @backupTooLargeThumbs.
  ///
  /// In en, this message translates to:
  /// **'This backup is still over 2 GB because receipts and documents keep their originals.'**
  String get backupTooLargeThumbs;

  /// No description provided for @backupContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get backupContinue;

  /// No description provided for @backupPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backupPasswordLabel;

  /// No description provided for @backupPasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get backupPasswordConfirm;

  /// No description provided for @backupPasswordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get backupPasswordShow;

  /// No description provided for @backupPasswordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get backupPasswordHide;

  /// No description provided for @backupPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get backupPasswordHelp;

  /// No description provided for @backupPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get backupPasswordTooShort;

  /// No description provided for @backupPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get backupPasswordMismatch;

  /// No description provided for @backupStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get backupStrengthWeak;

  /// No description provided for @backupStrengthFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get backupStrengthFair;

  /// No description provided for @backupStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get backupStrengthStrong;

  /// No description provided for @backupPasswordWarning.
  ///
  /// In en, this message translates to:
  /// **'Smart Warranty cannot recover this password. Keep it somewhere safe.'**
  String get backupPasswordWarning;

  /// No description provided for @backupPasswordSaved.
  ///
  /// In en, this message translates to:
  /// **'I have saved the password somewhere safe'**
  String get backupPasswordSaved;

  /// No description provided for @backupNotEstimated.
  ///
  /// In en, this message translates to:
  /// **'Not estimated'**
  String get backupNotEstimated;

  /// No description provided for @backupMissingLength.
  ///
  /// In en, this message translates to:
  /// **'Enter a password of at least 8 characters.'**
  String get backupMissingLength;

  /// No description provided for @backupMissingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Enter the same password again.'**
  String get backupMissingConfirm;

  /// No description provided for @backupMissingTick.
  ///
  /// In en, this message translates to:
  /// **'Tick the box once you have saved the password.'**
  String get backupMissingTick;

  /// No description provided for @backupSaving.
  ///
  /// In en, this message translates to:
  /// **'Making the backup…'**
  String get backupSaving;

  /// No description provided for @backupProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String backupProgress(int done, int total);

  /// No description provided for @backupPicking.
  ///
  /// In en, this message translates to:
  /// **'Choose where to save the file'**
  String get backupPicking;

  /// No description provided for @backupNotSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet'**
  String get backupNotSavedTitle;

  /// No description provided for @backupNotSavedBody.
  ///
  /// In en, this message translates to:
  /// **'The backup is ready, but you have not chosen where to save it.'**
  String get backupNotSavedBody;

  /// No description provided for @backupChooseLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get backupChooseLocation;

  /// No description provided for @backupLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get backupLeave;

  /// No description provided for @backupDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Backed up {items} items'**
  String backupDoneTitle(int items);

  /// No description provided for @backupDoneTip.
  ///
  /// In en, this message translates to:
  /// **'Keep the file somewhere other than this phone, such as Google Drive or a computer. If you lose the phone, you can still restore.'**
  String get backupDoneTip;

  /// No description provided for @backupDoneSkippedFields.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 field could not be read and was left empty} other{{count} fields could not be read and were left empty}}'**
  String backupDoneSkippedFields(int count);

  /// No description provided for @backupDoneSkippedFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file could not be read and is not in the backup} other{{count} files could not be read and are not in the backup}}'**
  String backupDoneSkippedFiles(int count);

  /// No description provided for @backupDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get backupDone;

  /// No description provided for @backupFailedStorage.
  ///
  /// In en, this message translates to:
  /// **'Not enough free space for the backup.'**
  String get backupFailedStorage;

  /// No description provided for @backupFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be made.'**
  String get backupFailedGeneric;

  /// No description provided for @backupTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get backupTryAgain;

  /// No description provided for @backupStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop the backup?'**
  String get backupStopTitle;

  /// No description provided for @backupStopBody.
  ///
  /// In en, this message translates to:
  /// **'The unfinished file will be deleted.'**
  String get backupStopBody;

  /// No description provided for @backupStopConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get backupStopConfirm;

  /// No description provided for @backupKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get backupKeepGoing;

  /// No description provided for @backupContentHeading.
  ///
  /// In en, this message translates to:
  /// **'What will be backed up?'**
  String get backupContentHeading;

  /// No description provided for @backupStatItems.
  ///
  /// In en, this message translates to:
  /// **'items'**
  String get backupStatItems;

  /// No description provided for @backupStatFiles.
  ///
  /// In en, this message translates to:
  /// **'photos & documents'**
  String get backupStatFiles;

  /// No description provided for @backupLastAt.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {when}'**
  String backupLastAt(String when);

  /// No description provided for @backupThumbsOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Smaller file, about {size}. Receipts stay in full.'**
  String backupThumbsOnlyBody(String size);

  /// No description provided for @backupEncryptedNote.
  ///
  /// In en, this message translates to:
  /// **'The backup file is encrypted with the password you set in the next step.'**
  String get backupEncryptedNote;

  /// No description provided for @backupPasswordHeading.
  ///
  /// In en, this message translates to:
  /// **'Set a password for the backup'**
  String get backupPasswordHeading;

  /// No description provided for @backupBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backupBack;

  /// No description provided for @backupDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Photos and receipts are in the file, encrypted with your password.'**
  String get backupDoneBody;

  /// No description provided for @backupDoneBodyNoFiles.
  ///
  /// In en, this message translates to:
  /// **'Photos and receipts are not in this file. It is encrypted with your password.'**
  String get backupDoneBodyNoFiles;

  /// No description provided for @backupFileSummary.
  ///
  /// In en, this message translates to:
  /// **'{items} items · {files} files · {size}'**
  String backupFileSummary(int items, int files, String size);

  /// No description provided for @backupFileSummaryNoFiles.
  ///
  /// In en, this message translates to:
  /// **'{items} items · {size}'**
  String backupFileSummaryNoFiles(int items, String size);

  /// No description provided for @restoreChoosePrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose the backup file (.swbackup) you want to restore.'**
  String get restoreChoosePrompt;

  /// No description provided for @restoreChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get restoreChooseFile;

  /// No description provided for @restorePasswordPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter the password for {name}'**
  String restorePasswordPrompt(String name);

  /// No description provided for @restoreOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get restoreOpen;

  /// No description provided for @restoreWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password'**
  String get restoreWrongPassword;

  /// No description provided for @restoreErrCorrupted.
  ///
  /// In en, this message translates to:
  /// **'The backup file is damaged or incomplete. Nothing on this phone was changed.'**
  String get restoreErrCorrupted;

  /// No description provided for @restoreErrNotBackup.
  ///
  /// In en, this message translates to:
  /// **'This is not a Smart Warranty backup.'**
  String get restoreErrNotBackup;

  /// No description provided for @restoreErrNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of the app. Update the app and try again.'**
  String get restoreErrNewer;

  /// No description provided for @restoreNoFiles.
  ///
  /// In en, this message translates to:
  /// **'This backup has no photos or receipts.'**
  String get restoreNoFiles;

  /// No description provided for @restoreThumbsOnly.
  ///
  /// In en, this message translates to:
  /// **'Some photos in this backup are thumbnails only.'**
  String get restoreThumbsOnly;

  /// No description provided for @restoreUpdateExisting.
  ///
  /// In en, this message translates to:
  /// **'Update items I already have if the backup is newer'**
  String get restoreUpdateExisting;

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @restoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get restoring;

  /// No description provided for @restoreKeepOpenNote.
  ///
  /// In en, this message translates to:
  /// **'Keep the app open until the restore finishes.'**
  String get restoreKeepOpenNote;

  /// No description provided for @restoreDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Restored {added} items'**
  String restoreDoneTitle(int added);

  /// No description provided for @restoreDoneSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} items already here were skipped'**
  String restoreDoneSkipped(int count);

  /// No description provided for @restoreDoneReplaced.
  ///
  /// In en, this message translates to:
  /// **'{count} items were updated'**
  String restoreDoneReplaced(int count);

  /// No description provided for @restoreDoneFiles.
  ///
  /// In en, this message translates to:
  /// **'{count} files could not be restored'**
  String restoreDoneFiles(int count);

  /// Rows of a backup left out because their values are invalid. Shown before and after restoring.
  ///
  /// In en, this message translates to:
  /// **'{count} damaged records cannot be restored'**
  String restoreDamaged(int count);

  /// No description provided for @restoreFailedStorage.
  ///
  /// In en, this message translates to:
  /// **'Not enough free space to restore. Free up space on this phone, then try again. Your data was not changed.'**
  String get restoreFailedStorage;

  /// No description provided for @restoreRetryNote.
  ///
  /// In en, this message translates to:
  /// **'The last restore did not finish. Your data was not changed. Enter the password to try again.'**
  String get restoreRetryNote;

  /// No description provided for @restoreChooseOther.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get restoreChooseOther;

  /// No description provided for @backupBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up your items'**
  String get backupBannerTitle;

  /// No description provided for @backupBannerBody.
  ///
  /// In en, this message translates to:
  /// **'It has been over 30 days. Save a backup so a lost phone does not take your receipts with it.'**
  String get backupBannerBody;

  /// No description provided for @backupBannerAction.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backupBannerAction;

  /// No description provided for @backupBannerDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get backupBannerDismiss;

  /// No description provided for @csvImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import CSV'**
  String get csvImportTitle;

  /// No description provided for @csvExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get csvExportTitle;

  /// No description provided for @csvPickPrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose a CSV file. Columns are matched for you, and you can adjust them next.'**
  String get csvPickPrompt;

  /// No description provided for @csvPickAction.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get csvPickAction;

  /// No description provided for @csvErrTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 5 MB.'**
  String get csvErrTooLarge;

  /// No description provided for @csvErrUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The file could not be read.'**
  String get csvErrUnreadable;

  /// No description provided for @csvErrEmpty.
  ///
  /// In en, this message translates to:
  /// **'The file has no data rows.'**
  String get csvErrEmpty;

  /// No description provided for @csvFileSummary.
  ///
  /// In en, this message translates to:
  /// **'{rows, plural, =1{1 row} other{{rows} rows}} · {columns, plural, =1{1 column} other{{columns} columns}}'**
  String csvFileSummary(int rows, int columns);

  /// No description provided for @csvAutoDetected.
  ///
  /// In en, this message translates to:
  /// **'detected automatically'**
  String get csvAutoDetected;

  /// No description provided for @csvMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Match columns to Smart Warranty fields'**
  String get csvMapTitle;

  /// No description provided for @csvMapSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get csvMapSkip;

  /// No description provided for @csvMapUnrecognized.
  ///
  /// In en, this message translates to:
  /// **'Not recognised'**
  String get csvMapUnrecognized;

  /// No description provided for @csvMapFileColumn.
  ///
  /// In en, this message translates to:
  /// **'Column in file'**
  String get csvMapFileColumn;

  /// No description provided for @csvMapNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Match a column to Name to continue'**
  String get csvMapNameRequired;

  /// No description provided for @csvPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview of the first row'**
  String get csvPreviewTitle;

  /// No description provided for @csvPreviewRow.
  ///
  /// In en, this message translates to:
  /// **'Row {row}'**
  String csvPreviewRow(int row);

  /// No description provided for @csvImportRows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 row} other{Import {count} rows}}'**
  String csvImportRows(int count);

  /// No description provided for @csvImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not import. Nothing was added.'**
  String get csvImportFailed;

  /// No description provided for @csvOverLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} more items need Premium'**
  String csvOverLimitTitle(int count);

  /// No description provided for @csvOverLimitBody.
  ///
  /// In en, this message translates to:
  /// **'The Free plan holds 25 items. Upgrade to add the rest.'**
  String get csvOverLimitBody;

  /// No description provided for @csvViewErrors.
  ///
  /// In en, this message translates to:
  /// **'View error rows'**
  String get csvViewErrors;

  /// No description provided for @csvErrorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rows with errors'**
  String get csvErrorsTitle;

  /// No description provided for @csvErrorRow.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: {reasons}'**
  String csvErrorRow(int row, String reasons);

  /// No description provided for @csvShareErrors.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get csvShareErrors;

  /// No description provided for @csvDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get csvDone;

  /// No description provided for @csvRowDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Date is not valid'**
  String get csvRowDateInvalid;

  /// No description provided for @csvRowPriceUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Price cannot be read'**
  String get csvRowPriceUnreadable;

  /// No description provided for @csvRowMonthsUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Warranty months cannot be read'**
  String get csvRowMonthsUnreadable;

  /// No description provided for @csvRowCategoryTooLong.
  ///
  /// In en, this message translates to:
  /// **'Category name is too long'**
  String get csvRowCategoryTooLong;

  /// No description provided for @csvRowRoomTooLong.
  ///
  /// In en, this message translates to:
  /// **'Room name is too long'**
  String get csvRowRoomTooLong;

  /// No description provided for @csvFieldId.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get csvFieldId;

  /// No description provided for @csvFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get csvFieldName;

  /// No description provided for @csvFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get csvFieldCategory;

  /// No description provided for @csvFieldRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get csvFieldRoom;

  /// No description provided for @csvFieldBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get csvFieldBrand;

  /// No description provided for @csvFieldModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get csvFieldModel;

  /// No description provided for @csvFieldSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get csvFieldSerial;

  /// No description provided for @csvFieldBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get csvFieldBarcode;

  /// No description provided for @csvFieldPurchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Purchase date'**
  String get csvFieldPurchaseDate;

  /// No description provided for @csvFieldPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get csvFieldPrice;

  /// No description provided for @csvFieldCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get csvFieldCurrency;

  /// No description provided for @csvFieldRetailer.
  ///
  /// In en, this message translates to:
  /// **'Retailer'**
  String get csvFieldRetailer;

  /// No description provided for @csvFieldInvoiceNo.
  ///
  /// In en, this message translates to:
  /// **'Invoice number'**
  String get csvFieldInvoiceNo;

  /// No description provided for @csvFieldWarrantyMonths.
  ///
  /// In en, this message translates to:
  /// **'Warranty months'**
  String get csvFieldWarrantyMonths;

  /// No description provided for @csvFieldWarrantyEnd.
  ///
  /// In en, this message translates to:
  /// **'Warranty end'**
  String get csvFieldWarrantyEnd;

  /// No description provided for @csvFieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get csvFieldStatus;

  /// No description provided for @csvFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get csvFieldNotes;

  /// No description provided for @csvExportDelimiter.
  ///
  /// In en, this message translates to:
  /// **'Separator'**
  String get csvExportDelimiter;

  /// No description provided for @csvDelimComma.
  ///
  /// In en, this message translates to:
  /// **'Comma ( , )'**
  String get csvDelimComma;

  /// No description provided for @csvDelimSemicolon.
  ///
  /// In en, this message translates to:
  /// **'Semicolon ( ; )'**
  String get csvDelimSemicolon;

  /// No description provided for @csvExportHint.
  ///
  /// In en, this message translates to:
  /// **'Use a semicolon if your spreadsheet opens everything in one column.'**
  String get csvExportHint;

  /// No description provided for @csvExportAction.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get csvExportAction;

  /// No description provided for @csvExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export the file.'**
  String get csvExportFailed;

  /// No description provided for @settingsVersionTitle.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersionTitle;

  /// No description provided for @diagnosticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagnosticsTitle;

  /// No description provided for @diagnosticsScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled reminders'**
  String get diagnosticsScheduled;

  /// No description provided for @diagnosticsSchedulerError.
  ///
  /// In en, this message translates to:
  /// **'Last scheduler error'**
  String get diagnosticsSchedulerError;

  /// No description provided for @diagnosticsAppError.
  ///
  /// In en, this message translates to:
  /// **'Last app error'**
  String get diagnosticsAppError;

  /// No description provided for @diagnosticsNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get diagnosticsNone;

  /// No description provided for @diagnosticsDataSize.
  ///
  /// In en, this message translates to:
  /// **'Data size'**
  String get diagnosticsDataSize;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Design gallery'**
  String get galleryTitle;

  /// No description provided for @galleryItemFridge.
  ///
  /// In en, this message translates to:
  /// **'Fridge'**
  String get galleryItemFridge;

  /// No description provided for @galleryItemWasher.
  ///
  /// In en, this message translates to:
  /// **'Washing machine'**
  String get galleryItemWasher;

  /// No description provided for @galleryItemMicrowave.
  ///
  /// In en, this message translates to:
  /// **'Microwave'**
  String get galleryItemMicrowave;

  /// No description provided for @galleryItemFan.
  ///
  /// In en, this message translates to:
  /// **'Standing fan'**
  String get galleryItemFan;

  /// No description provided for @galleryRoom.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get galleryRoom;

  /// No description provided for @galleryPaywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Limit of 25 items'**
  String get galleryPaywallTitle;

  /// No description provided for @galleryPaywallBody.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to add as many as you like.'**
  String get galleryPaywallBody;

  /// No description provided for @galleryButtonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get galleryButtonSave;

  /// No description provided for @galleryButtonTonal.
  ///
  /// In en, this message translates to:
  /// **'Tonal'**
  String get galleryButtonTonal;

  /// No description provided for @galleryButtonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get galleryButtonCancel;

  /// No description provided for @galleryButtonText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get galleryButtonText;

  /// No description provided for @galleryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get galleryEmptyTitle;

  /// No description provided for @galleryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first item to track its warranty.'**
  String get galleryEmptyBody;

  /// No description provided for @galleryEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get galleryEmptyAction;

  /// No description provided for @settingsSupportSection.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupportSection;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Email us with your device details'**
  String get feedbackSubtitle;

  /// No description provided for @feedbackPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview of your email'**
  String get feedbackPreviewTitle;

  /// No description provided for @feedbackPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Your email will include only this information. Your items are never included.'**
  String get feedbackPreviewNote;

  /// No description provided for @feedbackDevice.
  ///
  /// In en, this message translates to:
  /// **'Device: {value}'**
  String feedbackDevice(String value);

  /// No description provided for @feedbackAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android: {value}'**
  String feedbackAndroid(String value);

  /// No description provided for @feedbackAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version: {value}'**
  String feedbackAppVersion(String value);

  /// No description provided for @feedbackLocale.
  ///
  /// In en, this message translates to:
  /// **'Language: {value}'**
  String feedbackLocale(String value);

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSend;

  /// No description provided for @feedbackSubject.
  ///
  /// In en, this message translates to:
  /// **'Smart Warranty feedback'**
  String get feedbackSubject;

  /// No description provided for @feedbackNoMail.
  ///
  /// In en, this message translates to:
  /// **'No email app found. Address copied: {email}'**
  String feedbackNoMail(String email);

  /// No description provided for @rateTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get rateTitle;

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell a friend'**
  String get shareTitle;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'I keep my warranties in Smart Warranty. It is private and works offline: {url}'**
  String shareText(String url);

  /// No description provided for @settingsLegalSection.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get settingsLegalSection;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicyTitle;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get termsTitle;

  /// No description provided for @licensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get licensesTitle;

  /// No description provided for @settingsDangerSection.
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get settingsDangerSection;

  /// No description provided for @wipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get wipeTitle;

  /// No description provided for @wipeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Erase every item, file and setting on this device'**
  String get wipeSubtitle;

  /// No description provided for @wipeDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all data?'**
  String get wipeDialogTitle;

  /// No description provided for @wipeDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Every item, photo, document, reminder and setting on this device will be erased and cannot be recovered. Backup (.swbackup) and CSV files you already exported stay where you saved them. Your Premium plan belongs to your Google Play account and is not affected.'**
  String get wipeDialogBody;

  /// No description provided for @wipeConfirmWord.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get wipeConfirmWord;

  /// No description provided for @wipeTypePrompt.
  ///
  /// In en, this message translates to:
  /// **'Type {word} to confirm'**
  String wipeTypePrompt(String word);

  /// No description provided for @wipeConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get wipeConfirmButton;

  /// No description provided for @wipeRunning.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get wipeRunning;

  /// No description provided for @wipeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not erase everything. Try again.'**
  String get wipeFailed;

  /// No description provided for @wipeRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get wipeRetry;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get actionGoBack;

  /// No description provided for @unreadableTitle.
  ///
  /// In en, this message translates to:
  /// **'Encryption key lost'**
  String get unreadableTitle;

  /// No description provided for @unreadableBody.
  ///
  /// In en, this message translates to:
  /// **'Serial numbers, invoice numbers, notes and attachments can no longer be read. Everything else can be kept.'**
  String get unreadableBody;

  /// No description provided for @unreadableAction.
  ///
  /// In en, this message translates to:
  /// **'Reset key'**
  String get unreadableAction;

  /// No description provided for @keyResetDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset the encryption key?'**
  String get keyResetDialogTitle;

  /// No description provided for @keyResetDialogLost.
  ///
  /// In en, this message translates to:
  /// **'Removed: serial numbers, invoice numbers, notes, attachments and drafts.'**
  String get keyResetDialogLost;

  /// No description provided for @keyResetDialogKept.
  ///
  /// In en, this message translates to:
  /// **'Kept: names, brands, models, purchase dates, prices, warranty dates, reminders, categories and rooms.'**
  String get keyResetDialogKept;

  /// No description provided for @keyResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reset the key. Try again.'**
  String get keyResetFailed;

  /// No description provided for @keyResetBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Encryption key was reset'**
  String get keyResetBannerTitle;

  /// No description provided for @keyResetBannerBody.
  ///
  /// In en, this message translates to:
  /// **'If you have a backup, restore it to get back serial numbers, notes and attachments.'**
  String get keyResetBannerBody;

  /// No description provided for @restoreDoneRepaired.
  ///
  /// In en, this message translates to:
  /// **'{count} items got their serial numbers, notes and files back'**
  String restoreDoneRepaired(int count);

  /// No description provided for @dbUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t open your data'**
  String get dbUnavailableTitle;

  /// No description provided for @dbUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Your data is still on this phone, but the app couldn\'t open it. Restart the app to try again.'**
  String get dbUnavailableBody;

  /// No description provided for @dbUnavailableAction.
  ///
  /// In en, this message translates to:
  /// **'Restart app'**
  String get dbUnavailableAction;

  /// No description provided for @keystoreStuckBody.
  ///
  /// In en, this message translates to:
  /// **'The app still can\'t read its encryption key. Restart your phone and try again. If that doesn\'t help, you can reset the key: serial numbers, notes and attachments are removed, everything else is kept.'**
  String get keystoreStuckBody;

  /// No description provided for @dbMigrationFailedBody.
  ///
  /// In en, this message translates to:
  /// **'This update couldn\'t open your data. Your data is still safe on this phone. Update the app again when a fix is available.'**
  String get dbMigrationFailedBody;

  /// No description provided for @dbCorruptBody.
  ///
  /// In en, this message translates to:
  /// **'Your data file is damaged. A copy from {date}, made before the last update, is still on this phone.'**
  String dbCorruptBody(String date);

  /// No description provided for @dbSnapshotRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore earlier copy'**
  String get dbSnapshotRestoreAction;

  /// No description provided for @dbSnapshotRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore the copy from {date}?'**
  String dbSnapshotRestoreTitle(String date);

  /// No description provided for @dbSnapshotRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'Items and files added after {date} will be lost. The app restarts afterwards.'**
  String dbSnapshotRestoreBody(String date);

  /// No description provided for @dbSnapshotRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Restore and restart'**
  String get dbSnapshotRestoreConfirm;

  /// No description provided for @dbCorruptNoCopyBody.
  ///
  /// In en, this message translates to:
  /// **'Your data file is damaged and can\'t be opened. It stays on this phone. If you have a backup file, you can restore from it.'**
  String get dbCorruptNoCopyBody;

  /// No description provided for @dbBackupRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup'**
  String get dbBackupRestoreAction;

  /// No description provided for @dbBackupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup?'**
  String get dbBackupRestoreTitle;

  /// No description provided for @dbBackupRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'The damaged data is set aside, not deleted. The app restarts with empty data and opens Restore, which brings back only what your backup holds. Have your .swbackup file and its password ready. Settings such as language, appearance and app lock need to be set again. If you leave Restore, you start with empty data.'**
  String get dbBackupRestoreBody;

  /// No description provided for @dbBackupRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Continue and restart'**
  String get dbBackupRestoreConfirm;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Brand support'**
  String get supportTitle;

  /// No description provided for @supportCall.
  ///
  /// In en, this message translates to:
  /// **'Call for warranty'**
  String get supportCall;

  /// No description provided for @supportCallNumber.
  ///
  /// In en, this message translates to:
  /// **'Call {phone}'**
  String supportCallNumber(String phone);

  /// No description provided for @supportWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get supportWebsite;

  /// No description provided for @supportEmailAction.
  ///
  /// In en, this message translates to:
  /// **'Send email'**
  String get supportEmailAction;

  /// No description provided for @supportVerifiedOn.
  ///
  /// In en, this message translates to:
  /// **'Verified on {date}'**
  String supportVerifiedOn(String date);

  /// No description provided for @supportSource.
  ///
  /// In en, this message translates to:
  /// **'Smart Warranty support directory, updated {date}'**
  String supportSource(String date);

  /// No description provided for @supportStale.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get a newer version. Showing saved data.'**
  String get supportStale;

  /// No description provided for @supportNeedsBrand.
  ///
  /// In en, this message translates to:
  /// **'This item has no brand yet.'**
  String get supportNeedsBrand;

  /// No description provided for @supportNoBrand.
  ///
  /// In en, this message translates to:
  /// **'No support details for {brand} yet.'**
  String supportNoBrand(String brand);

  /// No description provided for @supportNotPublished.
  ///
  /// In en, this message translates to:
  /// **'No support directory for this country yet.'**
  String get supportNotPublished;

  /// No description provided for @supportOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the support directory. Check your connection and try again.'**
  String get supportOffline;

  /// No description provided for @supportCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get supportCountry;

  /// No description provided for @supportCountryNeeded.
  ///
  /// In en, this message translates to:
  /// **'Choose your country to see brand support.'**
  String get supportCountryNeeded;

  /// No description provided for @supportCountryChange.
  ///
  /// In en, this message translates to:
  /// **'{country} · Change'**
  String supportCountryChange(String country);

  /// No description provided for @supportEditBrand.
  ///
  /// In en, this message translates to:
  /// **'Edit brand'**
  String get supportEditBrand;

  /// No description provided for @supportCountrySearch.
  ///
  /// In en, this message translates to:
  /// **'Search country'**
  String get supportCountrySearch;

  /// No description provided for @supportChooseCountry.
  ///
  /// In en, this message translates to:
  /// **'Choose country'**
  String get supportChooseCountry;

  /// No description provided for @restoreStepFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get restoreStepFile;

  /// No description provided for @restoreStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get restoreStepReview;

  /// No description provided for @restorePreviewNew.
  ///
  /// In en, this message translates to:
  /// **'New items'**
  String get restorePreviewNew;

  /// No description provided for @restorePreviewExisting.
  ///
  /// In en, this message translates to:
  /// **'Already here'**
  String get restorePreviewExisting;

  /// No description provided for @restorePreviewMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing or damaged files'**
  String get restorePreviewMissing;

  /// No description provided for @restorePreviewKept.
  ///
  /// In en, this message translates to:
  /// **'Kept as they are'**
  String get restorePreviewKept;

  /// No description provided for @restorePreviewUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated if the backup is newer'**
  String get restorePreviewUpdated;

  /// No description provided for @csvResultToAdd.
  ///
  /// In en, this message translates to:
  /// **'To be added'**
  String get csvResultToAdd;

  /// No description provided for @csvDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved data?'**
  String get csvDiscardTitle;

  /// No description provided for @csvResultAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get csvResultAdded;

  /// No description provided for @csvResultDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get csvResultDuplicates;

  /// No description provided for @csvResultErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get csvResultErrors;

  /// No description provided for @csvExporting.
  ///
  /// In en, this message translates to:
  /// **'Exporting…'**
  String get csvExporting;

  /// No description provided for @paywallLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading plans…'**
  String get paywallLoading;

  /// No description provided for @lockTimeoutNeedsLock.
  ///
  /// In en, this message translates to:
  /// **'Turn on App Lock to set this time'**
  String get lockTimeoutNeedsLock;

  /// No description provided for @reportsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No report data yet'**
  String get reportsEmptyTitle;

  /// No description provided for @reportsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add items and their prices to see total value and when warranties end.'**
  String get reportsEmptyBody;

  /// No description provided for @csvPickHint.
  ///
  /// In en, this message translates to:
  /// **'The name column is required. You will see a preview before anything is saved.'**
  String get csvPickHint;

  /// No description provided for @wizardStepBasic.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get wizardStepBasic;

  /// No description provided for @wizardNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get wizardNext;

  /// No description provided for @wizardBasicHint.
  ///
  /// In en, this message translates to:
  /// **'A name and the warranty are enough to save.'**
  String get wizardBasicHint;

  /// No description provided for @wizardAttachHint.
  ///
  /// In en, this message translates to:
  /// **'A photo of the receipt makes a warranty claim easier.'**
  String get wizardAttachHint;

  /// No description provided for @wizardOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. You can fill this in later.'**
  String get wizardOptionalHint;

  /// No description provided for @detailSectionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No details yet'**
  String get detailSectionEmpty;

  /// No description provided for @detailSectionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get detailSectionAdd;

  /// No description provided for @codeOpenExisting.
  ///
  /// In en, this message translates to:
  /// **'Open existing item'**
  String get codeOpenExisting;

  /// No description provided for @codeKeepCode.
  ///
  /// In en, this message translates to:
  /// **'Use this code anyway'**
  String get codeKeepCode;

  /// No description provided for @noWarrantyTitle.
  ///
  /// In en, this message translates to:
  /// **'No warranty period yet'**
  String get noWarrantyTitle;

  /// No description provided for @noWarrantyBody.
  ///
  /// In en, this message translates to:
  /// **'The app will not remind you about this item.'**
  String get noWarrantyBody;

  /// No description provided for @noWarrantySave.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get noWarrantySave;

  /// No description provided for @fieldResponsible.
  ///
  /// In en, this message translates to:
  /// **'Responsible person'**
  String get fieldResponsible;

  /// No description provided for @noResponsible.
  ///
  /// In en, this message translates to:
  /// **'No one assigned'**
  String get noResponsible;

  /// No description provided for @householdTitle.
  ///
  /// In en, this message translates to:
  /// **'Household members'**
  String get householdTitle;

  /// No description provided for @householdLocalNote.
  ///
  /// In en, this message translates to:
  /// **'Stored only on this phone, not synced.'**
  String get householdLocalNote;

  /// No description provided for @householdEmpty.
  ///
  /// In en, this message translates to:
  /// **'No members yet'**
  String get householdEmpty;

  /// No description provided for @householdEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add the people in your household so you can say who looks after each item.'**
  String get householdEmptyBody;

  /// No description provided for @householdAdd.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get householdAdd;

  /// No description provided for @newMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'New member'**
  String get newMemberTitle;

  /// No description provided for @editMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit member'**
  String get editMemberTitle;

  /// No description provided for @memberRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role (optional)'**
  String get memberRoleLabel;

  /// No description provided for @errRoleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Role must be 40 characters or fewer'**
  String get errRoleTooLong;

  /// No description provided for @csvRowMemberTooLong.
  ///
  /// In en, this message translates to:
  /// **'Responsible person name is too long'**
  String get csvRowMemberTooLong;

  /// No description provided for @memberDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items are affected.} =1{1 item will no longer have a responsible person.} other{{count} items will no longer have a responsible person.}}'**
  String memberDeleteBody(int count);

  /// No description provided for @coverageAddExtended.
  ///
  /// In en, this message translates to:
  /// **'Add extended warranty'**
  String get coverageAddExtended;

  /// No description provided for @coverageAddReturn.
  ///
  /// In en, this message translates to:
  /// **'Add return window'**
  String get coverageAddReturn;

  /// No description provided for @coverageKindExtended.
  ///
  /// In en, this message translates to:
  /// **'Extended warranty'**
  String get coverageKindExtended;

  /// No description provided for @coverageKindReturn.
  ///
  /// In en, this message translates to:
  /// **'Return window'**
  String get coverageKindReturn;

  /// No description provided for @coverageNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get coverageNameLabel;

  /// No description provided for @coverageStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Starts on'**
  String get coverageStartLabel;

  /// No description provided for @coverageEndLabel.
  ///
  /// In en, this message translates to:
  /// **'Ends on'**
  String get coverageEndLabel;

  /// No description provided for @coverageReturnEndLabel.
  ///
  /// In en, this message translates to:
  /// **'Return by'**
  String get coverageReturnEndLabel;

  /// No description provided for @coverageProviderLabel.
  ///
  /// In en, this message translates to:
  /// **'Provider (optional)'**
  String get coverageProviderLabel;

  /// No description provided for @coverageCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost (optional)'**
  String get coverageCostLabel;

  /// No description provided for @coverageDaysChip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String coverageDaysChip(int count);

  /// No description provided for @coverageMonthsChip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String coverageMonthsChip(int count);

  /// No description provided for @coverageUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String coverageUntil(String date);

  /// No description provided for @coverageStateActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get coverageStateActive;

  /// No description provided for @coverageStateEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get coverageStateEnded;

  /// No description provided for @coverageStateUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get coverageStateUpcoming;

  /// No description provided for @errCoverageEndRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick an end date'**
  String get errCoverageEndRequired;

  /// No description provided for @errCoverageEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end date is before the start date'**
  String get errCoverageEndBeforeStart;

  /// No description provided for @errTooManyCoverages.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} coverages per item'**
  String errTooManyCoverages(int max);

  /// No description provided for @errReturnWindowDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This item already has a return window'**
  String get errReturnWindowDuplicate;

  /// No description provided for @detailSectionCoverage.
  ///
  /// In en, this message translates to:
  /// **'Other coverage'**
  String get detailSectionCoverage;

  /// No description provided for @notifReturnTitle.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Last day to return} =1{1 day left to return} other{{days} days left to return}}'**
  String notifReturnTitle(int days);

  /// No description provided for @notifReturnBody.
  ///
  /// In en, this message translates to:
  /// **'{item} can be returned until {date}.'**
  String notifReturnBody(String item, String date);

  /// No description provided for @notifHiddenReturnBody.
  ///
  /// In en, this message translates to:
  /// **'A return window is closing soon. Open the app to view.'**
  String get notifHiddenReturnBody;

  /// No description provided for @coverageRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String coverageRange(String start, String end);

  /// No description provided for @sharedTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared files'**
  String get sharedTitle;

  /// No description provided for @sharedCount.
  ///
  /// In en, this message translates to:
  /// **'Files: {count}'**
  String sharedCount(int count);

  /// No description provided for @sharedLeftOut.
  ///
  /// In en, this message translates to:
  /// **'Files left out: {count}.'**
  String sharedLeftOut(int count);

  /// No description provided for @sharedLimits.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 images or PDFs per share, 25 MB each.'**
  String get sharedLimits;

  /// No description provided for @sharedCreate.
  ///
  /// In en, this message translates to:
  /// **'Create a new item'**
  String get sharedCreate;

  /// No description provided for @sharedAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach to an existing item'**
  String get sharedAttach;

  /// No description provided for @sharedPickItem.
  ///
  /// In en, this message translates to:
  /// **'Choose an item'**
  String get sharedPickItem;

  /// No description provided for @sharedAttachAction.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get sharedAttachAction;

  /// No description provided for @sharedWaiting.
  ///
  /// In en, this message translates to:
  /// **'Shared files are waiting. They will show once you finish here.'**
  String get sharedWaiting;

  /// No description provided for @sharedAttached.
  ///
  /// In en, this message translates to:
  /// **'Files attached to {name}: {count}'**
  String sharedAttached(String name, int count);

  /// No description provided for @sharedAttachedSome.
  ///
  /// In en, this message translates to:
  /// **'Files attached: {saved} of {total}'**
  String sharedAttachedSome(int saved, int total);

  /// No description provided for @sweepTitle.
  ///
  /// In en, this message translates to:
  /// **'Add room by room'**
  String get sweepTitle;

  /// No description provided for @sweepHint.
  ///
  /// In en, this message translates to:
  /// **'Walk around and snap one item after another'**
  String get sweepHint;

  /// No description provided for @sweepPickRoom.
  ///
  /// In en, this message translates to:
  /// **'Which room are you in?'**
  String get sweepPickRoom;

  /// No description provided for @sweepNext.
  ///
  /// In en, this message translates to:
  /// **'Next item'**
  String get sweepNext;

  /// No description provided for @sweepAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item added} other{{count} items added}}'**
  String sweepAdded(int count);

  /// No description provided for @sweepMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item has no warranty yet. Add it to get a reminder before it expires.} other{{count} items have no warranty yet. Add it to get a reminder before it expires.}}'**
  String sweepMissing(int count);

  /// No description provided for @sweepHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get sweepHome;

  /// No description provided for @sweepAnotherRoom.
  ///
  /// In en, this message translates to:
  /// **'Add another room'**
  String get sweepAnotherRoom;

  /// No description provided for @sameReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Add item from this receipt'**
  String get sameReceiptTitle;

  /// No description provided for @sameReceiptPriceOf.
  ///
  /// In en, this message translates to:
  /// **'Price of {name}'**
  String sameReceiptPriceOf(String name);

  /// No description provided for @sameReceiptPriceHint.
  ///
  /// In en, this message translates to:
  /// **'This may be the receipt total. Change it to the price of this item alone.'**
  String get sameReceiptPriceHint;

  /// No description provided for @scanLabelAction.
  ///
  /// In en, this message translates to:
  /// **'Scan device label'**
  String get scanLabelAction;

  /// No description provided for @readAgainAction.
  ///
  /// In en, this message translates to:
  /// **'Read again'**
  String get readAgainAction;

  /// No description provided for @readSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Details found'**
  String get readSheetTitle;

  /// No description provided for @readCheckHint.
  ///
  /// In en, this message translates to:
  /// **'Compare each code with the label: 0 and O, 1 and I are easy to mix up.'**
  String get readCheckHint;

  /// No description provided for @readCurrentValue.
  ///
  /// In en, this message translates to:
  /// **'Saved now: {value}'**
  String readCurrentValue(String value);

  /// No description provided for @readReceiptTotal.
  ///
  /// In en, this message translates to:
  /// **'Receipt total'**
  String get readReceiptTotal;

  /// No description provided for @readApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get readApply;

  /// No description provided for @readNothing.
  ///
  /// In en, this message translates to:
  /// **'No details could be read. A sharp, close-up photo works best.'**
  String get readNothing;

  /// No description provided for @readNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Nothing new: these details are already saved.'**
  String get readNothingNew;

  /// No description provided for @missingLabel.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get missingLabel;

  /// No description provided for @missingWarranty.
  ///
  /// In en, this message translates to:
  /// **'No warranty'**
  String get missingWarranty;

  /// No description provided for @missingReceipt.
  ///
  /// In en, this message translates to:
  /// **'No receipt'**
  String get missingReceipt;

  /// No description provided for @missingPhoto.
  ///
  /// In en, this message translates to:
  /// **'No photo'**
  String get missingPhoto;

  /// No description provided for @missingSerial.
  ///
  /// In en, this message translates to:
  /// **'No serial number'**
  String get missingSerial;

  /// No description provided for @healthScore.
  ///
  /// In en, this message translates to:
  /// **'Records {percent}% complete'**
  String healthScore(int percent);

  /// No description provided for @healthNoWarranty.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item has no warranty} other{{count} items have no warranty}}'**
  String healthNoWarranty(int count);

  /// No description provided for @healthNoReceipt.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item has no receipt} other{{count} items have no receipt}}'**
  String healthNoReceipt(int count);

  /// No description provided for @healthNoPhoto.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item has no photo} other{{count} items have no photo}}'**
  String healthNoPhoto(int count);

  /// No description provided for @digestTitle.
  ///
  /// In en, this message translates to:
  /// **'Your monthly summary'**
  String get digestTitle;

  /// No description provided for @digestExpiring.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 warranty ends in the next {days} days} other{{count} warranties end in the next {days} days}}'**
  String digestExpiring(int count, int days);

  /// No description provided for @digestIncomplete.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item has incomplete records} other{{count} items have incomplete records}}'**
  String digestIncomplete(int count);

  /// No description provided for @digestBackup.
  ///
  /// In en, this message translates to:
  /// **'No backup for more than 30 days'**
  String get digestBackup;

  /// No description provided for @setDigest.
  ///
  /// In en, this message translates to:
  /// **'Monthly summary'**
  String get setDigest;

  /// No description provided for @setDigestHint.
  ///
  /// In en, this message translates to:
  /// **'On the 1st, skipped when there is nothing to report'**
  String get setDigestHint;

  /// No description provided for @checkupTitle.
  ///
  /// In en, this message translates to:
  /// **'Check before the warranty ends'**
  String get checkupTitle;

  /// No description provided for @checkupOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get checkupOk;

  /// No description provided for @checkupProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get checkupProblem;

  /// No description provided for @checkupAllGood.
  ///
  /// In en, this message translates to:
  /// **'All good'**
  String get checkupAllGood;

  /// No description provided for @checkupHint.
  ///
  /// In en, this message translates to:
  /// **'Answer every point to finish.'**
  String get checkupHint;

  /// No description provided for @checkupClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim the warranty'**
  String get checkupClaim;

  /// No description provided for @checkupContactSeller.
  ///
  /// In en, this message translates to:
  /// **'Contact the shop where you bought it and bring any purchase papers you still have.'**
  String get checkupContactSeller;

  /// No description provided for @checkupDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'These are suggestions for your own check. They do not replace a technician or the maker\'s warranty terms. Do not open the device.'**
  String get checkupDisclaimer;

  /// No description provided for @checkupAllGoodSnack.
  ///
  /// In en, this message translates to:
  /// **'Everything looks good'**
  String get checkupAllGoodSnack;

  /// No description provided for @notifActionCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get notifActionCheck;

  /// No description provided for @checkScreen.
  ///
  /// In en, this message translates to:
  /// **'The screen has no dead pixels, lines or stains'**
  String get checkScreen;

  /// No description provided for @checkTvSpeakers.
  ///
  /// In en, this message translates to:
  /// **'The speakers are clear, without crackling'**
  String get checkTvSpeakers;

  /// No description provided for @checkTvPorts.
  ///
  /// In en, this message translates to:
  /// **'The HDMI and USB ports detect devices'**
  String get checkTvPorts;

  /// No description provided for @checkTvWifi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi stays connected'**
  String get checkTvWifi;

  /// No description provided for @checkTvRemote.
  ///
  /// In en, this message translates to:
  /// **'The remote and buttons work'**
  String get checkTvRemote;

  /// No description provided for @checkTouch.
  ///
  /// In en, this message translates to:
  /// **'Touch responds in every corner'**
  String get checkTouch;

  /// No description provided for @checkBattery.
  ///
  /// In en, this message translates to:
  /// **'The battery does not drain fast or swell'**
  String get checkBattery;

  /// No description provided for @checkCharging.
  ///
  /// In en, this message translates to:
  /// **'It charges steadily'**
  String get checkCharging;

  /// No description provided for @checkSoundAndCamera.
  ///
  /// In en, this message translates to:
  /// **'The speaker, microphone and camera work'**
  String get checkSoundAndCamera;

  /// No description provided for @checkKeyboard.
  ///
  /// In en, this message translates to:
  /// **'The keyboard and touchpad work'**
  String get checkKeyboard;

  /// No description provided for @checkLaptopPorts.
  ///
  /// In en, this message translates to:
  /// **'Charging and all ports work'**
  String get checkLaptopPorts;

  /// No description provided for @checkLaptopHeat.
  ///
  /// In en, this message translates to:
  /// **'The fan is quiet and it does not overheat'**
  String get checkLaptopHeat;

  /// No description provided for @checkCooling.
  ///
  /// In en, this message translates to:
  /// **'It cools quickly and evenly'**
  String get checkCooling;

  /// No description provided for @checkDripping.
  ///
  /// In en, this message translates to:
  /// **'The indoor unit does not drip water'**
  String get checkDripping;

  /// No description provided for @checkNoise.
  ///
  /// In en, this message translates to:
  /// **'There is no unusual noise or vibration'**
  String get checkNoise;

  /// No description provided for @checkSmell.
  ///
  /// In en, this message translates to:
  /// **'There is no unusual smell'**
  String get checkSmell;

  /// No description provided for @checkAcRemote.
  ///
  /// In en, this message translates to:
  /// **'The remote and all modes work'**
  String get checkAcRemote;

  /// No description provided for @checkWashCycle.
  ///
  /// In en, this message translates to:
  /// **'It washes, rinses and spins to the end'**
  String get checkWashCycle;

  /// No description provided for @checkWaterLeak.
  ///
  /// In en, this message translates to:
  /// **'There is no water leak'**
  String get checkWaterLeak;

  /// No description provided for @checkDoorSeal.
  ///
  /// In en, this message translates to:
  /// **'The door and its seal close tightly'**
  String get checkDoorSeal;

  /// No description provided for @checkControls.
  ///
  /// In en, this message translates to:
  /// **'The buttons and control panel work'**
  String get checkControls;

  /// No description provided for @checkFridgeCold.
  ///
  /// In en, this message translates to:
  /// **'The fridge and freezer are cold enough'**
  String get checkFridgeCold;

  /// No description provided for @checkFrost.
  ///
  /// In en, this message translates to:
  /// **'There is no unusual water or frost build-up'**
  String get checkFrost;

  /// No description provided for @checkLightAndPanel.
  ///
  /// In en, this message translates to:
  /// **'The light and control panel work'**
  String get checkLightAndPanel;

  /// No description provided for @checkLikeNew.
  ///
  /// In en, this message translates to:
  /// **'It works as well as when it was new'**
  String get checkLikeNew;

  /// No description provided for @checkDamage.
  ///
  /// In en, this message translates to:
  /// **'Nothing is cracked, loose or bent'**
  String get checkDamage;

  /// No description provided for @checkMovingParts.
  ///
  /// In en, this message translates to:
  /// **'Buttons, locks and moving parts work'**
  String get checkMovingParts;

  /// No description provided for @checkUnusualSigns.
  ///
  /// In en, this message translates to:
  /// **'There is no unusual noise, smell or heat'**
  String get checkUnusualSigns;

  /// No description provided for @checkAccessories.
  ///
  /// In en, this message translates to:
  /// **'The accessories that came with it still work'**
  String get checkAccessories;

  /// No description provided for @claimTitle.
  ///
  /// In en, this message translates to:
  /// **'Something broke?'**
  String get claimTitle;

  /// No description provided for @claimRow.
  ///
  /// In en, this message translates to:
  /// **'Warranty claim: {status}'**
  String claimRow(String status);

  /// No description provided for @claimStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get claimStatusDraft;

  /// No description provided for @claimStatusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get claimStatusSubmitted;

  /// No description provided for @claimStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get claimStatusResolved;

  /// No description provided for @claimStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get claimStatusRejected;

  /// No description provided for @claimCoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Is it still covered?'**
  String get claimCoverTitle;

  /// No description provided for @claimCoverOwn.
  ///
  /// In en, this message translates to:
  /// **'Covered by its own warranty'**
  String get claimCoverOwn;

  /// No description provided for @claimReturnOpen.
  ///
  /// In en, this message translates to:
  /// **'Can still be returned until {date}'**
  String claimReturnOpen(String date);

  /// No description provided for @claimPapersTitle.
  ///
  /// In en, this message translates to:
  /// **'Papers'**
  String get claimPapersTitle;

  /// No description provided for @claimPaperHave.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get claimPaperHave;

  /// No description provided for @claimPaperMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get claimPaperMissing;

  /// No description provided for @claimContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get claimContactTitle;

  /// No description provided for @claimContactSeller.
  ///
  /// In en, this message translates to:
  /// **'Bought at {retailer}'**
  String claimContactSeller(String retailer);

  /// No description provided for @claimFaultTitle.
  ///
  /// In en, this message translates to:
  /// **'What is wrong'**
  String get claimFaultTitle;

  /// No description provided for @claimFaultHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the fault and when it happens'**
  String get claimFaultHint;

  /// No description provided for @claimFaultPhotos.
  ///
  /// In en, this message translates to:
  /// **'Fault photos ({count}/{max})'**
  String claimFaultPhotos(int count, int max);

  /// No description provided for @claimAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get claimAddPhoto;

  /// No description provided for @kindFaultPhoto.
  ///
  /// In en, this message translates to:
  /// **'Fault photo'**
  String get kindFaultPhoto;

  /// No description provided for @claimRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Record the claim'**
  String get claimRecordTitle;

  /// No description provided for @claimFieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get claimFieldStatus;

  /// No description provided for @claimFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date sent'**
  String get claimFieldDate;

  /// No description provided for @claimFieldReference.
  ///
  /// In en, this message translates to:
  /// **'Ticket number'**
  String get claimFieldReference;

  /// No description provided for @claimFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Remind me to follow up'**
  String get claimFollowUp;

  /// No description provided for @claimFollowUpDate.
  ///
  /// In en, this message translates to:
  /// **'Reminder date'**
  String get claimFollowUpDate;

  /// No description provided for @claimFollowUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow up on the warranty claim'**
  String get claimFollowUpTitle;

  /// No description provided for @claimMarkSent.
  ///
  /// In en, this message translates to:
  /// **'Mark as sent'**
  String get claimMarkSent;

  /// No description provided for @claimSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get claimSaved;

  /// No description provided for @claimClosedSnack.
  ///
  /// In en, this message translates to:
  /// **'Claim closed'**
  String get claimClosedSnack;

  /// No description provided for @claimDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete claim'**
  String get claimDelete;

  /// No description provided for @claimDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this claim and its fault photos?'**
  String get claimDeleteConfirm;

  /// No description provided for @claimCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Not OK: {text}'**
  String claimCheckFailed(String text);

  /// No description provided for @claimPackTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranty claim file'**
  String get claimPackTitle;

  /// No description provided for @claimPackAction.
  ///
  /// In en, this message translates to:
  /// **'Export claim file'**
  String get claimPackAction;

  /// No description provided for @claimPackMainWarranty.
  ///
  /// In en, this message translates to:
  /// **'Main warranty'**
  String get claimPackMainWarranty;

  /// No description provided for @claimPackWarning.
  ///
  /// In en, this message translates to:
  /// **'This file contains the serial number, the receipt and your fault photos. Share it only with the maker or the shop.'**
  String get claimPackWarning;

  /// No description provided for @claimPackSave.
  ///
  /// In en, this message translates to:
  /// **'Save to device'**
  String get claimPackSave;

  /// No description provided for @claimLookup.
  ///
  /// In en, this message translates to:
  /// **'Check the warranty on the maker\'s site'**
  String get claimLookup;

  /// No description provided for @claimLookupHint.
  ///
  /// In en, this message translates to:
  /// **'Your serial number is copied for you'**
  String get claimLookupHint;

  /// No description provided for @serviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Service history'**
  String get serviceTitle;

  /// No description provided for @serviceRow.
  ///
  /// In en, this message translates to:
  /// **'Service history ({count})'**
  String serviceRow(int count);

  /// No description provided for @serviceEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No repairs yet'**
  String get serviceEmptyTitle;

  /// No description provided for @serviceEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Record a repair to keep its date, cost and bill with this item.'**
  String get serviceEmptyBody;

  /// No description provided for @repairTitle.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get repairTitle;

  /// No description provided for @repairAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a repair'**
  String get repairAdd;

  /// No description provided for @repairFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Repair date'**
  String get repairFieldDate;

  /// No description provided for @repairFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'What was done'**
  String get repairFieldDescription;

  /// No description provided for @repairDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'For example: replaced the power board'**
  String get repairDescriptionHint;

  /// No description provided for @repairErrDescription.
  ///
  /// In en, this message translates to:
  /// **'Describe what was done'**
  String get repairErrDescription;

  /// No description provided for @repairMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'Add details'**
  String get repairMoreDetails;

  /// No description provided for @repairFieldProvider.
  ///
  /// In en, this message translates to:
  /// **'Repaired by'**
  String get repairFieldProvider;

  /// No description provided for @repairFieldCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get repairFieldCost;

  /// No description provided for @repairFieldWarrantyEnd.
  ///
  /// In en, this message translates to:
  /// **'Repair warranty until'**
  String get repairFieldWarrantyEnd;

  /// No description provided for @repairErrWarrantyEnd.
  ///
  /// In en, this message translates to:
  /// **'Must be on or after the repair date'**
  String get repairErrWarrantyEnd;

  /// No description provided for @repairWarrantyUntil.
  ///
  /// In en, this message translates to:
  /// **'Repair warranty until {date}'**
  String repairWarrantyUntil(String date);

  /// No description provided for @repairBillsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String repairBillsCount(int count, int max);

  /// No description provided for @repairAddBill.
  ///
  /// In en, this message translates to:
  /// **'Add a bill'**
  String get repairAddBill;

  /// No description provided for @repairSaved.
  ///
  /// In en, this message translates to:
  /// **'Repair saved'**
  String get repairSaved;

  /// No description provided for @repairDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete repair'**
  String get repairDelete;

  /// No description provided for @repairDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this repair and its bills?'**
  String get repairDeleteConfirm;

  /// No description provided for @claimRecordRepairTitle.
  ///
  /// In en, this message translates to:
  /// **'Record the repair?'**
  String get claimRecordRepairTitle;

  /// No description provided for @claimRecordRepairBody.
  ///
  /// In en, this message translates to:
  /// **'Keep the date, the cost and the bill of this repair with the item.'**
  String get claimRecordRepairBody;

  /// No description provided for @claimRecordRepairSkip.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get claimRecordRepairSkip;

  /// No description provided for @notifRepairTitle.
  ///
  /// In en, this message translates to:
  /// **'Repair warranty ends soon'**
  String get notifRepairTitle;

  /// No description provided for @notifRepairTitleToday.
  ///
  /// In en, this message translates to:
  /// **'Repair warranty ends today'**
  String get notifRepairTitleToday;

  /// No description provided for @notifRepairBody.
  ///
  /// In en, this message translates to:
  /// **'{item}: the repair is covered until {date}.'**
  String notifRepairBody(String item, String date);

  /// No description provided for @repairRemindPro.
  ///
  /// In en, this message translates to:
  /// **'Get reminded with Premium'**
  String get repairRemindPro;

  /// No description provided for @benefitMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Unlimited maintenance plans'**
  String get benefitMaintenance;

  /// No description provided for @maintTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get maintTitle;

  /// No description provided for @maintRow.
  ///
  /// In en, this message translates to:
  /// **'Maintenance ({count})'**
  String maintRow(int count);

  /// No description provided for @maintSuggestRow.
  ///
  /// In en, this message translates to:
  /// **'See what this item needs regularly'**
  String get maintSuggestRow;

  /// No description provided for @maintSuggestHint.
  ///
  /// In en, this message translates to:
  /// **'Suggestions – you can change them'**
  String get maintSuggestHint;

  /// No description provided for @maintAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get maintAdd;

  /// No description provided for @maintAddOwn.
  ///
  /// In en, this message translates to:
  /// **'Add another task'**
  String get maintAddOwn;

  /// No description provided for @maintAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {title}'**
  String maintAdded(String title);

  /// No description provided for @maintEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No maintenance planned'**
  String get maintEmptyTitle;

  /// No description provided for @maintEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a task that comes back, such as cleaning or a check.'**
  String get maintEmptyBody;

  /// No description provided for @maintRecordDate.
  ///
  /// In en, this message translates to:
  /// **'Date done'**
  String get maintRecordDate;

  /// No description provided for @maintRecordPlace.
  ///
  /// In en, this message translates to:
  /// **'Done by'**
  String get maintRecordPlace;

  /// No description provided for @maintRecordDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete maintenance record'**
  String get maintRecordDelete;

  /// No description provided for @maintRecordDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this maintenance record? The plan stays.'**
  String get maintRecordDeleteConfirm;

  /// No description provided for @taskAcFilter.
  ///
  /// In en, this message translates to:
  /// **'Clean the air filter'**
  String get taskAcFilter;

  /// No description provided for @taskAcService.
  ///
  /// In en, this message translates to:
  /// **'Full air conditioner service'**
  String get taskAcService;

  /// No description provided for @taskWaterFilter.
  ///
  /// In en, this message translates to:
  /// **'Replace the water filter'**
  String get taskWaterFilter;

  /// No description provided for @taskWaterTank.
  ///
  /// In en, this message translates to:
  /// **'Clean the water tank'**
  String get taskWaterTank;

  /// No description provided for @taskWasherDrum.
  ///
  /// In en, this message translates to:
  /// **'Clean the drum'**
  String get taskWasherDrum;

  /// No description provided for @taskWasherFilter.
  ///
  /// In en, this message translates to:
  /// **'Clean the drain filter'**
  String get taskWasherFilter;

  /// No description provided for @taskFridgeSeal.
  ///
  /// In en, this message translates to:
  /// **'Clean the door seal'**
  String get taskFridgeSeal;

  /// No description provided for @taskFridgeCoil.
  ///
  /// In en, this message translates to:
  /// **'Clean the condenser coils'**
  String get taskFridgeCoil;

  /// No description provided for @taskTyres.
  ///
  /// In en, this message translates to:
  /// **'Check the tyres'**
  String get taskTyres;

  /// No description provided for @taskVehicleService.
  ///
  /// In en, this message translates to:
  /// **'Regular vehicle service'**
  String get taskVehicleService;

  /// No description provided for @taskLaptopVents.
  ///
  /// In en, this message translates to:
  /// **'Clean the cooling vents'**
  String get taskLaptopVents;

  /// No description provided for @calendarAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get calendarAdd;

  /// No description provided for @calendarEventTitle.
  ///
  /// In en, this message translates to:
  /// **'{item}: warranty ends'**
  String calendarEventTitle(String item);

  /// No description provided for @calendarTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'{item}: {task}'**
  String calendarTaskTitle(String item, String task);

  /// No description provided for @notifAutoBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup is not working'**
  String get notifAutoBackupTitle;

  /// No description provided for @notifAutoBackupBodyAction.
  ///
  /// In en, this message translates to:
  /// **'Open the app to choose the backup folder again or enter the backup password.'**
  String get notifAutoBackupBodyAction;

  /// No description provided for @notifAutoBackupBodyWaiting.
  ///
  /// In en, this message translates to:
  /// **'No backup could be saved for 3 days. Open the app to check the backup folder.'**
  String get notifAutoBackupBodyWaiting;

  /// No description provided for @benefitAutoBackup.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups, several versions kept'**
  String get benefitAutoBackup;

  /// No description provided for @autoBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get autoBackupTitle;

  /// No description provided for @autoBackupRowOff.
  ///
  /// In en, this message translates to:
  /// **'Saves backups by itself to a folder you choose'**
  String get autoBackupRowOff;

  /// No description provided for @autoBackupRowPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get autoBackupRowPaused;

  /// No description provided for @autoBackupRowNotWorking.
  ///
  /// In en, this message translates to:
  /// **'Not working'**
  String get autoBackupRowNotWorking;

  /// No description provided for @autoBackupIntro.
  ///
  /// In en, this message translates to:
  /// **'Smart Warranty saves an encrypted backup to a folder you choose, daily or weekly, when your data has changed. Nobody can open the files without your password.'**
  String get autoBackupIntro;

  /// No description provided for @autoBackupPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Paused after the encryption key was reset'**
  String get autoBackupPausedTitle;

  /// No description provided for @autoBackupPausedBody.
  ///
  /// In en, this message translates to:
  /// **'The backups already in the folder still hold your photos and receipts. Restore one first if you need them: new backups will push the old ones out.'**
  String get autoBackupPausedBody;

  /// No description provided for @autoBackupResume.
  ///
  /// In en, this message translates to:
  /// **'Continue backing up'**
  String get autoBackupResume;

  /// No description provided for @autoBackupNoPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Paused because Premium has ended'**
  String get autoBackupNoPremiumTitle;

  /// No description provided for @autoBackupNoPremiumBody.
  ///
  /// In en, this message translates to:
  /// **'Your folder, your password and the saved backups are kept. Automatic backups start again when you renew Premium.'**
  String get autoBackupNoPremiumBody;

  /// No description provided for @autoBackupFolderLostTitle.
  ///
  /// In en, this message translates to:
  /// **'The backup folder cannot be reached'**
  String get autoBackupFolderLostTitle;

  /// No description provided for @autoBackupFolderLostBody.
  ///
  /// In en, this message translates to:
  /// **'The app no longer has access to the folder, or the folder was removed. Choose a folder again. Your password stays the same.'**
  String get autoBackupFolderLostBody;

  /// No description provided for @autoBackupKeyLostTitle.
  ///
  /// In en, this message translates to:
  /// **'Set the backup password again'**
  String get autoBackupKeyLostTitle;

  /// No description provided for @autoBackupKeyLostBody.
  ///
  /// In en, this message translates to:
  /// **'This phone no longer holds the key of your automatic backups. Set the password again to go on.'**
  String get autoBackupKeyLostBody;

  /// No description provided for @autoBackupFailingBody.
  ///
  /// In en, this message translates to:
  /// **'No backup could be saved for several days. Check that the folder still exists and has free space, then back up now.'**
  String get autoBackupFailingBody;

  /// No description provided for @autoBackupRetrying.
  ///
  /// In en, this message translates to:
  /// **'The last backup could not be saved. The app will try again by itself.'**
  String get autoBackupRetrying;

  /// No description provided for @autoBackupOnDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'The backups are on this phone itself'**
  String get autoBackupOnDeviceTitle;

  /// No description provided for @autoBackupOnDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'If the phone is lost or breaks, they are lost with it. Choose a folder on a memory card, or one that another app syncs to the cloud, or save a backup somewhere else from time to time.'**
  String get autoBackupOnDeviceBody;

  /// No description provided for @autoBackupVersions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 backup in the folder} other{{count} backups in the folder}}'**
  String autoBackupVersions(int count);

  /// No description provided for @autoBackupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get autoBackupNow;

  /// No description provided for @autoBackupRunning.
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get autoBackupRunning;

  /// No description provided for @autoBackupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get autoBackupSaved;

  /// No description provided for @autoBackupUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Already up to date'**
  String get autoBackupUpToDate;

  /// No description provided for @autoBackupBusy.
  ///
  /// In en, this message translates to:
  /// **'Another backup or restore is running. Try again in a moment.'**
  String get autoBackupBusy;

  /// No description provided for @autoBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be saved'**
  String get autoBackupFailed;

  /// No description provided for @autoBackupOptions.
  ///
  /// In en, this message translates to:
  /// **'Schedule and content'**
  String get autoBackupOptions;

  /// No description provided for @autoBackupFrequency.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get autoBackupFrequency;

  /// No description provided for @autoBackupDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get autoBackupDaily;

  /// No description provided for @autoBackupWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get autoBackupWeekly;

  /// No description provided for @autoBackupKeep.
  ///
  /// In en, this message translates to:
  /// **'Backups to keep'**
  String get autoBackupKeep;

  /// No description provided for @autoBackupKeepEstimate.
  ///
  /// In en, this message translates to:
  /// **'About {size} each × {count}'**
  String autoBackupKeepEstimate(String size, int count);

  /// No description provided for @autoBackupFolderSection.
  ///
  /// In en, this message translates to:
  /// **'Folder and password'**
  String get autoBackupFolderSection;

  /// No description provided for @autoBackupFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get autoBackupFolder;

  /// No description provided for @autoBackupChangeFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the folder?'**
  String get autoBackupChangeFolderTitle;

  /// No description provided for @autoBackupChangeFolderBody.
  ///
  /// In en, this message translates to:
  /// **'The backups in the current folder stay there. The app saves a full backup to the new folder.'**
  String get autoBackupChangeFolderBody;

  /// No description provided for @autoBackupChooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder'**
  String get autoBackupChooseFolder;

  /// No description provided for @autoBackupCheckPassword.
  ///
  /// In en, this message translates to:
  /// **'Check the password'**
  String get autoBackupCheckPassword;

  /// No description provided for @autoBackupCheckRight.
  ///
  /// In en, this message translates to:
  /// **'The password is right'**
  String get autoBackupCheckRight;

  /// No description provided for @autoBackupCheckWrong.
  ///
  /// In en, this message translates to:
  /// **'This is not the backup password'**
  String get autoBackupCheckWrong;

  /// No description provided for @autoBackupChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change the password'**
  String get autoBackupChangePassword;

  /// No description provided for @autoBackupChangePasswordNote.
  ///
  /// In en, this message translates to:
  /// **'The new password is for the backups made from now on. Those already in the folder still open with the old password.'**
  String get autoBackupChangePasswordNote;

  /// No description provided for @autoBackupPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get autoBackupPasswordChanged;

  /// No description provided for @autoBackupOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off automatic backup?'**
  String get autoBackupOffTitle;

  /// No description provided for @autoBackupOffBody.
  ///
  /// In en, this message translates to:
  /// **'The saved backups stay in the folder. To turn it on again, you set a password and choose a folder once more.'**
  String get autoBackupOffBody;

  /// No description provided for @autoBackupOffConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get autoBackupOffConfirm;

  /// No description provided for @autoBackupFolderHeading.
  ///
  /// In en, this message translates to:
  /// **'Choose where the backups go'**
  String get autoBackupFolderHeading;

  /// No description provided for @autoBackupFolderHintOwn.
  ///
  /// In en, this message translates to:
  /// **'Create or choose a folder of its own, for example Documents/SmartWarranty.'**
  String get autoBackupFolderHintOwn;

  /// No description provided for @autoBackupFolderHintSafe.
  ///
  /// In en, this message translates to:
  /// **'To stay safe if the phone is lost, choose a folder on a memory card, or one that another app syncs to the cloud.'**
  String get autoBackupFolderHintSafe;

  /// No description provided for @backupBannerBodyOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups are saved on this phone. Save one more backup somewhere else.'**
  String get backupBannerBodyOnDevice;

  /// No description provided for @autoBackupNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'No new backups are being saved until you take a look.'**
  String get autoBackupNoticeBody;

  /// No description provided for @autoBackupInvite.
  ///
  /// In en, this message translates to:
  /// **'Turn on automatic backup'**
  String get autoBackupInvite;

  /// No description provided for @diagnosticsAutoBackupError.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup error'**
  String get diagnosticsAutoBackupError;

  /// No description provided for @ownershipTitle.
  ///
  /// In en, this message translates to:
  /// **'Cost of ownership'**
  String get ownershipTitle;

  /// No description provided for @ownershipLocked.
  ///
  /// In en, this message translates to:
  /// **'See what your things really cost with Premium'**
  String get ownershipLocked;

  /// No description provided for @ownershipOpen.
  ///
  /// In en, this message translates to:
  /// **'See details'**
  String get ownershipOpen;

  /// No description provided for @ownershipSpent.
  ///
  /// In en, this message translates to:
  /// **'Total spent'**
  String get ownershipSpent;

  /// No description provided for @ownershipPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get ownershipPurchase;

  /// No description provided for @ownershipPerYear.
  ///
  /// In en, this message translates to:
  /// **'{amount} per year'**
  String ownershipPerYear(String amount);

  /// No description provided for @ownershipByYear.
  ///
  /// In en, this message translates to:
  /// **'Spending by year'**
  String get ownershipByYear;

  /// No description provided for @ownershipByCategory.
  ///
  /// In en, this message translates to:
  /// **'Spending by category'**
  String get ownershipByCategory;

  /// No description provided for @ownershipNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get ownershipNoDate;

  /// No description provided for @ownershipCovered.
  ///
  /// In en, this message translates to:
  /// **'{percent} of the purchase value is still under warranty'**
  String ownershipCovered(String percent);

  /// No description provided for @ownershipItems.
  ///
  /// In en, this message translates to:
  /// **'Items by cost per year'**
  String get ownershipItems;

  /// No description provided for @ownershipEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated current value'**
  String get ownershipEstimate;

  /// No description provided for @ownershipEstimateNote.
  ///
  /// In en, this message translates to:
  /// **'An estimate that lowers each price evenly over the lifetime of its category. It is not a valuation.'**
  String get ownershipEstimateNote;

  /// items is tileItems, e.g. "3 items".
  ///
  /// In en, this message translates to:
  /// **'{items} without a purchase date not estimated'**
  String ownershipUndated(String items);

  /// No description provided for @ownershipLifetimes.
  ///
  /// In en, this message translates to:
  /// **'Item lifetimes'**
  String get ownershipLifetimes;

  /// No description provided for @ownershipYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String ownershipYears(int count);

  /// No description provided for @ownershipRepairShare.
  ///
  /// In en, this message translates to:
  /// **'Repairs have cost {percent} of the purchase price. Compare with the price of a new one.'**
  String ownershipRepairShare(String percent);

  /// No description provided for @benefitOwnership.
  ///
  /// In en, this message translates to:
  /// **'Cost of ownership: repairs, maintenance and value'**
  String get benefitOwnership;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'ms',
    'nl',
    'pl',
    'pt',
    'ru',
    'th',
    'tr',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'ms':
      return AppLocalizationsMs();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'th':
      return AppLocalizationsTh();
    case 'tr':
      return AppLocalizationsTr();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
