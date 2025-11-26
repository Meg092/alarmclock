import 'package:get/get.dart';
import 'alarm_clock_alarm_interval_edit_logic.dart';

class AlarmClockAlarmIntervalEditBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AlarmClockAlarmIntervalEditLogic>(() => AlarmClockAlarmIntervalEditLogic());
  }
}
