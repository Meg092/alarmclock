import 'package:get/get.dart';
import '../../db_alarm_clock/db_alarm_clock.dart';
import '../alarm_clock_clock/alarm_clock_clock_logic.dart';

class AlarmClockSettingsLogic extends GetxController {
  final DatabaseService _dbService = Get.find<DatabaseService>();

  void _notifyClockRefresh() {
    if (Get.isRegistered<AlarmClockClockLogic>()) {
      Get.find<AlarmClockClockLogic>().refreshSettings();
    }
  }

  final selectedRingtone = 'Default'.obs;

  final showSeconds = true.obs;
  final showUnits = true.obs;
  final use24HourFormat = false.obs;
  final showDate = true.obs;

  final version = '0.0.1'.obs;

  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      isLoading.value = true;

      final setting = await _dbService.getSetting();
      if (setting != null) {
        final defaultRingtone = await _dbService.getRingtoneById(
          setting.ringtoneId,
        );
        if (defaultRingtone != null) {
          selectedRingtone.value = defaultRingtone.name;
        }

        showSeconds.value = setting.showSeconds;
        showUnits.value = setting.showUnits;
        use24HourFormat.value = setting.is24Hour;
        showDate.value = setting.showDate;
      }

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.log('加载设置失败: $e');
    }
  }

  void onRingtoneTap() async {
    try {
      final defaultRingtoneId = await _dbService.getDefaultRingtoneId();
      final result = await Get.toNamed(
        '/alarm_clock_ringtone',
        arguments: {'selectedId': defaultRingtoneId?.toString() ?? ''},
      );

      if (result != null && result is int) {
        await _dbService.setDefaultRingtoneId(result);
        await _loadSettings();
        Get.snackbar(
          '成功',
          '铃声设置已保存',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 1),
        );
      }
    } catch (e) {
      Get.snackbar('错误', '保存铃声失败: $e', snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> onShowSecondsToggle(bool value) async {
    try {
      showSeconds.value = value;
      await _dbService.setShowSeconds(value);
      _notifyClockRefresh();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save setting: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      showSeconds.value = !value;
    }
  }

  Future<void> onShowUnitsToggle(bool value) async {
    try {
      showUnits.value = value;
      await _dbService.setShowUnits(value);
      _notifyClockRefresh();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save setting: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      showUnits.value = !value;
    }
  }

  Future<void> on24HourFormatToggle(bool value) async {
    try {
      use24HourFormat.value = value;
      await _dbService.setIs24Hour(value);
      _notifyClockRefresh();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save setting: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      use24HourFormat.value = !value;
    }
  }

  Future<void> onShowDateToggle(bool value) async {
    try {
      showDate.value = value;
      await _dbService.setShowDate(value);
      _notifyClockRefresh();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save setting: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      showDate.value = !value;
    }
  }

}
