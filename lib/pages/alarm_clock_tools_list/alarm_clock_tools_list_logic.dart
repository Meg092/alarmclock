import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter/material.dart';

class AlarmClockToolsListLogic extends GetxController {
  final tools = [
    {
      'name': 'Pomodoro',
      'description': 'Focus timer with breaks',
      'icon': FontAwesomeIcons.pepperHot,
      'gradient': const LinearGradient(
        colors: [Color(0xFFE01E5A), Color(0xFFc41446)],
      ),
      'route': '/alarm_clock_pomodoro',
    },
    {
      'name': 'Timer',
      'description': 'Stopwatch & Countdown',
      'icon': FontAwesomeIcons.hourglassHalf,
      'gradient': const LinearGradient(
        colors: [Color(0xFFFF6B6B), Color(0xFFee5a52)],
      ),
      'route': '/alarm_clock_timer',
    },
    {
      'name': 'Memorial Day',
      'description': 'Track important dates',
      'icon': FontAwesomeIcons.heart,
      'gradient': const LinearGradient(
        colors: [Color(0xFF00D9FF), Color(0xFF00b8d4)],
      ),
      'route': '/alarm_clock_memorial',
    },
  ];

  void onToolTap(String route) {
    Get.toNamed(route);
  }
}
