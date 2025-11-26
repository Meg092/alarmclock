import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_colors.dart';
import '../../db_alarm_clock/ringtone.dart';
import 'alarm_clock_ringtone_logic.dart';

class AlarmClockRingtoneView extends GetView<AlarmClockRingtoneLogic> {
  const AlarmClockRingtoneView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AlarmClockRingtoneLogic());

    return Container(
      decoration: BoxDecoration(gradient: AppColors.bgGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: FaIcon(FontAwesomeIcons.chevronLeft, size: 24.sp),
            onPressed: () => controller.onBackPressed(),
          ),
          title: const Text('Ringtone'),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.ringtones.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FaIcon(
                    FontAwesomeIcons.music,
                    size: 64.sp,
                    color: AppColors.textDarkGray,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'No ringtones available',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: AppColors.textDarkGray,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: EdgeInsets.all(24.w),
            children: [
              _buildSectionTitle('DEFAULT RINGTONES'),
              SizedBox(height: 12.h),
              ...controller.ringtones.map(
                (ringtone) => _buildRingtoneItem(ringtone),
              ),
            ],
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

  Widget _buildRingtoneItem(Ringtone ringtone) {
    return Obx(() {
      final isSelected = controller.isSelected(ringtone);

      return GestureDetector(
        onTap: () => controller.onRingtoneTap(ringtone),
        child: Container(
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(12.w),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 2.w : 1.w,
            ),
          ),
          child: Row(
            children: [
              FaIcon(
                FontAwesomeIcons.music,
                size: 20.sp,
                color: isSelected ? AppColors.primary : AppColors.textGray,
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Text(
                  ringtone.name,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: isSelected ? AppColors.primary : AppColors.textWhite,
                    fontWeight: isSelected
                        ? FontWeight.w500
                        : FontWeight.normal,
                  ),
                ),
              ),
              if (isSelected)
                FaIcon(
                  FontAwesomeIcons.check,
                  size: 16.sp,
                  color: AppColors.primary,
                ),
            ],
          ),
        ),
      );
    });
  }
}
