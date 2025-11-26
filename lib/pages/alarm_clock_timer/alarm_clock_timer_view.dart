import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_colors.dart';
import 'alarm_clock_timer_logic.dart';

class AlarmClockTimerView extends GetView<AlarmClockTimerLogic> {
  const AlarmClockTimerView({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Get.put(AlarmClockTimerLogic());

    ever(logic.isCountdownComplete, (bool isComplete) {
      if (isComplete) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (Get.isDialogOpen != true) {
            _showCountdownCompleteDialog(context);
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
          title: const Text('Timer'),
        ),
        body: Column(
          children: [
            SizedBox(height: 20.h),
            _buildModeSelector(),
            SizedBox(height: 20.h),
            Expanded(
              child: Obx(() {
                if (controller.mode.value == TimerMode.stopwatch) {
                  return _buildStopwatchMode();
                } else {
                  return _buildCountdownMode();
                }
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeSelector() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 40.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.cardBg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(25.w),
      ),
      child: Row(
        children: [
          Expanded(
            child: Obx(
              () => GestureDetector(
                onTap: () => controller.switchMode(TimerMode.stopwatch),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  decoration: BoxDecoration(
                    color: controller.mode.value == TimerMode.stopwatch
                        ? AppColors.cardBg.withOpacity(0.9)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20.w),
                  ),
                  child: Center(
                    child: Text(
                      'Stopwatch',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: controller.mode.value == TimerMode.stopwatch
                            ? AppColors.textWhite
                            : AppColors.textGray,
                        fontWeight: controller.mode.value == TimerMode.stopwatch
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Obx(
              () => GestureDetector(
                onTap: () => controller.switchMode(TimerMode.countdown),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  decoration: BoxDecoration(
                    color: controller.mode.value == TimerMode.countdown
                        ? AppColors.cardBg.withOpacity(0.9)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20.w),
                  ),
                  child: Center(
                    child: Text(
                      'Countdown',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: controller.mode.value == TimerMode.countdown
                            ? AppColors.textWhite
                            : AppColors.textGray,
                        fontWeight: controller.mode.value == TimerMode.countdown
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStopwatchMode() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24.w),
      child: Column(
        children: [
          Obx(() => _buildDotProgressCircle()),
          SizedBox(height: 60.h),
          _buildStopwatchControls(),
          SizedBox(height: 40.h),
          Obx(() => _buildLapList()),
        ],
      ),
    );
  }

  Widget _buildCountdownMode() {
    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Center(
            child: Obx(() {
              if (controller.countdownTotalSeconds.value == 0) {
                return _buildTimePickerCircle();
              } else {
                return _buildCountdownCircle();
              }
            }),
          ),
          SizedBox(height: 40.h),
          _buildCountdownControls(),
          SizedBox(height: 40.h),
        ],
      ),
    );
  }

  Widget _buildDotProgressCircle() {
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
              color: AppColors.cardBg.withOpacity(0.3),
            ),
          ),
          CustomPaint(
            size: Size(280.w, 280.w),
            painter: DotProgressPainter(
              progress: controller.stopwatchProgress,
              isRunning: controller.stopwatchTimer?.isActive ?? false,
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                controller.stopwatchDisplay,
                style: TextStyle(
                  fontSize: 48.sp,
                  fontWeight: FontWeight.w300,
                  color: AppColors.textWhite,
                  fontFeatures: [const FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownCircle() {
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
              color: AppColors.cardBg.withOpacity(0.3),
            ),
          ),
          CustomPaint(
            size: Size(280.w, 280.w),
            painter: CountdownProgressPainter(
              progress: controller.countdownProgress,
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                controller.countdownDisplay,
                style: TextStyle(
                  fontSize: 48.sp,
                  fontWeight: FontWeight.w300,
                  color: AppColors.textWhite,
                  fontFeatures: [const FontFeature.tabularFigures()],
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Countdown',
                style: TextStyle(fontSize: 14.sp, color: AppColors.textGray),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimePickerCircle() {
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
              color: AppColors.cardBg.withOpacity(0.3),
            ),
          ),
          SizedBox(
            height: 150.h,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildWheelPicker(
                  itemCount: 24,
                  selectedValue: controller.countdownHours,
                  scrollController: controller.hoursScrollController,
                  label: 'H',
                ),
                _buildTimeSeparator(),
                _buildWheelPicker(
                  itemCount: 60,
                  selectedValue: controller.countdownMinutes,
                  scrollController: controller.minutesScrollController,
                  label: 'M',
                ),
                _buildTimeSeparator(),
                _buildWheelPicker(
                  itemCount: 60,
                  selectedValue: controller.countdownSecondsValue,
                  scrollController: controller.secondsScrollController,
                  label: 'S',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSeparator() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Text(
        ':',
        style: TextStyle(
          fontSize: 32.sp,
          fontWeight: FontWeight.w300,
          color: AppColors.textWhite.withOpacity(0.5),
        ),
      ),
    );
  }

  Widget _buildWheelPicker({
    required int itemCount,
    required RxInt selectedValue,
    required FixedExtentScrollController scrollController,
    required String label,
  }) {
    return SizedBox(
      width: 70.w,
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          ListWheelScrollView.useDelegate(
            controller: scrollController,
            itemExtent: 44.h,
            diameterRatio: 2,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: (index) {
              selectedValue.value = index;
              controller.updateCountdownTime(
                controller.countdownHours.value,
                controller.countdownMinutes.value,
                controller.countdownSecondsValue.value,
              );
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
                        fontSize: isSelected ? 32.sp : 28.sp,
                        fontWeight: isSelected
                            ? FontWeight.w500
                            : FontWeight.w300,
                        color: isSelected
                            ? AppColors.textWhite
                            : AppColors.textWhite.withOpacity(0.3),
                        fontFeatures: [const FontFeature.tabularFigures()],
                      ),
                      child: Text(index.toString().padLeft(2, '0')),
                    ),
                  );
                });
              },
              childCount: itemCount,
            ),
          ),
          Positioned(
            right: -2.w,
            child: IgnorePointer(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: 1.0,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.textGray,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStopwatchControls() {
    return Obx(() {
      final isRunning =
          controller.stopwatchTimer != null &&
          controller.stopwatchTimer!.isActive;
      final hasElapsed = controller.stopwatchElapsed.value > Duration.zero;

      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (hasElapsed && !isRunning)
            GestureDetector(
              onTap: controller.stopStopwatch,
              child: Container(
                width: 60.w,
                height: 60.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.cardBg,
                  border: Border.all(color: AppColors.border),
                ),
                child: Center(
                  child: FaIcon(
                    FontAwesomeIcons.arrowRotateLeft,
                    size: 20.sp,
                    color: AppColors.textWhite,
                  ),
                ),
              ),
            ),
          if (hasElapsed && !isRunning) SizedBox(width: 20.w),
          GestureDetector(
            onTap: isRunning
                ? controller.pauseStopwatch
                : controller.startStopwatch,
            child: Container(
              width: 80.w,
              height: 80.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppColors.primary, Color(0xFF2DD4A8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: FaIcon(
                  isRunning ? FontAwesomeIcons.pause : FontAwesomeIcons.play,
                  size: 24.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          if (isRunning) SizedBox(width: 20.w),
          if (isRunning)
            GestureDetector(
              onTap: controller.lapStopwatch,
              child: Container(
                width: 60.w,
                height: 60.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.cardBg,
                  border: Border.all(color: AppColors.border),
                ),
                child: Center(
                  child: FaIcon(
                    FontAwesomeIcons.stopwatch,
                    size: 20.sp,
                    color: AppColors.textWhite,
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildCountdownControls() {
    return Obx(() {
      final isRunning = controller.isCountdownRunning.value;
      final hasTime = controller.countdownTotalSeconds.value > 0;

      final hasSelectedTime =
          controller.countdownHours.value > 0 ||
          controller.countdownMinutes.value > 0 ||
          controller.countdownSecondsValue.value > 0;

      final canStart = hasTime || hasSelectedTime;
      final isIdle = !hasTime && !hasSelectedTime;

      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildCircleButton(
            icon: FontAwesomeIcons.arrowRotateLeft,
            onTap: isIdle || isRunning ? null : controller.resetCountdown,
            size: 56.w,
            iconSize: 20.sp,
            color: AppColors.cardBg.withOpacity(0.5),
            iconColor: isIdle || isRunning
                ? AppColors.textDarkGray
                : AppColors.textWhite,
          ),
          SizedBox(width: 40.w),
          _buildCircleButton(
            icon: isRunning ? FontAwesomeIcons.pause : FontAwesomeIcons.play,
            onTap: canStart
                ? (isRunning
                      ? controller.pauseCountdown
                      : controller.startCountdown)
                : null,
            size: 80.w,
            iconSize: 28.sp,
            gradient: canStart
                ? const LinearGradient(
                    colors: [AppColors.primary, Color(0xFF2DD4A8)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                : null,
            color: canStart ? null : AppColors.cardBg.withOpacity(0.3),
            iconColor: canStart ? Colors.white : AppColors.textDarkGray,
          ),
          SizedBox(width: 40.w),
          Container(width: 56.w, height: 56.w),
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
                    color: AppColors.primary.withOpacity(0.3),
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

  Widget _buildLapList() {
    if (controller.stopwatchLaps.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.cardBg.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16.w),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 60.w,
                child: Text(
                  'Lap',
                  style: TextStyle(fontSize: 14.sp, color: AppColors.textGray),
                ),
              ),
              Expanded(
                child: Text(
                  'Time',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14.sp, color: AppColors.textGray),
                ),
              ),
              SizedBox(
                width: 80.w,
                child: Text(
                  'Interval',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 14.sp, color: AppColors.textGray),
                ),
              ),
            ],
          ),
          Divider(color: AppColors.border.withOpacity(0.3), height: 24.h),
          ...controller.stopwatchLaps.asMap().entries.map((entry) {
            final index = entry.key;
            final lap = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 60.w,
                    child: Text(
                      '${controller.stopwatchLaps.length - index < 10 ? '0' : ''}${controller.stopwatchLaps.length - index}',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: AppColors.textWhite,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      controller.formatLapTime(lap),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: AppColors.textWhite,
                        fontFeatures: [const FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 80.w,
                    child: Text(
                      index == controller.stopwatchLaps.length - 1
                          ? controller.formatLapTime(lap)
                          : controller.formatLapInterval(index),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textDarkGray,
                        fontFeatures: [const FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showCountdownCompleteDialog(BuildContext context) {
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
                  color: AppColors.primary.withOpacity(0.2),
                ),
                child: Icon(
                  Icons.check_circle,
                  size: 50.sp,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                'Countdown Complete!',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textWhite,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Time\'s up!',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: AppColors.textWhite.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 32.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    controller.stopVibration();
                    Get.back();
                    controller.resetCountdown();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.w),
                    ),
                  ),
                  child: Text(
                    'OK',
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
        ),
      ),
    );
  }
}

class DotProgressPainter extends CustomPainter {
  final double progress;
  final bool isRunning;

  DotProgressPainter({required this.progress, required this.isRunning});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    final dotCount = 60;
    final dotRadius = 3.0;

    for (int i = 0; i < dotCount; i++) {
      final angle = (i / dotCount) * 2 * math.pi - math.pi / 2;
      final dotX = center.dx + radius * math.cos(angle);
      final dotY = center.dy + radius * math.sin(angle);

      final dotProgress = i / dotCount;

      Color dotColor;
      double currentDotRadius = dotRadius;

      if (isRunning) {
        if (dotProgress <= progress) {
          final t = dotProgress / progress;
          dotColor = Color.lerp(
            const Color(0xFF34D399),
            const Color(0xFFEC4899),
            t,
          )!;
          currentDotRadius = dotRadius * 1.2;
        } else {
          dotColor = const Color(0xFF4B5563);
        }
      } else {
        dotColor = const Color(0xFF4B5563);
      }

      final paint = Paint()
        ..color = dotColor
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(dotX, dotY), currentDotRadius, paint);
    }
  }

  @override
  bool shouldRepaint(DotProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isRunning != isRunning;
  }
}

class CountdownProgressPainter extends CustomPainter {
  final double progress;

  CountdownProgressPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    final strokeWidth = 12.0;

    final backgroundPaint = Paint()
      ..color = AppColors.border.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, backgroundPaint);

    if (progress > 0) {
      final progressPaint = Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final rect = Rect.fromCircle(center: center, radius: radius);
      final startAngle = -math.pi / 2;
      final sweepAngle = 2 * math.pi * progress;

      canvas.drawArc(rect, startAngle, sweepAngle, false, progressPaint);

      final dotAngle = startAngle + sweepAngle;
      final dotX = center.dx + radius * math.cos(dotAngle);
      final dotY = center.dy + radius * math.sin(dotAngle);
      final dotPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(dotX, dotY), strokeWidth / 2 + 2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(CountdownProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
