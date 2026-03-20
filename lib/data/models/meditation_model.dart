import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/meditation_entity.dart';

class MeditationModel extends MeditationEntity {
  const MeditationModel({
    required super.meditationId,
    required super.title,
    required super.description,
    required super.category,
    required super.thumbnailUrl,
    required super.audioUrl,
    super.videoUrl,
    required super.duration,
    required super.level,
    required super.teacherName,
    required super.createdAt,
    required super.status,
  });

  factory MeditationModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseDate(dynamic date) {
      if (date == null) return DateTime.now();
      if (date is Timestamp) return date.toDate();
      if (date is String) return DateTime.tryParse(date) ?? DateTime.now();
      return DateTime.now();
    }

    return MeditationModel(
      meditationId: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      thumbnailUrl: map['thumbnailUrl'] ?? '',
      audioUrl: map['audioUrl'] ?? '',
      videoUrl: map['videoUrl'],
      duration: map['duration'] ?? 0,
      level: map['level'] ?? 'Beginner',
      teacherName: map['teacherName'] ?? '',
      createdAt: parseDate(map['createdAt']),
      status: map['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'thumbnailUrl': thumbnailUrl,
      'audioUrl': audioUrl,
      'videoUrl': videoUrl,
      'duration': duration,
      'level': level,
      'teacherName': teacherName,
      'createdAt': createdAt.toIso8601String(),
      'status': status,
    };
  }
}
