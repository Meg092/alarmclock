import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import '../../db_alarm_clock/db_alarm_clock.dart';
import '../../db_alarm_clock/ringtone.dart';

enum TimerMode {
  stopwatch,
  countdown,
}

class AlarmClockTimerLogic extends GetxController {
  final DatabaseService _dbService = Get.find<DatabaseService>();
  final AudioPlayer _audioPlayer = AudioPlayer();

  final mode = TimerMode.stopwatch.obs;

  final stopwatchElapsed = Duration.zero.obs;
  final stopwatchLaps = <Duration>[].obs;
  Timer? stopwatchTimer;
  DateTime? stopwatchStartTime;
  Duration stopwatchPausedDuration = Duration.zero;

  final countdownSeconds = 0.obs;
  final countdownTotalSeconds = 0.obs;
  Timer? countdownTimer;
  final isCountdownRunning = false.obs;
  final isCountdownComplete = false.obs;
  Timer? _vibrationTimer;
  Ringtone? _defaultRingtone;

  final countdownHours = 0.obs;
  final countdownMinutes = 0.obs;
  final countdownSecondsValue = 0.obs;

  late final FixedExtentScrollController hoursScrollController;
  late final FixedExtentScrollController minutesScrollController;
  late final FixedExtentScrollController secondsScrollController;

  @override
  void onInit() {
    super.onInit();
    hoursScrollController = FixedExtentScrollController(initialItem: 0);
    minutesScrollController = FixedExtentScrollController(initialItem: 0);
    secondsScrollController = FixedExtentScrollController(initialItem: 0);
    _loadRingtone();
  }

  Future<void> _loadRingtone() async {
    try {
      final setting = await _dbService.getSetting();
      if (setting != null) {
        _defaultRingtone = await _dbService.getRingtoneById(setting.ringtoneId);
      }
    } catch (e) {
      Get.log('加载倒计时铃声失败: $e');
    }
  }

  @override
  void onClose() {
    stopwatchTimer?.cancel();
    countdownTimer?.cancel();
    _vibrationTimer?.cancel();
    _audioPlayer.dispose();
    hoursScrollController.dispose();
    minutesScrollController.dispose();
    secondsScrollController.dispose();
    super.onClose();
  }

  void switchMode(TimerMode newMode) {
    if (mode.value == TimerMode.stopwatch) {
      stopStopwatch();
    } else {
      stopCountdown();
    }
    mode.value = newMode;
  }

  String get stopwatchDisplay {
    final total = stopwatchElapsed.value;
    final minutes = total.inMinutes;
    final seconds = total.inSeconds % 60;
    final milliseconds = total.inMilliseconds % 1000 ~/ 10;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}.${milliseconds.toString().padLeft(2, '0')}';
  }

  double get stopwatchProgress {
    return (stopwatchElapsed.value.inMilliseconds % 60000) / 60000.0;
  }

  void startStopwatch() {
    if (stopwatchStartTime == null) {
      stopwatchStartTime = DateTime.now();
    }
    stopwatchTimer?.cancel();
    stopwatchTimer = Timer.periodic(const Duration(milliseconds: 10), (timer) {
      final now = DateTime.now();
      stopwatchElapsed.value = stopwatchPausedDuration + now.difference(stopwatchStartTime!);
    });
  }

  void pauseStopwatch() {
    stopwatchTimer?.cancel();
    stopwatchPausedDuration = stopwatchElapsed.value;
    stopwatchStartTime = null;
  }

  void stopStopwatch() {
    stopwatchTimer?.cancel();
    stopwatchElapsed.value = Duration.zero;
    stopwatchLaps.clear();
    stopwatchPausedDuration = Duration.zero;
    stopwatchStartTime = null;
  }

  void lapStopwatch() {
    if (stopwatchTimer != null && stopwatchTimer!.isActive) {
      stopwatchLaps.insert(0, stopwatchElapsed.value);
    }
  }

  String get countdownDisplay {
    final total = countdownSeconds.value;
    final hours = total ~/ 3600;
    final minutes = (total % 3600) ~/ 60;
    final seconds = total % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  double get countdownProgress {
    if (countdownTotalSeconds == 0) return 0.0;
    return countdownSeconds.value / countdownTotalSeconds.value;
  }

  void setCountdownTime(int minutes) {
    countdownTotalSeconds.value = minutes * 60;
    countdownSeconds.value = minutes * 60;
  }

  void updateCountdownTime(int hours, int minutes, int seconds) {
    countdownHours.value = hours;
    countdownMinutes.value = minutes;
    countdownSecondsValue.value = seconds;
  }

  void applyCountdownTime() {
    final totalSeconds = countdownHours.value * 3600 +
                        countdownMinutes.value * 60 +
                        countdownSecondsValue.value;
    countdownTotalSeconds.value = totalSeconds;
    countdownSeconds.value = totalSeconds;
  }

  void resetCountdown() {
    countdownTimer?.cancel();
    _stopAlarm();
    isCountdownRunning.value = false;
    isCountdownComplete.value = false;
    countdownHours.value = 0;
    countdownMinutes.value = 0;
    countdownSecondsValue.value = 0;
    countdownTotalSeconds.value = 0;
    countdownSeconds.value = 0;

    if (hoursScrollController.hasClients) {
      hoursScrollController.jumpToItem(0);
    }
    if (minutesScrollController.hasClients) {
      minutesScrollController.jumpToItem(0);
    }
    if (secondsScrollController.hasClients) {
      secondsScrollController.jumpToItem(0);
    }
  }

  void startCountdown() {
    if (countdownTotalSeconds.value == 0) {
      applyCountdownTime();
    }

    if (countdownTotalSeconds.value == 0) {
      Get.snackbar('提示', '请先设置倒计时时间',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    countdownTimer?.cancel();
    isCountdownRunning.value = true;
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdownSeconds.value > 0) {
        countdownSeconds.value--;
      } else {
        _onCountdownComplete();
      }
    });
  }

  void pauseCountdown() {
    countdownTimer?.cancel();
    isCountdownRunning.value = false;
  }

  void stopCountdown() {
    countdownTimer?.cancel();
    _stopAlarm();
    isCountdownRunning.value = false;
    isCountdownComplete.value = false;
    countdownSeconds.value = countdownTotalSeconds.value;
  }

  void _onCountdownComplete() {
    countdownTimer?.cancel();
    isCountdownRunning.value = false;
    isCountdownComplete.value = true;

    _startVibration();
    _playRingtone();
  }

  Future<void> _playRingtone() async {
    try {
      if (_defaultRingtone != null) {
        final assetPath = _defaultRingtone!.assetPath.replaceFirst(
          'assets/',
          '',
        );

        if (Platform.isIOS) {
          await _audioPlayer.setAudioContext(
            AudioContext(
              iOS: AudioContextIOS(
                category: AVAudioSessionCategory.playback,
                options: {
                  AVAudioSessionOptions.mixWithOthers,
                  AVAudioSessionOptions.duckOthers,
                },
              ),
              android: AudioContextAndroid(
                isSpeakerphoneOn: true,
                stayAwake: true,
                contentType: AndroidContentType.sonification,
                usageType: AndroidUsageType.alarm,
                audioFocus: AndroidAudioFocus.gain,
              ),
            ),
          );
        }

        await _audioPlayer.setVolume(1.0);
        await _audioPlayer.setReleaseMode(ReleaseMode.loop);

        await _audioPlayer.play(AssetSource(assetPath));
      }
    } catch (e) {
      Get.log('播放铃声失败: $e');
    }
  }

  Future<void> _startVibration() async {
    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        if (Platform.isIOS) {
          await Vibration.vibrate(duration: 100);
          HapticFeedback.heavyImpact();

          _vibrationTimer = Timer.periodic(const Duration(milliseconds: 800), (
            timer,
          ) {
            Vibration.vibrate(duration: 100);
            HapticFeedback.heavyImpact();
          });
        } else {
          await Vibration.vibrate(
            pattern: [0, 1000, 1000, 1000, 1000, 1000],
            repeat: 0,
          );
        }
      }
    } catch (e) {
      Get.log('启动震动失败: $e');
    }
  }

  void _stopAlarm() {
    _vibrationTimer?.cancel();
    _vibrationTimer = null;
    _audioPlayer.stop();
  }

  void stopVibration() {
    _stopAlarm();
    isCountdownComplete.value = false;
  }

  String formatLapTime(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    final milliseconds = duration.inMilliseconds % 1000 ~/ 10;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}.${milliseconds.toString().padLeft(2, '0')}';
  }

  String formatLapInterval(int index) {
    if (index == 0) return formatLapTime(stopwatchLaps[index]);
    final interval = stopwatchLaps[index - 1] - stopwatchLaps[index];
    return '+${formatLapTime(interval)}';
  }
}
