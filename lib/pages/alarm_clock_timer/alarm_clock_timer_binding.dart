import 'package:get/get.dart';
import 'alarm_clock_timer_logic.dart';

class AlarmClockTimerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AlarmClockTimerLogic>(() => AlarmClockTimerLogic());
  }
}
