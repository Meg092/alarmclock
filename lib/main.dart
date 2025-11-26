import 'package:alarm_clock/pages/alarm_clock_alarm_interval_edit/alarm_clock_alarm_interval_edit_binding.dart';
import 'package:alarm_clock/pages/alarm_clock_alarm_interval_edit/alarm_clock_alarm_interval_edit_view.dart';
import 'package:alarm_clock/pages/alarm_clock_alarm_list/alarm_clock_alarm_list_binding.dart';
import 'package:alarm_clock/pages/alarm_clock_alarm_list/alarm_clock_alarm_list_view.dart';
import 'package:alarm_clock/pages/alarm_clock_alarm_normal_edit/alarm_clock_alarm_normal_edit_binding.dart';
import 'package:alarm_clock/pages/alarm_clock_alarm_normal_edit/alarm_clock_alarm_normal_edit_view.dart';
import 'package:alarm_clock/pages/alarm_clock_clock/alarm_clock_clock_binding.dart';
import 'package:alarm_clock/pages/alarm_clock_clock/alarm_clock_clock_view.dart';
import 'package:alarm_clock/pages/alarm_clock_memorial/alarm_clock_memorial_binding.dart';
import 'package:alarm_clock/pages/alarm_clock_memorial/alarm_clock_memorial_view.dart';
import 'package:alarm_clock/pages/alarm_clock_memorial_edit/alarm_clock_memorial_edit_binding.dart';
import 'package:alarm_clock/pages/alarm_clock_memorial_edit/alarm_clock_memorial_edit_view.dart';
import 'package:alarm_clock/pages/alarm_clock_pomodoro/alarm_clock_pomodoro_binding.dart';
import 'package:alarm_clock/pages/alarm_clock_pomodoro/alarm_clock_pomodoro_view.dart';
import 'package:alarm_clock/pages/alarm_clock_project/alarm_clock_project_binding.dart';
import 'package:alarm_clock/pages/alarm_clock_project/alarm_clock_project_view.dart';
import 'package:alarm_clock/pages/alarm_clock_ring/alarm_clock_ring_binding.dart';
import 'package:alarm_clock/pages/alarm_clock_ring/alarm_clock_ring_view.dart';
import 'package:alarm_clock/pages/alarm_clock_ringtone/alarm_clock_ringtone_binding.dart';
import 'package:alarm_clock/pages/alarm_clock_ringtone/alarm_clock_ringtone_view.dart';
import 'package:alarm_clock/pages/alarm_clock_settings/alarm_clock_setting_feed.dart';
import 'package:alarm_clock/pages/alarm_clock_settings/alarm_clock_settings_binding.dart';
import 'package:alarm_clock/pages/alarm_clock_settings/alarm_clock_settings_view.dart';
import 'package:alarm_clock/pages/alarm_clock_tab/alarm_clock_tab_binding.dart';
import 'package:alarm_clock/pages/alarm_clock_tab/alarm_clock_tab_view.dart';
import 'package:alarm_clock/pages/alarm_clock_timer/alarm_clock_timer_binding.dart';
import 'package:alarm_clock/pages/alarm_clock_timer/alarm_clock_timer_view.dart';
import 'package:alarm_clock/pages/alarm_clock_tools_list/alarm_clock_tools_list_binding.dart';
import 'package:alarm_clock/pages/alarm_clock_tools_list/alarm_clock_tools_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'constants/app_theme.dart';
import 'db_alarm_clock/db_alarm_clock.dart';
import 'services/alarm_check_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  Get.put(DatabaseService());

  Get.put(AlarmCheckService());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<AlarmCheckService>().start();
    });

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Alarm Clock',
          theme: AppTheme.darkTheme,
          initialRoute: '/',
          getPages: Passs,
          defaultTransition: Transition.cupertino,
        );
      },
    );
  }
}
List<GetPage<dynamic>> Passs = [
  GetPage(
    name: '/',
    page: () => const AlarmClockProjectView(),
    binding: AlarmClockProjectBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/alarm_clock_tab',
    page: () => const AlarmClockTabView(),
    binding: AlarmClockTabBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/alarm_clock_alarm',
    page: () => const AlarmClockAlarmListView(),
    binding: AlarmClockAlarmListBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/alarm_clock_alarm_normal_edit',
    page: () => const AlarmClockAlarmNormalEditView(),
    binding: AlarmClockAlarmNormalEditBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/alarm_clock_alarm_interval_edit',
    page: () => const AlarmClockAlarmIntervalEditView(),
    binding: AlarmClockAlarmIntervalEditBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/alarm_clock_ring',
    page: () => const AlarmClockRingView(),
    binding: AlarmClockRingBinding(),
    transition: Transition.cupertino,
    popGesture: false,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/alarm_clock_feedback',
    page: () => AlarmClockSettingFeed(),
    transition: Transition.cupertino,
    popGesture: false,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/alarm_clock_clock',
    page: () => const AlarmClockClockView(),
    binding: AlarmClockClockBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),

  GetPage(
    name: '/alarm_clock_tools',
    page: () => const AlarmClockToolsListView(),
    binding: AlarmClockToolsListBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/alarm_clock_memorial',
    page: () => const AlarmClockMemorialView(),
    binding: AlarmClockMemorialBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/alarm_clock_memorial_edit',
    page: () => const AlarmClockMemorialEditView(),
    binding: AlarmClockMemorialEditBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/alarm_clock_pomodoro',
    page: () => const AlarmClockPomodoroView(),
    binding: AlarmClockPomodoroBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/alarm_clock_timer',
    page: () => const AlarmClockTimerView(),
    binding: AlarmClockTimerBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),

  GetPage(
    name: '/alarm_clock_settings',
    page: () => const AlarmClockSettingsView(),
    binding: AlarmClockSettingsBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/alarm_clock_ringtone',
    page: () => const AlarmClockRingtoneView(),
    binding: AlarmClockRingtoneBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
];