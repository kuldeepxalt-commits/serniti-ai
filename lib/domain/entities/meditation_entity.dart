import 'package:equatable/equatable.dart';

class MeditationEntity extends Equatable {
  final String meditationId;
  final String title;
  final String description;
  final String category;
  final String thumbnailUrl;
  final String audioUrl;
  final String? videoUrl;
  final int duration; // in seconds
  final String level;
  final String teacherName;
  final DateTime createdAt;
  final String status;

  const MeditationEntity({
    required this.meditationId,
    required this.title,
    required this.description,
    required this.category,
    required this.thumbnailUrl,
    required this.audioUrl,
    this.videoUrl,
    required this.duration,
    required this.level,
    required this.teacherName,
    required this.createdAt,
    required this.status,
  });

  @override
  List<Object?> get props => [
        meditationId,
        title,
        description,
        category,
        thumbnailUrl,
        audioUrl,
        videoUrl,
        duration,
        level,
        teacherName,
        createdAt,
        status,
      ];
}
