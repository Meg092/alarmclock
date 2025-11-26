class Ringtone {
  final int? id;
  final String name;
  final String assetPath;
  final int sortOrder;
  final String createdAt;
  final String updatedAt;

  const Ringtone({
    this.id,
    required this.name,
    required this.assetPath,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Ringtone.fromMap(Map<String, dynamic> map) {
    return Ringtone(
      id: map['id'] as int?,
      name: map['name'] as String,
      assetPath: map['asset_path'] as String,
      sortOrder: map['sort_order'] as int,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'asset_path': assetPath,
      'sort_order': sortOrder,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Ringtone copyWith({
    int? id,
    String? name,
    String? assetPath,
    int? sortOrder,
    String? createdAt,
    String? updatedAt,
  }) {
    return Ringtone(
      id: id ?? this.id,
      name: name ?? this.name,
      assetPath: assetPath ?? this.assetPath,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
