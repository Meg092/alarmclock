import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'alarm_clock_clock_logic.dart';
import 'dart:math' as math;

class AlarmClockClockView extends GetView<AlarmClockClockLogic> {
  const AlarmClockClockView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AlarmClockClockLogic());

    return Obx(
      () => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0a1628), Color(0xFF1a2332)],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: controller.isFullScreen.value
              ? null
              : AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  title: Text(
                    'Clock',
                    style: TextStyle(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                    ),
                  ),
                  centerTitle: false,
                  actions: [
                    IconButton(
                      icon: Transform.rotate(
                        angle: math.pi * 1.5,
                        child: FaIcon(
                          FontAwesomeIcons.mobileScreenButton,
                          size: 22.sp,
                        ),
                      ),
                      color: Colors.white,
                      onPressed: controller.toggleOrientation,
                    ),
                    IconButton(
                      icon: FaIcon(FontAwesomeIcons.expand, size: 20.sp),
                      color: Colors.white,
                      onPressed: controller.toggleFullScreen,
                    ),
                  ],
                ),
          body: Obx(() {
            final isLandscape = controller.isLandscape.value;
            return GestureDetector(
              onTap: isLandscape ? null : controller.toggleFullScreen,
              child: isLandscape
                  ? _buildLandscapeLayout()
                  : _buildPortraitLayout(),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildPortraitLayout() {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 8.h),
              Obx(() {
                if (controller.showDate.value &&
                    controller.dateString.isNotEmpty) {
                  final [date, weekday] = controller.dateString.split(' ');

                  return Padding(
                    padding: EdgeInsets.only(bottom: 44.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          date,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                        SizedBox(width: 40.w),
                        Text(
                          weekday,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return SizedBox(height: 20.h);
              }),
              _buildFlipClock(),
              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLandscapeLayout() {
    return SafeArea(
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(top: 18.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Obx(() {
                  if (controller.showDate.value &&
                      controller.dateString.isNotEmpty) {
                    final [date, weekday] = controller.dateString.split(' ');
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          date,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.7),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(width: 40.w),
                        Text(
                          weekday,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    );
                  }
                  return const SizedBox();
                }),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [_buildTimeRow()],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 16.h,
            right: 16.w,
            child: IconButton(
              icon: FaIcon(FontAwesomeIcons.mobileScreenButton, size: 12.sp),
              color: Colors.white,
              onPressed: controller.toggleOrientation,
            ),
          ),
        ],
      ),
    );
  }

  ({double cardSize, double cardHeight, double fontSize, double unitFontSize})
  _getFlipClockSizes(bool isLandscape) {
    return (
      cardSize: isLandscape ? 40.w : 100.w,
      cardHeight: isLandscape ? 200.h : 130.h,
      fontSize: isLandscape ? 70.sp : 140.sp,
      unitFontSize: isLandscape ? 12.sp : 18.sp,
    );
  }

  Widget _buildFlipClock() {
    return Obx(() {
      final isLandscape = controller.isLandscape.value;
      final sizes = _getFlipClockSizes(isLandscape);

      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildTimeUnit(
            digit1: controller.hour1,
            digit2: controller.hour2,
            unit: 'HOUR',
            cardSize: sizes.cardSize,
            cardHeight: sizes.cardHeight,
            fontSize: sizes.fontSize,
            unitFontSize: sizes.unitFontSize,
          ),
          SizedBox(height: 36.h),
          _buildTimeUnit(
            digit1: controller.minute1,
            digit2: controller.minute2,
            unit: 'MIN',
            cardSize: sizes.cardSize,
            cardHeight: sizes.cardHeight,
            fontSize: sizes.fontSize,
            unitFontSize: sizes.unitFontSize,
          ),
          if (controller.showSeconds.value) ...[
            SizedBox(height: 36.h),
            _buildTimeUnit(
              digit1: controller.second1,
              digit2: controller.second2,
              unit: 'SEC',
              cardSize: sizes.cardSize,
              cardHeight: sizes.cardHeight,
              fontSize: sizes.fontSize,
              unitFontSize: sizes.unitFontSize,
            ),
          ],
        ],
      );
    });
  }

  Widget _buildTimeRow() {
    return Obx(() {
      final isLandscape = controller.isLandscape.value;
      final sizes = _getFlipClockSizes(isLandscape);

      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildTimeUnit(
            digit1: controller.hour1,
            digit2: controller.hour2,
            unit: 'HOUR',
            cardSize: sizes.cardSize,
            cardHeight: sizes.cardHeight,
            fontSize: sizes.fontSize,
            unitFontSize: sizes.unitFontSize,
          ),
          SizedBox(width: 18.w),
          _buildTimeUnit(
            digit1: controller.minute1,
            digit2: controller.minute2,
            unit: 'MIN',
            cardSize: sizes.cardSize,
            cardHeight: sizes.cardHeight,
            fontSize: sizes.fontSize,
            unitFontSize: sizes.unitFontSize,
          ),
          if (controller.showSeconds.value) ...[
            SizedBox(width: 18.w),
            _buildTimeUnit(
              digit1: controller.second1,
              digit2: controller.second2,
              unit: 'SEC',
              cardSize: sizes.cardSize,
              cardHeight: sizes.cardHeight,
              fontSize: sizes.fontSize,
              unitFontSize: sizes.unitFontSize,
            ),
          ],
        ],
      );
    });
  }

  Widget _buildTimeUnit({
    required String digit1,
    required String digit2,
    required String unit,
    required double cardSize,
    required double cardHeight,
    required double fontSize,
    required double unitFontSize,
  }) {
    return Obx(() {
      final isLandscape = controller.isLandscape.value;

      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildFlipCard(digit1, cardSize, cardHeight, fontSize),
              SizedBox(width: isLandscape ? 6.w : 16.w),
              _buildFlipCard(digit2, cardSize, cardHeight, fontSize),
            ],
          ),
          if (controller.showUnits.value) ...[
            SizedBox(height: isLandscape ? 8.h : 12.h),
            Text(
              unit,
              style: TextStyle(
                fontSize: unitFontSize,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
          ],
        ],
      );
    });
  }

  Widget _buildFlipCard(
    String digit,
    double width,
    double height,
    double fontSize,
  ) {
    return _AnimatedFlipCard(
      digit: digit,
      width: width,
      height: height,
      fontSize: fontSize,
    );
  }
}

class _AnimatedFlipCard extends StatefulWidget {
  final String digit;
  final double width;
  final double height;
  final double fontSize;

  const _AnimatedFlipCard({
    required this.digit,
    required this.width,
    required this.height,
    required this.fontSize,
  });

  @override
  State<_AnimatedFlipCard> createState() => _AnimatedFlipCardState();
}

class _AnimatedFlipCardState extends State<_AnimatedFlipCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  String _displayDigit = '';
  String _oldDigit = '';

  @override
  void initState() {
    super.initState();
    _displayDigit = widget.digit;
    _oldDigit = widget.digit;

    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _controller.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void didUpdateWidget(_AnimatedFlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.digit != widget.digit) {
      _oldDigit = _displayDigit;
      _displayDigit = widget.digit;
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _animation.value;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16.w),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Stack(
          children: [
            _buildFullCard(_displayDigit),

            if (progress < 1.0)
              AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  final angle = progress * math.pi;
                  return Transform(
                    alignment: Alignment.bottomCenter,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.002)
                      ..rotateX(angle),
                    child: _buildFullCard(_oldDigit),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFullCard(String digit) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2d3e5a), Color(0xFF1e2937), Color(0xFF1a2332)],
        ),
        borderRadius: BorderRadius.circular(16.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: Offset(0, 6.h),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 2.h),
            spreadRadius: -2,
          ),
        ],
      ),
      child: Stack(
        children: [
          Center(
            child: Text(
              digit,
              style: TextStyle(
                fontSize: widget.fontSize,
                fontWeight: FontWeight.w400,
                color: Colors.white,
                fontFamily: 'decimal',
                letterSpacing: -2,
                height: 1.2,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.6),
                    offset: Offset(0, 2.h),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: widget.height / 2 - 2.h,
            child: Container(
              height: 4.h,
              decoration: BoxDecoration(color: Color(0x4D000000)),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: widget.height / 2,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16.w),
                  topRight: Radius.circular(16.w),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [Colors.white.withOpacity(0.1), Colors.transparent],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
