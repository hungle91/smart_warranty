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
  String get createNew => '+ Create new';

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
}
