import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../widgets/alarm_clock_setting_row.dart';
import '../../widgets/alarm_clock_toggle_switch.dart';
import 'alarm_clock_alarm_interval_edit_logic.dart';

class AlarmClockAlarmIntervalEditView
    extends GetView<AlarmClockAlarmIntervalEditLogic> {
  const AlarmClockAlarmIntervalEditView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AlarmClockAlarmIntervalEditLogic());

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
          title: const Text('Interval Alarm'),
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
              _buildIntervalDisplay(),
              SizedBox(height: 32.h),
              _buildSlider(
                'Minutes',
                0,
                59,
                controller.minutes,
                controller.onMinutesUpdate,
              ),
              _buildSlider(
                'Hours',
                0,
                23,
                controller.hours,
                controller.onHoursUpdate,
              ),
              _buildSlider(
                'Days',
                0,
                30,
                controller.days,
                controller.onDaysUpdate,
              ),
              _buildSlider(
                'Months',
                0,
                12,
                controller.months,
                controller.onMonthsUpdate,
              ),
              SizedBox(height: 12.h),
              Obx(
                () => AlarmClockSettingRow(
                  label: 'Start Date',
                  value: DateFormat(
                    'yyyy-MM-dd',
                  ).format(controller.startDate.value),
                  trailing: FaIcon(
                    FontAwesomeIcons.chevronRight,
                    size: 12.sp,
                    color: AppColors.textDarkGray,
                  ),
                  isFirst: true,
                  onTap: controller.onStartDateTap,
                ),
              ),
              Obx(
                () => AlarmClockSettingRow(
                  label: 'Label',
                  value: controller.label.value,
                  trailing: FaIcon(
                    FontAwesomeIcons.chevronRight,
                    size: 12.sp,
                    color: AppColors.textDarkGray,
                  ),
                  onTap: controller.onLabelTap,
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
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIntervalDisplay() {
    return Obx(
      () => Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(20.w),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  FaIcon(
                    FontAwesomeIcons.clock,
                    size: 14.sp,
                    color: Color(0xFF00D9FF),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Alarm will ring every',
                    style: TextStyle(fontSize: 14.sp, color: Color(0xFF00D9FF)),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              controller.intervalDisplay,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.w300,
                color: AppColors.textWhite,
                letterSpacing: 0.5,
                height: 1.5,
              ),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider(
    String label,
    double min,
    double max,
    RxInt value,
    Function(double) onChanged,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 58.w,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textGray,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 6.h,
                activeTrackColor: AppColors.primary,
                inactiveTrackColor: const Color(0x4064748b),
                thumbColor: Colors.white,
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8.w),
                overlayShape: RoundSliderOverlayShape(overlayRadius: 16.w),
              ),
              child: Obx(
                () => Slider(
                  value: value.value.toDouble(),
                  min: min,
                  max: max,
                  onChanged: onChanged,
                ),
              ),
            ),
          ),
        ],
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
