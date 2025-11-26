class MemorialDay {
  final int? id;
  final String title;
  final String date;
  final String? note;
  final String createdAt;
  final String updatedAt;

  const MemorialDay({
    this.id,
    required this.title,
    required this.date,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MemorialDay.fromMap(Map<String, dynamic> map) {
    return MemorialDay(
      id: map['id'] as int?,
      title: map['title'] as String,
      date: map['date'] as String,
      note: map['note'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'date': date,
      'note': note,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  MemorialDay copyWith({
    int? id,
    String? title,
    String? date,
    String? note,
    String? createdAt,
    String? updatedAt,
  }) {
    return MemorialDay(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
