import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import '../../db_alarm_clock/db_alarm_clock.dart';
import '../../db_alarm_clock/alarm.dart';
import '../../db_alarm_clock/ringtone.dart';
import '../../utils/date_time_util.dart';
import '../../services/alarm_check_service.dart';

class AlarmClockRingLogic extends GetxController {
  final DatabaseService _dbService = Get.find<DatabaseService>();
  final AudioPlayer _audioPlayer = AudioPlayer();

  final alarm = Rx<Alarm?>(null);
  final ringtone = Rx<Ringtone?>(null);
  final isLoading = true.obs;
  final isPlaying = false.obs;

  Timer? _vibrationTimer;

  @override
  void onInit() {
    super.onInit();
    _initData();
    _setupAudioPlayerListeners();
  }

  @override
  void onClose() {
    _stopAlarm();
    _vibrationTimer?.cancel();
    _audioPlayer.dispose();
    super.onClose();
  }

  void _setupAudioPlayerListeners() {
    _audioPlayer.onPlayerComplete.listen((_) {
      if (isPlaying.value) {
        _playRingtone();
      }
    });
  }

  Future<void> _initData() async {
    try {
      isLoading.value = true;

      final args = Get.arguments;
      if (args != null && args is Alarm) {
        alarm.value = args;

        if (args.ringtoneId.isNotEmpty) {
          final ringtoneId = int.tryParse(args.ringtoneId);
          if (ringtoneId != null) {
            ringtone.value = await _dbService.getRingtoneById(ringtoneId);
          }
        }

        await _startAlarm();
      }

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to initialize alarm: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _startAlarm() async {
    try {
      await _playRingtone();

      if (alarm.value?.vibrate == true) {
        await _startVibration();
      }
    } catch (e) {
    }
  }

  Future<void> _playRingtone() async {
    try {
      if (ringtone.value != null) {
        final assetPath = ringtone.value!.assetPath.replaceFirst('assets/', '');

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
        await _audioPlayer.setReleaseMode(ReleaseMode.stop);

        await _audioPlayer.play(AssetSource(assetPath));
        isPlaying.value = true;

      }
    } catch (e) {
    }
  }

  Future<void> _startVibration() async {
    try {
      final hasVibrator = await Vibration.hasVibrator();

      if (hasVibrator == true) {
        if (Platform.isIOS) {

          try {
            await Vibration.vibrate(duration: 100);
          } catch (e) {
          }

          try {
            HapticFeedback.heavyImpact();
          } catch (e) {
          }

          _vibrationTimer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
            try {
              Vibration.vibrate(duration: 100);
              HapticFeedback.heavyImpact();

              Future.delayed(const Duration(milliseconds: 200), () {
                HapticFeedback.mediumImpact();
              });
            } catch (e) {
            }
          });

        } else {
          await Vibration.vibrate(
            pattern: [0, 1000, 1000, 1000, 1000, 1000],
            repeat: 0,
          );
        }
      }
    } catch (e) {
    }
  }

  Future<void> _stopAlarm() async {
    try {
      if (isPlaying.value) {
        await _audioPlayer.stop();
        isPlaying.value = false;
      }

      _vibrationTimer?.cancel();
      _vibrationTimer = null;

      await Vibration.cancel();
    } catch (e) {
    }
  }

  Future<void> _disableAlarm() async {
    final currentAlarm = alarm.value;
    if (currentAlarm?.id == null) return;

    try {
      final updatedAlarm = currentAlarm!.copyWith(
        enabled: false,
        updatedAt: DateTimeUtil.getCurrentDateTime(),
      );

      await _dbService.updateAlarm(updatedAlarm);

      try {
        Get.find<AlarmCheckService>().updateAlarm(updatedAlarm);
      } catch (e) {
      }

    } catch (e) {
    }
  }

  Future<void> onDismissTap() async {
    await _stopAlarm();

    if (alarm.value?.repeatRule == RepeatRule.once) {
      await _disableAlarm();
    }

    Get.back(result: true);
  }
}
