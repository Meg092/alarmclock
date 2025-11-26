import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../widgets/alarm_clock_bottom_tab_bar.dart';
import '../alarm_clock_alarm_list/alarm_clock_alarm_list_view.dart';
import '../alarm_clock_clock/alarm_clock_clock_view.dart';
import '../alarm_clock_clock/alarm_clock_clock_logic.dart';
import '../alarm_clock_tools_list/alarm_clock_tools_list_view.dart';
import '../alarm_clock_settings/alarm_clock_settings_view.dart';
import 'alarm_clock_tab_logic.dart';

class AlarmClockTabView extends GetView<AlarmClockTabLogic> {
  const AlarmClockTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final clockLogic = Get.isRegistered<AlarmClockClockLogic>()
          ? Get.find<AlarmClockClockLogic>()
          : null;

      final shouldHideBottomBar =
          controller.currentIndex.value == 1 &&
          clockLogic != null &&
          clockLogic.isFullScreen.value;

      return Scaffold(
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: const [
            AlarmClockAlarmListView(),
            AlarmClockClockView(),
            AlarmClockToolsListView(),
            AlarmClockSettingsView(),
          ],
        ),
        bottomNavigationBar: shouldHideBottomBar
            ? null
            : AlarmClockBottomTabBar(
                currentIndex: controller.currentIndex.value,
                onTap: controller.onTabTap,
              ),
      );
    });
  }
}
