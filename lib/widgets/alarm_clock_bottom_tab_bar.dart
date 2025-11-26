import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/app_colors.dart';

class AlarmClockBottomTabBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const AlarmClockBottomTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 83.h,
      decoration: BoxDecoration(
        color: const Color(0xF20F172a),
        border: Border(
          top: BorderSide(color: AppColors.border, width: 1.w),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildTabItem(0, FontAwesomeIcons.bell, 'Alarm'),
          _buildTabItem(1, FontAwesomeIcons.clock, 'Clock'),
          _buildTabItem(2, FontAwesomeIcons.briefcase, 'Tools'),
          _buildTabItem(3, FontAwesomeIcons.userCircle, 'Settings'),
        ],
      ),
    );
  }

  Widget _buildTabItem(int index, IconData icon, String label) {
    final isActive = currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FaIcon(
                icon,
                size: 24.sp,
                color: isActive ? AppColors.primary : AppColors.textDarkGray,
              ),
              SizedBox(height: 4.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: isActive ? AppColors.primary : AppColors.textDarkGray,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
