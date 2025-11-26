import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_colors.dart';
import '../../widgets/alarm_clock_setting_row.dart';
import 'alarm_clock_memorial_edit_logic.dart';

class AlarmClockMemorialEditView extends GetView<AlarmClockMemorialEditLogic> {
  const AlarmClockMemorialEditView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(AlarmClockMemorialEditLogic());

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
              TextField(
                autofocus: !controller.isEditing,
                style: TextStyle(
                  fontSize: 24.sp,
                  color: AppColors.textWhite,
                  fontWeight: FontWeight.w300,
                ),
                decoration: InputDecoration(
                  hintText: 'Name',
                  hintStyle: TextStyle(
                    fontSize: 24.sp,
                    color: AppColors.textDarkGray,
                  ),
                  border: InputBorder.none,
                ),
                controller: TextEditingController(text: controller.title.value)
                  ..selection = TextSelection.fromPosition(
                    TextPosition(offset: controller.title.value.length),
                  ),
                onChanged: (value) => controller.title.value = value,
              ),
              SizedBox(height: 30.h),
              Obx(() => AlarmClockSettingRow(
                    label: 'Date',
                    value: controller.formattedDateText,
                    trailing: FaIcon(
                      FontAwesomeIcons.chevronRight,
                      size: 12.sp,
                      color: AppColors.textDarkGray,
                    ),
                    isFirst: true,
                    onTap: controller.onDateTap,
                  )),
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(12.w),
                  border: Border.all(color: AppColors.border),
                ),
                child: TextField(
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.textWhite,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Note',
                    hintStyle: TextStyle(
                      fontSize: 16.sp,
                      color: AppColors.textDarkGray,
                    ),
                    border: InputBorder.none,
                  ),
                  maxLines: 5,
                  controller: TextEditingController(text: controller.note.value)
                    ..selection = TextSelection.fromPosition(
                      TextPosition(offset: controller.note.value.length),
                    ),
                  onChanged: (value) => controller.note.value = value,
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

  Widget _buildDeleteButton() {
    return GestureDetector(
      onTap: controller.onDeleteTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: const Color(0x33EF4444),
          borderRadius: BorderRadius.circular(12.w),
          border: Border.all(
            color: const Color(0x4DEF4444),
            width: 1.w,
          ),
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
              'Delete Memorial Day',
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
