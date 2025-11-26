import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../db_alarm_clock/db_alarm_clock.dart';
import '../../db_alarm_clock/alarm.dart';
import '../../db_alarm_clock/ringtone.dart';
import '../../utils/date_time_util.dart';
import '../../services/alarm_check_service.dart';

class AlarmClockAlarmNormalEditLogic extends GetxController {
  final DatabaseService _dbService = Get.find<DatabaseService>();

  final selectedHour = 14.obs;
  final selectedMinute = 56.obs;
  final label = 'Alarm'.obs;
  final repeatRule = RepeatRule.daily.obs;
  final selectedRingtoneId = ''.obs;
  final vibrate = true.obs;

  final ringtones = <Ringtone>[].obs;
  final isLoading = true.obs;

  late FixedExtentScrollController hourScrollController;
  late FixedExtentScrollController minuteScrollController;

  Alarm? _editingAlarm;
  bool get isEditing => _editingAlarm != null;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;
    if (args != null && args is Alarm) {
      _editingAlarm = args;
      selectedHour.value = args.hour;
      selectedMinute.value = args.minute;
      label.value = args.label;
      repeatRule.value = args.repeatRule ?? RepeatRule.daily;
      selectedRingtoneId.value = args.ringtoneId;
      vibrate.value = args.vibrate;
    } else {
      final now = DateTime.now();
      selectedHour.value = now.hour;
      selectedMinute.value = now.minute;
    }

    hourScrollController = FixedExtentScrollController(
      initialItem: selectedHour.value,
    );
    minuteScrollController = FixedExtentScrollController(
      initialItem: selectedMinute.value,
    );

    _initData();
  }

  @override
  void onClose() {
    hourScrollController.dispose();
    minuteScrollController.dispose();
    super.onClose();
  }

  Future<void> _initData() async {
    try {
      isLoading.value = true;

      if (!isEditing) {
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

  String get repeatText {
    switch (repeatRule.value) {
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

  String get ringtoneText {
    if (selectedRingtoneId.value.isEmpty) {
      return 'Default';
    }
    final ringtone = ringtones.firstWhereOrNull(
      (r) => r.id.toString() == selectedRingtoneId.value,
    );
    return ringtone?.name ?? 'Default';
  }

  String get timeRemaining {
    final now = DateTime.now();
    var alarmTime = DateTime(
      now.year,
      now.month,
      now.day,
      selectedHour.value,
      selectedMinute.value,
    );

    if (alarmTime.isBefore(now)) {
      alarmTime = alarmTime.add(const Duration(days: 1));
    }

    final diff = alarmTime.difference(now);
    final hours = diff.inHours;
    final minutes = diff.inMinutes.remainder(60);

    return 'Alarm will ring in $hours hours $minutes minutes';
  }

  void onHourUpdate(int hour) {
    selectedHour.value = hour;
  }

  void onMinuteUpdate(int minute) {
    selectedMinute.value = minute;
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

  void onRepeatTap() {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1e293b),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildRepeatOption('Once', RepeatRule.once),
              const SizedBox(height: 12),
              _buildRepeatOption('Everyday', RepeatRule.daily),
              const SizedBox(height: 12),
              _buildRepeatOption('Weekdays', RepeatRule.weekdays),
              const SizedBox(height: 12),
              _buildRepeatOption('Weekends', RepeatRule.weekends),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRepeatOption(String title, RepeatRule rule) {
    return Obx(
      () => GestureDetector(
        onTap: () {
          repeatRule.value = rule;
          Get.back();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: repeatRule.value == rule
                ? const Color(0x9900D9FF)
                : const Color(0x991e293b),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: repeatRule.value == rule
                  ? const Color(0xFF00D9FF)
                  : const Color(0x1AFFFFFF),
            ),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                color: repeatRule.value == rule ? Colors.white : Colors.white70,
              ),
            ),
          ),
        ),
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

      if (selectedRingtoneId.value.isEmpty && ringtones.isNotEmpty) {
        selectedRingtoneId.value = ringtones.first.id.toString();
      }

      final now = DateTimeUtil.getCurrentDateTime();

      if (isEditing && _editingAlarm?.id != null) {
        final updatedAlarm = _editingAlarm!.copyWith(
          hour: selectedHour.value,
          minute: selectedMinute.value,
          label: label.value,
          repeatRule: repeatRule.value,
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
          'Alarm updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 1),
        );
      } else {
        final newAlarm = Alarm(
          type: AlarmType.normal,
          hour: selectedHour.value,
          minute: selectedMinute.value,
          label: label.value,
          repeatRule: repeatRule.value,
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
          'Alarm created successfully',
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
