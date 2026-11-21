class DefaultClassifier {
  const DefaultClassifier(this.id, this.iconKey);

  final String id;
  final String iconKey;
}

const defaultCategories = [
  DefaultClassifier('sys_cat_television', 'television'),
  DefaultClassifier('sys_cat_mobile', 'deviceMobile'),
  DefaultClassifier('sys_cat_laptop', 'laptop'),
  DefaultClassifier('sys_cat_air_conditioner', 'fan'),
  DefaultClassifier('sys_cat_washing_machine', 'washingMachine'),
  DefaultClassifier('sys_cat_refrigerator', 'snowflake'),
  DefaultClassifier('sys_cat_water_purifier', 'drop'),
  DefaultClassifier('sys_cat_vehicle', 'car'),
  DefaultClassifier('sys_cat_electrical', 'lightning'),
  DefaultClassifier('sys_cat_furniture', 'armchair'),
  DefaultClassifier('sys_cat_tools', 'wrench'),
  DefaultClassifier('sys_cat_jewelry', 'diamond'),
  DefaultClassifier('sys_cat_other', 'package'),
];

const defaultRooms = [
  DefaultClassifier('sys_room_living', 'couch'),
  DefaultClassifier('sys_room_bedroom', 'bed'),
  DefaultClassifier('sys_room_kitchen', 'cookingPot'),
  DefaultClassifier('sys_room_bathroom', 'bathtub'),
  DefaultClassifier('sys_room_office', 'desk'),
  DefaultClassifier('sys_room_garage', 'garage'),
  DefaultClassifier('sys_room_balcony', 'plant'),
];

const customCategoryIconKey = 'package';
const customRoomIconKey = 'house';
