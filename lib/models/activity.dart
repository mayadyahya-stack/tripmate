/// نموذج النشاط اليومي
class Activity {
  final int? id;
  final int tripId;
  final int dayNumber;
  final DateTime activityDate;
  final String time;
  final String title;
  final String? location;
  final String? description;
  final bool isCompleted;
  final DateTime createdAt;

  Activity({
    this.id,
    required this.tripId,
    required this.dayNumber,
    required this.activityDate,
    required this.time,
    required this.title,
    this.location,
    this.description,
    this.isCompleted = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trip_id': tripId,
      'day_number': dayNumber,
      'activity_date': activityDate.toIso8601String(),
      'time': time,
      'title': title,
      'location': location,
      'description': description,
      'is_completed': isCompleted ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'] as int?,
      tripId: map['trip_id'] as int,
      dayNumber: map['day_number'] as int,
      activityDate: DateTime.parse(map['activity_date'] as String),
      time: map['time'] as String,
      title: map['title'] as String,
      location: map['location'] as String?,
      description: map['description'] as String?,
      isCompleted: (map['is_completed'] as int) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Activity copyWith({
    int? id,
    int? tripId,
    int? dayNumber,
    DateTime? activityDate,
    String? time,
    String? title,
    String? location,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return Activity(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      dayNumber: dayNumber ?? this.dayNumber,
      activityDate: activityDate ?? this.activityDate,
      time: time ?? this.time,
      title: title ?? this.title,
      location: location ?? this.location,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
