import 'package:get/get.dart';
import 'alarm_clock_pomodoro_logic.dart';

class AlarmClockPomodoroBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AlarmClockPomodoroLogic>(() => AlarmClockPomodoroLogic());
  }
}
