import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../db_alarm_clock/db_alarm_clock.dart';
import '../../db_alarm_clock/alarm.dart';
import '../../db_alarm_clock/ringtone.dart';
import '../../utils/date_time_util.dart';
import '../../services/alarm_check_service.dart';

class AlarmClockAlarmIntervalEditLogic extends GetxController {
  final DatabaseService _dbService = Get.find<DatabaseService>();

  final months = 0.obs;
  final days = 0.obs;
  final hours = 0.obs;
  final minutes = 0.obs;

  final startDate = DateTime.now().obs;
  final label = 'Alarm'.obs;
  final selectedRingtoneId = ''.obs;
  final vibrate = true.obs;

  final ringtones = <Ringtone>[].obs;
  final isLoading = true.obs;

  Alarm? _editingAlarm;
  bool get isEditing => _editingAlarm != null;

  @override
  void onInit() {
    super.onInit();
    _initData();
  }

  Future<void> _initData() async {
    try {
      isLoading.value = true;

      final args = Get.arguments;
      if (args != null && args is Alarm) {
        _editingAlarm = args;
        hours.value = args.hour;
        minutes.value = args.minute;
        months.value = args.month ?? 0;
        days.value = args.day ?? 0;
        label.value = args.label;
        selectedRingtoneId.value = args.ringtoneId;
        vibrate.value = args.vibrate;

        if (args.startDate != null) {
          final date = DateTimeUtil.parseDate(args.startDate!);
          if (date != null) {
            startDate.value = date;
          }
        }
      } else {
        final defaultRingtone = await _dbService.getDefaultRingtone();
        if (defaultRingtone != null) {
          selectedRingtoneId.value = defaultRingtone.id.toString();
        }
      }

      ringtones.value = await _dbService.getRingtones();
      if (ringtones.isEmpty) {
        Get.snackbar(
          'Warning',
          'No ringtones available',
          snackPosition: SnackPosition.BOTTOM,
        );
      }

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to load data: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  String get intervalDisplay {
    final parts = <String>[];
    if (months.value > 0) {
      parts.add('${months.value} Month${months.value > 1 ? 's' : ''}');
    }
    if (days.value > 0) {
      parts.add('${days.value} Day${days.value > 1 ? 's' : ''}');
    }
    if (hours.value > 0) {
      parts.add('${hours.value} Hour${hours.value > 1 ? 's' : ''}');
    }
    if (minutes.value > 0) {
      parts.add('${minutes.value} Min${minutes.value > 1 ? 's' : ''}');
    }
    if (parts.isEmpty) {
      return '0 Month 0 Day 0 Hour 0 Min';
    }
    return parts.join(' ');
  }

  String get timeRemaining {
    final totalMinutes =
        months.value * 30 * 24 * 60 +
        days.value * 24 * 60 +
        hours.value * 60 +
        minutes.value;
    if (totalMinutes == 0) {
      return 'Please set interval';
    }
    final totalHours = totalMinutes ~/ 60;
    final remainingMinutes = totalMinutes % 60;
    if (totalHours > 24) {
      final totalDays = totalHours ~/ 24;
      final remainingHours = totalHours % 24;
      return 'Alarm will ring every $totalDays day${totalDays > 1 ? 's' : ''} $remainingHours hour${remainingHours > 1 ? 's' : ''} $remainingMinutes min${remainingMinutes > 1 ? 's' : ''}';
    }
    return 'Alarm will ring every $totalHours hour${totalHours > 1 ? 's' : ''} $remainingMinutes min${remainingMinutes > 1 ? 's' : ''}';
  }

  String get ringtoneText {
    if (selectedRingtoneId.value.isEmpty) {
      return 'Default';
    }
    final ringtone = ringtones.firstWhereOrNull(
      (r) => r.id.toString() == selectedRingtoneId.value,
    );
    return ringtone?.name ?? 'Default';
  }

  void onMonthsUpdate(double value) {
    months.value = value.round();
  }

  void onDaysUpdate(double value) {
    days.value = value.round();
  }

  void onHoursUpdate(double value) {
    hours.value = value.round();
  }

  void onMinutesUpdate(double value) {
    minutes.value = value.round();
  }

  Future<void> onStartDateTap() async {
    final picked = await showDatePicker(
      context: Get.context!,
      initialDate: startDate.value,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF00D9FF),
              onPrimary: Colors.white,
              surface: Color(0xFF1e293b),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      startDate.value = picked;
    }
  }

  void onLabelTap() {
    final textController = TextEditingController(text: label.value);
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1e293b),
        title: const Text('Label', style: TextStyle(color: Colors.white)),
        content: TextField(
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Enter alarm label',
            hintStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          controller: textController,
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              label.value = value.trim();
            }
            Get.back();
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () {
              if (textController.text.trim().isNotEmpty) {
                label.value = textController.text.trim();
              }
              Get.back();
            },
            child: const Text('OK', style: TextStyle(color: Color(0xFF00D9FF))),
          ),
        ],
      ),
    );
  }

  void onRingtoneTap() async {
    final result = await Get.toNamed(
      '/alarm_clock_ringtone',
      arguments: {'selectedId': selectedRingtoneId.value},
    );
    if (result != null && result is int) {
      selectedRingtoneId.value = result.toString();
    }
  }

  Future<void> onSaveTap() async {
    try {
      if (label.value.trim().isEmpty) {
        label.value = 'Alarm';
      }

      final totalMinutes =
          months.value * 30 * 24 * 60 +
          days.value * 24 * 60 +
          hours.value * 60 +
          minutes.value;
      if (totalMinutes == 0) {
        Get.snackbar(
          'Error',
          'Please set a valid interval',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      if (selectedRingtoneId.value.isEmpty && ringtones.isNotEmpty) {
        selectedRingtoneId.value = ringtones.first.id.toString();
      }

      final now = DateTimeUtil.getCurrentDateTime();
      final startDateStr = DateTimeUtil.formatDate(startDate.value);

      if (isEditing && _editingAlarm?.id != null) {
        final updatedAlarm = _editingAlarm!.copyWith(
          month: months.value,
          day: days.value,
          hour: hours.value,
          minute: minutes.value,
          label: label.value,
          startDate: startDateStr,
          ringtoneId: selectedRingtoneId.value,
          vibrate: vibrate.value,
          updatedAt: now,
        );
        await _dbService.updateAlarm(updatedAlarm);
        try {
          Get.find<AlarmCheckService>().updateAlarm(updatedAlarm);
        } catch (e) {
        }
        Get.back(result: true);
        Get.snackbar(
          'Success',
          'Interval alarm updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 1),
        );
      } else {
        final newAlarm = Alarm(
          type: AlarmType.interval,
          month: months.value,
          day: days.value,
          hour: hours.value,
          minute: minutes.value,
          label: label.value,
          startDate: startDateStr,
          ringtoneId: selectedRingtoneId.value,
          vibrate: vibrate.value,
          enabled: true,
          skipOnce: false,
          createdAt: now,
          updatedAt: now,
        );
        final alarmId = await _dbService.insertAlarm(newAlarm);
        try {
          final alarmWithId = newAlarm.copyWith(id: alarmId);
          Get.find<AlarmCheckService>().addAlarm(alarmWithId);
        } catch (e) {
        }
        Get.back(result: true);
        Get.snackbar(
          'Success',
          'Interval alarm created successfully',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 1),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save alarm: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> onDeleteTap() async {
    if (!isEditing || _editingAlarm?.id == null) {
      Get.back();
      return;
    }

    try {
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          backgroundColor: const Color(0xFF1e293b),
          title: const Text(
            'Delete Alarm',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'Are you sure you want to delete "${_editingAlarm!.label}"?',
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

      if (confirmed == true) {
        await _dbService.deleteAlarm(_editingAlarm!.id!);
        try {
          Get.find<AlarmCheckService>().removeAlarm(_editingAlarm!.id!);
        } catch (e) {
        }
        Get.back(result: true);
        Get.snackbar(
          'Success',
          'Alarm deleted',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 1),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete alarm: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
