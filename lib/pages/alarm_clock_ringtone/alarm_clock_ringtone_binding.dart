import 'package:get/get.dart';
import 'alarm_clock_ringtone_logic.dart';

class AlarmClockRingtoneBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AlarmClockRingtoneLogic>(() => AlarmClockRingtoneLogic());
  }
}
