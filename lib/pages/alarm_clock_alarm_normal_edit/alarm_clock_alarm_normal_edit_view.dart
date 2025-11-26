import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_colors.dart';
import '../../widgets/alarm_clock_setting_row.dart';
import '../../widgets/alarm_clock_toggle_switch.dart';
import 'alarm_clock_alarm_normal_edit_logic.dart';

class AlarmClockAlarmNormalEditView
    extends GetView<AlarmClockAlarmNormalEditLogic> {
  const AlarmClockAlarmNormalEditView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AlarmClockAlarmNormalEditLogic());

    return Container(
      decoration: BoxDecoration(gradient: AppColors.bgGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: FaIcon(FontAwesomeIcons.chevronLeft, size: 24.sp),
            onPressed: () => Get.back(),
          ),
          title: const Text('Normal Alarm'),
          actions: [
            TextButton(
              onPressed: controller.onSaveTap,
              child: Text(
                'Save',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: const Color(0xFF00D9FF),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Column(
            children: [
              _buildTimePicker(),
              SizedBox(height: 20.h),
              Obx(
                () => Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FaIcon(
                        FontAwesomeIcons.clock,
                        size: 14.sp,
                        color: Color(0xFF00D9FF),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        controller.timeRemaining,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Color(0xFF00D9FF),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30.h),
              Obx(
                () => AlarmClockSettingRow(
                  label: 'Label',
                  value: controller.label.value,
                  trailing: FaIcon(
                    FontAwesomeIcons.chevronRight,
                    size: 12.sp,
                    color: AppColors.textDarkGray,
                  ),
                  isFirst: true,
                  onTap: controller.onLabelTap,
                ),
              ),
              Obx(
                () => AlarmClockSettingRow(
                  label: 'Repeat',
                  value: controller.repeatText,
                  trailing: FaIcon(
                    FontAwesomeIcons.chevronRight,
                    size: 12.sp,
                    color: AppColors.textDarkGray,
                  ),
                  onTap: controller.onRepeatTap,
                ),
              ),
              Obx(
                () => AlarmClockSettingRow(
                  label: 'Ringtone',
                  value: controller.ringtoneText,
                  trailing: FaIcon(
                    FontAwesomeIcons.chevronRight,
                    size: 12.sp,
                    color: AppColors.textDarkGray,
                  ),
                  onTap: controller.onRingtoneTap,
                ),
              ),
              Obx(
                () => AlarmClockSettingRow(
                  label: 'Vibrate',
                  trailing: AlarmClockToggleSwitch(
                    value: controller.vibrate.value,
                    onChanged: (value) => controller.vibrate.value = value,
                  ),
                  isLast: true,
                ),
              ),
              if (controller.isEditing) ...[
                SizedBox(height: 32.h),
                _buildDeleteButton(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimePicker() {
    return SizedBox(
      height: 150.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildScrollPicker(
                  24,
                  controller.selectedHour,
                  controller.hourScrollController,
                ),
                _buildTimeSeparator(),
                _buildScrollPicker(
                  60,
                  controller.selectedMinute,
                  controller.minuteScrollController,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSeparator() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5.w,
            height: 5.w,
            decoration: BoxDecoration(
              color: const Color(0xFF00D9FF),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00D9FF).withOpacity(0.4),
                  blurRadius: 8.w,
                  spreadRadius: 1.w,
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          Container(
            width: 5.w,
            height: 5.w,
            decoration: BoxDecoration(
              color: const Color(0xFF00D9FF),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00D9FF).withOpacity(0.4),
                  blurRadius: 8.w,
                  spreadRadius: 1.w,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScrollPicker(
    int itemCount,
    RxInt selectedValue,
    FixedExtentScrollController scrollController,
  ) {
    return SizedBox(
      width: 100.w,
      child: ListWheelScrollView.useDelegate(
        controller: scrollController,
        itemExtent: 44.h,
        diameterRatio: 2,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (index) {
          selectedValue.value = index;
        },
        childDelegate: ListWheelChildBuilderDelegate(
          builder: (context, index) {
            if (index < 0 || index >= itemCount) return null;
            return Obx(() {
              final isSelected = index == selectedValue.value;
              return Center(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    fontSize: isSelected ? 40.sp : 38.sp,
                    fontWeight: isSelected ? FontWeight.w500 : FontWeight.w300,
                    color: isSelected
                        ? AppColors.textWhite
                        : AppColors.textWhite.withOpacity(0.3),
                    letterSpacing: 2.w,
                  ),
                  child: Text(index.toString().padLeft(2, '0')),
                ),
              );
            });
          },
          childCount: itemCount,
        ),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return GestureDetector(
      onTap: controller.onDeleteTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: const Color(0x33EF4444),
          borderRadius: BorderRadius.circular(12.w),
          border: Border.all(color: const Color(0x4DEF4444), width: 1.w),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(
              FontAwesomeIcons.trash,
              size: 16.sp,
              color: const Color(0xFFEF4444),
            ),
            SizedBox(width: 8.w),
            Text(
              'Delete Alarm',
              style: TextStyle(
                fontSize: 16.sp,
                color: const Color(0xFFEF4444),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
