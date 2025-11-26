import 'package:get/get.dart';
import 'alarm_clock_clock_logic.dart';

class AlarmClockClockBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AlarmClockClockLogic>(() => AlarmClockClockLogic());
  }
}
