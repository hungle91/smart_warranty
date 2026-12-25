/// A suggested task and how often to do it. [days] is a starting point the
/// user can change, not a maker's schedule.
enum MaintenanceTask {
  acFilter(90),
  acService(180),
  waterFilter(180),
  waterTank(180),
  washerDrum(30),
  washerFilter(90),
  fridgeSeal(90),
  fridgeCoil(180),
  tyres(30),
  vehicleService(180),
  laptopVents(180);

  const MaintenanceTask(this.days);

  final int days;
}

const _byCategory = {
  'sys_cat_air_conditioner': [
    MaintenanceTask.acFilter,
    MaintenanceTask.acService,
  ],
  'sys_cat_water_purifier': [
    MaintenanceTask.waterFilter,
    MaintenanceTask.waterTank,
  ],
  'sys_cat_washing_machine': [
    MaintenanceTask.washerDrum,
    MaintenanceTask.washerFilter,
  ],
  'sys_cat_refrigerator': [
    MaintenanceTask.fridgeSeal,
    MaintenanceTask.fridgeCoil,
  ],
  'sys_cat_vehicle': [MaintenanceTask.tyres, MaintenanceTask.vehicleService],
  'sys_cat_laptop': [MaintenanceTask.laptopVents],
};

/// Empty for a category without suggestions, or for none.
List<MaintenanceTask> maintenanceTasksOf(String? categoryId) =>
    _byCategory[categoryId] ?? const [];
