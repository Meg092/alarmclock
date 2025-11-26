import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_colors.dart';
import '../../widgets/alarm_clock_setting_row.dart';
import '../../widgets/alarm_clock_toggle_switch.dart';
import 'alarm_clock_settings_logic.dart';

class AlarmClockSettingsView extends GetView<AlarmClockSettingsLogic> {
  const AlarmClockSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AlarmClockSettingsLogic());

    return Container(
      decoration: BoxDecoration(gradient: AppColors.bgGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Settings',
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.w300,
              color: AppColors.textWhite,
            ),
          ),
          centerTitle: false,
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 24.h),
                _buildSectionTitle('GENERAL'),
                AlarmClockSettingRow(
                  label: 'Ringtone',
                  value: controller.selectedRingtone.value,
                  trailing: FaIcon(
                    FontAwesomeIcons.chevronRight,
                    size: 12.sp,
                    color: AppColors.textDarkGray,
                  ),
                  isFirst: true,
                  isLast: true,
                  onTap: controller.onRingtoneTap,
                ),
                SizedBox(height: 24.h),
                _buildSectionTitle('CLOCK'),
                Obx(
                  () => AlarmClockSettingRow(
                    label: 'Show Seconds',
                    isFirst: true,
                    trailing: AlarmClockToggleSwitch(
                      value: controller.showSeconds.value,
                      onChanged: controller.onShowSecondsToggle,
                    ),
                  ),
                ),
                Obx(
                  () => AlarmClockSettingRow(
                    label: 'Show Units',
                    trailing: AlarmClockToggleSwitch(
                      value: controller.showUnits.value,
                      onChanged: controller.onShowUnitsToggle,
                    ),
                  ),
                ),
                Obx(
                  () => AlarmClockSettingRow(
                    label: '24-Hour Format',
                    trailing: AlarmClockToggleSwitch(
                      value: controller.use24HourFormat.value,
                      onChanged: controller.on24HourFormatToggle,
                    ),
                  ),
                ),
                Obx(
                  () => AlarmClockSettingRow(
                    label: 'Show Date',
                    trailing: AlarmClockToggleSwitch(
                      value: controller.showDate.value,
                      onChanged: controller.onShowDateToggle,
                    ),
                    isLast: true,
                  ),
                ),
                SizedBox(height: 40.h),
                _buildVersionInfo(),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13.sp,
          color: AppColors.textGray,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildVersionInfo() {
    return Obx(
      () => Center(
        child: Column(
          children: [
            FaIcon(
              FontAwesomeIcons.clock,
              size: 32.sp,
              color: AppColors.textDarkGray,
            ),
            SizedBox(height: 8.h),
            Text(
              'Version ${controller.version.value}',
              style: TextStyle(fontSize: 14.sp, color: AppColors.textDarkGray),
            ),
          ],
        ),
      ),
    );
  }
}
