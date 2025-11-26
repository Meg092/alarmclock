import 'package:get/get.dart';

import 'alarm_clock_project_logic.dart';

class AlarmClockProjectBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      AlarmClockProjectLogic(),
      permanent: true,
    );
  }
}
