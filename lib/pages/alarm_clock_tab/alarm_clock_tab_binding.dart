import 'package:get/get.dart';
import 'alarm_clock_tab_logic.dart';
import '../alarm_clock_alarm_list/alarm_clock_alarm_list_logic.dart';
import '../alarm_clock_clock/alarm_clock_clock_logic.dart';
import '../alarm_clock_tools_list/alarm_clock_tools_list_logic.dart';
import '../alarm_clock_settings/alarm_clock_settings_logic.dart';

class AlarmClockTabBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AlarmClockTabLogic>(() => AlarmClockTabLogic());
    Get.lazyPut<AlarmClockAlarmListLogic>(() => AlarmClockAlarmListLogic());
    Get.lazyPut<AlarmClockClockLogic>(() => AlarmClockClockLogic());
    Get.lazyPut<AlarmClockToolsListLogic>(() => AlarmClockToolsListLogic());
    Get.lazyPut<AlarmClockSettingsLogic>(() => AlarmClockSettingsLogic());
  }
}
