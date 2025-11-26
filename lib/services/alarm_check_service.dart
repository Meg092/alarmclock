import 'dart:async';
import 'package:get/get.dart';
import '../db_alarm_clock/db_alarm_clock.dart';
import '../db_alarm_clock/alarm.dart';
import '../db_alarm_clock/memorial_day.dart';
import '../utils/date_time_util.dart';
import '../pages/alarm_clock_alarm_list/alarm_clock_alarm_list_logic.dart';

class AlarmCheckService extends GetxService {
  final DatabaseService _dbService = Get.find<DatabaseService>();

  Timer? _checkTimer;
  Timer? _memorialCheckTimer;
  Timer? _midnightResetTimer;
  final List<Alarm> _alarms = [];
  final Map<int, DateTime> _lastTriggered = {};
  final Set<String> _triggeredMemorials = {};

  Future<void> start() async {
    if (_checkTimer != null && _checkTimer!.isActive) {
      return;
    }

    await refreshAlarms();

    await _checkAlarms();

    final now = DateTime.now();
    final needDelay = now.second > 0 || now.millisecond >= 100;
    final nextMinute = needDelay
        ? DateTime(now.year, now.month, now.day, now.hour, now.minute + 1, 0, 0)
        : DateTime(now.year, now.month, now.day, now.hour, now.minute, 0, 0);
    final delayToNextMinute = nextMinute.difference(now);

    _checkTimer = Timer(delayToNextMinute, () {
      _checkAlarms();
      _checkTimer = Timer.periodic(const Duration(minutes: 1), (_) {
        _checkAlarms();
      });
    });

    _startMemorialCheck();

    _startMidnightReset();
  }

  void stop() {
    _checkTimer?.cancel();
    _checkTimer = null;
    _memorialCheckTimer?.cancel();
    _memorialCheckTimer = null;
    _midnightResetTimer?.cancel();
    _midnightResetTimer = null;
  }

  Future<void> refreshAlarms() async {
    try {
      final allAlarms = await _dbService.getAlarms();
      _alarms.clear();
      _alarms.addAll(allAlarms.where((a) => a.enabled));
    } catch (e) {
      // Ignore error
    }
  }

  void updateAlarmList(List<Alarm> alarms) {
    _alarms.clear();
    _alarms.addAll(alarms.where((a) => a.enabled));
  }

  void addAlarm(Alarm alarm) {
    if (alarm.enabled) {
      final index = _alarms.indexWhere((a) => a.id == alarm.id);
      if (index == -1) {
        _alarms.add(alarm);
      } else {
        _alarms[index] = alarm;
      }
    } else {
      removeAlarm(alarm.id);
    }
  }

  void updateAlarm(Alarm alarm) {
    if (alarm.enabled) {
      final index = _alarms.indexWhere((a) => a.id == alarm.id);
      if (index != -1) {
        _alarms[index] = alarm;
      } else {
        _alarms.add(alarm);
      }
    } else {
      removeAlarm(alarm.id);
    }
  }

  void removeAlarm(int? alarmId) {
    if (alarmId == null) return;
    _alarms.removeWhere((a) => a.id == alarmId);
    _lastTriggered.remove(alarmId);
  }

  Future<void> _checkAlarms() async {
    final now = DateTime.now();

    for (final alarm in _alarms) {
      try {
        bool shouldRing = false;

        if (alarm.type == AlarmType.normal) {
          shouldRing = await _shouldRingNormalAlarm(alarm, now);
        } else if (alarm.type == AlarmType.interval) {
          shouldRing = await _shouldRingIntervalAlarm(alarm, now);
        }

        if (shouldRing) {
          _triggerAlarm(alarm);
        }
      } catch (e) {
        // Ignore error
      }
    }
  }

  Future<bool> _shouldRingNormalAlarm(Alarm alarm, DateTime now) async {
    if (!alarm.enabled) return false;

    if (now.hour != alarm.hour || now.minute != alarm.minute) {
      return false;
    }

    if (!_matchesRepeatRule(alarm, now)) {
      return false;
    }

    if (_isRecentlyTriggered(alarm.id)) {
      return false;
    }

    if (alarm.skipOnce) {
      await _resetSkipOnce(alarm);
      return false;
    }

    return true;
  }

  Future<bool> _shouldRingIntervalAlarm(Alarm alarm, DateTime now) async {
    if (!alarm.enabled) return false;

    final totalMinutes =
        (alarm.month ?? 0) * 30 * 24 * 60 +
        (alarm.day ?? 0) * 24 * 60 +
        alarm.hour * 60 +
        alarm.minute;
    if (totalMinutes == 0) {
      return false;
    }

    final ringTimes = _calculateIntervalRingTimes(alarm, now);
    final currentTime = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    );

    bool matches = false;
    for (final ringTime in ringTimes) {
      final ringDateTime = DateTime(
        ringTime.year,
        ringTime.month,
        ringTime.day,
        ringTime.hour,
        ringTime.minute,
      );
      if (ringDateTime.isAtSameMomentAs(currentTime)) {
        matches = true;
        break;
      }
    }

    if (!matches) {
      return false;
    }

    if (_isRecentlyTriggered(alarm.id)) {
      return false;
    }

    if (alarm.skipOnce) {
      await _resetSkipOnce(alarm);
      return false;
    }

    return true;
  }

  bool _matchesRepeatRule(Alarm alarm, DateTime now) {
    if (alarm.repeatRule == null) {
      return true;
    }

    switch (alarm.repeatRule!) {
      case RepeatRule.once:
        try {
          final createdAt = DateTimeUtil.parseDateTime(alarm.createdAt);
          if (createdAt != null) {
            final createdDate = DateTime(
              createdAt.year,
              createdAt.month,
              createdAt.day,
            );
            final currentDate = DateTime(now.year, now.month, now.day);
            return createdDate.isAtSameMomentAs(currentDate);
          }
        } catch (e) {
          // Ignore parse error
        }
        return true;
      case RepeatRule.daily:
        return true;
      case RepeatRule.weekdays:
        return now.weekday >= 1 && now.weekday <= 5;
      case RepeatRule.weekends:
        return now.weekday == 6 || now.weekday == 7;
    }
  }

  List<DateTime> _calculateIntervalRingTimes(Alarm alarm, DateTime now) {
    final List<DateTime> ringTimes = [];

    if (alarm.startDate == null) {
      return ringTimes;
    }

    final startDate = DateTimeUtil.parseDate(alarm.startDate!);
    if (startDate == null) {
      return ringTimes;
    }

    final totalMinutes =
        (alarm.month ?? 0) * 30 * 24 * 60 +
        (alarm.day ?? 0) * 24 * 60 +
        alarm.hour * 60 +
        alarm.minute;

    if (totalMinutes == 0) {
      return ringTimes;
    }

    final interval = Duration(minutes: totalMinutes);

    var ringTime = startDate;

    while (ringTime.add(interval).isBefore(now) ||
        ringTime.add(interval).isAtSameMomentAs(now)) {
      ringTime = ringTime.add(interval);
    }

    if (ringTime.isBefore(now) || ringTime.isAtSameMomentAs(now)) {
      ringTimes.add(ringTime);
    }
    final nextTime = ringTime.add(interval);
    ringTimes.add(nextTime);

    return ringTimes;
  }

  bool _isRecentlyTriggered(int? alarmId) {
    if (alarmId == null) return false;

    final lastTriggered = _lastTriggered[alarmId];
    if (lastTriggered == null) {
      return false;
    }

    final now = DateTime.now();
    final diff = now.difference(lastTriggered);
    return diff.inMinutes < 1;
  }

  Future<void> _resetSkipOnce(Alarm alarm) async {
    if (alarm.id == null) return;

    try {
      final updatedAlarm = alarm.copyWith(
        skipOnce: false,
        updatedAt: DateTimeUtil.getCurrentDateTime(),
      );
      await _dbService.updateAlarm(updatedAlarm);

      final index = _alarms.indexWhere((a) => a.id == alarm.id);
      if (index != -1) {
        _alarms[index] = updatedAlarm;
      }

      _notifyAlarmListRefresh();
    } catch (e) {
      // Ignore error
    }
  }

  void _triggerAlarm(Alarm alarm) async {
    if (alarm.id == null) return;

    _lastTriggered[alarm.id!] = DateTime.now();

    try {
      final result = await Get.toNamed(
        '/alarm_clock_ring',
        arguments: alarm,
      );

      if (result == true) {
        _notifyAlarmListRefresh();
      }
    } catch (e) {
      // Ignore error
    }
  }

  void _notifyAlarmListRefresh() {
    try {
      if (Get.isRegistered<AlarmClockAlarmListLogic>()) {
        final alarmListLogic = Get.find<AlarmClockAlarmListLogic>();
        alarmListLogic.loadAlarms();
      }
    } catch (e) {
      // Ignore error
    }
  }

  void _startMemorialCheck() {
    final now = DateTime.now();

    var next8AM = DateTime(now.year, now.month, now.day, 8, 0, 0);

    if (now.isAfter(next8AM)) {
      next8AM = next8AM.add(const Duration(days: 1));
    }

    final delayTo8AM = next8AM.difference(now);

    _memorialCheckTimer = Timer(delayTo8AM, () {
      _checkMemorials();
      _memorialCheckTimer = Timer.periodic(const Duration(days: 1), (_) {
        _checkMemorials();
      });
    });
  }

  void _startMidnightReset() {
    final now = DateTime.now();

    var nextMidnight = DateTime(now.year, now.month, now.day + 1, 0, 0, 0);

    final delayToMidnight = nextMidnight.difference(now);

    _midnightResetTimer = Timer(delayToMidnight, () {
      _triggeredMemorials.clear();

      _midnightResetTimer = Timer.periodic(const Duration(days: 1), (_) {
        _triggeredMemorials.clear();
      });
    });
  }

  Future<void> _checkMemorials() async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final todayKey = DateTimeUtil.formatDate(today);

      final memorials = await _dbService.getMemorialDays();

      for (final memorial in memorials) {
        try {
          final memorialDate = DateTimeUtil.parseDate(memorial.date);
          if (memorialDate == null) {
            continue;
          }

          if (memorialDate.month == today.month &&
              memorialDate.day == today.day) {
            final memorialKey = '${todayKey}_${memorial.id}';
            if (_triggeredMemorials.contains(memorialKey)) {
              continue;
            }

            final alarm = await _createMemorialAlarm(memorial);
            if (alarm != null) {
              _triggerMemorialAlarm(alarm, memorial, memorialKey);
            }
          }
        } catch (e) {
          // Ignore error
        }
      }
    } catch (e) {
      // Ignore error
    }
  }

  Future<Alarm?> _createMemorialAlarm(MemorialDay memorial) async {
    try {
      final now = DateTime.now();

      final setting = await _dbService.getSetting();
      final ringtoneId = setting?.ringtoneId.toString() ?? '1';

      final alarm = Alarm(
        id: null,
        type: AlarmType.normal,
        hour: now.hour,
        minute: now.minute,
        label: memorial.title,
        repeatRule: RepeatRule.once,
        ringtoneId: ringtoneId,
        vibrate: setting?.vibrate ?? true,
        enabled: true,
        skipOnce: false,
        createdAt: DateTimeUtil.getCurrentDateTime(),
        updatedAt: DateTimeUtil.getCurrentDateTime(),
      );

      return alarm;
    } catch (e) {
      return null;
    }
  }

  void _triggerMemorialAlarm(
    Alarm alarm,
    MemorialDay memorial,
    String memorialKey,
  ) async {
    try {
      _triggeredMemorials.add(memorialKey);

      await Get.toNamed('/alarm_clock_ring', arguments: alarm);
    } catch (e) {
      // Ignore error
    }
  }

  @override
  void onClose() {
    stop();
    super.onClose();
  }
}
