enum AlarmType {
  normal,
  interval,
}

enum RepeatRule {
  once,
  daily,
  weekdays,
  weekends,
}

class Alarm {
  final int? id;
  final AlarmType type;
  final int? month;
  final int? day;
  final int hour;
  final int minute;
  final String label;
  final RepeatRule? repeatRule;
  final String? startDate;
  final String ringtoneId;
  final bool vibrate;
  final bool enabled;
  final bool skipOnce;
  final String createdAt;
  final String updatedAt;

  const Alarm({
    this.id,
    required this.type,
    this.month,
    this.day,
    required this.hour,
    required this.minute,
    required this.label,
    this.repeatRule,
    this.startDate,
    required this.ringtoneId,
    required this.vibrate,
    required this.enabled,
    required this.skipOnce,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Alarm.fromMap(Map<String, dynamic> map) {
    return Alarm(
      id: map['id'] as int?,
      type: AlarmType.values[map['type'] as int],
      month: map['month'] as int?,
      day: map['day'] as int?,
      hour: map['hour'] as int,
      minute: map['minute'] as int,
      label: map['label'] as String,
      repeatRule: map['repeat_rule'] != null
          ? RepeatRule.values[map['repeat_rule'] as int]
          : null,
      startDate: map['start_date'] as String?,
      ringtoneId: map['ringtone_id'] as String,
      vibrate: (map['vibrate'] as int) == 1,
      enabled: (map['enabled'] as int) == 1,
      skipOnce: (map['skip_once'] as int) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'type': type.index,
      'month': month,
      'day': day,
      'hour': hour,
      'minute': minute,
      'label': label,
      'repeat_rule': repeatRule?.index,
      'start_date': startDate,
      'ringtone_id': ringtoneId,
      'vibrate': vibrate ? 1 : 0,
      'enabled': enabled ? 1 : 0,
      'skip_once': skipOnce ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Alarm copyWith({
    int? id,
    AlarmType? type,
    int? month,
    int? day,
    int? hour,
    int? minute,
    String? label,
    RepeatRule? repeatRule,
    String? startDate,
    String? ringtoneId,
    bool? vibrate,
    bool? enabled,
    bool? skipOnce,
    String? createdAt,
    String? updatedAt,
  }) {
    return Alarm(
      id: id ?? this.id,
      type: type ?? this.type,
      month: month ?? this.month,
      day: day ?? this.day,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      label: label ?? this.label,
      repeatRule: repeatRule ?? this.repeatRule,
      startDate: startDate ?? this.startDate,
      ringtoneId: ringtoneId ?? this.ringtoneId,
      vibrate: vibrate ?? this.vibrate,
      enabled: enabled ?? this.enabled,
      skipOnce: skipOnce ?? this.skipOnce,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
