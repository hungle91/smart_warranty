import '../../../app/l10n/app_localizations.dart';
import '../domain/maintenance_task.dart';

String maintenanceTaskText(AppLocalizations l, MaintenanceTask task) =>
    switch (task) {
      MaintenanceTask.acFilter => l.taskAcFilter,
      MaintenanceTask.acService => l.taskAcService,
      MaintenanceTask.waterFilter => l.taskWaterFilter,
      MaintenanceTask.waterTank => l.taskWaterTank,
      MaintenanceTask.washerDrum => l.taskWasherDrum,
      MaintenanceTask.washerFilter => l.taskWasherFilter,
      MaintenanceTask.fridgeSeal => l.taskFridgeSeal,
      MaintenanceTask.fridgeCoil => l.taskFridgeCoil,
      MaintenanceTask.tyres => l.taskTyres,
      MaintenanceTask.vehicleService => l.taskVehicleService,
      MaintenanceTask.laptopVents => l.taskLaptopVents,
    };
