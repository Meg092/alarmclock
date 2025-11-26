import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import '../../db_alarm_clock/db_alarm_clock.dart';
import '../../db_alarm_clock/ringtone.dart';

enum PomodoroState {
  idle,
  focus,
  focusPause,
  focusComplete,
  rest,
  restPause,
  restComplete,
}

class AlarmClockPomodoroLogic extends GetxController {
  final DatabaseService _dbService = Get.find<DatabaseService>();
  final AudioPlayer _audioPlayer = AudioPlayer();

  final state = PomodoroState.idle.obs;
  final remainingSeconds = 0.obs;
  final label = 'fcffw'.obs;
  final enableReminder = true.obs;
  final enableVibration = true.obs;
  final enableSound = true.obs;
  final focusDuration = 25.obs;
  final breakDuration = 5.obs;

  Timer? _timer;
  Timer? _vibrationTimer;
  int _totalSeconds = 0;
  Ringtone? _defaultRingtone;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  @override
  void onClose() {
    _timer?.cancel();
    _vibrationTimer?.cancel();
    _audioPlayer.dispose();
    super.onClose();
  }

  Future<void> _loadSettings() async {
    try {
      focusDuration.value = 25;
      breakDuration.value = 5;

      final setting = await _dbService.getSetting();
      if (setting != null) {
        _defaultRingtone = await _dbService.getRingtoneById(setting.ringtoneId);
      }
    } catch (e) {
      Get.log('加载番茄钟设置失败: $e');
    }
  }

  String get timeDisplay {
    final minutes = remainingSeconds.value ~/ 60;
    final seconds = remainingSeconds.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  double get progress {
    if (_totalSeconds == 0) return 0.0;
    return remainingSeconds.value / _totalSeconds;
  }

  void startFocus() {
    _totalSeconds = focusDuration.value * 60;
    remainingSeconds.value = _totalSeconds;
    state.value = PomodoroState.focus;
    _startTimer();
  }

  void startRest() {
    _totalSeconds = breakDuration.value * 60;
    remainingSeconds.value = _totalSeconds;
    state.value = PomodoroState.rest;
    _startTimer();
  }

  void pause() {
    _timer?.cancel();
    if (state.value == PomodoroState.focus) {
      state.value = PomodoroState.focusPause;
    } else if (state.value == PomodoroState.rest) {
      state.value = PomodoroState.restPause;
    }
  }

  void resume() {
    if (state.value == PomodoroState.focusPause) {
      state.value = PomodoroState.focus;
    } else if (state.value == PomodoroState.restPause) {
      state.value = PomodoroState.rest;
    }
    _startTimer();
  }

  void stop() {
    _timer?.cancel();
    state.value = PomodoroState.idle;
    remainingSeconds.value = 0;
    _totalSeconds = 0;
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
      } else {
        _onTimerComplete();
      }
    });
  }

  void _onTimerComplete() {
    _timer?.cancel();

    if (state.value == PomodoroState.focus) {
      _onFocusComplete();
    } else if (state.value == PomodoroState.rest) {
      _onRestComplete();
    }
  }

  void _onFocusComplete() {
    _timer?.cancel();

    state.value = PomodoroState.focusComplete;

    if (enableVibration.value) {
      _startVibration();
    }
    if (enableSound.value) {
      _playRingtone();
    }
  }

  void _onRestComplete() {
    _timer?.cancel();

    state.value = PomodoroState.restComplete;

    if (enableVibration.value) {
      _startVibration();
    }
    if (enableSound.value) {
      _playRingtone();
    }
  }

  void startRestFromDialog() {
    _stopAlarm();
    startRest();
  }

  void skipRest() {
    _stopAlarm();
    stop();
  }

  void continueFocus() {
    _stopAlarm();
    startFocus();
  }

  void finishSession() {
    _stopAlarm();
    stop();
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
    _vibrationTimer?.cancel();
    _vibrationTimer = null;
    _audioPlayer.stop();
  }

  void onLabelTap() {
    final textController = TextEditingController(text: label.value);
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1e293b),
        title: const Text('Focus Label', style: TextStyle(color: Colors.white)),
        content: TextField(
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Enter focus label',
            hintStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          controller: textController,
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              label.value = value.trim();
            }
            Get.back();
          },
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
              if (textController.text.trim().isNotEmpty) {
                label.value = textController.text.trim();
              }
              Get.back();
            },
            child: const Text('OK', style: TextStyle(color: Color(0xFF00D9FF))),
          ),
        ],
      ),
    );
  }

  void onReminderToggle(bool value) {
    enableReminder.value = value;
  }

  void reset() {
    _timer?.cancel();
    state.value = PomodoroState.idle;
    remainingSeconds.value = 0;
    _totalSeconds = 0;
  }

  void openSettings() {
  }

  String get buttonText {
    switch (state.value) {
      case PomodoroState.idle:
        return 'Start';
      case PomodoroState.focus:
      case PomodoroState.rest:
        return 'Pause';
      case PomodoroState.focusPause:
      case PomodoroState.restPause:
        return 'Resume';
      case PomodoroState.focusComplete:
      case PomodoroState.restComplete:
        return 'Pause';
    }
  }

  void onButtonTap() {
    switch (state.value) {
      case PomodoroState.idle:
        startFocus();
        break;
      case PomodoroState.focus:
      case PomodoroState.rest:
        pause();
        break;
      case PomodoroState.focusPause:
      case PomodoroState.restPause:
        resume();
        break;
      case PomodoroState.focusComplete:
      case PomodoroState.restComplete:
        break;
    }
  }
}
