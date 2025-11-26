import 'package:get/get.dart';
import 'alarm_clock_memorial_logic.dart';

class AlarmClockMemorialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AlarmClockMemorialLogic>(() => AlarmClockMemorialLogic());
  }
}
