import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_colors.dart';
import '../../db_alarm_clock/memorial_day.dart';
import 'alarm_clock_memorial_logic.dart';

class AlarmClockMemorialView extends GetView<AlarmClockMemorialLogic> {
  const AlarmClockMemorialView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(AlarmClockMemorialLogic());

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
          title: const Text('Memorial Day'),
          actions: [
            IconButton(
              icon: FaIcon(FontAwesomeIcons.ellipsis, size: 20.sp),
              onPressed: () {},
            ),
          ],
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.memorialDays.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FaIcon(
                    FontAwesomeIcons.heart,
                    size: 64.sp,
                    color: AppColors.textDarkGray,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'No memorial days',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: AppColors.textDarkGray,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.loadMemorialDays,
            child: ListView.builder(
              padding: EdgeInsets.all(24.w),
              itemCount: controller.memorialDays.length,
              itemBuilder: (context, index) {
                final memorialDay = controller.memorialDays[index];
                return _buildMemorialDayCard(memorialDay);
              },
            ),
          );
        }),
        floatingActionButton: FloatingActionButton(
          onPressed: controller.onAddTap,
          backgroundColor: AppColors.primary,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildMemorialDayCard(MemorialDay memorialDay) {
    final daysUntil = controller.calculateDaysUntil(memorialDay.date);
    final daysText = controller.getDaysText(daysUntil);

    return GestureDetector(
      onTap: () => controller.onMemorialDayTap(memorialDay),
      onLongPress: () => controller.onDeleteTap(memorialDay),
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16.w),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    memorialDay.title,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textWhite,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12.w),
                  ),
                  child: Text(
                    daysText,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                FaIcon(
                  FontAwesomeIcons.calendar,
                  size: 14.sp,
                  color: AppColors.textGray,
                ),
                SizedBox(width: 8.w),
                Text(
                  controller.formatDate(memorialDay.date),
                  style: TextStyle(fontSize: 14.sp, color: AppColors.textGray),
                ),
              ],
            ),
            if (memorialDay.note != null && memorialDay.note!.isNotEmpty) ...[
              SizedBox(height: 8.h),
              Text(
                memorialDay.note!,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textDarkGray,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
