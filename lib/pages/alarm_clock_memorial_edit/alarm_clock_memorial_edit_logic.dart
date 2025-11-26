import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../db_alarm_clock/db_alarm_clock.dart';
import '../../db_alarm_clock/memorial_day.dart';
import '../../utils/date_time_util.dart';

class AlarmClockMemorialEditLogic extends GetxController {
  final DatabaseService _dbService = Get.find<DatabaseService>();

  final title = ''.obs;
  final selectedDate = DateTime.now().obs;
  final note = ''.obs;

  MemorialDay? _editingMemorialDay;
  bool get isEditing => _editingMemorialDay != null;

  @override
  void onInit() {
    super.onInit();
    _initData();
  }

  void _initData() {
    final args = Get.arguments;
    if (args != null && args is MemorialDay) {
      _editingMemorialDay = args;
      title.value = args.title;
      final date = DateTimeUtil.parseDate(args.date);
      if (date != null) {
        selectedDate.value = date;
      }
      note.value = args.note ?? '';
    }
  }

  String get dateText {
    return DateFormat('yyyy-MM-dd').format(selectedDate.value);
  }

  String get formattedDateText {
    return DateFormat('MMM dd, yyyy').format(selectedDate.value);
  }

  Future<void> onDateTap() async {
    final picked = await showDatePicker(
      context: Get.context!,
      initialDate: selectedDate.value,
      firstDate: DateTime(1900),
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
      selectedDate.value = picked;
    }
  }

  Future<void> onSaveTap() async {
    try {
      if (title.value.trim().isEmpty) {
        Get.snackbar('Error', 'Please enter a name',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }

      final now = DateTimeUtil.getCurrentDateTime();
      final dateStr = DateTimeUtil.formatDate(selectedDate.value);

      if (isEditing && _editingMemorialDay?.id != null) {
        final updatedMemorialDay = _editingMemorialDay!.copyWith(
          title: title.value.trim(),
          date: dateStr,
          note: note.value.trim().isEmpty ? null : note.value.trim(),
          updatedAt: now,
        );
        await _dbService.updateMemorialDay(updatedMemorialDay);
        Get.back(result: true);
        Get.snackbar('Success', 'Memorial day updated successfully',
            snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 1));
      } else {
        final newMemorialDay = MemorialDay(
          title: title.value.trim(),
          date: dateStr,
          note: note.value.trim().isEmpty ? null : note.value.trim(),
          createdAt: now,
          updatedAt: now,
        );
        await _dbService.insertMemorialDay(newMemorialDay);
        Get.back(result: true);
        Get.snackbar('Success', 'Memorial day created successfully',
            snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 1));
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save memorial day: $e',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> onDeleteTap() async {
    if (!isEditing || _editingMemorialDay?.id == null) {
      Get.back();
      return;
    }

    try {
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          backgroundColor: const Color(0xFF1e293b),
          title: const Text('Delete Memorial Day', style: TextStyle(color: Colors.white)),
          content: Text('Are you sure you want to delete "${_editingMemorialDay!.title}"?',
              style: const TextStyle(color: Colors.white70)),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await _dbService.deleteMemorialDay(_editingMemorialDay!.id!);
        Get.back(result: true);
        Get.snackbar('Success', 'Memorial day deleted',
            snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 1));
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete memorial day: $e',
          snackPosition: SnackPosition.BOTTOM);
    }
  }
}
