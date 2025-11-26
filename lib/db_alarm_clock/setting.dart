class Setting {
  final int? id;
  final int ringtoneId;
  final bool showSeconds;
  final bool showUnits;
  final bool is24Hour;
  final bool showDate;
  final bool vibrate;
  final String createdAt;
  final String updatedAt;

  const Setting({
    this.id,
    required this.ringtoneId,
    required this.showSeconds,
    required this.showUnits,
    required this.is24Hour,
    required this.showDate,
    required this.vibrate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Setting.fromMap(Map<String, dynamic> map) {
    return Setting(
      id: map['id'] as int?,
      ringtoneId: map['ringtone_id'] as int,
      showSeconds: (map['show_seconds'] as int) == 1,
      showUnits: (map['show_units'] as int) == 1,
      is24Hour: (map['is_24_hour'] as int) == 1,
      showDate: (map['show_date'] as int) == 1,
      vibrate: (map['vibrate'] as int) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'ringtone_id': ringtoneId,
      'show_seconds': showSeconds ? 1 : 0,
      'show_units': showUnits ? 1 : 0,
      'is_24_hour': is24Hour ? 1 : 0,
      'show_date': showDate ? 1 : 0,
      'vibrate': vibrate ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Setting copyWith({
    int? id,
    int? ringtoneId,
    bool? showSeconds,
    bool? showUnits,
    bool? is24Hour,
    bool? showDate,
    bool? vibrate,
    String? createdAt,
    String? updatedAt,
  }) {
    return Setting(
      id: id ?? this.id,
      ringtoneId: ringtoneId ?? this.ringtoneId,
      showSeconds: showSeconds ?? this.showSeconds,
      showUnits: showUnits ?? this.showUnits,
      is24Hour: is24Hour ?? this.is24Hour,
      showDate: showDate ?? this.showDate,
      vibrate: vibrate ?? this.vibrate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
