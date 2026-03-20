import '../../domain/entities/progress_entity.dart';

class ProgressModel extends ProgressEntity {
  const ProgressModel({
    required super.userId,
    required super.totalMinutes,
    required super.totalSessions,
    required super.streakDays,
    required super.lastSessionDate,
    super.detoxTimeMinutes = 0,
  });

  factory ProgressModel.fromMap(Map<String, dynamic> map, String id) {
    return ProgressModel(
      userId: id,
      totalMinutes: map['totalMinutes'] ?? 0,
      totalSessions: map['totalSessions'] ?? 0,
      streakDays: map['streakDays'] ?? 0,
      lastSessionDate: map['lastSessionDate'] != null 
          ? DateTime.parse(map['lastSessionDate']) 
          : DateTime.now(),
      detoxTimeMinutes: map['detoxTimeMinutes'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'totalMinutes': totalMinutes,
      'totalSessions': totalSessions,
      'streakDays': streakDays,
      'lastSessionDate': lastSessionDate.toIso8601String(),
      'detoxTimeMinutes': detoxTimeMinutes,
    };
  }
}
