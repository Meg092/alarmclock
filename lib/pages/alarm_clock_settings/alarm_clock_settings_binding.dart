import 'package:get/get.dart';
import 'alarm_clock_settings_logic.dart';

class AlarmClockSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AlarmClockSettingsLogic>(() => AlarmClockSettingsLogic());
  }
}
