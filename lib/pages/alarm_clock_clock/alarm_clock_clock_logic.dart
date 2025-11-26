import 'dart:async';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../db_alarm_clock/db_alarm_clock.dart';

class AlarmClockClockLogic extends GetxController {
  final DatabaseService _dbService = Get.find<DatabaseService>();

  final now = DateTime.now().obs;
  Timer? _timer;

  final showSeconds = true.obs;
  final showUnits = true.obs;
  final use24HourFormat = true.obs;
  final showDate = true.obs;

  final isLandscape = false.obs;

  final isFullScreen = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
    _startTimer();
  }

  @override
  void onReady() {
    super.onReady();
    _loadSettings();
  }

  @override
  void onClose() {
    _timer?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.onClose();
  }

  void toggleFullScreen() {
    if (isLandscape.value) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    } else {
      isFullScreen.value = !isFullScreen.value;
      if (isFullScreen.value) {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      } else {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    }
  }

  void toggleOrientation() {
    if (isLandscape.value) {
      isLandscape.value = false;
      isFullScreen.value = false;
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    } else {
      isLandscape.value = true;
      isFullScreen.value = true;
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
  }

  Future<void> _loadSettings() async {
    try {
      final setting = await _dbService.getSetting();
      if (setting != null) {
        showSeconds.value = setting.showSeconds;
        showUnits.value = setting.showUnits;
        use24HourFormat.value = setting.is24Hour;
        showDate.value = setting.showDate;
      }
    } catch (e) {
      Get.log('加载时钟设置失败: $e');
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      now.value = DateTime.now();
    });
  }

  int get _displayHour {
    if (use24HourFormat.value) {
      return now.value.hour;
    } else {
      final hour = now.value.hour;
      if (hour == 0) return 12;
      if (hour > 12) return hour - 12;
      return hour;
    }
  }

  String get hour1 {
    final hour = _displayHour;
    return (hour ~/ 10).toString();
  }

  String get hour2 {
    final hour = _displayHour;
    return (hour % 10).toString();
  }

  String get minute1 => (now.value.minute ~/ 10).toString();
  String get minute2 => (now.value.minute % 10).toString();
  String get second1 => (now.value.second ~/ 10).toString();
  String get second2 => (now.value.second % 10).toString();

  String get amPm {
    if (use24HourFormat.value) return '';
    return now.value.hour < 12 ? 'AM' : 'PM';
  }

  String get dateString {
    if (!showDate.value) return '';

    final date = now.value;

    final solarDate = '${date.year}-${date.month}-${date.day}';

    final weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final weekday = weekdays[date.weekday - 1];

    return '$solarDate $weekday';
  }

  Future<void> refreshSettings() async {
    await _loadSettings();
  }
}
