import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_colors.dart';
import '../../widgets/alarm_clock_setting_row.dart';
import '../../widgets/alarm_clock_toggle_switch.dart';
import 'alarm_clock_pomodoro_logic.dart';

class AlarmClockPomodoroView extends GetView<AlarmClockPomodoroLogic> {
  const AlarmClockPomodoroView({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Get.put(AlarmClockPomodoroLogic());

    ever(logic.state, (PomodoroState state) {
      if (state == PomodoroState.focusComplete) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (Get.isDialogOpen != true) {
            _showFocusCompleteDialog(context);
          }
        });
      } else if (state == PomodoroState.restComplete) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (Get.isDialogOpen != true) {
            _showRestCompleteDialog(context);
          }
        });
      }
    });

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
          title: const Text(
            'Pomodoro',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: AppColors.textWhite,
            ),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),
                  _buildProgressCircle(),
                  SizedBox(height: 30.h),
                  _buildLabel(),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 100.h),
              child: _buildControlButtons(),
            ),
          ],
        ),
      ),
    );
  }

  void _showFocusCompleteDialog(BuildContext context) {
    Get.dialog(
      WillPopScope(
        onWillPop: () async {
          controller.stopVibration();
          return false;
        },
        child: AlertDialog(
          backgroundColor: const Color(0xFF1e293b),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.w),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80.w,
                height: 80.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF4ECDC4).withOpacity(0.2),
                ),
                child: Icon(
                  Icons.check_circle,
                  size: 50.sp,
                  color: const Color(0xFF4ECDC4),
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                'Focus Complete!',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textWhite,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Great job! Time for a break?',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: AppColors.textWhite.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 32.h),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        controller.stopVibration();
                        Get.back();
                        controller.skipRest();
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.w),
                          side: BorderSide(
                            color: AppColors.border.withOpacity(0.3),
                          ),
                        ),
                      ),
                      child: Text(
                        'Skip',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: AppColors.textWhite.withOpacity(0.7),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        controller.stopVibration();
                        Get.back();
                        controller.startRestFromDialog();
                      },
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        backgroundColor: const Color(0xFF4ECDC4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.w),
                        ),
                      ),
                      child: Text(
                        'Take a Break',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  void _showRestCompleteDialog(BuildContext context) {
    Get.dialog(
      WillPopScope(
        onWillPop: () async {
          controller.stopVibration();
          return false;
        },
        child: AlertDialog(
          backgroundColor: const Color(0xFF1e293b),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.w),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80.w,
                height: 80.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF4ECDC4).withOpacity(0.2),
                ),
                child: FaIcon(
                  FontAwesomeIcons.mugHot,
                  size: 40.sp,
                  color: const Color(0xFF4ECDC4),
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                'Break Complete!',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textWhite,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Ready for next focus session?',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: AppColors.textWhite.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 32.h),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        controller.stopVibration();
                        Get.back();
                        controller.finishSession();
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.w),
                          side: BorderSide(
                            color: AppColors.border.withOpacity(0.3),
                          ),
                        ),
                      ),
                      child: Text(
                        'Finish',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: AppColors.textWhite.withOpacity(0.7),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        controller.stopVibration();
                        Get.back();
                        controller.continueFocus();
                      },
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        backgroundColor: const Color(0xFF4ECDC4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.w),
                        ),
                      ),
                      child: Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  Widget _buildProgressCircle() {
    return SizedBox(
      width: 280.w,
      height: 280.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 280.w,
            height: 280.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color.fromARGB(255, 55, 85, 131).withOpacity(0.2),
            ),
          ),
          Obx(() {
            final _ = controller.remainingSeconds.value;
            return Container(
              width: 240.w,
              height: 240.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color.fromARGB(
                  255,
                  111,
                  120,
                  134,
                ).withOpacity(0.2),
              ),
              child: CustomPaint(
                painter: _RoundedProgressPainter(
                  progress: controller.progress,
                  backgroundColor: AppColors.border.withOpacity(0.1),
                  progressColor: const Color(0xFF4ECDC4),
                  strokeWidth: 12.w,
                ),
              ),
            );
          }),
          Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (controller.state.value == PomodoroState.rest ||
                    controller.state.value == PomodoroState.restPause)
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: FaIcon(
                      FontAwesomeIcons.mugHot,
                      size: 32.sp,
                      color: const Color(0xFF4ECDC4),
                    ),
                  ),
                Text(
                  controller.timeDisplay,
                  style: TextStyle(
                    fontSize: 56.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textWhite,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel() {
    return GestureDetector(
      onTap: controller.onLabelTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColors.cardBg.withOpacity(0.5),
          borderRadius: BorderRadius.circular(24.w),
          border: Border.all(color: AppColors.border.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FaIcon(
              FontAwesomeIcons.seedling,
              size: 16.sp,
              color: const Color(0xFF4ECDC4),
            ),
            SizedBox(width: 8.w),
            Obx(
              () => Text(
                controller.label.value,
                style: TextStyle(fontSize: 16.sp, color: AppColors.textWhite),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButtons() {
    return Obx(() {
      final isRunning =
          controller.state.value == PomodoroState.focus ||
          controller.state.value == PomodoroState.rest;
      final isIdle = controller.state.value == PomodoroState.idle;

      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildCircleButton(
            icon: FontAwesomeIcons.arrowRotateLeft,
            onTap: isIdle ? null : controller.reset,
            size: 56.w,
            iconSize: 20.sp,
            color: AppColors.cardBg.withOpacity(0.5),
            iconColor: isIdle ? AppColors.textDarkGray : AppColors.textWhite,
          ),
          SizedBox(width: 40.w),
          _buildCircleButton(
            icon: isRunning ? FontAwesomeIcons.pause : FontAwesomeIcons.play,
            onTap: controller.onButtonTap,
            size: 80.w,
            iconSize: 28.sp,
            gradient: const LinearGradient(
              colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            iconColor: Colors.white,
          ),
          SizedBox(width: 40.w),
          _buildCircleButton(
            icon: FontAwesomeIcons.bell,
            onTap: () => _showSettingsSheet(Get.context!),
            size: 56.w,
            iconSize: 20.sp,
            color: AppColors.cardBg.withOpacity(0.5),
            iconColor: AppColors.textWhite,
          ),
        ],
      );
    });
  }

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback? onTap,
    required double size,
    required double iconSize,
    Color? color,
    LinearGradient? gradient,
    required Color iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: gradient == null ? color : null,
          gradient: gradient,
          border: gradient == null
              ? Border.all(color: AppColors.border.withOpacity(0.3))
              : null,
          boxShadow: gradient != null
              ? [
                  BoxShadow(
                    color: const Color(0xFF4ECDC4).withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: FaIcon(icon, size: iconSize, color: iconColor),
        ),
      ),
    );
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          gradient: AppColors.bgGradient,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.w)),
        ),
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pomodoro Settings',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textWhite,
                  ),
                ),
                IconButton(
                  icon: FaIcon(
                    FontAwesomeIcons.xmark,
                    size: 20.sp,
                    color: AppColors.textWhite,
                  ),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            SizedBox(height: 24.h),
            Obx(
              () => AlarmClockSettingRow(
                label: 'Vibration',
                trailing: AlarmClockToggleSwitch(
                  value: controller.enableVibration.value,
                  onChanged: (value) =>
                      controller.enableVibration.value = value,
                ),
                isFirst: true,
              ),
            ),
            Obx(
              () => AlarmClockSettingRow(
                label: 'Sound',
                trailing: AlarmClockToggleSwitch(
                  value: controller.enableSound.value,
                  onChanged: (value) => controller.enableSound.value = value,
                ),
              ),
            ),
            Obx(
              () => AlarmClockSettingRow(
                label: 'Focus Duration',
                value: '${controller.focusDuration.value} min',
                trailing: FaIcon(
                  FontAwesomeIcons.chevronRight,
                  size: 12.sp,
                  color: AppColors.textDarkGray,
                ),
                onTap: () => _showDurationPicker(
                  context,
                  'Focus Duration',
                  controller.focusDuration.value,
                  [15, 25, 30, 60],
                  (value) => controller.focusDuration.value = value,
                ),
              ),
            ),
            Obx(
              () => AlarmClockSettingRow(
                label: 'Break Duration',
                value: '${controller.breakDuration.value} min',
                trailing: FaIcon(
                  FontAwesomeIcons.chevronRight,
                  size: 12.sp,
                  color: AppColors.textDarkGray,
                ),
                isLast: true,
                onTap: () => _showDurationPicker(
                  context,
                  'Break Duration',
                  controller.breakDuration.value,
                  [2, 5, 10],
                  (value) => controller.breakDuration.value = value,
                ),
              ),
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  void _showDurationPicker(
    BuildContext context,
    String title,
    int currentValue,
    List<int> presets,
    Function(int) onChanged,
  ) {
    final textController = TextEditingController();
    final isCustom = !presets.contains(currentValue);
    if (isCustom) {
      textController.text = currentValue.toString();
    }

    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1e293b),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: 400.h,
            maxWidth: double.maxFinite,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Presets',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: presets.map((value) {
                    final isSelected = value == currentValue && !isCustom;
                    return GestureDetector(
                      onTap: () {
                        onChanged(value);
                        Get.back();
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF4ECDC4)
                              : AppColors.cardBg.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(16.w),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF4ECDC4)
                                : AppColors.border.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          '$value min',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textWhite,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 24.h),
                Text(
                  'Custom',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 8.h),
                TextField(
                  controller: textController,
                  autofocus: isCustom,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Enter minutes (min 1)',
                    hintStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: AppColors.cardBg.withOpacity(0.5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.w),
                      borderSide: BorderSide(
                        color: AppColors.border.withOpacity(0.3),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.w),
                      borderSide: BorderSide(
                        color: AppColors.border.withOpacity(0.3),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.w),
                      borderSide: const BorderSide(
                        color: Color(0xFF4ECDC4),
                        width: 2,
                      ),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                  ),
                  onSubmitted: (value) {
                    final intValue = int.tryParse(value);
                    if (intValue != null && intValue >= 1) {
                      onChanged(intValue);
                      Get.back();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () {
              final value = int.tryParse(textController.text);
              if (value != null && value >= 1) {
                onChanged(value);
                Get.back();
              } else {
                Get.snackbar(
                  'Invalid Input',
                  'Please enter a valid number (min 1)',
                  snackPosition: SnackPosition.BOTTOM,
                  duration: const Duration(seconds: 2),
                );
              }
            },
            child: const Text('OK', style: TextStyle(color: Color(0xFF4ECDC4))),
          ),
        ],
      ),
    );
  }
}

class _RoundedProgressPainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final Color progressColor;
  final double strokeWidth;

  _RoundedProgressPainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    if (progress > 0) {
      final progressPaint = Paint()
        ..color = progressColor
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * math.pi * progress;
      final startAngle = -math.pi / 2;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        progressPaint,
      );

      final dotAngle = startAngle + sweepAngle;
      final dotX = center.dx + radius * math.cos(dotAngle);
      final dotY = center.dy + radius * math.sin(dotAngle);

      final dotPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(dotX, dotY),
        strokeWidth / 2 - 2,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RoundedProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
