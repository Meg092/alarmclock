import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/app_colors.dart';

class AlarmClockSettingRow extends StatelessWidget {
  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isFirst;
  final bool isLast;
  final bool standalone;

  const AlarmClockSettingRow({
    Key? key,
    required this.label,
    this.value,
    this.trailing,
    this.onTap,
    this.isFirst = false,
    this.isLast = false,
    this.standalone = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    BorderRadius borderRadius;
    if (standalone) {
      borderRadius = BorderRadius.circular(12.w);
    } else if (isFirst && isLast) {
      borderRadius = BorderRadius.circular(12.w);
    } else if (isFirst) {
      borderRadius = BorderRadius.only(
        topLeft: Radius.circular(12.w),
        topRight: Radius.circular(12.w),
        bottomLeft: Radius.circular(2.w),
        bottomRight: Radius.circular(2.w),
      );
    } else if (isLast) {
      borderRadius = BorderRadius.only(
        topLeft: Radius.circular(2.w),
        topRight: Radius.circular(2.w),
        bottomLeft: Radius.circular(12.w),
        bottomRight: Radius.circular(12.w),
      );
    } else {
      borderRadius = BorderRadius.circular(2.w);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: isLast || standalone ? 12.h : 2.h),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: borderRadius,
          border: Border.all(
            color: const Color(0x0DFFFFFF),
            width: 1.w,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.textWhite,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (value != null)
                  Text(
                    value!,
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: AppColors.textDarkGray,
                    ),
                  ),
                if (trailing != null) ...[
                  if (value != null) SizedBox(width: 8.w),
                  trailing!,
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
