import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_colors.dart';
import 'alarm_clock_tools_list_logic.dart';

class AlarmClockToolsListView extends GetView<AlarmClockToolsListLogic> {
  const AlarmClockToolsListView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AlarmClockToolsListLogic());

    return Container(
      decoration: BoxDecoration(gradient: AppColors.bgGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(
            'Tools',
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.w300,
              color: AppColors.textWhite,
            ),
          ),
          centerTitle: false,
        ),
        body: ListView.builder(
          padding: EdgeInsets.all(24.w),
          itemCount: controller.tools.length,
          itemBuilder: (context, index) {
            final tool = controller.tools[index];
            return _buildToolCard(tool);
          },
        ),
      ),
    );
  }

  Widget _buildToolCard(Map<String, dynamic> tool) {
    return GestureDetector(
      onTap: () => controller.onToolTap(tool['route']),
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(20.w),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 56.w,
              height: 56.h,
              decoration: BoxDecoration(
                gradient: tool['gradient'],
                borderRadius: BorderRadius.circular(16.w),
              ),
              child: Center(
                child: FaIcon(tool['icon'], size: 28.sp, color: Colors.white),
              ),
            ),
            SizedBox(width: 20.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tool['name'],
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textWhite,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    tool['description'],
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textDarkGray,
                    ),
                  ),
                ],
              ),
            ),
            FaIcon(
              FontAwesomeIcons.chevronRight,
              size: 16.sp,
              color: const Color(0xFF6b7280),
            ),
          ],
        ),
      ),
    );
  }
}
