import 'package:get/get.dart';
import 'alarm_clock_alarm_list_logic.dart';

class AlarmClockAlarmListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AlarmClockAlarmListLogic>(() => AlarmClockAlarmListLogic());
  }
}
