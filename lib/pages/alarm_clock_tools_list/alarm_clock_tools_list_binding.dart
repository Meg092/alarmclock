import 'package:get/get.dart';
import 'alarm_clock_tools_list_logic.dart';

class AlarmClockToolsListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AlarmClockToolsListLogic>(() => AlarmClockToolsListLogic());
  }
}
