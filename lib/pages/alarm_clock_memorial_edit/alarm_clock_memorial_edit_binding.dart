import 'package:get/get.dart';
import 'alarm_clock_memorial_edit_logic.dart';

class AlarmClockMemorialEditBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AlarmClockMemorialEditLogic>(() => AlarmClockMemorialEditLogic());
  }
}
