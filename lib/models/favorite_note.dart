/// Kullanıcının favori durağına eklediği kişisel zamanlama / biniş notu modeli.
class FavoriteNote {
  final String id;
  final String stopId;
  final String targetTime; // örn. "08:10"
  final String note;
  final DateTime createdAt;

  const FavoriteNote({
    required this.id,
    required this.stopId,
    required this.targetTime,
    required this.note,
    required this.createdAt,
  });

  FavoriteNote copyWith({
    String? id,
    String? stopId,
    String? targetTime,
    String? note,
    DateTime? createdAt,
  }) {
    return FavoriteNote(
      id: id ?? this.id,
      stopId: stopId ?? this.stopId,
      targetTime: targetTime ?? this.targetTime,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory FavoriteNote.fromMap(Map<String, dynamic> map) {
    final rawDate = map['createdAt'] as String?;
    return FavoriteNote(
      id: (map['id'] as String?)?.trim() ?? '',
      stopId: (map['stopId'] as String?)?.trim() ?? 'c08',
      targetTime: (map['targetTime'] as String?)?.trim() ?? '08:00',
      note: (map['note'] as String?)?.trim() ?? '',
      createdAt: (rawDate != null ? DateTime.tryParse(rawDate) : null) ??
          DateTime.now(),
    );
  }

  factory FavoriteNote.fromJson(Map<String, dynamic> json) =>
      FavoriteNote.fromMap(json);

  Map<String, dynamic> toMap() => {
        'id': id,
        'stopId': stopId,
        'targetTime': targetTime,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  Map<String, dynamic> toJson() => toMap();
}
