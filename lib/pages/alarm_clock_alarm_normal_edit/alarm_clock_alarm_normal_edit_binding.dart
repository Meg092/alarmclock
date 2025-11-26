import 'package:get/get.dart';
import 'alarm_clock_alarm_normal_edit_logic.dart';

class AlarmClockAlarmNormalEditBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AlarmClockAlarmNormalEditLogic>(() => AlarmClockAlarmNormalEditLogic());
  }
}
