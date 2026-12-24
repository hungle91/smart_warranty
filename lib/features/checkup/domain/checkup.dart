import '../../reminders/domain/notification_plan.dart';
import '../../reminders/domain/reminder.dart';

/// One thing to look at before the warranty ends. Each is worded as the good
/// state, so "OK" always means "yes, that is so".
enum CheckupPoint {
  screen,
  tvSpeakers,
  tvPorts,
  tvWifi,
  tvRemote,
  touch,
  battery,
  charging,
  soundAndCamera,
  keyboard,
  laptopPorts,
  laptopHeat,
  cooling,
  dripping,
  noise,
  smell,
  acRemote,
  washCycle,
  waterLeak,
  doorSeal,
  controls,
  fridgeCold,
  frost,
  lightAndPanel,
  likeNew,
  damage,
  movingParts,
  unusualSigns,
  accessories,
}

const _general = [
  CheckupPoint.likeNew,
  CheckupPoint.damage,
  CheckupPoint.movingParts,
  CheckupPoint.unusualSigns,
  CheckupPoint.accessories,
];

const _byCategory = {
  'sys_cat_television': [
    CheckupPoint.screen,
    CheckupPoint.tvSpeakers,
    CheckupPoint.tvPorts,
    CheckupPoint.tvWifi,
    CheckupPoint.tvRemote,
  ],
  'sys_cat_mobile': [
    CheckupPoint.screen,
    CheckupPoint.touch,
    CheckupPoint.battery,
    CheckupPoint.charging,
    CheckupPoint.soundAndCamera,
  ],
  'sys_cat_laptop': [
    CheckupPoint.screen,
    CheckupPoint.keyboard,
    CheckupPoint.battery,
    CheckupPoint.laptopPorts,
    CheckupPoint.laptopHeat,
  ],
  'sys_cat_air_conditioner': [
    CheckupPoint.cooling,
    CheckupPoint.dripping,
    CheckupPoint.noise,
    CheckupPoint.smell,
    CheckupPoint.acRemote,
  ],
  'sys_cat_washing_machine': [
    CheckupPoint.washCycle,
    CheckupPoint.waterLeak,
    CheckupPoint.noise,
    CheckupPoint.doorSeal,
    CheckupPoint.controls,
  ],
  'sys_cat_refrigerator': [
    CheckupPoint.fridgeCold,
    CheckupPoint.doorSeal,
    CheckupPoint.frost,
    CheckupPoint.noise,
    CheckupPoint.lightAndPanel,
  ],
};

/// The list for a category; the general one for any other, or for none.
List<CheckupPoint> checkupPointsOf(String? categoryId) =>
    _byCategory[categoryId] ?? _general;

/// The open warranty reminder of an item whose day has come, the one a
/// finished check-up closes. The planner keeps at most one.
ScheduledReminder? dueWarrantyReminder(
  Iterable<ScheduledReminder> reminders, {
  required String itemId,
  required int today,
}) {
  for (final s in reminders) {
    final r = s.reminder;
    if (r.itemId == itemId &&
        r.type == ReminderType.warrantyAuto &&
        r.isOpen &&
        r.dueDate <= today) {
      return s;
    }
  }
  return null;
}
