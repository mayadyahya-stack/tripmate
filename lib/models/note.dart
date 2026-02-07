/// تصنيفات الملاحظات
enum NoteCategory {
  important('مهمة', 'important'),
  tips('نصائح', 'tips'),
  emergency('طوارئ', 'emergency'),
  general('عامة', 'general');

  final String arabicName;
  final String value;
  const NoteCategory(this.arabicName, this.value);

  static NoteCategory fromString(String value) {
    return NoteCategory.values.firstWhere(
      (e) => e.value == value,
      orElse: () => NoteCategory.general,
    );
  }
}

/// نموذج الملاحظة
class Note {
  final int? id;
  final int tripId;
  final String content;
  final NoteCategory category;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note({
    this.id,
    required this.tripId,
    required this.content,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trip_id': tripId,
      'content': content,
      'category': category.value,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as int?,
      tripId: map['trip_id'] as int,
      content: map['content'] as String,
      category: NoteCategory.fromString(map['category'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Note copyWith({
    int? id,
    int? tripId,
    String? content,
    NoteCategory? category,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      content: content ?? this.content,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
