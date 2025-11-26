import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_colors.dart';
import '../../widgets/alarm_clock_toggle_switch.dart';
import '../../db_alarm_clock/alarm.dart';
import 'alarm_clock_alarm_list_logic.dart';

class AlarmClockAlarmListView extends GetView<AlarmClockAlarmListLogic> {
  const AlarmClockAlarmListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: AppColors.bgGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Alarm',
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.w300,
              color: AppColors.textWhite,
            ),
          ),
          centerTitle: false,
          actions: [
            Obx(() {
              final hasAlarms =
                  controller.normalAlarms.isNotEmpty ||
                  controller.intervalAlarms.isNotEmpty;
              if (!hasAlarms) {
                return const SizedBox.shrink();
              }
              return TextButton(
                onPressed: controller.toggleEditMode,
                child: Text(
                  controller.isEditMode.value ? 'Done' : 'Edit',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: controller.isEditMode.value
                        ? AppColors.primary
                        : AppColors.textWhite,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }),
          ],
        ),
        body: Stack(
          children: [
            Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              return RefreshIndicator(
                onRefresh: controller.loadAlarms,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 100.h),
                  child: Obx(() {
                    final hasNoAlarms =
                        controller.normalAlarms.isEmpty &&
                        controller.intervalAlarms.isEmpty;

                    if (hasNoAlarms) {
                      return _buildEmptyState();
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 24.h),
                        if (controller.normalAlarms.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionTitle('NORMAL ALARMS'),
                              SizedBox(height: 12.h),
                              ...controller.normalAlarms.map(
                                (alarm) => _buildAlarmCard(alarm),
                              ),
                            ],
                          ),
                        SizedBox(height: 24.h),
                        if (controller.intervalAlarms.isNotEmpty)
                          _buildIntervalAlarmsSection(),
                      ],
                    );
                  }),
                ),
              );
            }),
            Obx(() {
              if (!controller.isFabExpanded.value) {
                return const SizedBox.shrink();
              }
              return GestureDetector(
                onTap: () => controller.isFabExpanded.value = false,
                child: Container(color: Colors.black.withOpacity(0.3)),
              );
            }),
          ],
        ),
        floatingActionButton: Obx(() {
          final hasNoAlarms =
              controller.normalAlarms.isEmpty &&
              controller.intervalAlarms.isEmpty;
          final shouldHideFab = controller.isEditMode.value && !hasNoAlarms;
          return shouldHideFab
              ? const SizedBox.shrink()
              : _buildExpandableFab();
        }),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(fontSize: 14.sp, color: Colors.white, letterSpacing: 1),
    );
  }

  Widget _buildIntervalAlarmsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('INTERVAL ALARMS'),
        SizedBox(height: 12.h),
        ...controller.intervalAlarms
            .map((alarm) => _buildIntervalAlarmCard(alarm))
            .toList(),
      ],
    );
  }

  Widget _buildIntervalAlarmCard(Alarm alarm) {
    return Obx(() {
      final isEditMode = controller.isEditMode.value;

      return GestureDetector(
        onTap: () => controller.onAlarmCardTap(alarm),
        onLongPress: isEditMode
            ? null
            : () => controller.onDeleteAlarmTap(alarm),
        child: Container(
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16.w),
            border: Border.all(
              color: isEditMode
                  ? Colors.red.withOpacity(0.3)
                  : AppColors.border,
              width: isEditMode ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatIntervalAlarmDate(alarm),
                      style: TextStyle(
                        fontSize: 40.sp,
                        fontWeight: FontWeight.w300,
                        color: AppColors.textWhite,
                        letterSpacing: -1,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      alarm.label,
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: AppColors.textGray,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Padding(
                      padding: EdgeInsets.only(right: 8.w),
                      child: Text(
                        controller.formatRepeatRule(alarm),
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.textDarkGray,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isEditMode)
                Padding(
                  padding: EdgeInsets.only(left: 16.w, right: 8.w),
                  child: Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.red, width: 2),
                    ),
                    child: Icon(Icons.remove, color: Colors.red, size: 20.sp),
                  ),
                ),
              if (!isEditMode)
                Column(
                  children: [
                    AlarmClockToggleSwitch(
                      value: alarm.enabled,
                      onChanged: (value) => controller.onToggleAlarmTap(alarm),
                    ),
                    SizedBox(height: 12.h),
                    _buildSkipOnceButton(alarm),
                    SizedBox(height: 4.h),
                    _buildCountdownText(alarm),
                  ],
                ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildAlarmCard(Alarm alarm) {
    return Obx(() {
      final isEditMode = controller.isEditMode.value;

      return GestureDetector(
        onTap: () => controller.onAlarmCardTap(alarm),
        onLongPress: isEditMode
            ? null
            : () => controller.onDeleteAlarmTap(alarm),
        child: Container(
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16.w),
            border: Border.all(
              color: isEditMode
                  ? Colors.red.withOpacity(0.3)
                  : AppColors.border,
              width: isEditMode ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.formatTime(alarm.hour, alarm.minute),
                      style: TextStyle(
                        fontSize: 44.sp,
                        fontWeight: FontWeight.w300,
                        color: AppColors.textWhite,
                        letterSpacing: -1,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      alarm.label,
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: AppColors.textGray,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Padding(
                      padding: EdgeInsets.only(right: 8.w),
                      child: Text(
                        controller.formatRepeatRule(alarm),
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.textDarkGray,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isEditMode)
                Padding(
                  padding: EdgeInsets.only(left: 16.w, right: 8.w),
                  child: Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.red, width: 2),
                    ),
                    child: Icon(Icons.remove, color: Colors.red, size: 20.sp),
                  ),
                ),
              if (!isEditMode)
                Column(
                  children: [
                    AlarmClockToggleSwitch(
                      value: alarm.enabled,
                      onChanged: (value) => controller.onToggleAlarmTap(alarm),
                    ),
                    SizedBox(height: 24.h),
                    _buildSkipOnceButton(alarm),
                  ],
                ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 48.w, vertical: 120.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120.w,
              height: 120.w,
              decoration: BoxDecoration(
                color: AppColors.cardBg.withOpacity(0.3),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.border.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Center(
                child: FaIcon(
                  FontAwesomeIcons.clock,
                  size: 56.sp,
                  color: AppColors.textGray.withOpacity(0.5),
                ),
              ),
            ),
            SizedBox(height: 32.h),
            Text(
              'No normal alarms',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w300,
                color: AppColors.textWhite,
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'Tap the + button to create\nyour first alarm',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textDarkGray,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandableFab() {
    return Obx(() {
      final isExpanded = controller.isFabExpanded.value;

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (isExpanded) ...[
            _buildFabOption(
              label: 'Interval Alarm',
              onTap: controller.onAddIntervalAlarmTap,
              color: Color(0xFF7C3AED),
            ),
            SizedBox(height: 8.h),
            _buildFabOption(
              label: 'Normal Alarm',
              onTap: controller.onAddNormalAlarmTap,
              color: Color(0xFF059669),
            ),
            SizedBox(height: 12.h),
          ],
          GestureDetector(
            onTap: controller.toggleFabExpanded,
            child: Container(
              width: 64.w,
              height: 64.h,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF00D9FF), Color(0xFF00b8d4)],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.4),
                    blurRadius: 24,
                    offset: Offset(0, 8.h),
                  ),
                ],
              ),
              child: AnimatedRotation(
                turns: isExpanded ? 0.125 : 0,
                duration: const Duration(milliseconds: 200),
                child: Icon(Icons.add, color: Colors.white, size: 32.sp),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildFabOption({
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12.w),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 8,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  String _formatIntervalAlarmDate(Alarm alarm) {
    final monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    if (alarm.startDate != null) {
      final dateParts = alarm.startDate!.split('-');
      if (dateParts.length == 3) {
        final month = int.tryParse(dateParts[1]);
        final day = int.tryParse(dateParts[2]);
        if (month != null && day != null && month >= 1 && month <= 12) {
          return '${monthNames[month - 1]} $day';
        }
      }
    }
    return 'Not Set';
  }

  bool _isAlarmSkipped(Alarm alarm) {
    return alarm.skipOnce;
  }

  Alarm? _getLatestAlarm(int? alarmId) {
    if (alarmId == null) return null;

    final normalAlarm = controller.normalAlarms.firstWhereOrNull(
      (a) => a.id == alarmId,
    );
    if (normalAlarm != null) return normalAlarm;

    final intervalAlarm = controller.intervalAlarms.firstWhereOrNull(
      (a) => a.id == alarmId,
    );
    return intervalAlarm;
  }

  Widget _buildSkipOnceButton(Alarm alarm) {
    return Obx(() {
      final latestAlarm = _getLatestAlarm(alarm.id) ?? alarm;
      final isSkipped = _isAlarmSkipped(latestAlarm);

      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => controller.onSkipOnceTap(latestAlarm),
          borderRadius: BorderRadius.circular(12.w),
          child: Ink(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: isSkipped
                  ? AppColors.primary.withOpacity(0.2)
                  : const Color(0xCC1e293b),
              borderRadius: BorderRadius.circular(12.w),
              border: Border.all(
                color: isSkipped ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Text(
              'Skip Once',
              style: TextStyle(
                fontSize: 13.sp,
                color: isSkipped ? AppColors.primary : AppColors.textDarkGray,
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildCountdownText(Alarm alarm) {
    if (alarm.type != AlarmType.interval) {
      return const SizedBox.shrink();
    }

    return Obx(() {
      final seconds = controller.getCountdownSeconds(alarm.id);
      if (seconds == null || seconds < 0) {
        return const SizedBox.shrink();
      }

      return Text(
        'in ${seconds} seconds',
        style: TextStyle(
          fontSize: 12.sp,
          color: Colors.red,
          fontWeight: FontWeight.w500,
        ),
      );
    });
  }
}
