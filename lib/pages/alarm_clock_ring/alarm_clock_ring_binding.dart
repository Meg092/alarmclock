import 'package:get/get.dart';
import 'alarm_clock_ring_logic.dart';

class AlarmClockRingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AlarmClockRingLogic());
  }
}
