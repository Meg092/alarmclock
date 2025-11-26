import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../db_alarm_clock/db_alarm_clock.dart';
import '../../db_alarm_clock/alarm.dart';
import '../../utils/date_time_util.dart';
import '../../services/alarm_check_service.dart';

class AlarmClockAlarmListLogic extends GetxController {
  final DatabaseService _dbService = Get.find<DatabaseService>();

  final normalAlarms = <Alarm>[].obs;
  final intervalAlarms = <Alarm>[].obs;
  final isLoading = true.obs;
  final isEditMode = false.obs;
  final isFabExpanded = false.obs;

  Timer? _countdownTimer;
  final countdownMap = <int, int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadAlarms();
    _startCountdownTimer();
  }

  @override
  void onClose() {
    _countdownTimer?.cancel();
    super.onClose();
  }

  @override
  void onReady() {
    super.onReady();
    loadAlarms();
  }

  Future<void> loadAlarms() async {
    try {
      isLoading.value = true;
      final allAlarms = await _dbService.getAlarms();

      normalAlarms.value = allAlarms
          .where((a) => a.type == AlarmType.normal)
          .toList();
      intervalAlarms.value = allAlarms
          .where((a) => a.type == AlarmType.interval)
          .toList();

      if (normalAlarms.isEmpty && intervalAlarms.isEmpty && isEditMode.value) {
        isEditMode.value = false;
      }

      try {
        final alarmCheckService = Get.find<AlarmCheckService>();
        final allEnabledAlarms = allAlarms.where((a) => a.enabled).toList();
        alarmCheckService.updateAlarmList(allEnabledAlarms);
      } catch (e) {
      }

      isLoading.value = false;

      try {
        _updateCountdowns();
      } catch (e) {
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to load alarms: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  String formatTime(int hour, int minute) {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  String formatRepeatRule(Alarm alarm) {
    if (alarm.type == AlarmType.interval) {
      final parts = <String>[];
      if (alarm.month != null && alarm.month! > 0) {
        parts.add('${alarm.month} Month${alarm.month! > 1 ? 's' : ''}');
      }
      if (alarm.day != null && alarm.day! > 0) {
        parts.add('${alarm.day} Day${alarm.day! > 1 ? 's' : ''}');
      }
      if (alarm.hour > 0) {
        parts.add('${alarm.hour} Hour${alarm.hour > 1 ? 's' : ''}');
      }
      if (alarm.minute > 0) {
        parts.add('${alarm.minute} Min${alarm.minute > 1 ? 's' : ''}');
      }
      if (parts.isEmpty) {
        return 'Once';
      }
      return 'Every ${parts.join(' ')}';
    } else {
      if (alarm.repeatRule == null) {
        return 'Once';
      }
      switch (alarm.repeatRule!) {
        case RepeatRule.once:
          return 'Once';
        case RepeatRule.daily:
          return 'Everyday';
        case RepeatRule.weekdays:
          return 'Weekdays';
        case RepeatRule.weekends:
          return 'Weekends';
      }
    }
  }

  Future<void> onToggleAlarmTap(Alarm alarm) async {
    try {
      final updatedAlarm = alarm.copyWith(
        enabled: !alarm.enabled,
        updatedAt: DateTimeUtil.getCurrentDateTime(),
      );
      await _dbService.updateAlarm(updatedAlarm);
      try {
        Get.find<AlarmCheckService>().updateAlarm(updatedAlarm);
      } catch (e) {
      }
      await loadAlarms();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update alarm: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> onSkipOnceTap(Alarm alarm) async {
    try {
      final updatedAlarm = alarm.copyWith(
        skipOnce: !alarm.skipOnce,
        updatedAt: DateTimeUtil.getCurrentDateTime(),
      );

      await _dbService.updateAlarm(updatedAlarm);
      try {
        Get.find<AlarmCheckService>().updateAlarm(updatedAlarm);
      } catch (e) {
      }
      await loadAlarms();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to skip alarm: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> onDeleteAlarmTap(Alarm alarm) async {
    try {
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          backgroundColor: const Color(0xFF1e293b),
          title: const Text(
            'Delete Alarm',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'Are you sure you want to delete "${alarm.label}"?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );

      if (confirmed == true && alarm.id != null) {
        await _dbService.deleteAlarm(alarm.id!);
        try {
          Get.find<AlarmCheckService>().removeAlarm(alarm.id!);
        } catch (e) {
        }
        await loadAlarms();
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete alarm: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void toggleEditMode() {
    isEditMode.value = !isEditMode.value;
  }

  void onAlarmCardTap(Alarm alarm) async {
    if (isEditMode.value) {
      await onDeleteAlarmTap(alarm);
      return;
    }

    if (alarm.type == AlarmType.normal) {
      final result = await Get.toNamed(
        '/alarm_clock_alarm_normal_edit',
        arguments: alarm,
      );
      if (result == true) {
        await loadAlarms();
      }
    } else {
      final result = await Get.toNamed(
        '/alarm_clock_alarm_interval_edit',
        arguments: alarm,
      );
      if (result == true) {
        await loadAlarms();
      }
    }
  }

  void toggleFabExpanded() {
    isFabExpanded.value = !isFabExpanded.value;
  }

  Future<void> onAddNormalAlarmTap() async {
    isFabExpanded.value = false;
    final result = await Get.toNamed('/alarm_clock_alarm_normal_edit');
    if (result == true) {
      await loadAlarms();
    }
  }

  Future<void> onAddIntervalAlarmTap() async {
    isFabExpanded.value = false;
    final result = await Get.toNamed(
      '/alarm_clock_alarm_interval_edit',
    );
    if (result == true) {
      await loadAlarms();
    }
  }

  void _startCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateCountdowns();
    });
  }

  void _updateCountdowns() {
    try {
      final now = DateTime.now();
      final newCountdownMap = <int, int>{};

      final alarms = intervalAlarms.toList();
      for (final alarm in alarms) {
        if (alarm.id != null && alarm.enabled) {
          final seconds = _calculateNextTriggerSeconds(alarm, now);
          if (seconds != null && seconds >= 0) {
            newCountdownMap[alarm.id!] = seconds;
          }
        }
      }

      countdownMap.value = newCountdownMap;
    } catch (e) {
    }
  }

  int? _calculateNextTriggerSeconds(Alarm alarm, DateTime now) {
    if (alarm.startDate == null) {
      return null;
    }

    final startDate = DateTimeUtil.parseDate(alarm.startDate!);
    if (startDate == null) {
      return null;
    }

    final totalMinutes =
        (alarm.month ?? 0) * 30 * 24 * 60 +
        (alarm.day ?? 0) * 24 * 60 +
        alarm.hour * 60 +
        alarm.minute;

    if (totalMinutes == 0) {
      return null;
    }

    final interval = Duration(minutes: totalMinutes);

    var ringTime = startDate;

    while (ringTime.isBefore(now)) {
      ringTime = ringTime.add(interval);
    }

    if (ringTime.isBefore(now) || ringTime.isAtSameMomentAs(now)) {
      ringTime = ringTime.add(interval);
    }

    final diff = ringTime.difference(now);
    return diff.inSeconds;
  }

  int? getCountdownSeconds(int? alarmId) {
    if (alarmId == null) return null;
    return countdownMap[alarmId];
  }
}
