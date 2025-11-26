import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../db_alarm_clock/db_alarm_clock.dart';
import '../../db_alarm_clock/ringtone.dart';

class AlarmClockRingtoneLogic extends GetxController {
  final DatabaseService _dbService = Get.find<DatabaseService>();
  final AudioPlayer _audioPlayer = AudioPlayer();

  final ringtones = <Ringtone>[].obs;
  final selectedId = ''.obs;
  final isLoading = true.obs;
  final isPlaying = false.obs;
  String? currentPlayingId;

  @override
  void onInit() {
    super.onInit();
    _initData();
    _setupAudioPlayerListeners();
  }

  @override
  void onClose() {
    _audioPlayer.dispose();
    super.onClose();
  }

  void _setupAudioPlayerListeners() {
    _audioPlayer.onPlayerComplete.listen((_) {
      isPlaying.value = false;
      currentPlayingId = null;
    });

    _audioPlayer.onPlayerStateChanged.listen((state) {
    });

    _audioPlayer.onLog.listen((msg) {
    });
  }

  Future<void> _initData() async {
    try {
      isLoading.value = true;

      final args = Get.arguments;
      if (args != null && args is Map) {
        final selectedIdValue = args['selectedId'];
        if (selectedIdValue != null) {
          selectedId.value = selectedIdValue.toString();
        }
      }

      ringtones.value = await _dbService.getRingtones();

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to load ringtones: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> onRingtoneTap(Ringtone ringtone) async {
    try {
      selectedId.value = ringtone.id.toString();

      await playRingtone(ringtone);
    } catch (e) {
    }
  }

  Future<void> playRingtone(Ringtone ringtone) async {
    try {
      if (currentPlayingId == ringtone.id.toString() && isPlaying.value) {
        await stopRingtone();
        return;
      }

      await stopRingtone();

      final assetPath = ringtone.assetPath.replaceFirst('assets/', '');

      await _audioPlayer.setVolume(1.0);
      await _audioPlayer.setReleaseMode(ReleaseMode.stop);

      await _audioPlayer.play(AssetSource(assetPath));
      isPlaying.value = true;
      currentPlayingId = ringtone.id.toString();

    } catch (e) {
    }
  }

  Future<void> stopRingtone() async {
    try {
      if (isPlaying.value) {
        await _audioPlayer.stop();
        isPlaying.value = false;
        currentPlayingId = null;
      }
    } catch (e) {
    }
  }

  bool isSelected(Ringtone ringtone) {
    return selectedId.value == ringtone.id.toString();
  }

  Future<void> onBackPressed() async {
    await stopRingtone();

    if (selectedId.value.isNotEmpty) {
      final ringtoneId = int.tryParse(selectedId.value);
      Get.back(result: ringtoneId);
    } else {
      Get.back();
    }
  }
}
