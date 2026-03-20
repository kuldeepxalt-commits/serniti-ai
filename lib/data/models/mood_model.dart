import '../../domain/entities/mood_entity.dart';

class MoodModel extends MoodEntity {
  const MoodModel({
    required super.userId,
    required super.mood,
    required super.date,
  });

  factory MoodModel.fromMap(Map<String, dynamic> map) {
    return MoodModel(
      userId: map['userId'] ?? '',
      mood: map['mood'] ?? '',
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'mood': mood,
      'date': date.toIso8601String(),
    };
  }
}
