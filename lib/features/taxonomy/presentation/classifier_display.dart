import 'package:material_ui/material_ui.dart';

import '../../../app/theme/phosphor_icons.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/utils/result.dart';
import '../domain/classifier.dart';

String unassignedLabel(AppLocalizations l, ClassifierKind kind) =>
    kind == ClassifierKind.room ? l.reportsNoRoom : l.uncategorized;

String classifierDisplayName(AppLocalizations l, Classifier c) =>
    classifierNameOf(l, c.id, c.name);

/// [name] is the stored name; null means the localized default for [id].
String classifierNameOf(AppLocalizations l, String id, String? name) {
  if (name != null) return name;
  return switch (id) {
    'sys_cat_television' => l.catTelevision,
    'sys_cat_mobile' => l.catMobile,
    'sys_cat_laptop' => l.catLaptop,
    'sys_cat_air_conditioner' => l.catAirConditioner,
    'sys_cat_washing_machine' => l.catWashingMachine,
    'sys_cat_refrigerator' => l.catRefrigerator,
    'sys_cat_water_purifier' => l.catWaterPurifier,
    'sys_cat_vehicle' => l.catVehicle,
    'sys_cat_electrical' => l.catElectrical,
    'sys_cat_furniture' => l.catFurniture,
    'sys_cat_tools' => l.catTools,
    'sys_cat_jewelry' => l.catJewelry,
    'sys_cat_other' => l.catOther,
    'sys_room_living' => l.roomLiving,
    'sys_room_bedroom' => l.roomBedroom,
    'sys_room_kitchen' => l.roomKitchen,
    'sys_room_bathroom' => l.roomBathroom,
    'sys_room_office' => l.roomOffice,
    'sys_room_garage' => l.roomGarage,
    'sys_room_balcony' => l.roomBalcony,
    _ => l.unnamedItem,
  };
}

const _icons = <String, IconData>{
  'television': AppIcons.television,
  'deviceMobile': AppIcons.deviceMobile,
  'laptop': AppIcons.laptop,
  'fan': AppIcons.fan,
  'washingMachine': AppIcons.washingMachine,
  'snowflake': AppIcons.snowflake,
  'drop': AppIcons.drop,
  'car': AppIcons.car,
  'lightning': AppIcons.lightning,
  'armchair': AppIcons.armchair,
  'wrench': AppIcons.wrench,
  'diamond': AppIcons.diamond,
  'package': AppIcons.package,
  'couch': AppIcons.couch,
  'bed': AppIcons.bed,
  'cookingPot': AppIcons.cookingPot,
  'bathtub': AppIcons.bathtub,
  'desk': AppIcons.desk,
  'garage': AppIcons.garage,
  'plant': AppIcons.plant,
  'house': AppIcons.house,
};

IconData classifierIcon(String key) => _icons[key] ?? AppIcons.package;

String classifierErrorText(AppLocalizations l, AppFailure failure) {
  if (failure is ValidationFailure && failure.errors.isNotEmpty) {
    return switch (failure.errors.first) {
      ClassifierError.nameRequired => l.errNameRequired,
      ClassifierError.nameTooLong => l.errNameTooLong,
      ClassifierError.nameDuplicate => l.errNameDuplicate,
      _ => l.errGeneric,
    };
  }
  return l.errGeneric;
}

String? classifierErrorOf(AppLocalizations l, Result<Object?> r) => switch (r) {
  Ok() => null,
  Err(:final failure) => classifierErrorText(l, failure),
};
