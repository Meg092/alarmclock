import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../db_alarm_clock/db_alarm_clock.dart';
import '../../db_alarm_clock/memorial_day.dart';
import '../../utils/date_time_util.dart';

class AlarmClockMemorialLogic extends GetxController {
  final DatabaseService _dbService = Get.find<DatabaseService>();

  final memorialDays = <MemorialDay>[].obs;
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadMemorialDays();
  }

  Future<void> loadMemorialDays() async {
    try {
      isLoading.value = true;
      memorialDays.value = await _dbService.getMemorialDays();
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to load memorial days: $e',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  int calculateDaysUntil(String dateStr) {
    try {
      final targetDate = DateTimeUtil.parseDate(dateStr);
      if (targetDate == null) return 0;

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final target = DateTime(targetDate.year, targetDate.month, targetDate.day);

      var nextDate = target;
      if (nextDate.isBefore(today)) {
        nextDate = DateTime(target.year + 1, target.month, target.day);
      }

      final difference = nextDate.difference(today).inDays;
      return difference;
    } catch (e) {
      return 0;
    }
  }

  String formatDate(String dateStr) {
    try {
      final date = DateTimeUtil.parseDate(dateStr);
      if (date == null) return dateStr;
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  String getDaysText(int days) {
    if (days == 0) {
      return 'Today';
    } else if (days == 1) {
      return 'Tomorrow';
    } else if (days < 365) {
      return '$days days';
    } else {
      final years = days ~/ 365;
      final remainingDays = days % 365;
      if (remainingDays == 0) {
        return '$years year${years > 1 ? 's' : ''}';
      }
      return '$years year${years > 1 ? 's' : ''} $remainingDays days';
    }
  }

  void onMemorialDayTap(MemorialDay memorialDay) async {
    final result = await Get.toNamed('/alarm_clock_memorial_edit', arguments: memorialDay);
    if (result == true) {
      await loadMemorialDays();
    }
  }

  void onAddTap() async {
    final result = await Get.toNamed('/alarm_clock_memorial_edit');
    if (result == true) {
      await loadMemorialDays();
    }
  }

  Future<void> onDeleteTap(MemorialDay memorialDay) async {
    try {
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          backgroundColor: const Color(0xFF1e293b),
          title: const Text('Delete Memorial Day', style: TextStyle(color: Colors.white)),
          content: Text('Are you sure you want to delete "${memorialDay.title}"?',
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

      if (confirmed == true && memorialDay.id != null) {
        await _dbService.deleteMemorialDay(memorialDay.id!);
        await loadMemorialDays();
        Get.snackbar('Success', 'Memorial day deleted',
            snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 1));
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete memorial day: $e',
          snackPosition: SnackPosition.BOTTOM);
    }
  }
}
